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

final _hangul = RegExp('[가-힣]');
final _lead = RegExp(r'^([^가-힣ㄱ-ㅎA-Za-z0-9\u0E00-\u0E7F\u0E80-\u0EFF]+)(.+)$', dotAll: true);
final _readingOnly = RegExp(r'''^[가-힣ㄱ-ㅎㅏ-ㅣ\s\d.,!?~…"'“”‘’()\-·/:]+$''');

/// 앞에 붙인 그림 글자(「💡 」「💬 」) — 이것만 먼저 뗀다. [_lead] 는 「-c→ㄱ 종성」「…」처럼 글 자체의 앞 기호까지 떼어 버린다.
final _mark = RegExp(r'^([^가-힣ㄱ-ㅎA-Za-z0-9\u0E00-\u0E7F\u0E80-\u0EFF\s]+\s+)(.+)$', dotAll: true);

/// 화면에 그릴 글([Text] 가 부른다, core/tr_text.dart) — 화면 문구 → 학습 자료 뜻풀이 묶음 차례로 옮긴다.
/// 번역 언어에서 한글만으로 된 글(한글 독음처럼 번역이 없는 것)은 그리지 않는다.
/// 뜻풀이 묶음을 받기 전에는 숨기지 않는다(빈 화면이 되지 않게).
String showText(String s) {
  if (UiLang.isKo || s.isEmpty || !_hangul.hasMatch(s)) return s;
  final a = _find(s);
  if (a != s) return a;
  final c = UiLang.content(s);
  if (c != null) return c;
  // 이모지·기호를 앞에 붙인 글(「🌹 제목」「💡 메모」)은 앞 기호를 떼고 찾는다
  for (final re in [_mark, _lead]) {
    final lead = re.firstMatch(s);
    if (lead == null) continue;
    final rest = lead[2]!;
    final r = _find(rest);
    if (r != rest) return '${lead[1]}$r';
    final rc = UiLang.content(rest);
    if (rc != null) return '${lead[1]}$rc';
  }
  if (UiLang.hasContent && _readingOnly.hasMatch(s)) return '';
  return s;
}

/// 회화 메모 — 통째로 옮긴 것이 있으면 그것, 없으면 「낱말 = 뜻 · 쓰는 때」의 뒤쪽 조각만 화면 언어로(앞의 배우는 말은 그대로).
String showNote(String n) {
  if (UiLang.isKo) return n;
  final whole = showText(n);
  if (whole != n) return whole;
  return n.split('\n').map((line) {
    final i = line.indexOf(' = ');
    final head = i < 0 ? '' : '${line.substring(0, i)} = ';
    final parts = line.substring(i < 0 ? 0 : i + 3).split(' · ').map(showText).where((x) => x.isNotEmpty);
    return '$head${parts.join(' · ')}';
  }).join('\n');
}

/// 뜻으로 찾기 — 한국어 뜻이나 화면에 보이는(옮긴) 뜻에 찾는 말이 들어 있는가. 대소문자는 가리지 않는다.
bool meaningHas(String ko, String query) {
  final q = query.trim().toLowerCase();
  return ko.toLowerCase().contains(q) || !UiLang.isKo && showText(ko).toLowerCase().contains(q);
}

/// 뜻이 여럿인 풀이의 첫 뜻 — 전체를 옮긴 뒤 자른다. 먼저 자르면 조각은 번역 묶음에 없거나 다른 낱말의 뜻과 글자가 같아
/// 뜻이 사라지거나 엉뚱한 뜻이 나온다. 괄호 안의 쉼표에서는 자르지 않는다.
String firstMeaning(String ko) {
  final s = showText(ko);
  var depth = 0;
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (c == '(' || c == '（') depth++;
    if (c == ')' || c == '）') depth--;
    if (depth <= 0 && i > 0 && ',;·/、，；၊'.contains(c)) return s.substring(0, i).trim();
  }
  return s.trim();
}

/// 뜻·제목을 다른 글과 이어 붙일 때 — 조각마다 옮긴 뒤 잇는다. 이어 붙인 글은 번역 묶음에 없어 한국어가 그대로 나온다.
/// 옮긴 뒤 빈 조각(한글 독음)은 구분 기호까지 뺀다.
String showJoin(List<String> parts, [String sep = ' · ']) => parts.map(showText).where((s) => s.isNotEmpty).join(sep);

/// UI 문구 — 고른 언어의 번역 묶음 → 옛 사전 → 없으면 한국어 그대로.
String tr(String ko) => _find(ko);

/// 보간 문구 — 템플릿의 `{0}`, `{1}`… 자리에 값을 채운다.
/// 예) trf('{0}단계 · 문장당 {1}초', [stage, sec])
String trf(String template, List<Object?> args) {
  var s = _find(template);
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  // 영어 단수: 「1 episodes」→「1 episode」(uk 12-10, es 와 같은 방식)
  if (UiLang.code == 'en') s = s.replaceAllMapped(_enOne, (m) => '${m[1]}${m[2]}').replaceAll('every 1 ', 'every '); // 「every 1 month」→「every month」
  return s;
}

final _enOne = RegExp(r'(?<![\d.,])(1 )(episode|item|session|word|sentence|day|minute|month|card|line|stage|lesson|verb|time|question|root|expression|point)s\b');
