import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import 'content_sync.dart';
import 'dialogue_service.dart';
import 'learner_prefs.dart';
import 'tts_service.dart';

/// 회화 턴의 생성 음성(mp4) — 일본어앱 dialogue_audio.dart 이식(2026-11-07, 모든 언어앱 공통).
///
/// 목록은 `ContentSync.audioIndex`(편 → 턴 → 판 m·f). 학습자 성별의 판을 쓴다.
/// 기기에 받아 둔 파일이 있으면 파일로, 없으면 주소로 바로 재생한다. 음성이 없는 턴은 기기 음성(TTS)으로 읽는다.
class DialogueAudio {
  DialogueAudio._();
  static final DialogueAudio instance = DialogueAudio._();

  AudioPlayer? _player;
  Completer<void>? _wait;
  int _gen = 0;

  /// 이 턴에 쓸 음성(없으면 null). [scripts] 를 주면 녹음 글이 그 원고(남자판·여자판) 가운데 하나와 맞을 때만 —
  /// 대사를 고치고 아직 다시 녹음하지 않은 줄은 새 글을 보여 주고 기기 음성으로 읽는다(2026-12-25).
  AudioLine? line(String episodeId, int turn, {List<String?>? scripts}) {
    final l = ContentSync.instance.audioIndex[episodeId]?[turn]?[LearnerPrefs.isFemale ? 'f' : 'm'];
    if (l == null || l.text.isEmpty || scripts == null) return l;
    return scripts.any((s) => s != null && audioFitsScript(l.text, s)) ? l : null;
  }

  AudioLine? turnLine(String episodeId, DialogueTurn t) => line(episodeId, t.num, scripts: [t.th, t.thF]);

  /// 이름 자리가 있는 턴마다 음성이 있는가(있으면 이름을 묻지 않는다 — 음성판의 이름으로 보인다).
  bool covers(Dialogue d) => d.turns.every((t) => !t.th.contains('{name}') || turnLine(d.id, t) != null);

  /// 음성을 끝까지 재생한다. 음성이 없거나 재생에 실패하면 false(부르는 쪽이 TTS 로 넘긴다).
  Future<bool> play(String episodeId, int turn, {double rate = 1.0, List<String?>? scripts}) async {
    final l = line(episodeId, turn, scripts: scripts);
    if (l == null) return false;
    final my = ++_gen;
    try {
      await TtsService.instance.stop();
      final p = _player ??= AudioPlayer();
      await p.stop();
      _wait?.complete();
      final done = _wait = Completer<void>();
      final sub = p.onPlayerComplete.listen((_) {
        if (!done.isCompleted) done.complete();
      });
      try {
        final url = '${ContentSync.instance.base}/${l.key}';
        final f = ContentSync.instance.localFile(url);
        await p.setPlaybackRate(rate);
        await p.play(f != null ? DeviceFileSource(f.path) : UrlSource(url)).timeout(const Duration(seconds: 12));
        if (my != _gen) return true;
        await p.setPlaybackRate(rate); // 일부 기기는 재생을 시작한 뒤에야 속도가 먹는다
        await done.future.timeout(Duration(milliseconds: (l.ms / rate).round() + 6000), onTimeout: () {});
      } finally {
        await sub.cancel();
      }
      return true;
    } catch (e) {
      debugPrint('DialogueAudio: 재생 실패 $episodeId/$turn $e');
      return false;
    }
  }

  Future<void> stop() async {
    _gen++;
    final w = _wait;
    if (w != null && !w.isCompleted) w.complete();
    try {
      await _player?.stop();
    } catch (_) {}
    await TtsService.instance.stop();
  }
}

/// 녹음 글이 원고 줄과 같은 말인가. 이름 자리({name})는 아무 글이나, 남녀 끝말(ครับ·ค่ะ)과 「나」(ผม·ฉัน)의 차이,
/// 웃음(555)·문장부호·띄어쓰기·괄호 속 지문은 보지 않는다.
bool audioFitsScript(String audio, String script) {
  String norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[（(][^)）]*[)）]'), '')
      .replaceAll(RegExp(r'5{3,}|ฮ่า+ๆ*|ฮ่ะ'), '')
      .replaceAll(RegExp(r'ครับผม|ครับ|ค่ะ|คะ|คับ|ค้าบ|จ้ะ|จ๊ะ'), '')
      .replaceAll(RegExp(r'กระผม|ผม|ดิฉัน|ฉัน'), 'I')
      .replaceAll(RegExp(r'[^\u0E00-\u0E7FIa-z0-9]|ๆ'), '');
  final parts = script.split(RegExp(r'\{[a-z_]+\}')).map((p) => RegExp.escape(norm(p)));
  return RegExp('^${parts.join('.*?')}\$').hasMatch(norm(audio));
}

/// TTS 에 넘길 태국어 — 이름 자리 채우고 555 → 웃음, 말줄임 → 쉼.
String ttsTextOf(DialogueTurn t) =>
    LearnerPrefs.fill(t.th).replaceAll(RegExp(r'5{3,}'), 'ฮ่าๆ').replaceAll(RegExp(r'[…~]+'), ' ').replaceAll(RegExp(r'\{[a-z_]+\}'), '').trim();

/// 턴 하나 읽기: 생성 음성이 있으면 그것, 없으면 기기 음성. 끝날 때까지 기다린다.
Future<void> speakTurn(Dialogue d, DialogueTurn t, {double rate = 1.0}) async {
  if (await DialogueAudio.instance.play(d.id, t.num, rate: rate, scripts: [t.th, t.thF])) return;
  final s = ttsTextOf(t);
  if (s.isEmpty) return;
  await TtsService.instance.speakAndWait(s, gender: LearnerPrefs.voiceGender(t.speaker), rate: rate * 0.45);
}
