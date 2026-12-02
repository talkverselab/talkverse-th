import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thai_universe/screens/l0_course_screen.dart';

void main() {
  final j = json.decode(File('assets/data/sentences/th_l0_sentences.json').readAsStringSync()) as Map<String, dynamic>;

  test('L0 문장 — 하루 20문장, 번호는 1부터 이어짐, 여자판은 말끝·1인칭만 바뀜', () {
    final m = L0Data.parse(j, female: false), f = L0Data.parse(j, female: true);
    final all = [for (final d in m) ...d];
    expect(all.length, greaterThanOrEqualTo(200));
    expect(m.take(m.length - 1).every((d) => d.length == 20), isTrue);
    expect([for (final s in all) s.n], [for (var i = 1; i <= all.length; i++) i]);
    expect(all.every((s) => s.th.isNotEmpty && s.rd.isNotEmpty && s.ko.isNotEmpty), isTrue);
    expect(m[0][0].th, 'ครับ');
    expect(f[0][0].th, 'ค่ะ');
    expect([for (final d in f) ...d].any((s) => s.th.contains('ครับ') || s.th.contains('ผม')), isFalse);
  });

  test('L0 진도 — 앞 날을 끝내야 열리고 2일차부터 복습 먼저, 달성률', () {
    final p = L0Progress({}, {}, {});
    expect([p.open(0), p.open(1), p.needsReview(0)], [true, false, false]);
    p.days.add(0);
    expect([p.open(1), p.needsReview(1)], [true, true]);
    p.reviewed.add(1);
    expect(p.needsReview(1), isFalse);
    expect([L0Progress.pct(0, 0), L0Progress.pct(51, 204), L0Progress.pct(204, 204)], [0, 25, 100]);
  });
}
