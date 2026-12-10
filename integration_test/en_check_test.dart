// 영어 화면 네 곳 확인(uk 12-10 EN_SCREEN_CHECK) — 컷마다 화면에 남은 한글을 `HANGUL:<컷>:<글>` 로 찍는다.
// 실행: python3 tools/pane_shots.py <아이폰 UDID> <출력폴더> integration_test/en_check_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:thai_universe/core/l10n.dart';
import 'package:thai_universe/data/db/app_database.dart';
import 'package:thai_universe/data/db/seed_loader.dart';
import 'package:thai_universe/embed.dart';
import 'package:thai_universe/screens/curriculum_screen.dart';
import 'package:thai_universe/screens/sense_course_screen.dart';
import 'package:thai_universe/screens/thai_roots_screen.dart';
import 'package:thai_universe/screens/thai_sound_chart_screen.dart';
import 'package:thai_universe/screens/paywall_screen.dart';
import 'package:thai_universe/services/ko_reading.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  final hangul = RegExp(r'[가-힣]');

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  void scan(String name) {
    final seen = <String>{};
    for (final e in find.byType(RichText).evaluate()) {
      final s = (e.widget as RichText).text.toPlainText();
      if (hangul.hasMatch(s) && seen.add(s)) {
        // ignore: avoid_print
        print('HANGUL:$name:${s.replaceAll('\n', ' ')}');
      }
    }
  }

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 2000);
    scan(name);
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(t, 2500);
  }

  Future<void> step(String name, Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      // ignore: avoid_print
      print('SKIP:$name $e');
    }
  }

  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);
  Future<void> back(WidgetTester t) async {
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
  }

  Future<void> push(WidgetTester t, Widget w, {int ms = 3500}) async {
    nav(t).push(MaterialPageRoute<void>(builder: (_) => w));
    await wait(t, ms);
  }

  Future<void> down(WidgetTester t, double dy) async {
    final sc = find.byType(Scrollable);
    if (sc.evaluate().isNotEmpty) await t.drag(sc.last, Offset(0, -dy));
    await wait(t, 800);
  }

  testWidgets('en check', timeout: const Timeout(Duration(minutes: 20)), (t) async {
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
    // 0) 한국어로 켠 뒤 앱을 끄지 않고 영어로 — 홈 메뉴가 한국어로 남는지(NOTICES 12-10 16:40)
    await UiLang.set('ko');
    await wait(t, 3000);
    await UiLang.set('en');
    await wait(t, 12000); // 서버 뜻풀이 묶음 받기
    await shot(t, '00_home_after_switch_en');

    // 1) 언어감각: 목록 + 회차 본문(위·아래)
    await step('sense', () async {
      await push(t, const SenseCourseScreen());
      await shot(t, '01_sense_list_en');
      await back(t);
      await push(t, const SenseLessonScreen(index: 0), ms: 5000);
      await shot(t, '02_sense_lesson_en');
      await down(t, 700);
      await shot(t, '03_sense_lesson_lower_en');
      await down(t, 900);
      await shot(t, '03b_sense_lesson_bottom_en');
      await back(t);
    });
    // 2) 어근: 목록 + 묶음 하나
    await step('roots', () async {
      await push(t, const ThaiRootsScreen());
      await shot(t, '04_roots_list_en');
      await t.tap(find.byWidgetPredicate((w) => w.runtimeType.toString() == '_RootCard').first);
      await wait(t, 2500);
      await shot(t, '05_roots_family_en');
      await back(t);
    });
    // 3) 커리큘럼
    await step('curriculum', () async {
      await push(t, const CurriculumScreen());
      await shot(t, '06_curriculum_en');
      await back(t);
    });
    // 4) 글자·소리: 표 + 자음 한 장 + 성조 한 장
    await step('sound', () async {
      await push(t, const ThaiSoundChartScreen());
      await shot(t, '07_sound_chart_en');
      await t.tap(find.text('ก').first);
      await wait(t, 2500);
      await shot(t, '08_sound_sheet_en');
      await down(t, 600);
      await shot(t, '08b_sound_sheet_lower_en');
      await back(t);
    });
    await step('tones', () async {
      await push(t, const ThaiSoundChartScreen());
      await t.tap(find.text(tr('성조')).first);
      await wait(t, 2000);
      await shot(t, '09_tone_tab_en');
      await back(t);
    });
    // 5) 이용권 갱신 문구(「every 1 month」)
    await step('paywall', () async {
      PaywallScreen.show(nav(t).overlay!.context);
      await wait(t, 3000);
      await down(t, 500);
      await shot(t, '10_paywall_en');
      await back(t);
    });
  });
}
