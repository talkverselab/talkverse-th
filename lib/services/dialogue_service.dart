import 'achievements.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/services.dart' show AssetManifest;
import 'script_sync.dart';

import 'dialogue_audio.dart';
import 'learner_prefs.dart';
import '../core/embed_env.dart';
import '../core/prefs.dart';
import '../core/l10n.dart';

/// 새 회화(R0~R4, 주제별 JSON) 로더 — 2026-11-03 (일본어앱 이식).
///
/// 파일: `assets/data/dialogues/R<레벨>/<주제>/<편id>.json` (구조는 `docs/DIALOGUE_WORKFLOW_TH.md`).
/// 레벨: R0 쉬운 초보 · R1 초보(기본) · R2 중급 · R3 고급 · R4 최상급 — 절벽 구간 기준.
/// 사용자 레벨 모드(`dialogue_level`): 기본 R1, "너무 힘들면" R0. R2 이상은 주제 목록에서 그대로 열 수 있다.
/// 문장 내용어 한 개: 표면형·기본형(태국어는 어형 변화가 없어 보통 표면형과 같음)·한글 독음. `tools/add_lemmas.py` 가 채운다.
class Lemma {
  final String surface, base, reading;
  final String ko; // 이 문장에서의 뜻 — 단어장의 첫 뜻과 다를 때만 있다(tools/lemma_fixes.json)
  const Lemma(this.surface, this.base, this.reading, [this.ko = '']);
}

class DialogueTurn {
  final int num;
  final String speaker; // A(학습자)·B·C·D
  final String th;
  final String rd; // 한글 독음
  final String ko;
  final String note;
  final List<String> tags;
  final List<String> newWords;
  final String? at; // 채팅 시각
  final String? stamp; // 채팅 스탬프 이모지
  final String? emoji; // 문장 끝 어조사의 감정 이모지(태국어 줄 끝에 표시, 음성에는 없음 — 2026-11-07)
  final bool bubble; // 채팅 말풍선 표시
  final String? art; // 장면 그림 URL(나중에 채움)
  final List<Lemma> lemmas; // 문장 내용어(표면형·기본형·독음) — 단어장 연결(2026-11-04)
  /// 여자 학습자판 본문(다를 때만) — 녹음이 없는 편에서 쓴다(tools/para/to_app.py, 2026-12-03).
  final String? thF, rdF, koF;
  const DialogueTurn({
    required this.num,
    required this.speaker,
    required this.th,
    required this.rd,
    required this.ko,
    required this.note,
    required this.tags,
    this.lemmas = const [],
    required this.newWords,
    this.at,
    this.stamp,
    this.emoji,
    this.bubble = false,
    this.art,
    this.thF,
    this.rdF,
    this.koF,
  });
  factory DialogueTurn.fromJson(Map<String, dynamic> j) => DialogueTurn(
        num: j['num'] as int? ?? 0,
        speaker: j['speaker'] as String? ?? 'A',
        th: j['th'] as String? ?? '',
        rd: j['rd'] as String? ?? '',
        ko: j['ko'] as String? ?? '',
        note: j['note'] as String? ?? '',
        tags: (j['tags'] as List?)?.cast<String>() ?? const [],
        newWords: (j['new'] as List?)?.cast<String>() ?? const [],
        at: j['at'] as String?,
        stamp: j['stamp'] as String?,
        emoji: j['emoji'] as String?,
        bubble: j['ui'] == 'bubble',
        art: j['art'] as String?,
        thF: j['th_f'] as String?,
        rdF: j['rd_f'] as String?,
        koF: j['ko_f'] as String?,
        lemmas: [for (final l in (j['lemmas'] as List? ?? const [])) if (l is List && l.length >= 2) Lemma('${l[0]}', '${l[1]}', l.length > 2 ? '${l[2]}' : '', l.length > 3 ? '${l[3]}' : '')],
      );

  /// 본문만 바꾼 복사(음성판 본문 표시용).
  DialogueTurn withText({required String th, required String rd, required String ko}) => DialogueTurn(
        num: num, speaker: speaker, th: th, rd: rd, ko: ko, note: note, tags: tags, lemmas: lemmas, newWords: newWords,
        at: at, stamp: stamp, emoji: emoji, bubble: bubble, art: art);

