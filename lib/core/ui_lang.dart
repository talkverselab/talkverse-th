import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../services/script_sync.dart';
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
    code = c != null && has(c) ? c : 'ko';
    await _load();
    notifier.value = code;
  }

  /// 기기 언어에서 짐작한 첫 제안.
  static String guess() {
    final l = PlatformDispatcher.instance.locale.languageCode;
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

  static Future<void> _load() async {
    _s = const {};
    if (code == 'ko') return;
    try {
      _s = parse(await ScriptSync.instance.load('i18n/$code.json'));
    } catch (_) {/* 묶음이 없으면 한국어 그대로 */}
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
  static void debugSet(String c, Map<String, String> table) {
    code = c;
    _s = table;
  }
}
