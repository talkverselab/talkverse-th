import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_universe/services/known_words_store.dart';
import 'package:thai_universe/services/memorized_store.dart';
import 'package:thai_universe/services/vocab_service.dart';

Map<String, dynamic> _j(String p) => json.decode(File(p).readAsStringSync()) as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('바로잡은 읽기·뜻이 단어표와 성조표에 같이 들어 있다', () {
    final cliff = {for (final w in _j('assets/data/wordsets/th_cliff_words.json')['words'] as List) (w as Map)['w']: w};
    final vocab = {for (final w in _j('assets/data/vocab/th_vocab.json')['entries'] as List) (w as Map)['th']: w};
    final tones = _j('assets/data/vocab/th_tones.json')['entries'] as Map<String, dynamic>;
    for (final (w, rd) in [('แก้ว', '깨우'), ('โทร', '토'), ('ธรรมดา', '탐마다'), ('เหตุผล', '헷폰'), ('ละคร', '라컨'), ('ขโมย', '카모이'), ('กล้องวงจรปิด', '끌렁웡쩐삣')]) {
      expect(cliff[w]!['rd'], rd);
      expect((tones[w]['ko'] as String).replaceAll(RegExp('[ˋˆˊˇ ]'), ''), rd);
    }
    expect(cliff['ถูก']!['ko'], contains('맞다'));
    expect(vocab['คืน']!['ko'], contains('밤'));
    for (final w in ['นิ', 'รี', 'เห', 'เดอะ', 'โรคจิต', 'ทางเพศ', 'แอ', 'นคะ']) {
      expect(cliff.containsKey(w) || vocab.containsKey(w), isFalse, reason: w);
    }
  });

  test('철자를 바로잡은 낱말의 기록이 이어지고, 거친 말은 교육부 단어에 안 나온다', () async {
    SharedPreferences.setMockInitialValues({'known_words_th': ['แอ'], 'memorized_words': ['นคะ']});
    await KnownWordsStore.load();
    await MemorizedStore.load();
    expect(KnownWordsStore.isKnown('แอป'), isTrue);
    expect(MemorizedStore.contains('นะคะ'), isTrue);
    await VocabService.instance.ensureLoaded();
    expect(VocabService.instance.lookup('แอ')?.th, 'แอป'); // 회화의 낱말 칩에 옛 글자가 남아 있다
    expect(VocabService.instance.byLemma('แอ')?.th, 'แอป');
    final shown = {for (final e in VocabService.instance.obecEntries) e.th};
    expect(shown, isNotEmpty);
    expect(shown.intersection({'กู', 'มึง', 'ห่า', 'ไอ้', 'ตูด', 'ตีน'}), isEmpty);
  });

  test('가른 뜻(병·타다·친구 …)이 단어표에 들어 있고, 20개 언어에 번역이 있고, 화면 문구와 겹치지 않는다', () {
    final split = (_j('tools/vocab_pipeline/gloss_split.json')).cast<String, String>();
    final ui = (_j('data/i18n/ui_src.json')['s'] as List).toSet();
    final rows = [
      ...(_j('assets/data/wordsets/th_cliff_words.json')['words'] as List).map((e) => (e['w'], e['ko'])),
      ...(_j('assets/data/vocab/th_vocab.json')['entries'] as List).map((e) => (e['th'], e['ko'])),
    ];
    for (final (w, ko) in rows) {
      if (split.containsKey(w)) expect(ko, split[w], reason: '$w');
    }
    for (final ko in split.values) {
      expect(ui.contains(ko), isFalse, reason: ko);
    }
    final langs = Directory('data/i18n/content_tr').listSync().whereType<Directory>().toList();
    expect(langs.length, 20);
    for (final d in langs) {
      final all = <String, dynamic>{for (final f in d.listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) ..._j(f.path)};
      for (final ko in split.values) {
        expect(all[ko], isNotEmpty, reason: '${d.path} $ko');
      }
    }
  });
}
