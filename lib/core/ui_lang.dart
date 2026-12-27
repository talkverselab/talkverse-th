import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../services/script_sync.dart';
import 'embed_env.dart';
import 'lang.dart';
import 'prefs.dart';

/// 화면 언어(설명 언어) — 출시국에서 쓰는 말 가운데 고른다(사용자 지시 2026-12-03, 모든 언어앱 공통).
/// 처음 켤 때 고르고 프로필에서 바꾼다. 원문은 한국어이고, 번역 묶음 `i18n/<코드>.json`({"s": {한국어: 번역}})이
/// 「한국어 문구 → 그 언어 문구」 표다. 묶음은 서버 원고(ScriptSync)로도 받아 빌드 없이 고칠 수 있다.
/// 묶음에 없는 문구는 한국어 그대로 나온다. 가르치는 말(태국어)은 목록에 없다.
class UiLang {
  UiLang._();

  /// (코드, 그 언어로 쓴 이름, 한국어 이름)
  static const langs = <(String, String, String)>[
    ('ko', '한국어', '한국어'),
    ('en', 'English', '영어'),
    ('ja', '日本語', '일본어'),
    ('zh-Hant', '繁體中文', '중국어 번체'),
    ('vi', 'Tiếng Việt', '베트남어'),
    ('id', 'Bahasa Indonesia', '인도네시아어'),
    ('ms', 'Bahasa Melayu', '말레이어'),
    ('fil', 'Filipino', '필리핀어'),
    ('my', 'မြန်မာ', '미얀마어'),
    ('km', 'ខ្មែរ', '크메르어'),
    ('lo', 'ລາວ', '라오어'),
    ('hi', 'हिन्दी', '힌디어'),
    ('uz', 'Oʻzbekcha', '우즈베크어'),
    ('kk', 'Қазақша', '카자흐어'),
    ('mn', 'Монгол', '몽골어'),
    ('es', 'Español', '스페인어'),
    ('pt', 'Português', '포르투갈어'),
    ('de', 'Deutsch', '독일어'),
    ('fr', 'Français', '프랑스어'),
    ('it', 'Italiano', '이탈리아어'),
    ('nl', 'Nederlands', '네덜란드어'),
  ];

  static String code = 'ko';

  /// 사용자가 한 번이라도 골랐는가 — 아니면 첫 화면에서 묻는다.
  static bool chosen = false;

  /// 바뀌면 앱 전체를 다시 그린다(embed.dart 가 듣는다).
  static final ValueNotifier<String> notifier = ValueNotifier<String>('ko');

  /// 뜻풀이 묶음을 새로 받아 바꿔 끼울 때마다 1씩 오른다 — 이미 그려진 탭 화면이 듣고 다시 그린다
  /// (첫 실행에 언어를 고른 뒤 묶음이 늦게 도착하면 홈 카드 제목이 한국어로 남았다, 12-09).
  static final ValueNotifier<int> contentRev = ValueNotifier<int>(0);

  static const _key = 'ui_lang', _oldKey = 'app_lang'; // 옛 값 ko·en·ja·zh(4개 언어 때)
  static Map<String, String> _s = const {};

  static bool get isKo => code == 'ko';
  static bool has(String c) => langs.any((l) => l.$1 == c);
  static String nameOf(String c) => langs.firstWhere((l) => l.$1 == c, orElse: () => langs.first).$2;

  /// 옛 4개 언어 설정 값을 새 코드로(zh → zh-Hant). 모르는 값은 null.
  static String? migrate(String? old) => switch (old) { 'en' => 'en', 'ja' => 'ja', 'zh' => 'zh-Hant', _ => null };

  static Future<void> init() async {
    final p = await Prefs.getInstance();
    var c = p.getString(_key);
    if (c == null) {
      // 옛 설정에서 한국어가 아닌 말을 골라 둔 사람은 그대로 잇는다(한국어·처음인 사람은 첫 화면에서 묻는다)
      c = migrate(p.getString(_oldKey));
      if (c != null) await p.setString(_key, c);
    }
    chosen = c != null;
    // 아직 고르지 않았으면 기기 언어로 시작한다(첫 실행 내려받기 화면이 그 언어로 보이게) — 고르기 화면의 기본 선택과 같다
    code = c != null && has(c) ? c : (c == null ? guess() : 'ko');
    await _load();
    notifier.value = code;
  }

