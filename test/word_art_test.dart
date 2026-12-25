import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thai_universe/services/art_service.dart';

void main() {
  test('낱말 그림은 낱말이 정확히 같을 때만 — 순위가 같은 다른 그림·글자만 겹친 그림을 붙이지 않는다', () async {
    final art = ArtService.instance
      ..setForTest(json.encode({
        'base': 'https://x/art/',
        'items': [
          {'word': 'พระ', 'rank': 579, 'key_512': 'monk.webp'},
          {'word': 'นี้', 'rank': 8, 'key_512': 'this.webp'},
          {'word': 'อ่านหนังสือ', 'rank': 900, 'key_512': 'read.webp'},
        ],
      }));
    expect(await art.urlFor('พระ'), 'https://x/art/monk.webp');
    expect(await art.urlFor('ไข่'), isNull); // 낱말표 579위
    expect(await art.urlInWords(['พรุ่งนี้', 'มี', 'สอบ']), isNull);
    expect((await art.urlInWords(['ต้อง', 'อ่าน', 'หนังสือ']))?.key, 'อ่านหนังสือ');
  });

  test('학습 낱말표에 사람 이름·낱말 조각이 없다', () {
    final cliff = json.decode(File('assets/data/wordsets/th_cliff_words.json').readAsStringSync()) as Map<String, dynamic>;
    final obec = json.decode(File('assets/data/wordsets/th_obec_basic.json').readAsStringSync()) as Map<String, dynamic>;
    bool bad(Object? ko) => ko == '(이름)' || ko == '(조각)' || '$ko'.contains('(인명)') && !'$ko'.contains(','); // 「팀(인명), 긴 건물」처럼 다른 뜻이 있으면 둔다
    expect([for (final w in [...cliff['words'] as List, ...cliff['conv'] as List]) if (bad((w as Map)['ko'])) w['w']], isEmpty);
    expect([for (final w in obec['standard'] as List) if (bad((w as Map)['ko'])) w['th']], isEmpty);
  });
}
