// 외부 리뷰 수정 확인 컷(12-13): L0 상황 지도 · 결제창 닫기 단추 — 영어 화면
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:thai_universe/core/l10n.dart';
import 'package:thai_universe/data/db/app_database.dart';
import 'package:thai_universe/data/db/seed_loader.dart';
import 'package:thai_universe/embed.dart';
import 'package:thai_universe/screens/l0_course_screen.dart';
import 'package:thai_universe/screens/paywall_screen.dart';
import 'package:thai_universe/services/ko_reading.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String n) async {
    await wait(t, 2500);
    // ignore: avoid_print
    print('SHOT:$n');
    await wait(t, 2500);
  }

  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);

  testWidgets('l0 map', timeout: const Timeout(Duration(minutes: 8)), (t) async {
    appDb = AppDatabase();
    await SeedLoader(appDb).seedIfNeeded();
    await KoReadingPrefs.load();
    await AppLangPrefs.load();
    await t.pumpWidget(const ThaiUniverseApp());
    await wait(t, 3000);
    if (!UiLang.chosen) {
      final ok = find.textContaining('OK');
      if (ok.evaluate().isNotEmpty) await t.tap(ok.last);
      await wait(t, 2000);
    }
    await UiLang.set('en');
    await wait(t, 4000);
    nav(t).push(MaterialPageRoute<void>(builder: (_) => const L0CourseScreen()));
    await shot(t, '01_l0_map_en');
    final pin = find.byKey(const ValueKey('l0-pin-office'));
    if (pin.evaluate().isNotEmpty) {
      await t.tap(pin);
      await shot(t, '02_l0_pin_sheet_en');
    }
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
    PaywallScreen.show(nav(t).overlay!.context);
    await shot(t, '03_paywall_en');
  });
}
