import 'dart:ui' show DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/material.dart';

/// 두 화면 기기(듀오)·접는 폰의 가림 — MediaQuery.displayFeatures 를 읽어 가려지는 만큼 안쪽 여백을 준다.
/// 앱 맨 바깥(MaterialApp.builder) 한 곳에서 감싸 모든 화면에 같은 규칙이 들어가게 한다.
/// - 좌우 시스템 여백(MediaQuery.padding.left/right): 그만큼 여백(안쪽 화면에는 0 으로 넘김 — 겹쳐 두 번 들어가지 않게)
/// - 가장자리에 붙은 가림(컷아웃 등): 그 쪽에 가린 폭만큼 여백
/// - 가운데를 가르는 경첩(hinge): 넓은 쪽 화면에만 그린다(가른 쪽 너머를 여백으로)
class DisplayFeatureInset extends StatelessWidget {
  final Widget child;
  const DisplayFeatureInset({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    var l = 0.0, t = 0.0, r = 0.0, b = 0.0;
    for (final f in mq.displayFeatures) {
      final rect = f.bounds;
      if (rect.isEmpty && f.type != DisplayFeatureType.hinge) continue; // 접힌 자국만 있고 가리는 폭이 없으면 그대로
      if (f.type == DisplayFeatureType.fold && f.state == DisplayFeatureState.postureFlat && rect.isEmpty) continue;
      if (rect.left <= 0 && rect.width < size.width / 2) {
        l = l < rect.right ? rect.right : l;
      } else if (rect.right >= size.width && rect.width < size.width / 2) {
        r = r < size.width - rect.left ? size.width - rect.left : r;
      } else if (rect.top <= 0 && rect.height < size.height / 2) {
        t = t < rect.bottom ? rect.bottom : t;
      } else if (rect.bottom >= size.height && rect.height < size.height / 2) {
        b = b < size.height - rect.top ? size.height - rect.top : b;
      } else if (rect.height >= size.height * 0.9) {
        // 세로 경첩 — 넓은 쪽만
        if (rect.left >= size.width - rect.right) {
          r = size.width - rect.left;
        } else {
          l = rect.right;
        }
      } else if (rect.width >= size.width * 0.9) {
        // 가로 경첩 — 위·아래 중 넓은 쪽만
        if (rect.top >= size.height - rect.bottom) {
          b = size.height - rect.top;
        } else {
          t = rect.bottom;
        }
      }
    }
    // 좌우 시스템 여백(가로로 눕힌 폰·듀오의 상태 표시 줄 등) — 탭 화면들이 이 여백을 무시하고 끝까지 그려서 시계·와이파이 밑에 깔렸다(uk 12-13 TV-Duo)
    if (mq.padding.left > l) l = mq.padding.left;
    if (mq.padding.right > r) r = mq.padding.right;
    if (l == 0 && t == 0 && r == 0 && b == 0) return child;
    final w = size.width - l - r, h = size.height - t - b;
    // 남은 칸을 새 화면 크기로 알려 화면마다 폭 규칙(isWide 등)이 같은 기준을 쓰게 한다
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: EdgeInsets.fromLTRB(l, t, r, b),
        child: MediaQuery(
          data: mq.copyWith(
            size: Size(w, h),
            displayFeatures: const [],
            padding: _trim(mq.padding, l, t, r, b),
            viewPadding: _trim(mq.viewPadding, l, t, r, b),
          ),
          child: child,
        ),
      ),
    );
  }

  static EdgeInsets _trim(EdgeInsets p, double l, double t, double r, double b) => EdgeInsets.fromLTRB(
        l > 0 ? 0 : p.left, t > 0 ? 0 : p.top, r > 0 ? 0 : p.right, b > 0 ? 0 : p.bottom);
}
