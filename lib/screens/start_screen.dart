import '../core/lang.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';

/// 켜자마자 보이는 시작 화면(uk 12-25) — 설정을 읽고 서버를 확인하는 동안 로고에 멈춰 보이지 않게.
/// 화면 언어를 아직 모를 때도 나오므로 글자는 언어 이름뿐이다. MaterialApp 밖에서도 그려진다.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) => const Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: AppColors.cream,
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(Lang.startWord,
                  style: TextStyle(
                      inherit: false,
                      fontFamilyFallback: AppTheme.fontFallback,
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      color: AppColors.kluayMaiDeep)),
              SizedBox(height: 24),
              SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.kluayMai)),
            ]),
          ),
        ),
      );
}
