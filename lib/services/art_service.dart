import '../core/lang.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;

import 'content_sync.dart';
import 'learner_prefs.dart';
import '../core/prefs.dart';
import '../data/pair_cut_episodes.dart';

/// 단어 그림·회화 장면 컷(talkverse.uk 공용 그림 저장소) — 일본어앱 art_service.dart 이식(2026-11-02).
///
/// talkverse.uk 세션이 Cloudflare 에 올린 공개 API(인증 없음):
/// - 목록 `GET https://auth.talkverse.uk/art/th/manifest?level=R1` (level 생략 = 전체, `food` = 태국 음식 50)
///   → `{lang, level, count, base, items:[{id, rank, level, word, reading, ko, en, pos, key_1024, key_512}]}`
/// - 그림 = `base + key` (512·1024 webp, 1년 캐시). 태국 전용 그림이 있으면 그것, 없으면 일본어 그림을 공유(일본색 그림은 제외).
/// 매니페스트는 Prefs 에 하루 캐시하고, 없으면 그림 없이 타일이 그대로 나온다(실패해도 화면은 멀쩡해야 한다).
class ArtService {
  ArtService._();
  static final ArtService instance = ArtService._();

  static const manifestUrl = 'https://auth.talkverse.uk/art/${Lang.code}/manifest';
  /// 회화 장면 컷: `GET …/art/th/scene/manifest?episode=<편id>` → items[{episode,cut,key_1168,key_584,w,h}], 그림 = base+key.
  /// 컷 번호 N = A·B 대화 한 쌍(턴 2개)당 1장(N 은 1부터). 그림에는 말풍선·글자가 없고 앱이 얹는다. (회화 작성 시작 뒤 채움)
  static const sceneManifestUrl = 'https://auth.talkverse.uk/art/${Lang.code}/scene/manifest';
  final Map<String, Map<int, String>> _scene = {}; // 편id → {컷번호 → URL(584폭)}
  final Map<String, Future<void>> _sceneLoading = {};
  static const _prefKey = 'art_manifest_th_v1';
  static const _prefAt = 'art_manifest_th_at';
  static const _ttl = Duration(hours: 24);

  String _base = '';
  final Map<String, String> _byWord = {}; // word → key_512
  Future<void>? _loading;
  bool get isLoaded => _byWord.isNotEmpty;

  /// 단어(표제어)로 512px 그림 주소 — 낱말이 정확히 같을 때만. 없으면 null.
  /// 순위로는 찾지 않는다 — 그림 목록의 순위가 단어표와 달라 엉뚱한 그림이 붙는다(「달걀」에 스님 그림, 2026-12-26).
  Future<String?> urlFor(String word) async {
    await _ensure();
    return urlForSync(word);
  }

  /// 로드 없이 즉시 조회(이미 받아 둔 경우만).
  String? urlForSync(String word) {
    final key = _byWord[word.trim()];
    if (key == null || _base.isEmpty) return null;
    return _base.endsWith('/') ? '$_base$key' : '$_base/$key';
  }

  /// 문장의 낱말([words] = 쪼갠 낱말 차례대로) 중 그림이 있는 가장 긴 것 — 새 단어·핵심 표현에 그림이 없을 때의 보조.
  /// 낱말 하나이거나 이어진 낱말을 붙인 꼴(「읽다」+「책」)만 — 글자만 겹친 것(「내일」 속의 「이」)은 쓰지 않는다.
  Future<MapEntry<String, String>?> urlInWords(List<String> words) async {
    await _ensure();
    if (_base.isEmpty) return null;
    String? best;
    for (var i = 0; i < words.length; i++) {
      var w = '';
      for (var j = i; j < words.length && j < i + 4; j++) {
        w += words[j].trim();
        if (w.length >= 2 && _byWord.containsKey(w) && (best == null || w.length > best.length)) best = w;
      }
    }
    if (best == null) return null;
    final key = _byWord[best]!;
    return MapEntry(best, _base.endsWith('/') ? '$_base$key' : '$_base/$key');
  }

  /// 편의 장면 컷 URL(턴 번호 1부터). [total] 줄을 컷 수로 고르게 나눈다 — 두 줄에 한 컷씩 넘기면 9줄이 넘는 편은 그림이 대사보다 앞서간다(2026-12-26). 없으면 null. 편당 한 번만 받아 둔다(실패해도 조용히 null).
  Future<String?> sceneCut(String episodeId, int turnNum, {required int total, bool large = false}) async {
    if (kPairCutEpisodes.contains(episodeId)) total = 0; // 두 줄에 한 컷으로 그린 편
    // 학습자가 여자로 설정돼 있으면 여자판 컷(편id + '_f', 2026-11-04)을 먼저 — 없으면 기본 컷
    if (LearnerPrefs.gender.value == 'female') {
      final f = await _sceneCuts('${episodeId}_f', large: large);
      if (f.isNotEmpty) return pickCut(f, turnNum, total);
    }
    final cuts = await _sceneCuts(episodeId, large: large);
    return pickCut(cuts, turnNum, total);
  }