  /// 기기 언어에서 짐작한 첫 제안.
  static String guess([Locale? device]) {
    final l = (device ?? PlatformDispatcher.instance.locale).languageCode;
    if (l == 'zh') return 'zh-Hant';
    if (l == 'tl') return 'fil';
    return has(l) ? l : 'en';
  }

  static Future<void> set(String c) async {
    code = has(c) ? c : 'ko';
    chosen = true;
    final p = await Prefs.getInstance();
    await p.setString(_key, code);
    await _load();
    notifier.value = code;
  }

  // ── 회화 이름표(사용자 지시 2026-12-25: 화면 언어에서 읽을 수 없는 글자로 남기지 않는다) ──
  // `i18n/speaker_names.json` = {태국어 이름: {latn, ko, ja, zh-Hant, my, km, lo, hi, kk, mn}}. 로마자를 쓰는 언어는 latn.
  // 새 이름표는 tools/newdlg/name_speakers.py 에 넣고 이 표에도 적는다(test/ui_lang_test.dart 가 빠진 이름을 잡는다).
  static Map<String, dynamic> _names = const {};

  /// 태국어 이름표 → 화면 언어 글자. 표에 없으면 그대로.
  static String speaker(String th) {
    final e = _names[th];
    return e is Map ? (e[code] ?? e['latn'] ?? th) as String : th;
  }

  static Future<void> _loadNames() async {
    try {
      _names = json.decode(await ScriptSync.instance.load('i18n/speaker_names.json')) as Map<String, dynamic>;
    } catch (_) {/* 없으면 태국 글자 그대로 */}
  }

  /// 서버 원고를 새로 받은 뒤 화면 문구·이름표를 다시 읽는다(읽는 동안 지금 것을 비우지 않는다).
  static Future<void> reload() async {
    await _loadNames();
    final want = code;
    if (want == 'ko') return;
    try {
      final s = parse(await ScriptSync.instance.load('i18n/$want.json'));
      if (want == code) _s = s;
    } catch (_) {}
  }

  static Future<void> _load() async {
    // 다 읽은 다음 한꺼번에 바꾼다 — 먼저 비우면 그사이 한국어가 비친다
    final want = code;
    await _loadNames();
    var s = const <String, String>{};
    if (want != 'ko') {
      try {
        s = parse(await ScriptSync.instance.load('i18n/$want.json'));
      } catch (_) {/* 묶음이 없으면 한국어 그대로 */}
    }
    if (want != code) return; // 읽는 사이 언어가 바뀜 — 새 언어 쪽이 바꾼다
    _s = s;
    if (want == 'ko') return;
    await _loadContent(fetch: true);
  }

  // ── 학습 자료 뜻풀이(회화 뜻·낱말 뜻·문법 설명) ─────────────────────────────
  // 언어마다 크므로(수만 문장) 앱에 넣지 않고 고른 언어 것만 서버 자리
  // `script/th/i18n_content/<코드>.json` ({"s": {한국어: 번역}, "t": [[틀, 번역 틀]]})에서 받는다.
  // 고른 언어 것이 아직 없으면 영어 뜻풀이를 쓴다. 묶음 만들기 = tools/i18n/pack_content.py.
  static Map<String, String> _c = const {};
  static List<(RegExp, String)> _t = const [];
  static final Map<String, String?> _memo = {};
  static bool _content = false;

  /// 뜻풀이 묶음을 하나라도 받았는가 — 받은 뒤에만 번역 언어에서 한글 독음을 숨긴다.
  static bool get hasContent => _content;

  static Future<File> _contentFile(String c) async =>
      File(adoptLegacy((await getApplicationSupportDirectory()).path, '${Lang.legacyStore}_i18n_content_$c.json', '${storePrefix}i18n_content_$c.json'));

  static Future<void> _loadContent({required bool fetch}) async {
    final c = <String, String>{};
    final t = <(RegExp, String)>[];
    var got = false;
    final want = code;
    if (want != 'ko') {
      for (final lc in {'en', want}) {
        try {
          final f = await _contentFile(lc);
          if (!f.existsSync()) continue;
          final (cs, ts) = parseContent(await f.readAsString());
          c.addAll(cs);
          t.insertAll(0, ts);
          got = true;
        } catch (_) {/* 없거나 깨졌으면 건너뜀 */}
      }
    }
    if (want != code) return; // 읽는 사이 언어가 바뀜
    _c = c;
    _t = t;
    _content = got;
    _memo.clear();
    if (!fetch) contentRev.value++;
    if (fetch && want != 'ko') {
      if (want != 'en') _fetchContent('en').ignore();
      _fetchContent(want).ignore();
    }
  }

