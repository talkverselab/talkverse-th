/// 12+ 연령 등급에 맞춰 화면에서 빼는 자료(uk 공통 판정 12-08 ⑩).
/// 가벼운 음주(주문·건배·회식)는 그대로 두고, 취함·과음 강요·선정적 낱말·성매매 낱말만 뺀다.
/// 자료 파일은 그대로 두고 읽을 때 거른다(도구가 자료를 다시 만들어도 숨김이 유지되게).
class AgeHidden {
  AgeHidden._();

  /// 언어감각 대화 `key#ep` (모든 성별 변형).
  static const scripts = {
    'night.romance.rooftop#2', // 취해서 한 말
    'phone.thrill.2am#1', // 취해서 연락
    'phone.thrill.2am#2', // 앞 편의 이어짐
    'night.win.exit#1', // 술 취한 손님의 술 강요
    'night.status.liver#1', // 과음 농담
  };

  /// 낱말(태국어 표제어) — 영어 유래 단어·교육부 기초 단어.
  static const words = {'เซ็กซี่', 'แพศยา'};

  /// 옛 L1 스토리 편(`레벨/편 id`) — 클럽 장면.
  static const episodes = {'L1/ep4', 'L1/ep6'};

  static bool script(String key, int ep) => scripts.contains('$key#$ep');
}
