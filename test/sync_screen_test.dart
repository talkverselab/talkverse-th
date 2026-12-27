import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thai_universe/core/ui_lang.dart';
import 'package:thai_universe/screens/sync_screen.dart';
import 'package:thai_universe/services/content_sync.dart';

/// 작은 서버 — 목록 셋과 그림 20장. [slow] 면 그림마다 조금 늦게 준다.
class _Server {
  late HttpServer s;
  final files = <String>[];
  Duration slow = Duration.zero;
  int ver = 1;
  Future<void> start() async {
    s = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    s.listen((r) async {
      final p = r.uri.path;
      if (p.endsWith('/scene/manifest')) {
        r.response.write(json.encode({'items': []}));
      } else if (p.endsWith('/audio/manifest')) {
        r.response.write(json.encode({
          'items': [
            if (ver > 1)
              for (final v in ['m', 'f']) {'episode': 'x', 'turn': 1, 'voice': v, 'key': 'audio/th/x/1_$v.mp4?v=1'},
          ],
        }));
      } else if (p.endsWith('/manifest')) {
        r.response.write(json.encode({
          'items': [
            for (var i = 0; i < 20; i++) {'key_512': 'th/512/$i.webp?v=$ver'},
          ],
        }));
      } else {
        files.add(p);
        await Future<void>.delayed(slow);
        r.response.add([1, 2, 3]);
      }
      await r.response.close();
    });
  }
}

/// auth.talkverse.uk 로 가는 요청을 시험 서버로 돌린다.
class _Route extends HttpOverrides {
  _Route(this.port);
  final int port;
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final c = super.createHttpClient(context);
    c.connectionFactory = (uri, _, _) => Socket.startConnect(InternetAddress.loopbackIPv4, port);
    return c;
  }
}

void main() {
  test('묻기 전에는 받지 않고, 멈추면 정말 멈추고, 다시 부르면 이어 받는다', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final dir = Directory.systemTemp.createTempSync('th_sync');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    final srv = _Server()..slow = const Duration(milliseconds: 60);
    await srv.start();
    final old = HttpOverrides.current;
    HttpOverrides.global = _Route(srv.s.port);
    addTearDown(() async {
      HttpOverrides.global = old;
      await srv.s.close(force: true);
      dir.deleteSync(recursive: true);
    });
    final c = ContentSync.instance;
    expect(await c.init(), isTrue);
    expect(c.missing, 20);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(srv.files, isEmpty, reason: '목록만 받고 그림은 받지 않는다');

    final run = c.download();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    c.cancel();
    final again = c.download(); // 멈추는 중에 다시 눌러도 이어 받는다
    await run;
    final atStop = srv.files.length;
    expect(atStop, lessThan(20));
    await again;
    expect(c.missing, 0);
    // 멈출 때 받던 것(한 번에 여섯까지)은 바로 끊고 다시 받는다 — 그 밖에는 두 번 받지 않는다
    expect(srv.files.toSet().length, 20);
    expect(srv.files.length, lessThanOrEqualTo(26), reason: '이미 받은 것은 다시 받지 않는다');
  });

  test('받기·멈춤을 빨리 번갈아 눌러도 마지막이 멈춤이면 더 받지 않는다. 「나중에」 뒤에는 성별을 바꿔도 다시 묻지 않는다', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final dir = Directory.systemTemp.createTempSync('th_sync2');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    final srv = _Server()
      ..ver = 2
      ..slow = const Duration(milliseconds: 60);
    await srv.start();
    final old = HttpOverrides.current;
    HttpOverrides.global = _Route(srv.s.port);
    addTearDown(() async {
      HttpOverrides.global = old;
      await srv.s.close(force: true);
      dir.deleteSync(recursive: true);
    });
    final c = ContentSync.instance;
    expect(await c.init(), isTrue);
    final runs = [c.download()];
    await Future<void>.delayed(const Duration(milliseconds: 20));
    c.cancel();
    runs.add(c.download());
    expect(c.active, isFalse);
    await c.later();
    await Future.wait(runs);
    final n = srv.files.length;
    expect(n, lessThan(20));
    await Future<void>.delayed(const Duration(milliseconds: 250));
    expect(srv.files.length, n, reason: '멈춘 뒤에는 받지 않는다');
    expect(c.active, isFalse);

    expect(await c.init(), isFalse, reason: '「나중에」를 고른 그림은 켤 때 다시 묻지 않는다');
    expect(await c.init(female: true), isFalse, reason: '성별을 바꿔도 묻지 않는다');
    expect(c.missing, greaterThan(0)); // 설정에서 이어 받을 것은 남아 있다
    srv.ver = 3;
    expect(await c.init(), isTrue, reason: '그림이 새로 나오면 한 번 묻는다');
  });

  testWidgets('첫 화면은 묻는다 — 「나중에」를 누르면 받지 않고 앱을 연다', (t) async {
    UiLang.code = 'ko';
    SyncScreen.passed = false;
    await t.pumpWidget(const MaterialApp(home: SyncScreen(next: Scaffold(body: Text('홈')))));
    expect(find.text('지금 받기'), findsOneWidget);
    expect(find.text('와이파이에서 받기를 권해요. 「나중에」를 고르면 받지 않고 앱을 엽니다.'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await t.tap(find.text('나중에'));
    await t.pumpAndSettle();
    expect(find.text('홈'), findsOneWidget);
    expect(SyncScreen.passed, isTrue);
    expect(ContentSync.instance.progress.value.running, isFalse);
  });
}
