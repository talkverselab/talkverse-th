import 'dart:convert';

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../core/embed_env.dart';
import '../core/ui_lang.dart';
import '../data/renamed_words.dart';

/// 단어 힌트(2026-12-26) — 낱말 → 외우는 데 도움 되는 한두 줄. 데이터 = assets/data/wordsets/th_hints.json
/// {"낱말": {"ko": [줄…], "en": [줄…], "r": 1 검토 끝 | 0 초안}}. 화면 언어가 한국어면 ko, 나머지는 모두 en.
class HintService {
  HintService._();
  static final HintService instance = HintService._();

  Map<String, dynamic> _map = const {};
  Future<void>? _loading;

  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    try {
      _map = json.decode(await tvBundle.loadString('assets/data/wordsets/th_hints.json')) as Map<String, dynamic>;
    } catch (_) {}
  }

  /// 힌트 줄(많아야 2). 없으면 빈 목록.
  List<String> of(String word) {
    final w = word.trim();
    final m = _map[kRenamedWords[w] ?? w] as Map<String, dynamic>?;
    return ((m?[UiLang.isKo ? 'ko' : 'en'] as List?) ?? const []).cast<String>().take(2).toList();
  }

  @visibleForTesting
  Iterable<String> get words => _map.keys;
}
