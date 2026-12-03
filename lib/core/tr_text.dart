import 'package:flutter/material.dart' as m;

import 'l10n.dart';

/// 화면 언어를 따라가는 Text — material 의 Text 를 가리고 쓴다(`hide Text`).
/// 한국어 문장은 [showText] 로 옮기고, 그 밖의 글자(태국어 등)는 그대로 둔다.
class Text extends m.StatelessWidget {
  const Text(
    String this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  }) : textSpan = null;

  const Text.rich(
    m.InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  }) : data = null;

  final String? data;
  final m.InlineSpan? textSpan;
  final m.TextStyle? style;
  final m.StrutStyle? strutStyle;
  final m.TextAlign? textAlign;
  final m.TextDirection? textDirection;
  final m.Locale? locale;
  final bool? softWrap;
  final m.TextOverflow? overflow;
  final m.TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final m.TextWidthBasis? textWidthBasis;
  final m.TextHeightBehavior? textHeightBehavior;
  final m.Color? selectionColor;

  static m.InlineSpan _span(m.InlineSpan s) {
    if (s is! m.TextSpan) return s;
    final t = s.text, c = s.children;
    if ((t == null || showText(t) == t) && c == null) return s;
    return m.TextSpan(
      text: t == null ? null : showText(t),
      children: c?.map(_span).toList(),
      style: s.style,
      recognizer: s.recognizer,
      mouseCursor: s.mouseCursor,
      onEnter: s.onEnter,
      onExit: s.onExit,
      semanticsLabel: s.semanticsLabel,
      locale: s.locale,
      spellOut: s.spellOut,
    );
  }

  @override
  m.Widget build(m.BuildContext context) {
    final d = data;
    if (d != null) {
      return m.Text(showText(d),
          style: style, strutStyle: strutStyle, textAlign: textAlign, textDirection: textDirection, locale: locale, softWrap: softWrap,
          overflow: overflow, textScaler: textScaler, maxLines: maxLines, semanticsLabel: semanticsLabel, textWidthBasis: textWidthBasis,
          textHeightBehavior: textHeightBehavior, selectionColor: selectionColor);
    }
    return m.Text.rich(UiLang.isKo ? textSpan! : _span(textSpan!),
        style: style, strutStyle: strutStyle, textAlign: textAlign, textDirection: textDirection, locale: locale, softWrap: softWrap,
        overflow: overflow, textScaler: textScaler, maxLines: maxLines, semanticsLabel: semanticsLabel, textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior, selectionColor: selectionColor);
  }
}
