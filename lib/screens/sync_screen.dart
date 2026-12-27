import '../core/lang.dart';
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/content_sync.dart';
import '../services/learner_prefs.dart';

/// 학습 자료(회화 음성, 생기면 그림도) 내려받기 — 먼저 개수·크기를 보이고 「지금 받기 / 나중에」를 묻는다. 누르기 전에는 받지 않는다(외부 리뷰 12-13).
/// 「나중에」·「그만 받고 앱 열기」는 정말 멈추고 같은 판은 켤 때 다시 묻지 않는다. 이어 받기 = 프로필 설정(uk 12-25).
/// [next] 가 있으면 시작 화면(끝나면 그리로), 없으면 설정에서 연 화면(끝나면 닫힘).
class SyncScreen extends StatefulWidget {
  final Widget? next;
  const SyncScreen({super.key, this.next});

  /// 이번 실행에서 내려받기 화면을 지났는가 — 화면 언어를 바꿔 앱이 다시 그려질 때 또 띄우지 않는다(th·km 과 같게).
  static bool passed = false;

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  final _sync = ContentSync.instance;
  bool _left = false;
  late bool _started = _sync.active; // 설정에서 다시 열었을 때 받는 중이면 진행률부터
  bool _listing = false; // 설정에서 열었을 때 목록을 받는 중
  int _failed = 0;
  int _run = 0; // 앞선 받기가 늦게 끝나도 지금 받기의 화면을 바꾸지 않게
  late (int, int) _size = _sync.estimate; // 받는 동안 줄어들지 않게 시작할 때 값

  bool get _atStart => widget.next != null;

  @override
  void initState() {
    super.initState();
    if (_started) {
      _wait();
    } else if (!_atStart) {
      _list();
    }
  }

  @override
  void dispose() {
    if (_started && !_left) _sync.cancel(); // 뒤로 가기로 나가도 멈춘다
    super.dispose();
  }

  Future<void> _list() async {
    _listing = true;
    await _sync.ensureListed(female: LearnerPrefs.isFemale);
    if (!mounted) return;
    setState(() {
      _listing = false;
      _size = _sync.estimate;
    });
  }

  void _start() {
    setState(() {
      _started = true;
      _failed = 0;
      _size = _sync.estimate;
    });
    _wait();
  }

  void _wait() {
    final run = ++_run;
    _sync.download().then((_) {
      if (!mounted || _left || run != _run) return;
      final left = _sync.missing;
      left > 0 ? setState(() => _failed = left) : _go();
    });
  }

  void _later() {
    _sync.later().ignore();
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

  static const _small = TextStyle(fontSize: 13, color: AppColors.khramLight, height: 1.5);
  static const _strong = TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.khram);

  Widget _primary(String t, VoidCallback f) => FilledButton(
        onPressed: f,
        style: FilledButton.styleFrom(backgroundColor: AppColors.kluayMai, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(50), shape: const StadiumBorder()),
        child: Text(t, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
      );

  Widget _secondary(String t, VoidCallback f) => OutlinedButton(
        onPressed: f,
        style: OutlinedButton.styleFrom(foregroundColor: AppColors.khram, minimumSize: const Size.fromHeight(46), side: const BorderSide(color: AppColors.thong), shape: const StadiumBorder()),
        child: Text(t, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
      );

  List<Widget> _ask() {
    if (_listing) return const [Center(child: CircularProgressIndicator(color: AppColors.kluayMai))];
    if (!_sync.listed) {
      return [
        Text(tr('네트워크에 연결하지 못했습니다. 와이파이·데이터를 확인해 주세요.'), textAlign: TextAlign.center, style: _small),
        const SizedBox(height: 22),
        _primary(tr('다시 시도'), () => setState(_list)),
        const SizedBox(height: 10),
        _secondary(tr('닫기'), _go),
      ];
    }
    final (n, mb) = _size;
    if (n == 0) {
      return [
        Text(tr('모두 받았어요'), textAlign: TextAlign.center, style: _strong),
        const SizedBox(height: 22),
        _secondary(tr('닫기'), _go),
      ];
    }
    return [
      Text(tr('회화 음성 같은 학습 파일이에요. 받아 두면 인터넷이 없어도 들을 수 있어요.'), textAlign: TextAlign.center, style: _small),
      const SizedBox(height: 14),
      Text(trf('파일 {0}개 · 약 {1}MB', [n, mb]), textAlign: TextAlign.center, style: _strong),
      if (_atStart) ...[
        const SizedBox(height: 6),
        Text(tr('와이파이에서 받기를 권해요. 「나중에」를 고르면 받지 않고 앱을 엽니다.'), textAlign: TextAlign.center, style: _small),
        const SizedBox(height: 6),
        Text(tr('나중에 프로필의 「학습 자료 내려받기」에서 받을 수 있어요.'), textAlign: TextAlign.center, style: _small),
      ],
      const SizedBox(height: 22),
      _primary(tr('지금 받기'), _start),
      const SizedBox(height: 10),
      _atStart ? _secondary(tr('나중에'), _later) : _secondary(tr('닫기'), _go),
    ];
  }

  List<Widget> _progress(SyncProgress p) {
    final (n, mb) = _size;
    return [
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(value: p.total == 0 ? null : p.ratio, minHeight: 10, backgroundColor: AppColors.creamDeep, color: AppColors.kluayMai),
      ),
      const SizedBox(height: 10),
      Text('${p.done} / ${p.total}   ·   ${trf('파일 {0}개 · 약 {1}MB', [n, mb])}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.thongDeep)),
      const SizedBox(height: 28),
      if (_failed > 0) ...[
        Text(trf('파일 {0}개를 받지 못했어요.', [_failed]), textAlign: TextAlign.center, style: _strong),
        const SizedBox(height: 10),
        _primary(tr('다시 시도'), _start),
        const SizedBox(height: 10),
        _secondary(_atStart ? tr('앱 열기') : tr('닫기'), _later),
      ] else
        _secondary(_atStart ? tr('그만 받고 앱 열기') : tr('그만 받기'), _later),
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.cream,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ValueListenableBuilder<SyncProgress>(
                  valueListenable: _sync.progress,
                  builder: (context, p, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(Lang.appName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.kluayMaiDeep)),
                    const SizedBox(height: 28),
                    Text(_started && _failed == 0 ? tr('내려받는 중') : tr('학습 자료 내려받기'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.khram)),
                    const SizedBox(height: 14),
                    ...(_started ? _progress(p) : _ask()),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
}
