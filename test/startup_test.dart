import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_universe/core/ui_lang.dart';
import 'package:thai_universe/embed.dart';
import 'package:thai_universe/screens/start_screen.dart';
import 'package:thai_universe/screens/ui_lang_select_screen.dart';
import 'package:thai_universe/services/script_sync.dart';

/// 답이 영영 오지 않는 망.
class _Stuck extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _StuckClient();
}

class _StuckClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) => Completer<HttpClientRequest>().future;
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) => Completer<HttpClientRequest>().future;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// 켤 때 화면을 먼저 그리고, 오래 걸리는 일은 뒤에서 한다(2026-12-25).
void main() {
  testWidgets('시작 일이 끝나기 전에는 시작 화면, 끝나면 다음 화면', (t) async {
    UiLang.chosen = false; // 첫 실행
    final st = ValueNotifier<bool?>(null);
    await t.pumpWidget(ThaiUniverseApp(startup: st));
    expect(find.text('ภาษาไทย'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(UiLangSelectScreen), findsNothing);
    st.value = false;
    await t.pump();
    expect(find.byType(StartScreen), findsNothing);
    expect(find.byType(UiLangSelectScreen), findsOneWidget);
  });

  testWidgets('main 이 먼저 그리는 시작 화면은 앱 틀 없이도 그려진다', (t) async {
    await t.pumpWidget(const StartScreen());
    expect(find.text('ภาษาไทย'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  test('통합 앱(embedded): 망이 멈춰 있어도 embedInit 은 바로 끝나고, 한도 안에 앱이 열린다', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final dir = Directory.systemTemp.createTempSync('th_startup');
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    m.setMockMethodCallHandler(const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'), (_) async => null);
    // 통합 앱에서는 에셋 키에 packages/thai_universe/ 가 붙는다 — 저장소 파일로 이어 준다
    final asked = <String>{};
    m.setMockMessageHandler('flutter/assets', (msg) async {
      final key = Uri.decodeFull(const StringCodec().decodeMessage(msg)!);
      asked.add(key);
      const pre = 'packages/thai_universe/';
      final f = File(key.startsWith(pre) ? key.substring(pre.length) : '없음');
      return f.existsSync() ? ByteData.sublistView(f.readAsBytesSync()) : null;
    });
    final old = HttpOverrides.current;
    HttpOverrides.global = _Stuck();
    addTearDown(() async {
      HttpOverrides.global = old;
      await appDb.close();
      embedded = false;
      dir.deleteSync(recursive: true);
    });

    final w = Stopwatch()..start();
    await embedInit();
    expect(embedded, isTrue);
    expect(w.elapsed, lessThan(const Duration(seconds: 2)), reason: '망을 기다리지 않는다');
    final st = (embedApp() as ThaiUniverseApp).startup!;
    expect(st.value, isNull);

    final done = Completer<void>();
    st.addListener(() => done.complete());
    await done.future.timeout(artWait + const Duration(seconds: 3));
    expect(st.value, isFalse); // 그림 목록을 못 받았으니 내려받기 화면 없이 연다
    expect(asked, contains('packages/thai_universe/assets/data/wordsets/th_top1000.csv'));
    expect(await appDb.select(appDb.words).get(), isNotEmpty);
  });

  test('기다리는 한도', () {
    expect(ScriptSync.startupWait, const Duration(seconds: 3));
    expect(artWait, lessThanOrEqualTo(const Duration(seconds: 5)));
  });
}
