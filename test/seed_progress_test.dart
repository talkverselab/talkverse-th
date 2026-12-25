import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_universe/core/prefs.dart';
import 'package:thai_universe/data/db/app_database.dart';
import 'package:thai_universe/data/db/seed_loader.dart';

/// 자료 번호가 바뀌어 다시 채워도 학습 기록은 같은 문장에 남아야 한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('다시 채워도 학습 기록이 같은 문장에 남고, 없어진 문장의 기록만 버린다', () async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final seed = SeedLoader(db);
    await seed.seedIfNeeded();
    final turns = await db.select(db.turns).get();
    expect(turns, isNotEmpty);
    final words = await seed.wordCount();

    // 옛 자료 흉내: 앞쪽 문장 하나가 없었고(새로 생길 문장), 지금은 없는 문장이 하나 더 있었다.
    await (db.delete(db.turns)..where((r) => r.id.equals(turns[1].id))).go();
    final gone = await db.into(db.turns).insert(TurnsCompanion.insert(level: 'L1', episodeId: const Value('없어진편'), num: 1, speaker: 'A', th: 'x'));
    final when = DateTime(2026, 11, 1);
    final t = turns[3];
    for (final id in [t.id, turns.last.id, gone]) {
      await db.into(db.userProgress).insert(UserProgressCompanion.insert(
          turnId: Value(id), learned: const Value(true), favorite: const Value(true), lastReviewed: Value(when), reviewCount: const Value(5)));
    }

    await (await Prefs.getInstance()).setInt('db_version', -1);
    await seed.seedIfNeeded();

    final after = await db.select(db.turns).get();
    expect(after.length, turns.length);
    expect(await seed.wordCount(), words);
    final byId = {for (final r in after) r.id: r};
    final p = await db.select(db.userProgress).get();
    expect({for (final r in p) r.turnId}, {t.id, turns.last.id});
    for (final old in [t, turns.last]) {
      final now = byId[old.id]!;
      expect([now.level, now.episodeId, now.num, now.th], [old.level, old.episodeId, old.num, old.th]);
    }
    for (final r in p) {
      expect([r.learned, r.favorite, r.reviewCount, r.lastReviewed], [true, true, 5, when]);
    }
  });

  test('다시 채우다 실패하면 옛 문장과 기록이 그대로 남는다', () async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final seed = SeedLoader(db);
    await (await Prefs.getInstance()).setInt('db_version', -1); // 앞 시험의 저장값이 남아 있다
    await seed.seedIfNeeded();
    final n = await seed.turnCount(), w = await seed.wordCount();
    final t = (await db.select(db.turns).get())[3];
    await db.into(db.userProgress).insert(UserProgressCompanion.insert(turnId: Value(t.id), learned: const Value(true)));
    await db.customStatement("CREATE TRIGGER stop BEFORE INSERT ON turns WHEN NEW.level = 'L3' BEGIN SELECT RAISE(ABORT, 'x'); END");
    await (await Prefs.getInstance()).setInt('db_version', -1);
    await expectLater(seed.seedIfNeeded(), throwsA(anything));
    expect([await seed.turnCount(), await seed.wordCount()], [n, w]);
    expect((await db.select(db.userProgress).get()).single.turnId, t.id);
    expect((await Prefs.getInstance()).getInt('db_version'), -1);
  });
}
