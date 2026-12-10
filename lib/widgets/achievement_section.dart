import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/achievements.dart';

/// 진행 탭 맨 위의 달성률 — 전체 % · 연속 일수 · 갈래별 막대 · 배지 20개(받은 것은 색, 아직은 흐리게 + 받는 법).
class AchievementSection extends StatelessWidget {
  const AchievementSection({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: Achieve.tick,
        builder: (context, _, _) => FutureBuilder<AchSnapshot>(
          future: Achieve.snapshot(),
          builder: (context, snap) {
            final s = snap.data;
            if (s == null) return const SizedBox(height: 80);
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _card(Row(children: [
                SizedBox(
                  width: 74,
                  height: 74,
                  child: Stack(alignment: Alignment.center, children: [
                    SizedBox(width: 74, height: 74, child: CircularProgressIndicator(value: s.overall / 100, strokeWidth: 8, backgroundColor: AppColors.thong.withValues(alpha: 0.3), color: AppColors.kluayMai)),
                    Text('${s.overall}%', key: const ValueKey('ach-overall'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.khram)),
                  ]),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tr('전체 달성률'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.khram)),
                    const SizedBox(height: 4),
                    Text(trf('🔥 {0}일 연속 · 공부한 날 {1}일', [s.streak, s.studyDays]), style: const TextStyle(fontSize: 12.5, color: AppColors.khramLight)),
                    Text(trf('🏅 배지 {0} / {1}', [s.earned, s.badges.length]), style: const TextStyle(fontSize: 12.5, color: AppColors.khramLight)),
                  ]),
                ),
              ])),
              const SizedBox(height: 10),
              _card(Column(children: [
                for (final a in s.areas)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text('${a.emoji} ${tr(a.title)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.khram))),
                        Text('${a.unit == '일' ? trf('{0}일', ['${a.done}/${a.total}']) : '${a.done}/${a.total}${UiLang.isKo ? '' : ' '}${tr(a.unit)}'} · ${a.pct}%${a.complete ? ' 🏅' : ''}', style: const TextStyle(fontSize: 12, color: AppColors.thongDeep)),
                      ]),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(value: a.rate, minHeight: 7, backgroundColor: AppColors.thong.withValues(alpha: 0.3), color: a.complete ? AppColors.morakot : AppColors.kluayMai),
                      ),
                    ]),
                  ),
              ])),
              const SizedBox(height: 10),
              _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr('배지'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.khram)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final b in s.badges)
                    Tooltip(
                      message: tr(b.how),
                      triggerMode: TooltipTriggerMode.tap,
                      child: Opacity(
                        opacity: b.earned ? 1 : 0.35,
                        child: Container(
                          width: 76,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          decoration: BoxDecoration(color: b.earned ? AppColors.thong.withValues(alpha: 0.25) : Colors.transparent, border: Border.all(color: AppColors.thong), borderRadius: BorderRadius.circular(12)),
                          child: Column(children: [
                            Text(b.emoji, style: const TextStyle(fontSize: 24)),
                            const SizedBox(height: 2),
                            Text(tr(b.title), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.khram, height: 1.2)),
                          ]),
                        ),
                      ),
                    ),
                ]),
                const SizedBox(height: 6),
                Text(tr('배지를 누르면 받는 법이 보여요'), style: const TextStyle(fontSize: 11, color: AppColors.thongDeep)),
              ])),
              const SizedBox(height: 14),
            ]);
          },
        ),
      );

  Widget _card(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.thong), borderRadius: BorderRadius.circular(16)),
        child: child,
      );
}
