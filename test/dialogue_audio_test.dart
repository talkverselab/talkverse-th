import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_universe/services/content_sync.dart';
import 'package:thai_universe/services/dialogue_audio.dart';
import 'package:thai_universe/services/dialogue_service.dart';
import 'package:thai_universe/services/learner_prefs.dart';

/// 고친 대사와 옛 녹음 — 글이 다르면 녹음을 쓰지 않는다.
void main() {
  test('녹음 글 ↔ 원고 견주기', () {
    expect(audioFitsScript('มินโฮ มาทางนี้ครับ', '{name} มาทางนี้ครับ'), isTrue); // 이름은 빼고
    expect(audioFitsScript('ฉันชอบค่ะ', 'ผมชอบครับ'), isTrue); // 여자판
    expect(audioFitsScript('โอเค ฮ่าๆ ไปกัน', 'โอเค 555 ไปกัน!'), isTrue);
    expect(audioFitsScript('แก้วเดียวพอ', 'เพลงเดียวพอ'), isFalse);
    expect(audioFitsScript('มินโฮ มาทางนี้ครับ', '{name} ไปทางนั้นครับ'), isFalse);
  });

  test('고친 줄은 새 글을 보이고, 뜻만 고친 줄은 녹음을 그대로 쓴다', () {
    SharedPreferences.setMockInitialValues({});
    expect(LearnerPrefs.isFemale, isFalse);
    ContentSync.instance.audioIndex = {
      'x': {
        1: {'m': const AudioLine('a.mp4', 900, 'แก้วเดียวพอ', '', '깨우 디아우 퍼', '한 잔이면 돼')},
        2: {'m': const AudioLine('b.mp4', 900, 'มินโฮ มาทางนี้ครับ', '', '민호 마 탕니 크랍', '민호, 이쪽으로 와요')},
      },
    };
    addTearDown(() => ContentSync.instance.audioIndex = {});
    Dialogue d(String th, String ko, {int num = 1}) => Dialogue.fromJson({
          'id': 'x',
          'turns': [
            {'num': num, 'speaker': 'A', 'th': th, 'rd': '원고 독음', 'ko': ko},
          ],
        });
    final changed = d('เพลงเดียวพอ', '한 곡이면 돼');
    expect(DialogueAudio.instance.turnLine('x', changed.turns.first), isNull);
    expect(changed.view(changed.turns.first).th, 'เพลงเดียวพอ');
    final gloss = d('แก้วเดียวพอ', '한 잔만');
    expect(DialogueAudio.instance.turnLine('x', gloss.turns.first)?.key, 'a.mp4');
    expect(gloss.view(gloss.turns.first).ko, '한 잔만');
    final named = d('{name} มาทางนี้ครับ', '{name}, 이쪽으로 와요', num: 2);
    expect(named.view(named.turns.first).ko, '민호, 이쪽으로 와요');
    expect(DialogueAudio.instance.covers(named), isTrue);
  });
}
