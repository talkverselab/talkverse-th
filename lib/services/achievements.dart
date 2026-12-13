import 'package:flutter/foundation.dart';

import '../core/prefs.dart';
import '../screens/l0_course_screen.dart';
import '../screens/sense_course_screen.dart';
import 'dialogue_service.dart';

/// 한 갈래의 달성률 — 한 것 / 전체.
class AchArea {
  final String key, emoji, title, unit;
  final int done, total;
  const AchArea(this.key, this.emoji, this.title, this.done, this.total, this.unit);
  double get rate => total <= 0 ? 0 : (done / total).clamp(0, 1).toDouble();
  int get pct => (rate * 100).round();
  bool get complete => total > 0 && done >= total;
}

class AchBadge {
  final String id, emoji, title, how;
  final bool earned;
  const AchBadge(this.id, this.emoji, this.title, this.how, this.earned);
}

class AchSnapshot {
  final List<AchArea> areas;
  final List<AchBadge> badges;
  final int streak, studyDays;
  const AchSnapshot(this.areas, this.badges, this.streak, this.studyDays);
  int get earned => badges.where((b) => b.earned).length;

  /// 전체 달성률 — 갈래마다 같은 무게.
  int get overall => areas.isEmpty ? 0 : (areas.fold<double>(0, (s, a) => s + a.rate) / areas.length * 100).round();
}

/// 달성률과 배지(사용자 2026-12-03, 베트남어앱 `achievements.dart` 를 태국어 기록에 맞게 옮김).
/// 기록은 저마다의 저장소(L0 · 회화 · 언어감각)를 그대로 읽는다. 공부한 날은 여기 [touch] 로 적는다.
class Achieve {
  Achieve._();

  /// 기록이 바뀔 때마다 오른다 — 화면이 이걸 듣고 다시 그린다.
  static final ValueNotifier<int> tick = ValueNotifier<int>(0);
  static const _kDays = 'ach_days';

