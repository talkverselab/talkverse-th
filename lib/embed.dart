import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/embed_env.dart';
import 'core/l10n.dart';
import 'core/thai_font.dart';
import 'core/theme.dart';
import 'data/db/app_database.dart';
import 'data/db/seed_loader.dart';
import 'data/entitlement.dart';
import 'data/purchase.dart';
import 'screens/main_screen.dart';
import 'screens/sync_screen.dart';
import 'screens/ui_lang_select_screen.dart';
import 'services/auth_service.dart';
import 'services/cliff_service.dart';
import 'services/content_sync.dart';
import 'services/script_sync.dart';
import 'services/dev_notes.dart';
import 'services/ko_reading.dart';
import 'services/learner_prefs.dart';
import 'core/display_feature_inset.dart';
import 'services/update_service.dart';
import 'services/tone_recorder.dart';
import 'services/tts_service.dart';
import 'services/dialogue_audio.dart';
import 'services/audio_service.dart';
import 'widgets/dev_note_overlay.dart';
import 'services/usage.dart';

export 'core/embed_env.dart' show embedded;

/// 통합 앱(Talkverse) 연결점 — 2026-11-09 ~/talkverse/talkverse-app/EMBED_GUIDE.md.
/// 단독 앱 `main()` 도 이 두 함수를 쓴다: `await embedInit(standalone: true)` → `runApp(embedApp())`.
/// 통합 앱: `await embedInit()` → 이 언어 화면을 열 때 `embedApp(onSwitchLanguage: …)`.

late final AppDatabase appDb;
bool _inited = false;

/// 켤 때 할 일(낱말 채우기·서버 원고·그림 목록)의 결과 — null 이면 하는 중(시작 화면), 끝나면 내려받기 화면을 띄울지(2026-12-25).
final ValueNotifier<bool?> _startup = ValueNotifier(null);

/// 그림 목록을 기다리는 한도 — 넘으면 앱을 먼저 연다(그림은 주소로 바로 보이고, 내려받기는 다음에 켤 때 묻는다).
const artWait = Duration(seconds: 5);

/// 「다른 언어 배우기」 — 통합 앱이 넘긴 콜백(없으면 메뉴를 안 보인다).
VoidCallback? switchLanguage;

/// 초기화(runApp 제외). 여러 번 불러도 한 번만 한다. 시간이 걸리는 일은 기다리지 않고 뒤에서 한다([_startupWork]).
Future<void> embedInit({bool standalone = false}) async {
  if (_inited) return;
  _inited = true;
  embedded = !standalone;
  WidgetsFlutterBinding.ensureInitialized();
  appDb = AppDatabase();
  try {
    await _prepare(standalone);
  } finally {
    // 준비가 실패해도 시작 화면에 머물지 않게 반드시 시작한다. 기다리지 않는다 — 첫 화면이 먼저다.
    _startupWork().then((v) => _startup.value = v, onError: (Object _) => _startup.value = false);
  }
}

/// 기기 안 설정 읽기 — 네트워크를 기다리지 않는다.
Future<void> _prepare(bool standalone) async {
  await KoReadingPrefs.load();
  await AppLangPrefs.load();
  await LearnerPrefs.load();
  await ThaiFontPrefs.load();
  CliffService.instance.ensureLoaded(); // 절벽구간 배지 — 기다리지 않음
  await DevNotes.instance.load();
  await AuthService.instance.init(); // 실패해도 앱은 뜬다(오프라인)
  Usage.init(); // 화면 열람 기록(기다리지 않음)
  UsagePause.add(() => AudioService.instance.stop());
  UsagePause.add(() => DialogueAudio.instance.stop());
  UsagePause.add(() => TtsService.instance.stop());
  UsagePause.add(() => ToneRecorder.instance.cancel());
  Purchase.ownStream = standalone; // 통합 앱이면 결제 스트림은 공용 결제가 넘겨준다
  Entitlement.configure(); // 스토어 상품(기다리지 않음) — 가격표 ~/talkverse/PRICING.md
  if (standalone) UpdateService.instance.loadCurrent(); // 앱 버전 표시(단독 앱만)
}