  /// 그림 조회용 핵심 단어 후보: new → expr 태그 → 없음.
  List<String> get pictureWords {
    final out = <String>[...newWords];
    for (final t in tags) {
      if (t.startsWith('expr:')) out.add(t.substring(5).replaceAll(RegExp(r'[?!…]'), ''));
    }
    return out;
  }
}

class Dialogue {
  final String id;
  final String region; // R0..R4
  final String island; // survival friends love life travel culture work study
  final String kind; // survival short long chat
  final String title;
  final String emoji;
  final String scene;
  final Map<String, String> speakers;
  final String register;
  final int twist;
  final List<String> expressions;
  final List<DialogueTurn> turns;
  final bool draft;
  /// 이용권 없이 열리는 편(편 파일의 `free` — tools/free_mark.py, 서버 원고로 바꿀 수 있음).
  final bool free;
  final String? art; // 편 대표 장면 그림 URL(나중에 채움)
  /// 묶음 태그(편 파일의 `series`, 예: 「토크버스 필수 회화」) — 서버 원고에서 오며, 값이 있는 편은 회화 목록 맨 위 줄에 「★ 필수」와 함께 보인다. 편 id 는 코드에 없다(2026-12-14).
  final String series;

  /// 상대 이름의 한국어 표기(편 파일의 `speakersKo`).
  final Map<String, String> speakersKo;
  bool get essential => series.isNotEmpty;
  const Dialogue({
    required this.id,
    required this.region,
    required this.island,
    required this.kind,
    required this.title,
    required this.emoji,
    required this.scene,
    required this.speakers,
    required this.register,
    required this.twist,
    required this.expressions,
    required this.turns,
    this.draft = false,
    this.free = false,
    this.art,
    this.series = '',
    this.speakersKo = const {},
  });
  factory Dialogue.fromJson(Map<String, dynamic> j) => Dialogue(
        id: j['id'] as String,
        region: j['region'] as String? ?? 'R1',
        island: j['island'] as String? ?? '',
        kind: j['kind'] as String? ?? 'long',
        title: j['title'] as String? ?? '',
        emoji: j['emoji'] as String? ?? '💬',
        scene: j['scene'] as String? ?? '',
        speakers: ((j['speakers'] as Map?) ?? const {}).map((k, v) => MapEntry(k.toString(), v.toString())),
        register: j['register'] as String? ?? '',
        twist: j['twist'] as int? ?? 0,
        expressions: (j['expressions'] as List?)?.cast<String>() ?? const [],
        turns: ((j['turns'] as List?) ?? const []).map((t) => DialogueTurn.fromJson(t as Map<String, dynamic>)).toList(),
        draft: j['draft'] == true,
        free: j['free'] == true,
        art: j['art'] as String?,
        series: (j['series'] as String? ?? '').trim(),
        speakersKo: {for (final e in (j['speakersKo'] as Map? ?? const {}).entries) '${e.key}': '${e.value}'},
      );
  bool get isChat => kind == 'chat';

  /// 화자 표시 이름: `{name}`(학습자 자리) → 프로필 이름 또는 「나」, 그 밖의 중괄호는 뗀다.
  /// 화면에 보일 턴: 생성 음성이 있으면 그 음성이 읽는 본문(학습자 성별판, 이름이 들어간 글) — 듣는 말과 글이 같아야 한다(2026-11-07).
  DialogueTurn view(DialogueTurn t) {
    final l = DialogueAudio.instance.turnLine(id, t);
    if (l == null || l.text.isEmpty) {
      // 녹음이 없거나 대사를 고친 뒤 다시 녹음하지 않은 줄 — 여자 학습자에게는 원고의 여자판 본문을 보여 주고 기기 음성도 그것을 읽는다
      if (LearnerPrefs.isFemale && t.thF != null) return t.withText(th: t.thF!, rd: t.rdF ?? t.rd, ko: t.koF ?? t.ko);
      return t;
    }
    return t.withText(th: l.text, rd: l.rd.isNotEmpty ? l.rd : t.rd, ko: _ko(t, l.ko));
  }

