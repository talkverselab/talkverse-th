import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:drift/drift.dart';

import 'app_database.dart';
import '../../core/embed_env.dart';
import '../../core/prefs.dart';

class SeedLoader {
  final AppDatabase db;
  SeedLoader(this.db);

  /// 번들 `assets/data/version.json` 의 `db`(업데이트 번호)와 저장된 번호가 다르면 DB 를 전부 다시 채운다(사용자 지시 2026-11-04, 모든 언어앱 공통).
  /// 옛 키(`db_seeded_th_v5`)는 더 쓰지 않는다 — 번호는 version.json 한 곳에서만 올린다.
  static const _kDbVersion = 'db_version';
  Future<void> seedIfNeeded() async {
    final prefs = await Prefs.getInstance();
    final bundled = await bundledVersion();
    if (prefs.getInt(_kDbVersion) == bundled) return;

    // 한 트랜잭션 — 중간에 앱이 꺼져도 옛 자료와 학습 기록이 그대로 남는다.
    await db.transaction(() async {
      await db.delete(db.words).go();
      await _seedWords();
      await _seedTurns();
    });

    await prefs.setInt(_kDbVersion, bundled);
  }

  static Future<int> bundledVersion() async {
    try {
      final j = json.decode(await tvBundle.loadString('assets/data/version.json')) as Map<String, dynamic>;
      return (j['db'] as num).toInt();
    } catch (_) {
      return 0;
    }
  }

  Future<void> _seedWords() async {
    final raw =
        await tvBundle.loadString('assets/data/wordsets/th_top1000.csv');
    final rows = const CsvToListConverter(eol: '\n').convert(raw);
    final batch = <Insertable<WordRow>>[];
    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.length < 5) continue;
      batch.add(WordsCompanion.insert(
        rank: Value(int.tryParse('${row[0]}') ?? 0),
        word: '${row[1]}',
        freq: Value(double.tryParse('${row[2]}')),
        tier: Value('${row[3]}'),
        domain: Value('${row[4]}'),
      ));
    }
    await db.batch((b) => b.insertAllOnConflictUpdate(db.words, batch));
  }

  static String _turnKey(String level, String? episodeId, int num) => '$level/$episodeId/$num';

  /// L1~L3 전체 턴 시딩. L1은 'episodes', L2/L3은 'dialogues' 키 사용.
  /// 같은 턴(단계·편·턴 번호)은 쓰던 id 를 그대로 받는다 — 학습 기록(user_progress)과 문장 카드의 마지막 묶음이 id 로 묶여 있어
  /// 자료를 다시 채워도 지워지거나 다른 문장으로 옮겨 붙지 않는다(사용자 결정 2026-12-26).
  Future<void> _seedTurns() async {
    final oldIds = {for (final t in await db.select(db.turns).get()) _turnKey(t.level, t.episodeId, t.num): t.id};
    final kept = <int>{};
    final batch = <Insertable<TurnRow>>[];
    for (final level in ['L1', 'L2', 'L3']) {
      // 못 읽으면 그대로 실패시킨다 — 건너뛰면 그 단계의 문장과 기록이 지워진다. 옛 자료로 두고 다음에 켤 때 다시 한다.
      final data = json.decode(await tvBundle.loadString('assets/data/dialogues/$level.json')) as Map<String, dynamic>;
      final units =
          (data['episodes'] as List?) ?? (data['dialogues'] as List?) ?? [];
      for (final ep in units) {
        final epMap = ep as Map<String, dynamic>;
        final epId = epMap['id'] as String?;
        final turns = (epMap['turns'] as List?) ?? [];
        for (final t in turns) {
          final m = t as Map<String, dynamic>;
          final id = oldIds.remove(_turnKey(level, epId, m['num'] as int));
          if (id != null) kept.add(id);
          batch.add(TurnsCompanion.insert(
            id: Value.absentIfNull(id),
            level: level,
            episodeId: Value(epId),
            num: m['num'] as int,
            speaker: m['speaker'] as String,
            th: m['th'] as String,
            roman: Value(m['roman'] as String?),
            ko: Value(m['ko'] as String?),
            note: Value(m['note'] as String?),
            tagsJson: Value(m['tags'] != null ? json.encode(m['tags']) : null),
          ));
        }
      }
    }
    if (batch.isNotEmpty) {
      // 없어진 턴의 기록만 버린다.
      for (final p in await db.select(db.userProgress).get()) {
        if (!kept.contains(p.turnId)) await (db.delete(db.userProgress)..where((r) => r.turnId.equals(p.turnId))).go();
      }
      await db.delete(db.turns).go();
      await db.batch((b) => b.insertAll(db.turns, batch));
    }
  }

  Future<int> turnCount() => db.turns.count().getSingle();
  Future<int> wordCount() => db.words.count().getSingle();
}
