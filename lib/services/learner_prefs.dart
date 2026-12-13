import '../core/l10n.dart';
import 'package:flutter/foundation.dart';
import '../core/prefs.dart';

/// 학습자 프로필(「나」) — 일본어앱 learner_prefs.dart 이식(2026-11-02). 글로벌 버전이라 인물 이름을 고정하지 않는다(사용자 지시).
/// 회화의 화자 A = 학습자. 성별 → A 의 목소리(나중엔 장면 그림의 A 도), 이름 → `{name}` 자리.
class LearnerPrefs {
  LearnerPrefs._();
  static const _kName = 'learner_name';
  static const _kGender = 'learner_gender'; // male | female

  static final ValueNotifier<String> name = ValueNotifier('');
  static final ValueNotifier<String> gender = ValueNotifier('male');

  static Future<void> load() async {
    final p = await Prefs.getInstance();
    name.value = p.getString(_kName) ?? '';
    gender.value = p.getString(_kGender) ?? 'male';
  }

  static Future<void> setName(String v) async {
    name.value = v.trim();
    (await Prefs.getInstance()).setString(_kName, name.value);
  }

  static Future<void> setGender(String v) async {
    gender.value = v == 'female' ? 'female' : 'male';
    (await Prefs.getInstance()).setString(_kGender, gender.value);
  }

  static bool get isFemale => gender.value == 'female';

  /// 화자 코드 → 목소리 성별. A = 학습자(프로필), C = 남성 조연, 그 밖(B·D) = 여성.
  static String voiceGender(String speaker) => speaker == 'A' ? gender.value : (speaker == 'C' ? 'male' : 'female');

  /// 본문의 `{name}` 치환(외부 리뷰 12-13 — 빈칸 기호 「○○」를 화면에 남기지 않는다, km 와 같은 방식).
  /// 이름이 없으면 기본 이름: 태국어 줄은 อเล็กซ์/สเตลล่า, 한국어 화면의 한국어 글은 알렉스/스텔라(조사를 끝소리에 맞춤),
  /// 다른 화면 언어에서는 Alex/Stella — 한국어 글은 뜻풀이 묶음으로 옮겨지므로 조사는 그대로 둔다.
  static String fill(String text, {bool ko = false}) {
    if (!text.contains('{')) return text;
    final f = isFemale;
    final String n;
    if (name.value.isNotEmpty) {
      n = name.value;
    } else if (!ko) {
      n = f ? 'สเตลล่า' : 'อเล็กซ์';
    } else if (UiLang.isKo) {
      n = f ? '스텔라' : '알렉스';
    } else {
      n = f ? 'Stella' : 'Alex';
    }
    if (ko && UiLang.isKo) {
      final b = _endsClosed(n);
      const pairs = {'이': '이가', '가': '이가', '을': '을를', '를': '을를', '은': '은는', '는': '은는', '과': '과와', '와': '과와'};
      text = text.replaceAllMapped(RegExp(r'\{name\}(이|가|을|를|은|는|과|와)(?![가-힣])'), (m) => '{name}${pairs[m[1]]![b ? 0 : 1]}');
      text = text.replaceAllMapped(RegExp(r'\{name\}(이에요|예요)'), (m) => '{name}${b ? '이에요' : '예요'}');
    }
    return text.replaceAll('{name}', n).replaceAllMapped(RegExp(r'\{(country|city|lang)\}'),
        (m) => ko ? const {'country': '한국', 'city': '서울', 'lang': '한국어'}[m[1]]! : const {'country': 'เกาหลี', 'city': 'โซล', 'lang': 'ภาษาเกาหลี'}[m[1]]!);
  }

  /// 이름이 받침으로 끝나는가. 한글은 받침으로, 로마자는 끝 글자로 어림한다.
  static bool _endsClosed(String n) {
    if (n.isEmpty) return false;
    final c = n.runes.last;
    if (c >= 0xAC00 && c <= 0xD7A3) return (c - 0xAC00) % 28 != 0;
    return 'lmnr'.contains(String.fromCharCode(c).toLowerCase());
  }
}
