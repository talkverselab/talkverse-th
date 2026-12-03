import 'package:flutter_test/flutter_test.dart';
import 'package:thai_universe/screens/important_words_screen.dart';
import 'package:thai_universe/screens/sense_course_screen.dart';
import 'package:thai_universe/services/cliff_service.dart';
import 'package:thai_universe/services/dialogue_service.dart';

void main() {
  test('화면 이름 — 구간 L0·L1~L3, 회화 L1~L4, 언어감각 S(내부 키는 그대로)', () {
    expect([for (var i = 1; i <= 5; i++) CliffService.labelOf('R$i')], ['L0', 'L1', 'L2', 'L3', 'L4']);
    expect(CliffService.rangeLabel('R1'), 'L0 · 1-106');
    expect(CliffService.regionOfRank(1), 'R1');
    expect([for (final s in ImportantWordsScreen.stages.take(5)) s.range], ['1-106', '107-419', '420-661', '662-1139', '1140-1423']);
    expect([for (var i = 1; i <= 4; i++) DialogueService.levelLabel('R$i')], ['L1', 'L2', 'L3', 'L4']);
    expect(DialogueService.levelLabel('R0'), 'L1');
    expect([SenseCourse.label('L1'), SenseCourse.label('L10')], ['S1', 'S10']);
  });
}
