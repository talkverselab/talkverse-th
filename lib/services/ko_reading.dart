import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/theme.dart';
import 'learner_prefs.dart';
import 'tone_service.dart';
import '../core/l10n.dart';
import '../core/prefs.dart';

/// 독음 표시 방식 — 한글 / 한글+성조 / 로마자(우리 표기)+성조 / 숨김.
enum ReadingStyle { ko, koTone, roman, off }

/// 독음(발음 표기) 전역 설정 — 모든 메뉴 공용.
/// 성조·로마자 표시는 `ToneService`(th_tones.json) 가 해당 문자열을 알 때만 가능하며,
/// 모르면 원래 한글 독음으로 표시한다.
class KoReadingPrefs {
  KoReadingPrefs._();

  static const _key = 'show_ko_reading';
  static const _styleKey = 'reading_style';
  static const _toneDefaultKey = 'reading_tone_default_v1';

  /// 하위 호환: 표시 여부 (off 가 아니면 true).
  static final ValueNotifier<bool> show = ValueNotifier<bool>(false);
  static final ValueNotifier<ReadingStyle> style =
      ValueNotifier<ReadingStyle>(ReadingStyle.off);

  static Future<void> load() async {
    final p = await Prefs.getInstance();
    final idx = p.getInt(_styleKey);
    if (idx != null && idx >= 0 && idx < ReadingStyle.values.length) {
      style.value = ReadingStyle.values[idx];
    } else {
      style.value =
          (p.getBool(_key) ?? false) ? ReadingStyle.ko : ReadingStyle.off; // 기본 미표시(사용자 지시 2026-11-07)
    }
    // 성조표기를 기본으로(사용자 지시 2026-12-02 「모든 회화에도 성조표기를 하고 끌 수 있게」) — 한 번만 켜 주고, 그 뒤로는 고른 대로 둔다.
    if (!(p.getBool(_toneDefaultKey) ?? false)) {
      style.value = ReadingStyle.koTone;
      await p.setInt(_styleKey, style.value.index);
      await p.setBool(_key, true);
      await p.setBool(_toneDefaultKey, true);
    }
    show.value = style.value != ReadingStyle.off;
    ToneService.instance.ensureLoaded();
  }

  static Future<void> set(ReadingStyle s) async {
    style.value = s;
    show.value = s != ReadingStyle.off;
    final p = await Prefs.getInstance();
    await p.setInt(_styleKey, s.index);
    await p.setBool(_key, show.value);
  }

  /// 한글 → 한글+성조 → 로마자 → 숨김 → 한글 … 순환.
  static Future<void> toggle() => !AppLangPrefs.isKo
      ? set(style.value == ReadingStyle.off ? ReadingStyle.roman : ReadingStyle.off) // 번역 화면: 로마자 ↔ 숨김
      : set(ReadingStyle.values[(style.value.index + 1) % ReadingStyle.values.length]);

  /// 켤 때 격려 안내(사용자 지시 2026-11-07) — 앱바 버튼·회화 칩·프로필이 함께 쓴다.
  static void encourage(BuildContext context) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(tr('힘들어도 독음을 보지 않고 익혀보세요'))));
  }

  /// 켜기·끄기(켜면 한글 독음). 회화 칩·프로필 줄.
  static Future<void> switchShown(BuildContext context) async {
    final on = style.value == ReadingStyle.off;
    if (on) encourage(context);
    await set(on ? ReadingStyle.ko : ReadingStyle.off);
  }

  // 번역 화면은 독음이 늘 로마자로 나온다(KoReadingText) — 단추도 「ABC」(uk 12-10 「한」 단추)
  static String label(ReadingStyle s) => !AppLangPrefs.isKo ? 'ABC' : switch (s) {
        ReadingStyle.ko => tr('한'),
        ReadingStyle.koTone => tr('한ˊ'),
        ReadingStyle.roman => 'ABC',
        ReadingStyle.off => tr('한'),
      };

  static String tooltip(ReadingStyle s) => switch (s) {
        ReadingStyle.ko => tr('한글 독음 (탭: 성조 표시)'),
        ReadingStyle.koTone => tr('한글 독음 + 성조 (탭: 로마자)'),
        ReadingStyle.roman => tr('로마자 + 성조 (탭: 독음 숨기기)'),
        ReadingStyle.off => tr('독음 숨김 (탭: 한글 독음)'),
      };
}

