import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_universe/data/entitlement.dart';
import 'package:thai_universe/data/purchase.dart';
import 'package:thai_universe/screens/curriculum_screen.dart' show openPool;
import 'package:thai_universe/screens/dialogue_screen.dart' show TodayCut;
import 'package:thai_universe/services/chunk_index_service.dart';
import 'package:thai_universe/services/curriculum_service.dart';
import 'package:thai_universe/services/dialogue_service.dart';

/// 이용권이 없을 때 유료 회화의 문장이 다른 화면으로 새지 않는다(2026-12-29).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final svc = DialogueService.instance;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await svc.ensureLoaded();
  });
  tearDown(() => Purchase.owned.value = const {});

  Set<String> regionsNow() => {for (final d in svc.all) if (!d.essential) d.region};

  test('첫 화면의 「오늘의 컷」 — 잠긴 편의 첫 대사를 보이지 않는다', () async {
    final paid = svc.all.firstWhere((d) => !d.free);
    svc.setLastOpened(paid.id); // 이용권이 있을 때 읽던 편
    Purchase.owned.value = const {};
    expect(TodayCut.lastOpen(svc), isNull);
    for (final r in regionsNow()) {
      expect(TodayCut.pick(svc, r)!.free, isTrue, reason: r);
    }
    Purchase.owned.value = const {'lang_th_1m': 0};
    expect(TodayCut.pick(svc, paid.region)!.id, paid.id);
  });

  test('확인 문제의 틀린 보기 — 잠긴 편의 뜻이 섞이지 않고, 문제 수는 그대로', () {
    for (final r in regionsNow()) {
      Purchase.owned.value = const {};
      final pool = openPool(r);
      expect(pool.every(Entitlement.dialogueFree), isTrue);
      for (final d in pool) {
        final ok = {for (final p in [d, ...pool]) for (final t in p.turns) t.ko.trim()};
        final qs = buildQuestions(d, limit: 10, pool: pool, seed: 1);
        expect(qs.length, buildQuestions(d, limit: 10, pool: svc.list(region: r), seed: 1).length, reason: d.id);
        for (final q in qs.where((q) => q.kind == 'meaning')) {
          expect(q.choices.every(ok.contains), isTrue, reason: d.id);
        }
      }
      Purchase.owned.value = const {'lang_th_1m': 0};
      expect(openPool(r).length, svc.list(region: r).length);
    }
  });

  test('문장 카드·말하기·찾기가 읽는 기본 회화(L1~L3)에 유료 회화의 문장이 없다', () {
    String n(String s) => s.replaceAll(RegExp(r'[\s…?!.,]'), '');
    final free = {for (final d in svc.all.where((d) => d.free)) for (final t in d.turns) n(t.th)};
    final paid = {for (final d in svc.all.where((d) => !d.free)) for (final t in d.turns) n(t.th)}..removeAll(free);
    var lines = 0;
    for (final l in ['L1', 'L2', 'L3']) {
      final j = json.decode(File('assets/data/dialogues/$l.json').readAsStringSync()) as Map<String, dynamic>;
      for (final e in (j['episodes'] ?? j['dialogues']) as List) {
        for (final t in e['turns'] as List) {
          lines++;
          expect(paid.contains(n(t['th'] as String)), isFalse, reason: '$l ${e['id']} ${t['num']}');
        }
      }
    }
    expect(lines, greaterThan(200));
  });

  test('찾기 — 잠긴 문법 스텝의 예문은 이용권이 있을 때만', () async {
    final idx = ChunkIndexService.instance;
    await idx.ensureLoaded();
    final sfp = json.decode(File('assets/data/grammar/sfp.json').readAsStringSync()) as Map<String, dynamic>;
    final ex = [for (final i in sfp['items'] as List) for (final e in (i['examples'] as List? ?? const [])) e as Map<String, dynamic>];
    expect(ex, isNotEmpty);
    int seen() => {
          for (final e in ex) ...[
            for (final s in idx.searchSentencesByKo(e['ko'] as String)) if (s.grammarStep != null) s.th,
            for (final h in idx.search(e['ko'] as String)) for (final s in h.sentences) if (s.grammarStep != null) s.th,
            for (final h in idx.search(e['th'] as String)) for (final s in h.sentences) if (s.grammarStep != null) s.th,
          ]
        }.length;
    Purchase.owned.value = const {};
    expect(seen(), 0);
    final free = idx.sentenceCount;
    Purchase.owned.value = const {'lang_th_1m': 0};
    expect(seen(), {for (final e in ex) e['th']}.length);
    expect(idx.sentenceCount, free + ex.length);
  });
}
