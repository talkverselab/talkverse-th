import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_universe/core/l10n.dart';
import 'package:thai_universe/screens/ui_lang_select_screen.dart';

void main() {
  tearDown(() => UiLang.debugSet('ko', const {}));

  test('화면 언어 목록 — 한국어 + 번역 20개, 가르치는 말(태국어)은 없고 베트남어가 있다', () {
    final codes = [for (final l in UiLang.langs) l.$1];
    expect(codes.length, 21);
    expect(codes.toSet().length, 21);
    expect(codes.first, 'ko');
    expect(codes.contains('th'), isFalse);
    expect(codes.contains('vi'), isTrue);
    expect([UiLang.migrate('zh'), UiLang.migrate('en'), UiLang.migrate('ja'), UiLang.migrate('ko'), UiLang.migrate(null)], ['zh-Hant', 'en', 'ja', null, null]);
  });

  test('tr — 번역 묶음 → 옛 사전 → 영어 → 한국어 차례, 자리표는 채운다', () {
    expect(tr('복습'), '복습'); // 한국어는 원문 그대로
    UiLang.debugSet('de', {'복습': 'Wiederholen', '문장 {0}개': '{0} Sätze'});
    expect(tr('복습'), 'Wiederholen');
    expect(trf('문장 {0}개', [12]), '12 Sätze');
    expect(tr('문법'), 'Grammar'); // 묶음에 없으면 영어 옛 사전
    expect(tr('사전에도 없는 문구'), '사전에도 없는 문구');
    UiLang.debugSet('ja', const {});
    expect(tr('문법'), '文法'); // 일본어는 옛 사전이 받친다
  });

  test('번역 묶음 파일 — 20개 언어 모두 있고, 키는 원본에 있는 것만, 자리표가 원문과 같고 한글이 남지 않는다', () {
    final src = ((json.decode(File('data/i18n/ui_src.json').readAsStringSync()) as Map)['s'] as List).cast<String>().toSet();
    final ph = RegExp(r'\{\d+\}'), han = RegExp('[가-힣]');
    List<String> phs(String s) => [for (final m in ph.allMatches(s)) m[0]!]..sort();
    for (final (code, _, _) in UiLang.langs.skip(1)) {
      final f = File('assets/data/i18n/$code.json');
      expect(f.existsSync(), isTrue, reason: code);
      final s = UiLang.parse(f.readAsStringSync());
      for (final e in s.entries) {
        expect(src.contains(e.key), isTrue, reason: '$code ${e.key}');
        expect(phs(e.value), phs(e.key), reason: '$code ${e.key}');
        if (e.key != '언어 / Language') expect(han.hasMatch(e.value), isFalse, reason: '$code ${e.key}');
      }
    }
    expect(UiLang.parse(File('assets/data/i18n/en.json').readAsStringSync()).length, greaterThan(900));
  });

  test('회화 이름표 — 모든 화면 언어에 읽을 수 있는 이름이 있고 태국 글자·역할 이름만 남은 것이 없다', () {
    final names = json.decode(File('assets/data/i18n/speaker_names.json').readAsStringSync()) as Map<String, dynamic>;
    UiLang.debugNames(names);
    final thai = RegExp('[\u0E00-\u0E7F]'), han = RegExp('[가-힣]');
    final labels = <String>{
      for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'/R\d/.*\.json$').hasMatch(f.path)))
        ...((json.decode(f.readAsStringSync()) as Map)['speakers'] as Map).values.cast<String>(),
    }..remove('{name}');
    expect(labels.length, greaterThan(50));
    for (final (code, _, _) in UiLang.langs) {
      UiLang.debugSet(code, const {});
      for (final l in labels) {
        final v = UiLang.speaker(l);
        expect(v.isNotEmpty && !thai.hasMatch(v), isTrue, reason: '$code $l → $v');
        expect(han.hasMatch(v), code == 'ko', reason: '$code $l → $v');
      }
    }
    UiLang.debugNames(const {});
  });

  testWidgets('화면 언어 고르기 — 고르고 OK 를 누르면 저장되고 onDone 을 부른다', (t) async {
    SharedPreferences.setMockInitialValues({});
    var done = false;
    await t.pumpWidget(MaterialApp(home: UiLangSelectScreen(onDone: () => done = true)));
    expect(find.text('Choose your language'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('ui-lang-ja')));
    await t.pump();
    await t.runAsync(() async {
      await t.tap(find.byKey(const ValueKey('ui-lang-ok')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pump();
    expect(done, isTrue);
    expect([UiLang.code, UiLang.chosen], ['ja', true]);
  });
}
