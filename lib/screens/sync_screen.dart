import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/content_sync.dart';

/// 그림(장면 컷·단어 그림)·음성을 기기에 내려받는 화면.
/// 묻지 않고 받지 않는다(2026-12-25, 독일어앱과 같게) — 개수·크기를 보이고 「지금 받기 / 나중에」. 「나중에」는 받기를 멈춘다.
/// 첫 실행이면 끝난 뒤 [next] 로, 프로필 설정에서 열었으면([next] 없음) 뒤로 돌아간다.
class SyncScreen extends StatefulWidget {
  final Widget? next;
  const SyncScreen({super.key, this.next});

  /// 이번 실행에서 내려받기 화면을 지났는가 — 화면 언어를 골라 앱이 다시 그려질 때 또 띄우지 않는다.
  static bool passed = false;

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  bool _left = false;
  late bool _started = ContentSync.instance.active; // 설정에서 다시 열었을 때 받는 중이면 진행률부터
  int _failed = 0;
  int _run = 0; // 앞선 받기가 늦게 끝나도 지금 받기의 화면을 바꾸지 않게
  final (int, int) _size = ContentSync.instance.estimate;

  @override
  void initState() {
    super.initState();
    if (_started) _wait();
  }

  void _start() {
    setState(() {
      _started = true;
      _failed = 0;
    });
    _wait();
  }

  void _wait() {
    final run = ++_run;
    ContentSync.instance.download().then((_) {
      if (!mounted || _left || run != _run) return;
      final left = ContentSync.instance.missing;
      if (left > 0) {
        setState(() => _failed = left);
      } else {
        _go();
      }
    });
  }

  /// 「나중에」 = 정말 멈춘다.
  void _later() {
    ContentSync.instance.later().ignore();
    _go();
  }

  void _go() {
    if (_left) return;
    _left = true;
    final next = widget.next;
    if (next == null) {
      Navigator.of(context).pop();
      return;
    }
    SyncScreen.passed = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, _, _) => next,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 350),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.next != null;
    final size = trf('그림·음성 {0}개 · 약 {1}MB', [_size.$1, _size.$2]);
    const note = TextStyle(fontSize: 13, color: AppColors.khramLight, height: 1.5);
    final filled = FilledButton.styleFrom(backgroundColor: AppColors.kluayMaiDeep, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(50), shape: const StadiumBorder());
    final outlined = OutlinedButton.styleFrom(foregroundColor: AppColors.khram, side: const BorderSide(color: AppColors.thong), minimumSize: const Size.fromHeight(46), shape: const StadiumBorder());
    const bold = TextStyle(fontWeight: FontWeight.w800);
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: first ? null : AppBar(backgroundColor: AppColors.cream, foregroundColor: AppColors.khram, elevation: 0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (first) ...[
                  Text(tr('태국어유니버스'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.kluayMaiDeep)),
                  const SizedBox(height: 28),
                ],
                Text(_started && _failed == 0 ? tr('그림·음성을 내려받는 중') : tr('그림·음성 내려받기'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.khram)),
                const SizedBox(height: 8),
                if (!_started) ...[
                  if (first) Text(tr('처음 한 번만 그림을 내려받습니다. 다음부터는 바로 열립니다.'), textAlign: TextAlign.center, style: note),
                  const SizedBox(height: 14),
                  Text(size, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.khram)),
                  const SizedBox(height: 6),
                  Text(first ? tr('와이파이에서 받기를 권해요. 「나중에」를 고르면 받지 않고 앱을 엽니다.') : tr('와이파이에서 받기를 권해요.'), textAlign: TextAlign.center, style: note),
                  const SizedBox(height: 22),
                  FilledButton(onPressed: _start, style: filled, child: Text(tr('지금 받기'), style: bold)),
                  const SizedBox(height: 10),
                  OutlinedButton(onPressed: _later, style: outlined, child: Text(tr('나중에'), style: bold)),
                ] else ...[
                  const SizedBox(height: 14),
                  ValueListenableBuilder<SyncProgress>(
                    valueListenable: ContentSync.instance.progress,
                    builder: (context, p, _) => Column(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(value: p.total == 0 ? null : p.ratio, minHeight: 10, backgroundColor: AppColors.creamDeep, color: AppColors.kluayMai),
                      ),
                      const SizedBox(height: 10),
                      Text('${p.done} / ${p.total}   ·   $size', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.thongDeep)),
                    ]),
                  ),
                  const SizedBox(height: 28),
                  if (_failed > 0) ...[
                    Text(trf('그림 {0}장을 받지 못했어요.', [_failed]), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.kluayMaiDeep)),
                    const SizedBox(height: 10),
                    FilledButton(onPressed: _start, style: filled, child: Text(tr('다시 받기'), style: bold)),
                    const SizedBox(height: 10),
                  ],
                  OutlinedButton(
                    onPressed: _later,
                    style: outlined,
                    child: Text(!first ? tr('나중에') : _failed > 0 ? tr('앱 열기') : tr('그만 받고 앱 열기'), style: bold),
                  ),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
