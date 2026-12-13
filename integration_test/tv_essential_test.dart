// 토크버스 필수 회화 확인 컷(12-14): 회화 목록 맨 위 줄 「★ 필수」 5편
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:thai_universe/core/l10n.dart';
import 'package:thai_universe/data/db/app_database.dart';
import 'package:thai_universe/data/db/seed_loader.dart';
import 'package:thai_universe/embed.dart';
import 'package:thai_universe/screens/dialogue_screen.dart';
import 'package:thai_universe/services/dialogue_service.dart';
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

  testWidgets('tv essential', timeout: const Timeout(Duration(minutes: 8)), (t) async {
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
    await UiLang.set('ko');
    await wait(t, 3000);
    nav(t).push(MaterialPageRoute<void>(builder: (_) => const DialogueHomeScreen()));
    await wait(t, 6000); // 서버 원고 받기까지
    final n = DialogueService.instance.essentials.values.fold<int>(0, (a, b) => a + b.length);
    // ignore: avoid_print
    print('ESSENTIAL:$n');
    expect(n, greaterThanOrEqualTo(5));
    expect(find.byType(EssentialBadge), findsWidgets);
    await shot(t, '01_essential_list_ko');
    await UiLang.set('en');
    await wait(t, 3000);
    await shot(t, '02_essential_list_en');
  });
}