  static String _day(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// 오늘 공부했음을 적는다 — 어떤 연습이든 한 번 끝내면 부른다.
  static Future<void> touch({DateTime? now}) async {
    try {
      final p = await Prefs.getInstance();
      final s = {...?p.getStringList(_kDays)};
      if (s.add(_day(now ?? DateTime.now()))) await p.setStringList(_kDays, s.toList());
    } catch (_) {}
    tick.value++;
  }

  /// 지금 이어진 날 수 — 홈 불꽃 칩·프로필(외부 리뷰 12-13: 「1」로 박혀 있던 것).
  static Future<(int streak, int days)> streakNow() async {
    try {
      final days = {...?(await Prefs.getInstance()).getStringList(_kDays)};
      return (streakOf(days, DateTime.now()), days.length);
    } catch (_) {
      return (0, 0);
    }
  }

  /// 공부한 날짜들(진행 탭의 연속·주간 표시).
  static Future<Set<DateTime>> studyDates() async {
    try {
      final out = <DateTime>{};
      for (final s in [...?(await Prefs.getInstance()).getStringList(_kDays)]) {
        final d = DateTime.tryParse(s);
        if (d != null) out.add(DateTime(d.year, d.month, d.day));
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  /// 오늘(또는 어제)까지 이어진 날 수.
  static int streakOf(Set<String> days, DateTime now) {
    var d = DateTime(now.year, now.month, now.day);
    if (!days.contains(_day(d))) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (days.contains(_day(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  static Future<T> _safe<T>(Future<T> Function() f, T fallback) async {
    try {
      return await f();
    } catch (_) {
      return fallback;
    }
  }

  static Future<AchSnapshot> snapshot({DateTime? now}) async {
    final p = await Prefs.getInstance();

    // L0 — 끝낸 날, 아는 문장
    final l0 = await _safe(() => L0Data.load(), const <List<L0Item>>[]);
    final l0p = await _safe<L0Progress?>(() => L0Progress.load(), null);
    final l0Days = l0.length;
    final l0Done = (l0p?.days.length ?? 0).clamp(0, l0Days);
    final l0Known = l0p?.known.length ?? 0;

    // 회화 — 끝까지 들은 편(화면 단계별, R0·R1 = L1)
    final svc = DialogueService.instance;
    await _safe(() => svc.ensureLoaded(), null);
    final byLv = <String, List<bool>>{};
    for (final d in svc.all) {
      byLv.putIfAbsent(DialogueService.levelLabel(d.region), () => []).add(svc.isDone(d.id));
    }
    int dn(String lv) => byLv[lv]?.where((x) => x).length ?? 0;
    int tt(String lv) => byLv[lv]?.length ?? 0;
    final dlgDone = byLv.values.fold<int>(0, (s, l) => s + l.where((x) => x).length);
    final dlgAll = byLv.values.fold<int>(0, (s, l) => s + l.length);

    // 언어감각 — 끝낸 회
    final senseIds = await _safe(() async => [for (final x in SenseCourse.flat(await SenseCourse.load())) '${x.$2['id']}'], const <String>[]);
    final senseDone = (await _safe(() => SenseCourse.done(), <String>{})).intersection(senseIds.toSet()).length;

    final days = {...?p.getStringList(_kDays)};
    final streak = streakOf(days, now ?? DateTime.now());

    return build(l0Done: l0Done, l0Days: l0Days, l0Known: l0Known, dlg: {for (final lv in ['L1', 'L2', 'L3', 'L4']) lv: (dn(lv), tt(lv))},
        dlgDone: dlgDone, dlgAll: dlgAll, senseDone: senseDone, senseAll: senseIds.length, streak: streak, studyDays: days.length);
  }

  /// 숫자 → 갈래·배지(시험하기 쉽게 따로 뗌).
  static AchSnapshot build({
    required int l0Done,
    required int l0Days,
    required int l0Known,
    required Map<String, (int, int)> dlg,
    required int dlgDone,
    required int dlgAll,
    required int senseDone,
    required int senseAll,
    required int streak,
    required int studyDays,
  }) {
    final areas = [
      AchArea('sense', '🧠', '언어감각 익히기', senseDone, senseAll, '회'),
      AchArea('l0', '🗣️', 'L0 자주 쓰는 문장', l0Done, l0Days, '일'),
      for (final e in dlg.entries)
        if (e.value.$2 > 0) AchArea('dlg_${e.key}', '💬', '${e.key} 회화', e.value.$1, e.value.$2, '편'),
    ];
    bool has(String k) => areas.any((a) => a.key == k && a.complete);
    final badges = [
      AchBadge('sense1', '🧠', '감각의 시작', '언어감각 한 회 끝내기', senseDone >= 1),
      AchBadge('sense10', '📖', '감각 열 걸음', '언어감각 10회 끝내기', senseDone >= 10),
      AchBadge('sense', '🎓', '언어감각 완주', '언어감각을 모두 끝내기', has('sense')),
      AchBadge('l0d1', '🌱', 'L0 첫날', 'L0 첫날 문장 끝내기', l0Done >= 1),
      AchBadge('l0half', '🌿', 'L0 절반', 'L0 묶음을 절반 끝내기', l0Days > 0 && l0Done * 2 >= l0Days),
      AchBadge('l0', '🌳', 'L0 완주', 'L0 문장을 끝까지 보기', has('l0')),
      AchBadge('l0k50', '🖐️', '문장 50개', '아는 L0 문장 50개', l0Known >= 50),
      AchBadge('l0k100', '💯', '문장 100개', '아는 L0 문장 100개', l0Known >= 100),
      AchBadge('dlg1', '💬', '첫 회화', '회화 한 편 끝까지 듣기', dlgDone >= 1),
      AchBadge('dlg10', '🗨️', '회화 10편', '회화 10편 끝까지 듣기', dlgDone >= 10),
      AchBadge('dlg30', '📗', '회화 30편', '회화 30편 끝까지 듣기', dlgDone >= 30),
      AchBadge('dlg50', '📚', '회화 50편', '회화 50편 끝까지 듣기', dlgDone >= 50),
      AchBadge('dlg100', '🗂️', '회화 100편', '회화 100편 끝까지 듣기', dlgDone >= 100),
      AchBadge('dlgL1', '🥉', 'L1 정복', 'L1 회화를 모두 듣기', has('dlg_L1')),
      AchBadge('dlgL2', '🥈', 'L2 정복', 'L2 회화를 모두 듣기', has('dlg_L2')),
      AchBadge('dlgAll', '🏆', '회화 정복', '회화를 모두 듣기', dlgAll > 0 && dlgDone >= dlgAll),
      AchBadge('streak3', '✨', '3일 연속', '3일 이어서 공부하기', streak >= 3),
      AchBadge('streak7', '🔥', '7일 연속', '7일 이어서 공부하기', streak >= 7),
      AchBadge('streak30', '🌟', '30일 연속', '30일 이어서 공부하기', streak >= 30),
      AchBadge('all', '👑', '태국어 유니버스', '모든 갈래를 100% 채우기', areas.isNotEmpty && areas.every((a) => a.complete)),
    ];
    return AchSnapshot(areas, badges, streak, studyDays);
  }
}
