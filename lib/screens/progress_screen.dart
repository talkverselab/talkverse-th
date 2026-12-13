import '../services/dialogue_service.dart';
import '../services/achievements.dart';
import '../widgets/achievement_section.dart';
import 'episode_screen.dart' show EpisodeCatalog;
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/theme.dart';
import '../main.dart';
import '../widgets/thai_decor.dart';
import '../core/l10n.dart';

/// 학습 진행 — Turns/UserProgress 실데이터 기반.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _LevelStat {
  final String level;
  final int learned;
  final int total;
  _LevelStat(this.level, this.learned, this.total);
  double get pct => total == 0 ? 0 : learned / total;
}

class _ProgressScreenState extends State<ProgressScreen> {
  bool _loading = true;
  int _learnedTotal = 0;
  int _turnsTotal = 0;
  int _doneEpisodes = 0;
  int _streakDays = 0;
  List<bool> _weekActive = List.filled(7, false);
  List<_LevelStat> _levels = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final turns = await appDb.select(appDb.turns).get();
    final progress = await appDb.select(appDb.userProgress).get();
    final learnedIds =
        progress.where((p) => p.learned).map((p) => p.turnId).toSet();

    // 레벨별 통계
    final levels = <_LevelStat>[];
    for (final lv in ['L1', 'L2', 'L3']) {
      final lvTurns = turns.where((t) => t.level == lv).toList();
      final learned = lvTurns.where((t) => learnedIds.contains(t.id)).length;
      levels.add(_LevelStat(lv, learned, lvTurns.length));
    }

    // 완료 에피소드 수 (레벨 무관, episodeId 기준 전부 학습되면 완료)
    final byEp = <String, List<int>>{};
    for (final t in turns) {
      byEp.putIfAbsent('${t.level}/${t.episodeId}', () => []).add(t.id);
    }
    final doneEps = byEp.values
        .where((ids) => ids.isNotEmpty && ids.every(learnedIds.contains))
        .length;
    // 새 회화에서 끝까지 들은 편도 완료 편 수에 넣는다
    var newDone = 0;
    try {
      final svc = DialogueService.instance;
      await svc.ensureLoaded();
      newDone = svc.all.where((d) => svc.isDone(d.id)).length;
    } catch (_) {}

