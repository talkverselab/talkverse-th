import '../services/tone_recorder.dart';
import '../services/usage.dart';

/// 이 언어에만 있는 시작 준비(embed.dart 가 부른다) — 태국어: 앱이 뒤로 가면 성조 녹음도 멈춘다.
void startupExtra() => UsagePause.add(() => ToneRecorder.instance.cancel());
