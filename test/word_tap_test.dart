import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thai_universe/core/l10n.dart';
import 'package:thai_universe/services/root_service.dart';
import 'package:thai_universe/services/thai_dict_service.dart';
import 'package:thai_universe/services/vocab_service.dart';

/// 눌러 보는 낱말이 문장의 낱말인지(2026-12-26, uk WORDCHECK2) — หมา(개)를 눌렀는데 มา(오다)가 나오던 것.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dict = ThaiDictService.instance;
  setUpAll(() async {
    await dict.ensureLoaded();
    await RootService.instance.ensureLoaded();
  });
  List<String> cut(String s) => [for (final t in dict.segment(s)) if (t['compound'] == true) t['text'] as String];

  test('긴 낱말 속의 짧은 낱말이 눌리지 않는다', () {
    expect(cut('หมาตัวนั้น'), contains('หมา'));
    expect(cut('หมาตัวนั้น'), isNot(contains('มา')));
    expect(cut('ข้าวอร่อย'), contains('ข้าว'));
    expect(cut('ข้าวอร่อย'), isNot(contains('ข้า')));
    for (final w in ['ลา', 'กา', 'รอ', 'เอ']) {
      expect(cut('ไอซ์ลาเต้ กาแฟ รองเท้า เอ้า'), isNot(contains(w)), reason: w);
    }
    expect(dict.wordIndex('หมามาแล้ว', 'มา'), 3);
    expect(dict.wordIndex('หมาตัวนั้น', 'มา'), -1);
  });

  test('회화 전체 — 이으면 원문이고, 칩의 낱말을 문장에서 낱말로 찾는다', () {
    var n = 0;
    final miss = <String>[];
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'/R\d/.*\.json$').hasMatch(f.path))) {
      for (final t in ((json.decode(f.readAsStringSync()) as Map)['turns'] as List).cast<Map>()) {
        final th = t['th'] as String;
        expect(dict.segment(th).map((x) => x['text']).join(), th);
        for (final l in (t['lemmas'] as List? ?? const [])) {
          n++;
          if (dict.wordIndex(th, l[0] as String) < 0) miss.add('${f.uri.pathSegments.last} ${t['num']} ${l[0]} | $th');
        }
      }
    }
    expect(n, greaterThan(10000));

    expect(miss, isEmpty);
  });

  test('뿌리 칩 — 철자만 겹친다고 적어 둔 것은 낱말 창에도 안 나온다', () {
    final d = json.decode(File('assets/data/vocab/th_roots.json').readAsStringSync()) as Map;
    for (final r in (d['reject'] as List).cast<String>()) {
      final [root, word] = r.split('|');
      expect(RootService.instance.rootsOf(word).map((x) => x.th), isNot(contains(root)), reason: r);
    }
  });

  test('자주 쓰는 낱말은 회화에서 쓰는 뜻이 먼저 나온다', () async {
    await VocabService.instance.ensureLoaded();
    expect(VocabService.instance.byLemma('ผม')!.ko, startsWith('저')); // 교육부 뜻 「머리카락」만 나오던 것
    expect(VocabService.instance.byLemma('หก')!.ko, startsWith('6'));
  });

  test('첫 뜻은 옮긴 뒤에 자르고, 괄호 안에서는 자르지 않는다', () {
    expect(firstMeaning('네, 맞다, ~이다'), '네');
    expect(firstMeaning('저, 나(여성, 어린이)'), '저');
    expect(firstMeaning('감(과일, 나무)'), '감(과일, 나무)');
  });

  test('회화 칩 — 고침 표가 그대로 들어 있다', () {
    final fx = (json.decode(File('tools/lemma_fixes.json').readAsStringSync()) as Map)['fixes'] as Map;
    final turns = <String, List>{};
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'/R\d/.*\.json$').hasMatch(f.path))) {
      final d = json.decode(f.readAsStringSync()) as Map;
      for (final t in (d['turns'] as List).cast<Map>()) {
        turns['${d['id']}#${t['num']}'] = t['lemmas'] as List? ?? const [];
      }
    }
    for (final MapEntry(:key, :value) in fx.entries) {
      final lem = turns[key]!.cast<List>();
      for (final MapEntry(key: w, value: ko) in ((value as Map)['sense'] as Map? ?? {}).entries) {
        final word = (w as String).split('@').first;
        expect(lem.any((l) => l[0] == word && l.length > 3 && l[3] == ko), isTrue, reason: '$key $w');
      }
      final cut = value['cut'] as Map? ?? {};
      for (final w in cut.keys) {
        if (!cut.values.contains(w)) expect(lem.any((l) => l[0] == w), isFalse, reason: '$key $w');
      }
    }
  });

  test('낱말 뜻과 글자가 같은 화면 문구는 번역도 같다', () {
    Map read(String p) {
      final d = json.decode(File(p).readAsStringSync()) as Map;
      return (d['s'] ?? d) as Map;
    }

    final words = <String>{};
    for (final (p, keys) in [('vocab/th_vocab.json', ['entries']), ('wordsets/th_cliff_words.json', ['words', 'conv']), ('wordsets/th_obec_basic.json', ['standard'])]) {
      final d = json.decode(File('assets/data/$p').readAsStringSync()) as Map;
      for (final k in keys) {
        words.addAll([for (final m in (d[k] as List).cast<Map>()) '${m['ko']}']);
      }
    }
    // 사람이 보고 둔 것 — 말만 다르고 뜻은 같다.
    const same = {'태국어', '카페', '사랑', '이메일'};
    for (final dir in Directory('data/i18n/content_tr').listSync().whereType<Directory>()) {
      final code = dir.path.split('/').last;
      final ui = read('data/i18n/tr/$code.json'), content = {};
      for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()..sort((a, b) => a.path.compareTo(b.path))) {
        content.addAll(read(f.path));
      }
      for (final w in words) {
        final a = '${ui[w] ?? ''}', b = '${content[w] ?? ''}';
        if (a.isEmpty || b.isEmpty || same.contains(w)) continue;
        expect(a.toLowerCase(), b.toLowerCase(), reason: '$code $w');
      }
    }
  });
}