    // 활동 날짜 (lastReviewed 기준) → 연속 학습·주간
    final activeDates = progress
        .where((p) => p.lastReviewed != null)
        .map((p) {
          final d = p.lastReviewed!;
          return DateTime(d.year, d.month, d.day);
        })
        .toSet();
    // 새 회화·언어감각·L0 등에서 적은 공부한 날도 함께(외부 리뷰 12-13 — 옛 이야기 문장만 세던 것)
    activeDates.addAll(await Achieve.studyDates());
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    var streak = 0;
    var cursor = todayDate;
    while (activeDates.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    // 이번 주 (월요일 시작)
    final monday = todayDate.subtract(Duration(days: todayDate.weekday - 1));
    final week = List.generate(7, (i) {
      final d = monday.add(Duration(days: i));
      return activeDates.contains(d);
    });

    if (!mounted) return;
    setState(() {
      _turnsTotal = turns.length;
      _learnedTotal = turns.where((t) => learnedIds.contains(t.id)).length;
      _doneEpisodes = doneEps + newDone;
      _streakDays = streak;
      _weekActive = week;
      _levels = levels;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.khram,
        elevation: 0,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr('학습 진행'),
                style: TextStyle(
                    color: AppColors.khram,
                    fontWeight: FontWeight.w800,
                    fontSize: 16)),
            SizedBox(height: 2),
            Text('ความคืบหน้า',
                style: TextStyle(
                    color: AppColors.khramLight,
                    fontSize: 10,
                    letterSpacing: 2)),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.khram),
            onPressed: () {
              setState(() => _loading = true);
              _load();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.kluayMai))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const AchievementSection(),
                _OverallCard(
                  percent: _turnsTotal == 0 ? 0 : _learnedTotal / _turnsTotal,
                  learned: _learnedTotal,
                  total: _turnsTotal,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                        child: _StatBox(
                            label: tr('완료 에피소드'),
                            value: '$_doneEpisodes',
                            emblem: 'จบ')),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _StatBox(
                            label: tr('학습한 문장'),
                            value: '$_learnedTotal',
                            emblem: 'คำ')),
                    const SizedBox(width: 8),
                    Expanded(
                        child: _StatBox(
                            label: tr('연속 학습'),
                            value: trf('{0}일', [_streakDays]),
                            emblem: 'วัน')),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    GoldEmblem(text: 'สัปดาห์', size: 22),
                    SizedBox(width: 8),
                    Text(
                      tr('이번 주 학습'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.khram,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _WeeklyRow(active: _weekActive),
                const SizedBox(height: 18),
                const SilkDivider(),
                const SizedBox(height: 14),
                Row(
                  children: [
                    GoldEmblem(text: 'บท', size: 22),
                    SizedBox(width: 8),
                    Text(
                      tr('레벨별 회화 진행'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.khram,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ..._levels.map((s) => _CategoryBar(
                      label: '${EpisodeCatalog.shortName(s.level)} (${s.learned}/${s.total})',
                      percent: s.pct,
                      color: switch (s.level) {
                        'L1' => AppColors.kluayMai,
                        'L2' => const Color(0xFFAD1457),
                        _ => AppColors.thongDeep,
                      },
                    )),
              ],
            ),
    );
  }
}

class _OverallCard extends StatelessWidget {
  final double percent;
  final int learned;
  final int total;
  const _OverallCard(
      {required this.percent, required this.learned, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.kluayMaiDeep, AppColors.kluayMai],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.thong, width: 1.5),
      ),
      child: Stack(
        children: [
          const Positioned(
              top: -4, right: -4, child: GoldEmblem(text: 'สู้ๆ', size: 50)),
          Padding(
            padding: const EdgeInsets.only(right: 60),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trf('회화 전체 진행률 · {0}/{1}문장', [learned, total]),
                  style: const TextStyle(
                    color: AppColors.thongBright,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${(percent * 100).round()}',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: AppColors.cream,
                        height: 0.9,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '%',
                        style: TextStyle(
                          fontSize: 20,
                          color: AppColors.cream.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Stack(
                    children: [
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.cream.withValues(alpha: 0.25),
                          border: Border.all(
                              color: AppColors.thong.withValues(alpha: 0.4)),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: percent.clamp(0.0, 1.0),
                        child:
                            Container(height: 8, color: AppColors.thongBright),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final String emblem;
  const _StatBox(
      {required this.label, required this.value, required this.emblem});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.thong.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          GoldEmblem(text: emblem, size: 26),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.kluayMaiDeep,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.khramLight,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _WeeklyRow extends StatelessWidget {
  final List<bool> active;
  const _WeeklyRow({required this.active});

  static List<String> get _days => AppLangPrefs.isKo ? const ['월', '화', '수', '목', '금', '토', '일'] : [for (final d in const ['월', '화', '수', '목', '금', '토', '일']) tr('$d(요일)')];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.creamDeep,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.thong.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: List.generate(7, (i) {
          final done = active[i];
          return Expanded(
            child: Column(
              children: [
                Text(
                  _days[i],
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.khramLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: done ? AppColors.kluayMai : AppColors.cream,
                    border: Border.all(
                      color: done
                          ? AppColors.kluayMaiDeep
                          : AppColors.thong.withValues(alpha: 0.5),
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    done ? Icons.check : Icons.circle_outlined,
                    size: done ? 18 : 12,
                    color: done
                        ? AppColors.cream
                        : AppColors.khramLight.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final String label;
  final double percent;
  final Color color;
  const _CategoryBar(
      {required this.label, required this.percent, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.khram,
                  ),
                ),
              ),
              Text(
                '${(percent * 100).round()}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(
                  height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.creamDeep,
                    border: Border.all(
                        color: AppColors.thong.withValues(alpha: 0.3)),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: percent.clamp(0.0, 1.0),
                  child: Container(height: 7, color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
