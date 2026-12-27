import 'screens/start_screen.dart';
import 'package:flutter/material.dart';

import 'embed.dart';

export 'embed.dart' show appDb;

/// 단독 앱진입점 — 초기화와 앱 위젯은 embed.dart(통합 앱과 같은 코드).
void main() async {
  runApp(const StartScreen()); // 준비를 기다리는 동안 로고에 멈춰 보이지 않게 먼저 그린다(2026-12-25)
  // 준비 단계가 실패해도 앱은 뜬다 — 묶여 있는 내용으로 열고 서버 확인은 다음에(외부 리뷰 12-13)
  try {
    await embedInit(standalone: true);
  } catch (e, st) {
    debugPrint('embedInit 실패: $e\n$st');
  }
  runApp(embedApp());
}
