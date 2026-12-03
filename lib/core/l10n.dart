import 'l10n_dict.dart';
import 'ui_lang.dart';

export 'ui_lang.dart';

/// 앱 표시 언어 — 2026-12-03 부터 [UiLang](21개 언어, 번역 묶음 `i18n/<코드>.json`)이 맡는다.
/// 여기 [AppLangPrefs] 는 옛 코드가 쓰던 이름을 이어 주는 얇은 껍데기다.
/// 화면 문구(메뉴·버튼·안내)만 바뀐다. 회화·단어 콘텐츠는 그대로.
class AppLangPrefs {
  AppLangPrefs._();

  static bool get isKo => UiLang.isKo;
  static bool get isEn => UiLang.code == 'en';

  static Future<void> load() => UiLang.init();
}

/// 앱에 들어 있는 옛 사전(4개 언어 때 것) — 번역 묶음에 없는 문구의 두 번째 자리.
/// 중국어는 간체 사전뿐이라 번체 묶음이 비어 있는 문구에만 쓴다.
Map<String, String>? _seedFor(String code) => switch (code) {
      'en' => kDictEn,
      'ja' => kDictJa,
      'zh-Hant' => kDictZh,
      _ => null,
    };

String _find(String ko) {
  if (UiLang.isKo) return ko;
  // 번역이 아직 없는 언어·문구는 한국어보다 영어가 낫다 — 영어 옛 사전을 마지막 자리로
  return UiLang.lookup(ko) ?? _seedFor(UiLang.code)?[ko] ?? kDictEn[ko] ?? ko;
}

/// UI 문구 — 고른 언어의 번역 묶음 → 옛 사전 → 없으면 한국어 그대로.
String tr(String ko) => _find(ko);

/// 보간 문구 — 템플릿의 `{0}`, `{1}`… 자리에 값을 채운다.
/// 예) trf('{0}단계 · 문장당 {1}초', [stage, sec])
String trf(String template, List<Object?> args) {
  var s = _find(template);
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  return s;
}