  /// 뜻풀이 묶음 읽기 — (문장 표, 이름 틀). 틀 「{0}아, 안녕」 은 ^(.+?)아, 안녕$ 로 바꿔 둔다.
  static (Map<String, String>, List<(RegExp, String)>) parseContent(String text) {
    final j = json.decode(text) as Map<String, dynamic>;
    final t = <(RegExp, String)>[];
    for (final e in (j['t'] as List? ?? const [])) {
      final ko = e[0] as String, tr = e[1] as String;
      if (tr.isEmpty) continue;
      final parts = ko.split(RegExp(r'\{\d+\}'));
      final order = RegExp(r'\{(\d+)\}').allMatches(ko).map((m) => m[1]!).toList();
      var out = tr;
      for (var i = 0; i < order.length; i++) {
        out = out.replaceAll('{${order[i]}}', '\u0001$i\u0002');
      }
      t.add((RegExp('^${parts.map(RegExp.escape).join('(.+?)')}\$', dotAll: true), out));
    }
    return (parse(text), t);
  }

  static Future<void> _fetchContent(String c) async {
    try {
      final p = await Prefs.getInstance();
      final tagKey = '${Lang.contentTagKey}$c';
      final f = await _contentFile(c);
      final tag0 = p.getString(tagKey);
      final r = await http.get(
        Uri.parse('https://auth.talkverse.uk/art/script/${Lang.code}/i18n_content/$c.json'),
        headers: {if (f.existsSync() && tag0 != null) 'If-None-Match': tag0},
      ).timeout(const Duration(seconds: 40));
      if (r.statusCode != 200) return;
      json.decode(utf8.decode(r.bodyBytes)); // 깨진 것은 쓰지 않는다
      await f.writeAsBytes(r.bodyBytes, flush: true);
      final tag = r.headers['etag'];
      if (tag != null) await p.setString(tagKey, tag);
      if (c == code || (c == 'en' && code != 'ko')) await _loadContent(fetch: false);
    } catch (_) {/* 없거나 끊기면 다음에 */}
  }

  /// 뜻풀이 묶음에서 찾는다(문장 그대로 → 앞뒤 공백 뺀 것 → 이름 틀). 없으면 null.
  static String? content(String ko) {
    if (_c.isEmpty && _t.isEmpty) return null;
    final hit = _c[ko];
    if (hit != null) return hit;
    if (_memo.containsKey(ko)) return _memo[ko];
    String? out;
    final trimmed = ko.trim();
    final h2 = trimmed.length != ko.length ? _c[trimmed] : null;
    if (h2 != null) {
      out = ko.replaceFirst(trimmed, h2);
    } else {
      for (final (re, tpl) in _t) {
        final mm = re.firstMatch(ko);
        if (mm == null) continue;
        out = tpl.replaceAllMapped(RegExp('\u0001(\\d+)\u0002'), (x) => mm.group(int.parse(x[1]!) + 1) ?? '');
        break;
      }
    }
    if (_memo.length > 4000) _memo.clear();
    return _memo[ko] = out;
  }

  /// 번역 묶음 읽기 — 빈 값은 버린다.
  static Map<String, String> parse(String text) {
    final j = json.decode(text) as Map<String, dynamic>;
    return {
      for (final e in (j['s'] as Map<String, dynamic>? ?? const {}).entries)
        if (e.value is String && (e.value as String).isNotEmpty) e.key: e.value as String,
    };
  }

  /// 고른 언어 묶음에서 찾는다. 없으면 null.
  static String? lookup(String ko) => _s[ko];

  /// 시험용 — 묶음을 직접 넣는다.
  @visibleForTesting
  static void debugNames(Map<String, dynamic> names) => _names = names;

  /// 시험용 — 묶음을 직접 넣는다.
  @visibleForTesting
  static void debugSet(String c, Map<String, String> table, {String? content}) {
    code = c;
    _s = table;
    _memo.clear();
    if (content == null) {
      _c = const {};
      _t = const [];
      _content = false;
    } else {
      final (cs, ts) = parseContent(content);
      _c = cs;
      _t = ts;
      _content = true;
    }
  }
}
