import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/embed_env.dart';
import '../core/l10n.dart';
import '../core/theme.dart';

/// 동네 지도의 장소 하나 — `assets/data/map_places.json`. 지도 안 자리(0~1) = 그림 지도의 ix·iy.
/// 자리는 모든 언어앱이 같다(ko 본보기, uk 12-13 L0_MAP_GUIDE) — 이름만 화면 언어로.
class L0Place {
  final String id, name, emoji;
  final double x, y;
  const L0Place(this.id, this.name, this.emoji, this.x, this.y);

  static List<L0Place> parse(String raw) => [
        for (final p in ((jsonDecode(raw) as Map<String, dynamic>)['places'] as List).cast<Map<String, dynamic>>())
          L0Place(p['id'] as String, p['name'] as String, p['emoji'] as String? ?? '📍', ((p['ix'] ?? p['x']) as num).toDouble(), ((p['iy'] ?? p['y']) as num).toDouble()),
      ];

  static Future<List<L0Place>>? _f;
  static Future<List<L0Place>> load() =>
      _f ??= tvBundle.loadString('assets/data/map_places.json').then(parse).catchError((Object _) => const <L0Place>[]);
}

/// L0 상황 지도 — 태국 동네 그림 지도(서버 art/map/th/l0_town.jpg 를 앱에 넣음) 위에 장소 핀.
/// 핀 = 장소 이모지 + 끝낸 묶음/전체, 누르면 [onTap]. 그림을 못 읽으면 옅은 바탕만.
class L0PlaceMap extends StatelessWidget {
  final List<L0Place> places;
  final Map<String, int> done; // 장소별 끝낸 묶음 수
  final Map<String, int> total; // 장소별 묶음 수
  final void Function(L0Place) onTap;
  const L0PlaceMap({super.key, required this.places, required this.done, required this.total, required this.onTap});

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 3 / 2,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.thong)),
          child: LayoutBuilder(builder: (context, c) {
            // 핀은 44pt 이상(외부 리뷰 — ko 는 핀이 작았다)
            final pin = (c.maxWidth / 9).clamp(44.0, 58.0);
            return Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Image.asset(assetPath('assets/images/map/l0_town.jpg'), fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFFEAF4E4))),
              ),
              for (final p in places)
                if ((total[p.id] ?? 0) > 0)
                  Positioned(
                    left: (p.x * c.maxWidth - pin / 2).clamp(0.0, c.maxWidth - pin),
                    top: (p.y * c.maxHeight - pin * 0.6).clamp(0.0, c.maxHeight - pin - 18),
                    child: _Pin(place: p, size: pin, done: done[p.id] ?? 0, total: total[p.id] ?? 0, onTap: () => onTap(p)),
                  ),
            ]);
          }),
        ),
      );
}

class _Pin extends StatelessWidget {
  final L0Place place;
  final double size;
  final int done, total;
  final VoidCallback onTap;
  const _Pin({required this.place, required this.size, required this.done, required this.total, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final all = total > 0 && done >= total;
    return Semantics(
      button: true,
      label: tr(place.name),
      child: GestureDetector(
        key: ValueKey('l0-pin-${place.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: size,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(clipBehavior: Clip.none, children: [
              Container(
                width: size * 0.82,
                height: size * 0.82,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: all ? AppColors.morakot : AppColors.khram, width: 2),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 6, offset: const Offset(0, 2))],
                ),
                child: Text(place.emoji, style: TextStyle(fontSize: size * 0.38)),
              ),
              Positioned(
                right: -8,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(color: done > 0 ? AppColors.morakot : AppColors.khramLight, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 1.5)),
                  child: Text('$done/$total', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: Colors.white)),
                ),
              ),
            ]),
            const SizedBox(height: 2),
            // 이름표는 핀 폭 안에서 줄여 그린다 — 옆 핀 이름과 겹치지 않게
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(6)),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(tr(place.name), maxLines: 1, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.khram)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