  /// 뜻은 원고 것(뜻만 고친 것이 재녹음 없이 보이게). 이름 자리가 든 줄만 녹음 목록의 것 — 음성이 읽는 이름과 맞춘다.
  static String _ko(DialogueTurn t, String audioKo) {
    final k = LearnerPrefs.isFemale ? t.koF ?? t.ko : t.ko;
    return k.isEmpty || (k.contains('{name}') && audioKo.isNotEmpty) ? (audioKo.isNotEmpty ? audioKo : t.ko) : k;
  }

  /// 화면에 보일 장면 설명 — 원고의 「A」(학습자)를 이름(없으면 「나」)으로(일본어앱 111, 사용자 지시 2026-11-17).
  /// 번역 화면에서는 먼저 옮기고 나서 바꾼다 — 이름을 먼저 넣으면 번역 묶음의 열쇠와 달라 한국어로 남는다. 영어 관사 A 와 섞이지 않게 마지막 A 만.
  String get sceneShown {
    final re = RegExp(r'(?<![A-Za-z])A(?![A-Za-z]) ?(?=[가-힣])');
    if (!re.hasMatch(scene)) return scene;
    if (UiLang.isKo) return scene.replaceAllMapped(re, (_) => speakerName('A'));
    final s = showText(scene);
    final name = LearnerPrefs.name.value;
    final at = s.lastIndexOf(RegExp(r'(?<![A-Za-z])A(?![A-Za-z])'));
    return s == scene || name.isEmpty || at < 0 ? s : s.replaceRange(at, at + 1, name);
  }

  String speakerName(String sp) {
    final raw = speakers[sp] ?? sp;
    // 한국어 이름이 원고에 있으면 화면 언어로 옮겨 보인다. 옮긴 것이 없으면 이름표([UiLang.speaker])나 원래 글자
    final ko = speakersKo[sp] ?? '';
    if (ko.isNotEmpty) {
      final shown = showText(ko);
      if (shown.isNotEmpty && (UiLang.isKo || shown != ko)) return shown;
    }
    if (raw.contains('{name}')) return LearnerPrefs.name.value.isNotEmpty ? LearnerPrefs.name.value : '나';
    return UiLang.speaker(raw.replaceAll(RegExp(r'[{}]'), ''));
  }

  /// 편 순서 키: survival → a → b → c, 번호 순.
  String get orderKey {
    final m = RegExp(r'_([abcs])(\d+)$').firstMatch(id);
    if (m == null) return id;
    const o = {'s': 0, 'a': 1, 'b': 2, 'c': 3};
    return '${o[m.group(1)]}${m.group(2)!.padLeft(2, '0')}';
  }
}

class DialogueService {
  DialogueService._();
  static final DialogueService instance = DialogueService._();

  static const islands = ['survival', 'friends', 'love', 'life', 'travel', 'culture', 'work', 'study'];
  static const islandKo = {
    'survival': '서바이벌',
    'friends': '친구',
    'love': '사랑',
    'life': '생활',
    'travel': '여행',
    'culture': '문화',
    'work': '일',
    'study': '학업',
  };
  static const islandEmoji = {
    'survival': '🆘',
    'friends': '🤝',
    'love': '💘',
    'life': '🏠',
    'travel': '✈️',
    'culture': '🎬',
    'work': '💼',
    'study': '🎓',
  };
  static const levels = ['R0', 'R1', 'R2', 'R3', 'R4'];
  /// 화면 이름(2026-12-01): 회화 단계는 L1~L4. R0·R1 은 둘 다 L1 로 보인다(「왕초보」 표기는 사용자 2026-12-02 폐기). 내부 키 R0~R4 는 그대로.
  static String levelLabel(String region) => region == 'R0' ? 'L1' : region.replaceFirst('R', 'L');

  static const levelKo = {'R0': '쉬운 초보', 'R1': '초보', 'R2': '중급', 'R3': '고급', 'R4': '최상급'};
  static const _prefLevel = 'dialogue_level';
  static const _prefLast = 'dialogue_last';
  static const _prefDone = 'dialogue_done';
  String? _lastOpened;
  final Set<String> _done = {};

  /// 마지막으로 연 편(홈 「이어서 읽기」).
  String? get lastOpenedId => _lastOpened;
  Future<void> setLastOpened(String id) async {
    _lastOpened = id;
    (await Prefs.getInstance()).setString(_prefLast, id);
  }

  bool isDone(String id) => _done.contains(id);