/// 시간이 걸리는 시작 일 셋을 함께 한다. 하나가 실패하거나 늦어도 앱은 열린다.
Future<bool> _startupWork() async {
  Future<void> seed() async {
    try {
      await SeedLoader(appDb).seedIfNeeded();
    } catch (e) {
      debugPrint('SeedLoader: $e');
    }
  }

  // 회화 원고는 켤 때마다 무조건 서버 판을 확인해 받는다 — 그림·음성 내려받기(선택·「나중에」)와 따로(2026-11-18, 일본어앱 114 와 같게).
  // 느린 망에서는 startupWait 까지만 기다리고 앱을 연다(받기는 뒤에서 이어지고, 끝나면 회화 목록을 다시 읽는다).
  Future<void> script() async {
    try {
      final got = ScriptSync.instance.refresh().then((changed) async {
        if (changed) await UiLang.reload(); // 새로 받은 화면 문구·이름표도 이번 실행부터
      });
      await got.timeout(ScriptSync.startupWait);
    } catch (_) {}
  }

  // 그림(장면 컷·단어 그림)·회화 음성 기기 내려받기: 버전이 다르면 로딩 화면에서 받고 시작
  Future<bool> art() async {
    try {
      return await ContentSync.instance.init(large: _isTablet(), female: LearnerPrefs.isFemale).timeout(artWait);
    } catch (_) {
      return false;
    }
  }

  final (_, _, syncFirst) = await (seed(), script(), art()).wait;
  DevNotes.instance.flushQueue().ignore();
  return syncFirst;
}

/// 짧은 변 600 이상(태블릿·폴드 펼침)이면 큰 장면 컷(1168)을 받는다.
bool _isTablet() {
  try {
    final v = WidgetsBinding.instance.platformDispatcher.views.first;
    final s = v.physicalSize / v.devicePixelRatio;
    return s.shortestSide >= 600;
  } catch (_) {
    return false;
  }
}

/// runApp 에 넘기는 위젯(통합 앱은 이 언어 화면으로). [onSwitchLanguage] 가 있으면 프로필 설정 맨 위에 「다른 언어 배우기」.
Widget embedApp({VoidCallback? onSwitchLanguage}) {
  switchLanguage = onSwitchLanguage;
  return ThaiUniverseApp(startup: _startup);
}

class ThaiUniverseApp extends StatelessWidget {
  /// 켤 때 할 일의 결과(null = 하는 중). 없으면 바로 다음 화면.
  final ValueListenable<bool?>? startup;
  const ThaiUniverseApp({super.key, this.startup});

  // 첫 실행 차례(전 언어 공통 2026-12-08): 내용 내려받기 → 화면 언어 고르기 → 홈
  static Widget _open(bool sync) => sync && !SyncScreen.passed
      ? const SyncScreen(next: _FirstLang(child: MainScreen()))
      : const _FirstLang(child: MainScreen());

  @override
  Widget build(BuildContext context) {
    // 표시 언어가 바뀌면 key 가 바뀌어 앱 전체가 새로 그려진다 (홈으로 돌아감).
    return ValueListenableBuilder<String>(
      valueListenable: UiLang.notifier,
      builder: (context, lang, _) => ValueListenableBuilder<String>(
        // 태국어 글꼴이 바뀌면 테마만 바뀐다(화면 위치는 그대로)
        valueListenable: ThaiFontPrefs.id,
        builder: (context, _, _) => MaterialApp(
          key: ValueKey(lang),
          title: tr('태국어유니버스'),
          debugShowCheckedModeBanner: false,
          navigatorKey: DevNotes.instance.navigatorKey,
          navigatorObservers: [DevNotes.instance.observer],
          theme: AppTheme.light(fontFamily: ThaiFontPrefs.family),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.light,
          // 아이폰 Dynamic Type·갤럭시 글자 크기 설정이 커도 타일이 깨지지 않게 1.2배까지만
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.2)),
              // 두 화면 기기(듀오)·옆 상태 표시 여백 — 모든 화면 공통(외부 리뷰 12-13, vi 와 같은 틀)
              child: DisplayFeatureInset(child: DevNoteOverlay(child: child ?? const SizedBox.shrink())),
            );
          },
          home: startup == null
              ? _open(false)
              : ValueListenableBuilder<bool?>(
                  valueListenable: startup!,
                  builder: (_, sync, _) => sync == null ? const BootScreen() : _open(sync),
                ),
        ),
      ),
    );
  }
}

/// 준비하는 동안 바로 보이는 시작 화면. 화면 언어를 아직 모르므로 글자는 언어 이름(태국어)만.
class BootScreen extends StatelessWidget {
  const BootScreen({super.key});

  @override
  Widget build(BuildContext context) => const Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: AppColors.cream,
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('ภาษาไทย', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: AppColors.khram, decoration: TextDecoration.none)),
              SizedBox(height: 24),
              SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.thongDeep)),
            ]),
          ),
        ),
      );
}

/// 처음 켰을 때 화면 언어를 한 번 묻는다(사용자 지시 2026-12-03). 고른 뒤에는 그대로 [child].
class _FirstLang extends StatefulWidget {
  final Widget child;
  const _FirstLang({required this.child});

  @override
  State<_FirstLang> createState() => _FirstLangState();
}

class _FirstLangState extends State<_FirstLang> {
  @override
  Widget build(BuildContext context) =>
      UiLang.chosen ? widget.child : UiLangSelectScreen(onDone: () => setState(() {}));
}