/// 앱바용 독음 토글 버튼 — 한 / 한ˊ / ABC / 숨김 순환.
class KoReadingToggleAction extends StatelessWidget {
  const KoReadingToggleAction({super.key});

  @override
  Widget build(BuildContext context) {
    final base = IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurface;
    return ValueListenableBuilder<ReadingStyle>(
      valueListenable: KoReadingPrefs.style,
      builder: (context, s, _) {
        final on = s != ReadingStyle.off;
        final color = on ? base : base.withValues(alpha: 0.35);
        return IconButton(
          tooltip: KoReadingPrefs.tooltip(s),
          onPressed: () {
            if (s == ReadingStyle.off) KoReadingPrefs.encourage(context);
            KoReadingPrefs.toggle();
          },
          icon: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 1.2),
              borderRadius: BorderRadius.circular(6),
              color: s == ReadingStyle.ko || s == ReadingStyle.off
                  ? null
                  : color.withValues(alpha: 0.12),
            ),
            child: Text(
              KoReadingPrefs.label(s),
              style: TextStyle(
                fontSize: s == ReadingStyle.roman ? 11 : 14,
                fontWeight: FontWeight.w700,
                color: color,
                decoration: on ? null : TextDecoration.lineThrough,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 독음 텍스트 — 전역 설정에 따라 한글 / 한글+성조 / 로마자+성조 / 숨김.
/// `th` 를 주면 성조·로마자 모드에서 ToneService 값으로 바꿔 보여 준다.
class KoReadingText extends StatelessWidget {
  const KoReadingText(
    this.reading, {
    super.key,
    this.th,
    this.style,
    this.textAlign,
    this.forceTone = false,
  });

  /// 독음 설정과 상관없이 성조 붙은 독음을 보인다(성조연습 — 성조가 주제인 화면).
  final bool forceTone;
  final String reading;
  final String? th;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ReadingStyle>(
      valueListenable: KoReadingPrefs.style,
      builder: (context, s0, _) {
        final s = forceTone && s0 != ReadingStyle.roman ? ReadingStyle.koTone : s0;
        if (s == ReadingStyle.off) return const SizedBox.shrink();
        // 영어 모드: 한글 독음 대신 로마자 (성조 DB가 아는 문자열만, 모르면 원래 독음)
        final wantRoman = s == ReadingStyle.roman || !AppLangPrefs.isKo;
        if ((s == ReadingStyle.ko && !wantRoman) || th == null) {
          return Text(reading, textAlign: textAlign, style: style);
        }
        final tone = ToneService.instance.lookup(th!);
        if (tone == null) {
          return Text(reading, textAlign: textAlign, style: style);
        }
        if (s == ReadingStyle.koTone && !wantRoman) {
          return Text(LearnerPrefs.fill(tone.ko, ko: true), textAlign: textAlign, style: style);
        }
        return RomanText(tone.ro, textAlign: textAlign, style: style);
      },
    );
  }
}

/// 우리 로마자 표기 렌더러 — `{..}` 구간을 밑줄(장음)로.
class RomanText extends StatelessWidget {
  const RomanText(this.text, {super.key, this.style, this.textAlign});

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? const TextStyle()).copyWith(
      fontFamilyFallback: AppTheme.fontFallback,
      decorationColor: style?.color,
      decorationThickness: 2,
    );
    final spans = <TextSpan>[];
    final re = RegExp(r'\{([^}]*)\}');
    var last = 0;
    for (final m in re.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      spans.add(TextSpan(
        text: m.group(1),
        style: const TextStyle(decoration: TextDecoration.underline),
      ));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(
      TextSpan(style: base, children: spans),
      textAlign: textAlign,
    );
  }
}
