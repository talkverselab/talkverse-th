import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_universe/data/account.dart';
import 'package:thai_universe/data/entitlement.dart';
import 'package:thai_universe/data/purchase.dart';
import 'package:thai_universe/screens/opi_screen.dart';

/// 말하기 시험(OPI · OPIc) — 시험 권한 경계 · 자료 꼴 · 답안 채우기 · 화면 흐름.
void main() {
  final topics = ((jsonDecode(File('assets/data/opi/practice_th.json').readAsStringSync()) as Map)['topics'] as List).cast<Map<String, dynamic>>();

  test('시험 권한 — 프로만으로는 안 열리고 프로+OPI · 평생 · 종합이 연다', () {
    Account.examLangs.value = const [];
    bool ex(Map<String, int> owned) {
      Purchase.owned.value = owned;
      return Entitlement.exam;
    }

    expect(ex(const {}), isFalse);
    expect([ex(const {'lang_th_1m': 0}), ex(const {'lang_th_3m': 0}), ex(const {'lang_th_1y': 0})], [false, false, false]);
    expect([ex(const {'lang_th_exam_1m': 0}), ex(const {'lang_th_exam_3m': 0}), ex(const {'lang_th_exam_1y': 0})], [true, true, true]);
    expect([ex(const {'lang_th_life': 0}), ex(const {'all_1y': 0}), ex(const {'all_life': 0})], [true, true, true]);
    expect([ex(const {'lang_ja_exam_1y': 0}), ex(const {'lang_ja_life': 0})], [false, false]); // 다른 언어 것은 안 됨
    expect(ex(const {'lang_th_exam_1m': 1}), isFalse); // 기한이 지남
    Purchase.owned.value = const {'lang_th_exam_1m': 0};
    expect(Entitlement.premium, isTrue); // 프로+OPI 는 프로를 포함
    Purchase.owned.value = const {'lang_th_1y': 0};
    expect([Entitlement.opiOpen(0), Entitlement.opiOpen(1)], [true, false]); // 첫 주제만 맛보기
    Account.examLangs.value = const ['th']; // 계정 권한 응답의 exam
    expect([Entitlement.exam, Entitlement.opiOpen(16)], [true, true]);
    Account.examLangs.value = const [];
    Purchase.owned.value = const {};
  });

  test('자료 — 17주제, 칸·보기·틀이 맞물린다', () {
    expect(topics.length, 17);
    expect(topics.first['id'], 'intro');
    expect(topics.any((t) => t['id'] == 'study_th'), isTrue);
    for (final t in topics) {
      final slots = {for (final s in (t['slots'] as List).cast<Map<String, dynamic>>()) s['id'] as String: s};
      for (final lv in ['basic', 'upgraded']) {
        final asked = OpiPractice.asked(t, lv);
        expect(asked, isNotEmpty, reason: '${t['id']} $lv');
        // 보기마다 첫째·마지막을 골라 원고를 만들어 본다 — 빈칸 표시가 남지 않아야 한다
        for (final pick in [0, -1]) {
          final ans = <String, String>{
            for (final s in asked)
              s['id'] as String: s['options'] == null ? 'Minsu' : ((s['options'] as List)[pick < 0 ? (s['options'] as List).length - 1 : 0] as Map)['ko'] as String,
          };
          for (final female in [false, true]) {
            for (final l in OpiPractice.script(t, lv, ans, female: female)) {
              for (final s in [l.th, l.rd, l.ko]) {
                expect(s.contains('{') || s.contains('[') || s.trim().isEmpty, isFalse, reason: '${t['id']} $lv: $s');
              }
              expect(l.th.contains(female ? 'ครับ' : 'ค่ะ'), isFalse, reason: l.th);
              expect(l.th.contains(female ? 'ผม' : 'ฉัน'), isFalse, reason: l.th);
            }
          }
        }
      }
      expect(slots, isNotEmpty);
    }
  });

  test('답안 채우기 — 한국어 조사와 여자판', () {
    final intro = topics.first;
    final ans = {'name': 'Minsu', 'job': '회사원', 'city': 'Seoul', 'hobby': '영화 보기', 'age': '30대', 'char': '밝은 사람'};
    final m = OpiPractice.script(intro, 'basic', ans);
    expect(m.first.th, 'สวัสดีครับ ผมชื่อ Minsu ครับ');
    expect(m.first.ko, '안녕하세요. 제 이름은 Minsu입니다.');
    final f = OpiPractice.script(intro, 'basic', ans, female: true);
    expect(f.first.th, 'สวัสดีค่ะ ฉันชื่อ Minsu ค่ะ');
    expect(f.first.rd, '싸왓디 카 찬 츠 Minsu 카');
    expect(OpiPractice.voice('ลองไปดูนะครับ', true), 'ลองไปดูนะคะ');
    expect([OpiPractice.batchim('서울') != 0, OpiPractice.batchim('부산') != 0, OpiPractice.batchim('제주도') != 0], [true, true, false]);
    final slots = {
      'a': {
        'id': 'a',
        'options': [
          {'ko': '서울', 'th': 'โซล', 'rd': '쏜'},
          {'ko': '제주도', 'th': 'เชจู', 'rd': '체주'},
        ],
      },
    };
    expect(OpiPractice.fillKo('{a}[으로/로] {a}[이/가]', slots, {'a': '서울'}), '서울로 서울이');
    expect(OpiPractice.fillKo('{a}[으로/로] {a}[을/를]', slots, {'a': '제주도'}), '제주도로 제주도를');
  });

  testWidgets('화면 — 기본 문장을 고르고 보기를 골라 답안을 만든다', (t) async {
    SharedPreferences.setMockInitialValues({});
    final family = topics[1];
    await t.pumpWidget(MaterialApp(home: OpiPracticeScreen(topic: family)));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('opi-level-basic')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('opi-level-basic')));
    await t.pumpAndSettle();
    final asked = OpiPractice.asked(family, 'basic');
    for (final s in asked) {
      final first = ((s['options'] as List).first as Map)['ko'];
      final k = find.byKey(ValueKey('opi-opt-${s['id']}-$first'));
      await t.scrollUntilVisible(k, 120, scrollable: find.byType(Scrollable).first);
      await t.tap(k);
      await t.pumpAndSettle();
    }
    expect(find.byKey(const ValueKey('opi-line-0')), findsOneWidget);
    expect(find.textContaining('ครอบครัวผมมีทั้งหมดสองคนครับ'), findsOneWidget);
    await t.scrollUntilVisible(find.byKey(const ValueKey('opi-memorize')), 120, scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const ValueKey('opi-memorize')));
    await t.pumpAndSettle();
    expect(find.textContaining('ครอบครัวผมมีทั้งหมดสองคนครับ'), findsNothing); // 외우기 — 태국어가 가려진다
    await t.scrollUntilVisible(find.byKey(const ValueKey('opi-line-0')), -120, scrollable: find.byType(Scrollable).first);
    expect(find.text('우리 가족은 모두 두 명입니다.'), findsOneWidget);
  });
}