  /// 줄 → 컷 번호. 컷 수 = 그 편의 가장 큰 컷 번호.
  static int cutNo(int turnNum, int total, int cuts) => total <= 0 ? (turnNum + 1) ~/ 2 : ((turnNum - 1) * cuts ~/ total + 1).clamp(1, cuts);

  /// 빠진 컷은 가장 가까운 컷으로.
  static String? pickCut(Map<int, String> cuts, int turnNum, int total) {
    if (cuts.isEmpty) return null;
    final n = cutNo(turnNum, total, cuts.keys.reduce((a, b) => a > b ? a : b));
    return cuts[n] ?? cuts[cuts.keys.reduce((a, b) => (a - n).abs() <= (b - n).abs() ? a : b)];
  }

  Future<Map<int, String>> _sceneCuts(String episodeId, {bool large = false}) async {
    final key = '$episodeId${large ? ':L' : ''}';
    if (_scene.containsKey(key)) return _scene[key]!;
    // 시작 때 받아 둔 전체 장면 매니페스트(ContentSync) — 편마다 네트워크를 타지 않는다(2026-11-04)
    final idx = ContentSync.instance.sceneIndex[episodeId];
    if (idx != null && idx.isNotEmpty) {
      final b = ContentSync.instance.base;
      return _scene[key] = {for (final e in idx.entries) e.key: '$b/${e.value}'};
    }
    await (_sceneLoading[key] ??= () async {
      final out = <int, String>{};
      try {
        final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
        final req = await client.getUrl(Uri.parse('$sceneManifestUrl?episode=${Uri.encodeQueryComponent(episodeId)}'));
        req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-${Lang.code}/0.2');
        final res = await req.close().timeout(const Duration(seconds: 12));
        if (res.statusCode == 200) {
          final j = json.decode(await res.transform(utf8.decoder).join()) as Map<String, dynamic>;
          final base = (j['base'] as String? ?? '').replaceAll(RegExp(r'/$'), '');
          for (final it in (j['items'] as List? ?? const [])) {
            final m = it as Map<String, dynamic>;
            final k = (large ? m['key_1168'] : m['key_584']) as String? ?? m['key_1168'] as String?;
            final cut = m['cut'];
            if (k != null && cut is int && base.isNotEmpty) out[cut] = '$base/$k';
          }
        }
        client.close();
      } catch (e) {
        debugPrint('ArtService: scene manifest 실패 $episodeId $e');
      }
      _scene[key] = out;
    }());
    return _scene[key] ?? const {};
  }

  Future<void> _ensure() => _loading ??= _load();

  Future<void> _load() async {
    final prefs = await Prefs.getInstance();
    final at = prefs.getInt(_prefAt) ?? 0;
    final cached = prefs.getString(_prefKey);
    final fresh = DateTime.now().millisecondsSinceEpoch - at < _ttl.inMilliseconds;
    if (cached != null && fresh && _apply(cached)) return;
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      final req = await client.getUrl(Uri.parse(manifestUrl));
      req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-${Lang.code}/0.2');
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        if (_apply(body)) {
          await prefs.setString(_prefKey, body);
          await prefs.setInt(_prefAt, DateTime.now().millisecondsSinceEpoch);
          client.close();
          return;
        }
      }
      client.close();
    } catch (e) {
      debugPrint('ArtService: manifest 실패 $e');
    }
    if (cached != null) _apply(cached); // 오래된 캐시라도 쓴다
  }

  /// 시험용 — 그림 목록을 바로 넣는다.
  @visibleForTesting
  void setForTest(String manifest) {
    _apply(manifest);
    _loading = Future.value();
  }

  bool _apply(String body) {
    try {
      final j = json.decode(body) as Map<String, dynamic>;
      final base = j['base'] as String? ?? '';
      final items = j['items'] as List<dynamic>? ?? const [];
      if (base.isEmpty || items.isEmpty) return false;
      _base = base;
      _byWord.clear();
      for (final it in items) {
        final m = it as Map<String, dynamic>;
        final key = m['key_512'] as String? ?? m['key_1024'] as String?;
        if (key == null) continue;
        final w = m['word'] as String?;
        if (w != null && w.isNotEmpty) _byWord[w] = key;
      }
      return _byWord.isNotEmpty;
    } catch (e) {
      debugPrint('ArtService: manifest 파싱 실패 $e');
      return false;
    }
  }
}
