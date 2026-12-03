import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_universe/screens/thai_sound_chart_screen.dart';
import 'package:thai_universe/widgets/thai_sound_sheet.dart';

void main() {
  testWidgets('문자와 발음 — 글자 띠에서 고르면 아래 설명이 그 글자로 바뀐다', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(const MaterialApp(home: ThaiSoundChartScreen()));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump();
    expect(find.byKey(const ValueKey('sound-strip')), findsOneWidget);
    ThaiSoundDetail d() => t.widget<ThaiSoundDetail>(find.byType(ThaiSoundDetail));
    expect(d().glyph, 'ก');
    expect(d().autoPlay, isFalse); // 처음 열 때는 소리를 내지 않는다
    await t.tap(find.descendant(of: find.byKey(const ValueKey('sound-strip')), matching: find.text('ข')));
    await t.pump();
    expect(d().glyph, 'ข');
    expect(d().autoPlay, isTrue);
    await t.pump(const Duration(seconds: 2)); // 자동 재생 타이머 비움
    await t.tap(find.text('성조'));
    await t.pump();
    expect(d().tone, isNotNull);
    await t.pump(const Duration(seconds: 2));
  });
}
