import 'package:flutter_test/flutter_test.dart';
import 'package:thai_universe/services/achievements.dart';

void main() {
  test('연속 일수 — 오늘 안 했어도 어제까지 이어졌으면 센다', () {
    final now = DateTime(2026, 12, 3);
    expect(Achieve.streakOf({'2026-12-03', '2026-12-02', '2026-12-01'}, now), 3);
    expect(Achieve.streakOf({'2026-12-02', '2026-12-01'}, now), 2);
    expect(Achieve.streakOf({'2026-12-01'}, now), 0);
  });

  test('갈래·배지 — 전체 %는 갈래 평균, 배지는 스무 개', () {
    final s = Achieve.build(l0Done: 11, l0Days: 11, l0Known: 60, dlg: {'L1': (10, 100), 'L2': (0, 50), 'L3': (0, 0)},
        dlgDone: 10, dlgAll: 150, senseDone: 0, senseAll: 20, streak: 3, studyDays: 5);
    expect([for (final a in s.areas) a.key], ['sense', 'l0', 'dlg_L1', 'dlg_L2']); // 편이 없는 단계는 뺀다
    expect(s.overall, 28); // (0 + 100 + 10 + 0) / 4
    expect(s.badges.length, 20);
    final got = {for (final b in s.badges) if (b.earned) b.id};
    expect(got, {'l0d1', 'l0half', 'l0', 'l0k50', 'dlg1', 'dlg10', 'streak3'});
  });
}
