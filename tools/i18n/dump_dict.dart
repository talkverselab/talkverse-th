// 옛 4개 언어 사전(lib/core/l10n_dict.dart)을 JSON 으로 — tools/i18n/extract_ui.py 가 부른다.
//   dart run tools/i18n/dump_dict.dart
import 'dart:convert';

import 'package:thai_universe/core/l10n_dict.dart';

void main() => print(jsonEncode({'en': kDictEn, 'ja': kDictJa, 'zh': kDictZh}));