  /// 끝까지 들은 편 기록. 처음이면 true.
  Future<bool> markDone(String id) async {
    final first = _done.add(id);
    Achieve.touch();
    (await Prefs.getInstance()).setStringList(_prefDone, _done.toList());
    return first;
  }

  final Map<String, Dialogue> _byId = {};
  bool _loaded = false;
  String _level = 'R1';

  /// 사용자 레벨 모드(R0 쉬운 초보 / R1 초보). 기본 R1.
  String get level => _level;
  Future<void> setLevel(String lv) async {
    _level = lv;
    (await Prefs.getInstance()).setString(_prefLevel, lv);
  }

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    final prefs = await Prefs.getInstance();
    _level = prefs.getString(_prefLevel) ?? 'R1';
    _lastOpened = prefs.getString(_prefLast);
    _done.addAll(prefs.getStringList(_prefDone) ?? const []);
    await ScriptSync.instance.init();
    final before = ScriptSync.instance.rev;
    await _readAll();
    _loaded = true;
    // 서버에 더 새 원고가 있으면 뒤에서 받아 다시 읽는다(없거나 실패하면 그대로) — 2026-11-18 일본어앱 113·114 와 같게
    ScriptSync.instance.refresh().then((changed) async {
      if (!changed && ScriptSync.instance.rev == before) return; // 읽는 사이에 받기가 끝났을 수도 있다
      await _readAll();
      revision.value++;
    });
  }

  /// 원고가 서버 판으로 바뀌어 다시 읽힐 때마다 오른다.
  final ValueNotifier<int> revision = ValueNotifier(0);

  /// 앱 안 편 + 서버에서 받은 새 편을 읽는다. 각 파일은 덮어쓴 판이 있으면 그것([ScriptSync]).
  Future<void> _readAll() async {
    final sync = ScriptSync.instance;
    await sync.init();
    final manifest = await AssetManifest.loadFromAssetBundle(tvBundle);
    final pat = RegExp(r'^assets/data/dialogues/R[0-4]/[^/]+/[^/]+\.json$');
    // 매니페스트 키는 통합 앱이면 packages/<패키지>/ 가 붙어 있다 — 접두를 떼고 견준다
    final rels = <String>{
      for (final p in manifest.listAssets().map(stripAssetPrefix).where(pat.hasMatch)) p.substring('assets/data/'.length),
      ...sync.added.where((p) => pat.hasMatch('assets/data/$p')),
    }..removeAll(sync.removed);
    final next = <String, Dialogue>{};
    for (final rel in rels) {
      try {
        final d = Dialogue.fromJson(json.decode(await sync.load(rel)) as Map<String, dynamic>);
        if (d.turns.isNotEmpty) next[d.id] = d;
      } catch (_) {}
    }
    _byId
      ..clear()
      ..addAll(next);
  }

  Dialogue? byId(String id) => _byId[id];
  List<Dialogue> get all => _byId.values.toList();

  /// 레벨·주제의 편 목록(편 순서대로).
  List<Dialogue> list({String? region, String? island}) {
    final r = region ?? _level;
    final out = _byId.values.where((d) => !d.essential && d.region == r && (island == null || d.island == island)).toList();
    out.sort((a, b) => a.orderKey.compareTo(b.orderKey));
    return out;
  }

  /// 묶음 태그가 달린 편(필수 회화) — 묶음 이름별, 편 id 순. 회화 목록 맨 위 줄에 쓴다. 태그가 없어진 편은 주제 목록으로 내려간다.
  Map<String, List<Dialogue>> get essentials {
    final out = <String, List<Dialogue>>{};
    for (final d in _byId.values.where((d) => d.essential)) {
      (out[d.series] ??= []).add(d);
    }
    for (final l in out.values) {
      l.sort((a, b) => a.id.compareTo(b.id));
    }
    return out;
  }

  /// 레벨별 주제 목록(편이 있는 주제만, 고정 순서).
  List<String> islandsOf(String region) {
    final has = _byId.values.where((d) => !d.essential && d.region == region).map((d) => d.island).toSet();
    return islands.where(has.contains).toList();
  }

  int count(String region) => _byId.values.where((d) => !d.essential && d.region == region).length;
  int get total => _byId.length;
}
