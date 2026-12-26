import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/hint_service.dart';

/// 뜻 바로 아래 힌트 한두 줄. 힌트가 없는 낱말은 자리도 만들지 않는다.
/// 이미 화면 언어로 고른 글이라 번역을 거치는 tr_text 의 Text 를 쓰지 않는다.
class WordHint extends StatelessWidget {
  final String word;
  final TextAlign textAlign;
  const WordHint(this.word, {super.key, this.textAlign = TextAlign.start});

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
        future: HintService.instance.ensureLoaded(),
        builder: (context, _) {
          final lines = HintService.instance.of(word);
          if (lines.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              lines.join('\n'),
              textAlign: textAlign,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: AppColors.khramLight,
                fontFamilyFallback: AppTheme.fontFallback,
              ),
            ),
          );
        },
      );
}
