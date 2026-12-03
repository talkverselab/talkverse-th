import 'package:flutter_test/flutter_test.dart';
import 'package:thai_universe/data/entitlement.dart';
import 'package:thai_universe/data/purchase.dart';
import 'package:thai_universe/services/dialogue_service.dart';
import 'package:thai_universe/widgets/episode_grammar_intro.dart';
import 'package:thai_universe/widgets/episode_word_intro.dart';

void main() {
  DialogueTurn turn(int n, String th) => DialogueTurn.fromJson({'num': n, 'th': th});

  test('문법 한 장 — 대사에 나온 항목만, 많이 나온 것부터 다섯 개까지', () {
    final pts = EpisodeGrammarIntro.parse({
      'lessons': [
        {
          'items': [
            {'form': 'ครับ', 'nameKo': '남자의 존댓말 끝', 'desc': ''},
            {'form': 'ผม / ฉัน', 'nameKo': '나', 'desc': ''},
            {'form': '…ใช่ไหม', 'nameKo': '~맞죠?', 'desc': ''}, // 틀은 그대로 못 찾으니 뺀다
            {'form': '명사 + 숫자 + 분류사', 'nameKo': '세는 순서', 'desc': ''},
            {'form': 'อยาก', 'nameKo': '~하고 싶다', 'desc': ''},
          ],
        },
      ],
    });
    expect([for (final p in pts) p.words.first], ['ครับ', 'ผม', 'อยาก']);
    final hits = EpisodeGrammarIntro.hitsOf([turn(1, 'ฉันหิว'), turn(2, 'ไปกินข้าวไหมครับ'), turn(3, 'ได้ครับ')], pts);
    expect([for (final h in hits) '${h.point.words.first}:${h.count}:${h.turn.num}'], ['ครับ:2:2', 'ผม:1:1']);
  });

  test('L0 낱말은 새 단어에서 빠진다(내부 구간 R1 = 106위까지)', () {
    expect([EpisodeWordIntro.isL0(1), EpisodeWordIntro.isL0(106), EpisodeWordIntro.isL0(107), EpisodeWordIntro.isL0(null)], [true, true, false, false]);
  });

  test('편 잠금 — 무료 표시가 없고 이용권도 없으면 닫힘', () {
    Dialogue d(bool free) => Dialogue.fromJson({'id': 'x', if (free) 'free': true, 'turns': []});
    Purchase.owned.value = const {};
    expect([Entitlement.dialogueOpen(d(true)), Entitlement.dialogueOpen(d(false))], [true, false]);
    Purchase.owned.value = const {'lang_th_life': 0};
    expect(Entitlement.dialogueOpen(d(false)), isTrue);
    Purchase.owned.value = const {};
  });
}
