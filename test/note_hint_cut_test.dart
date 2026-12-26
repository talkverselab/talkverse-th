import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_universe/core/l10n.dart';
import 'package:thai_universe/data/pair_cut_episodes.dart';
import 'package:thai_universe/services/art_service.dart';
import 'package:thai_universe/services/dialogue_service.dart';
import 'package:thai_universe/services/hint_service.dart';
import 'package:thai_universe/services/learner_prefs.dart';
import 'package:thai_universe/services/vocab_service.dart';
import 'package:thai_universe/widgets/vocab_sheet.dart';

/// 2026-12-26 — 회화 메모·장면 번역, 새 단어·메모 머리말, 뜻으로 찾기, 그림 넘김, 단어 힌트.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() {
    UiLang.debugSet('ko', const {});
    LearnerPrefs.name.value = '';
  });
  final eps = [
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>())
      if (f.path.endsWith('.json') && RegExp(r'/R\d/').hasMatch(f.path)) json.decode(f.readAsStringSync()) as Map<String, dynamic>
  ];

  test('「💡 」·「💬 」를 붙인 메모와 장면도 번역 묶음의 글 그대로 나온다(20개 언어)', () {
    final dir = Directory('build/i18n_content');
    if (!dir.existsSync()) return markTestSkipped('묶음 없음 — tools/i18n/pack_content.py');
    final han = RegExp('[가-힣]');
    final bad = <String>[];
    for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final code = f.uri.pathSegments.last.replaceAll('.json', '');
      final raw = f.readAsStringSync();
      final s = (json.decode(raw) as Map)['s'] as Map;
      UiLang.debugSet(code, const {}, content: raw);
      for (final d in eps) {
        for (final t in d['turns'] as List) {
          final n = (t['note'] ?? '') as String;
          if (!han.hasMatch(n)) continue;
          final got = showText('💡 $n');
          if (s[n] == null ? han.hasMatch(got) : got != '💡 ${s[n]}') bad.add('$code ${d['id']}#${t['num']} $n → $got');
        }
        final sc = d['scene'] as String;
        final got = showText('💬 $sc');
        if (han.hasMatch(got)) bad.add('$code ${d['id']} 장면 $got');
      }
    }
    expect(bad, isEmpty, reason: '${bad.length} ${bad.take(8).join('\n')}');
  });

  test('장면의 A 는 번역한 뒤 이름으로 — 영어 관사 A 는 그대로', () {
    const ko = '야시장 노점. 태국 돈이 낯선 A와 아주머니.', en = 'A night market stall. A, who is new to Thai money, and the lady.';
    final d = Dialogue.fromJson({...eps.firstWhere((e) => e['id'] == 'tv_04'), 'scene': ko});
    UiLang.debugSet('en', const {}, content: json.encode({'s': {ko: en}, 't': []}));
    expect(d.sceneShown, en);
    LearnerPrefs.name.value = 'Alex';
    expect(d.sceneShown, 'A night market stall. Alex, who is new to Thai money, and the lady.');
    UiLang.debugSet('ko', const {});
    expect(d.sceneShown, isNot(contains('A와')));
  });

  test('새 단어와 메모 머리말은 그 줄에 있는 말', () {
    String th(Object? s) => '$s'.replaceAll(RegExp('[^\u0E00-\u0E7F]'), '');
    final bad = <String>[];
    for (final d in eps) {
      for (final t in d['turns'] as List) {
        final line = th('${t['th']}${t['th_f'] ?? ''}');
        for (final w in (t['new'] as List? ?? const [])) {
          if (!line.contains(th(w))) bad.add('${d['id']}#${t['num']} $w');
        }
      }
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('뜻으로 찾기 — 화면에 보이는 뜻과 한국어 뜻 모두, 대소문자 안 가림', () {
    UiLang.debugSet('en', const {}, content: json.encode({'s': {'빨래방': 'Laundromat'}, 't': []}));
    expect([meaningHas('빨래방', 'laundro'), meaningHas('빨래방', '빨래'), meaningHas('빨래방', 'bank')], [true, true, false]);
  });

  test('그림 넘김 — 줄 수를 컷 수로 고르게, 두 줄씩 그린 편은 그대로', () {
    List<int> cuts(int lines, int n) => [for (var i = 1; i <= lines; i++) ArtService.cutNo(i, lines, n)];
    expect(cuts(8, 4), [1, 1, 2, 2, 3, 3, 4, 4]);
    expect(cuts(10, 4), [1, 1, 1, 2, 2, 3, 3, 3, 4, 4]);
    expect(cuts(12, 4), [1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4]);
    expect(cuts(14, 4), [1, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4]);
    expect(cuts(14, 7), [for (var i = 1; i <= 14; i++) (i + 1) ~/ 2]);
    expect(ArtService.pickCut({1: 'a', 4: 'd'}, 5, 14), 'a'); // 빠진 컷은 가까운 컷
    expect([for (var i = 1; i <= 10; i++) ArtService.pickCut({1: 'a', 2: 'b', 3: 'c', 4: 'd'}, i, 0)].join(), 'aabbccdddd');
    final ids = {for (final d in eps) d['id']};
    expect(kPairCutEpisodes.difference(ids), isEmpty);
  });

  testWidgets('단어 카드 — 뜻 아래 힌트, 한국어 화면은 ko 나머지는 en, 없으면 자리 없음', (t) async {
    final hints = json.decode(File('assets/data/wordsets/th_hints.json').readAsStringSync()) as Map;
    await t.runAsync(HintService.instance.ensureLoaded);
    VocabEntry e(String th) => VocabEntry.fromJson({'id': 'x', 'th': th, 'reading': '', 'ko': '뜻'});
    Future<void> show(String th) => t.pumpWidget(MaterialApp(home: Scaffold(body: VocabDetail(key: UniqueKey(), entry: e(th)))));
    await show('ไป');
    await t.pump();
    expect(find.text((hints['ไป']['ko'] as List).join('\n')), findsOneWidget);
    UiLang.debugSet('fr', const {});
    await show('ไป');
    await t.pump();
    expect(find.text((hints['ไป']['en'] as List).join('\n')), findsOneWidget);
    expect(HintService.instance.of('없는말'), isEmpty);
    expect(hints.values.every((v) => ((v['ko'] ?? []) as List).length <= 2 && ((v['en'] ?? []) as List).length <= 2), isTrue);
  });
}
