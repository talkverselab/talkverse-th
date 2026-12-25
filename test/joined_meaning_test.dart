import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_universe/core/l10n.dart';
import 'package:thai_universe/data/models/alphabet.dart';
import 'package:thai_universe/screens/alphabet_screen.dart';

/// 낱말과 뜻을 한 글로 이어 붙인 자리 — 화면 언어로 나온다(2026-12-26, 라오어앱 9a50b2b 와 같은 문제).
void main() {
  tearDown(() => UiLang.debugSet('ko', const {}));

  test('showJoin — 조각마다 옮기고, 옮길 말이 없는 독음은 구분 기호까지 뺀다', () {
    UiLang.debugSet('en', const {}, content: '{"s":{"닭":"chicken"},"t":[]}');
    expect(showJoin(['ก ไก่', '닭']), 'ก ไก่ · chicken');
    expect(showJoin(['꺼 까이', '닭']), 'chicken');
    UiLang.debugSet('ko', const {});
    expect(showJoin(['꺼 까이', '닭']), '꺼 까이 · 닭');
  });

  testWidgets('영어 화면의 모음 창 「예시」 뜻은 영어', (t) async {
    SharedPreferences.setMockInitialValues({});
    final v = ((json.decode(File('assets/data/alphabet/th_alphabet.json').readAsStringSync()) as Map)['vowels'] as List).first as Map;
    UiLang.debugSet('en', const {'모음': 'Vowels'}, content: json.encode({'s': {v['exampleKo']: 'EXAMPLE'}, 't': []}));
    await t.pumpWidget(const MaterialApp(home: AlphabetScreen()));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Vowels').first);
    await t.pumpAndSettle();
    await t.tap(find.text(v['form'] as String).first);
    await t.pumpAndSettle();
    expect(find.text('${v['example']}  ·  EXAMPLE'), findsOneWidget);
    expect(find.textContaining(v['exampleKo'] as String), findsNothing);
  });

  test('글자 소리 — 한국어가 아닌 화면은 발음 기호로 나오고 한글이 남지 않는다', () {
    final d = json.decode(File('assets/data/alphabet/th_alphabet.json').readAsStringSync()) as Map;
    final cons = [for (final c in d['consonants'] as List) ThaiConsonant.fromJson((c as Map).cast())];
    final vowels = [for (final v in d['vowels'] as List) ThaiVowel.fromJson((v as Map).cast())];
    String of(String ch) => cons.firstWhere((c) => c.char == ch).sound;
    expect([of('ย'), of('ล')], ['여', '러']);
    UiLang.debugSet('en', const {'여': 'Female', '어': 'words'});
    expect([of('ญ'), of('ย'), of('ร'), of('ล'), of('ฬ'), of('อ')], ['jɔː', 'jɔː', 'rɔː', 'lɔː', 'lɔː', 'ʔɔː']);
    final han = RegExp('[가-힣ㄱ-ㅎ]');
    for (final s in [...cons.map((c) => c.sound), ...vowels.map((v) => v.sound)]) {
      expect(s.isNotEmpty && !han.hasMatch(s), isTrue, reason: s);
    }
    expect([jamoOff('ㄲ (k)'), jamoOff('ŋ (ng)'), jamoOff('f')], ['k', 'ŋ (ng)', 'f']);
  });
}
