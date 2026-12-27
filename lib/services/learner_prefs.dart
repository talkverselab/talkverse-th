import '../core/l10n.dart';
import '../core/lang.dart';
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

  /// 본문의 `{name}` 치환(외부 리뷰 12-13 — 배우는 말의 줄에 「○○」가 남던 것, km 과 같게).
  /// 이름이 없으면 기본 이름(사용자 2026-12-02 전 언어 공통 알렉스·스텔라): 배우는 말의 줄은 그 글자로(lang.dart), 한국어 화면의 한국어 글은 알렉스/스텔라(조사를 끝소리에 맞춤),
  /// 다른 화면 언어에서는 Alex/Stella. [ko] = 뜻풀이 줄(화면 언어로 옮긴 뒤 부른다).
  static String fill(String text, {bool ko = false}) {
    if (!text.contains('{')) return text;
    final f = isFemale;
    final String n;
    if (name.value.trim().isNotEmpty) {
      n = name.value.trim();
    } else if (!ko) {
      n = f ? Lang.names.$2 : Lang.names.$1;
    } else if (UiLang.code == 'ko') {
      n = f ? '스텔라' : '알렉스';
    } else {
      n = f ? 'Stella' : 'Alex';
    }
    if (ko && UiLang.code == 'ko') {
      text = text.replaceAllMapped(RegExp(r'\{name\}(이에요|예요|이야|이|가|은|는|을|를|과|와|의)(?![가-힣])'), (m) => _withParticle(n, m[1] ?? ''));
    }
    return text.replaceAll('{name}', n).replaceAllMapped(RegExp(r'\{(country|city|lang)\}'),
        (m) => ko ? const {'country': '한국', 'city': '서울', 'lang': '한국어'}[m[1]]! : Lang.places[m[1]]!);
  }

  /// 한국어 조사 맞춤 — 이름 끝소리(받침)에 맞춘다.
  static String _withParticle(String n, String p) {
    if (p.isEmpty) return n;
    final c = n.codeUnitAt(n.length - 1);
    // 한글은 받침으로, 로마자는 끝 글자로 어림한다
    final bat = c >= 0xAC00 && c <= 0xD7A3 ? (c - 0xAC00) % 28 != 0 : 'lmnr'.contains(n[n.length - 1].toLowerCase());
    const pair = {'이': ['이', '가'], '가': ['이', '가'], '은': ['은', '는'], '는': ['은', '는'], '을': ['을', '를'], '를': ['을', '를'], '과': ['과', '와'], '와': ['과', '와'], '이에요': ['이에요', '예요'], '예요': ['이에요', '예요'], '이야': ['이야', '야']};
    final q = pair[p];
    return n + (q == null ? p : (bat ? q[0] : q[1]));
  }
}
