import 'package:flutter/material.dart' as m;
import 'package:flutter_test/flutter_test.dart';
import 'package:thai_universe/core/l10n.dart';
import 'package:thai_universe/core/tr_text.dart';

void main() {
  tearDown(() => UiLang.debugSet('ko', const {}));

  test('한국어면 그대로', () {
    UiLang.debugSet('ko', const {});
    expect(showText('안녕하세요'), '안녕하세요');
  });

  test('화면 문구가 뜻풀이보다 먼저, 없으면 뜻풀이, 이름 틀도 옮긴다', () {
    UiLang.debugSet('en', const {'설정': 'Settings'},
        content: '{"s":{"설정":"X","밥 먹었어요?":"Have you eaten?"},"t":[["{0}도 왔어요","{0} came too"]]}');
    expect(showText('설정'), 'Settings');
    expect(showText('밥 먹었어요?'), 'Have you eaten?');
    expect(showText('  밥 먹었어요? '), '  Have you eaten? ');
    expect(showText('민수도 왔어요'), '민수 came too');
    expect(showText('สวัสดี'), 'สวัสดี');
  });

  test('뜻풀이를 받은 뒤에만 번역 없는 한글(독음)을 숨긴다', () {
    UiLang.debugSet('en', const {});
    expect(showText('싸왓디 크랍'), '싸왓디 크랍');
    UiLang.debugSet('en', const {}, content: '{"s":{"가":"a"}}');
    expect(showText('싸왓디 크랍'), '');
    expect(showText('싸왓디 OK'), '싸왓디 OK');
  });

  testWidgets('Text 가 옮겨 그린다', (t) async {
    UiLang.debugSet('en', const {}, content: '{"s":{"고마워요":"Thank you"}}');
    await t.pumpWidget(const m.MaterialApp(home: Text('고마워요')));
    expect(find.text('Thank you'), findsOneWidget);
  });
}
