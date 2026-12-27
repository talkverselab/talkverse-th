import 'lang.dart';

/// 서버 접속값 — Talkverse ID(auth.talkverse.uk)·공용 학습 API. 비밀값은 앱에 넣지 않는다.
/// 계정 클라이언트는 `lib/data/account.dart`(clientId·딥링크는 lang.dart).
class Backend {
  Backend._();

  /// 이 앱의 언어 코드 — 이용권·학습 데이터의 키.
  static const appLang = Lang.code;
}
