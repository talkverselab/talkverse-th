// 심사 준비 화면 모음(uk 12-08 공지) — 화면마다 'SHOT:<이름>' 을 찍게 한다.
// 실행: python3 tools/pane_shots.py <시뮬레이터 UDID> <출력폴더> integration_test/review_shots_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:thai_universe/core/l10n.dart';
import 'package:thai_universe/data/db/app_database.dart';
import 'package:thai_universe/data/db/seed_loader.dart';
import 'package:thai_universe/embed.dart';
import 'package:thai_universe/screens/account_screen.dart';
import 'package:thai_universe/screens/curriculum_screen.dart';
import 'package:thai_universe/screens/dialogue_screen.dart';
import 'package:thai_universe/screens/grammar_hub_screen.dart';
import 'package:thai_universe/screens/keyboard_practice_screen.dart';
import 'package:thai_universe/screens/l0_course_screen.dart';
import 'package:thai_universe/screens/loanword_screen.dart';
import 'package:thai_universe/screens/login_screen.dart';
import 'package:thai_universe/screens/opi_screen.dart';
import 'package:thai_universe/screens/paywall_screen.dart';
import 'package:thai_universe/screens/sense_course_screen.dart';
import 'package:thai_universe/screens/thai_roots_screen.dart';
import 'package:thai_universe/screens/thai_sound_chart_screen.dart';
import 'package:thai_universe/screens/tone_drill_screen.dart';
import 'package:thai_universe/screens/tones_screen.dart';
import 'package:thai_universe/screens/ui_lang_select_screen.dart';
import 'package:thai_universe/screens/vocab_hub_screen.dart';
import 'package:thai_universe/screens/vocab_screen.dart';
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

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 2500);
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(t, 2500);
  }

  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);

  Future<void> open(WidgetTester t, String name, Widget screen) async {
    nav(t).push(MaterialPageRoute<void>(builder: (_) => screen));
    await shot(t, name);
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
  }

  Future<void> openScrolled(WidgetTester t, String name, Widget screen, double dy) async {
    nav(t).push(MaterialPageRoute<void>(builder: (_) => screen));
    await wait(t, 2500);
    final sc = find.byType(Scrollable);
    if (sc.evaluate().isNotEmpty) await t.drag(sc.last, Offset(0, -dy));
    await shot(t, name);
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
  }

  Future<void> viaButton(WidgetTester t, String name, Widget screen) async {
    nav(t).push(MaterialPageRoute<void>(builder: (_) => screen));
    await wait(t, 2500);
    final b = find.text(tr('이용권 보기'));
    if (b.evaluate().isNotEmpty) {
      await t.tap(b.last);
      await shot(t, name);
    } else {
      // ignore: avoid_print
      print('NOBUTTON:$name');
    }
    nav(t).popUntil((r) => r.isFirst);
    await wait(t, 800);
  }

  Future<void> tab(WidgetTester t, String label, String name) async {
    final f = find.text(tr(label));
    if (f.evaluate().isNotEmpty) await t.tap(f.last);
    await shot(t, name);
  }

  testWidgets('review shots', timeout: const Timeout(Duration(minutes: 25)), (t) async {
    appDb = AppDatabase();
    await SeedLoader(appDb).seedIfNeeded();
    await KoReadingPrefs.load();
    await AppLangPrefs.load();
    await t.pumpWidget(const ThaiUniverseApp());
    await wait(t, 3000);
    if (!UiLang.chosen) {
      await shot(t, '01_first_lang_select_ko');
      // 첫 실행 언어 고르기 — 확인 단추를 눌러 홈으로 간다
      final ok = find.textContaining('OK');
      if (ok.evaluate().isNotEmpty) await t.tap(ok.last);
      await wait(t, 3000);
      if (!UiLang.chosen) await UiLang.set('ko');
    }
    final ds = DialogueService.instance;
    await ds.ensureLoaded();
    final oldEp = ds.byId('r1_culture_a1')!;
    final newEp = ds.byId('r1_friends_n21')!;

    for (final lang in ['ko', 'en']) {
      final en = lang == 'en';
      if (en) {
        await UiLang.set('en');
        await wait(t, 12000); // 영어 뜻풀이 묶음이 내려와 탭 화면이 다시 그려질 때까지
      }
      final p = en ? '5' : '0';
      await tab(t, '홈', '${p}2_home_$lang');
      if (!en) {
        await tab(t, '학습', '03_learn_tab_ko');
        await tab(t, '진행', '04_progress_tab_ko');
        await tab(t, '프로필', '05_profile_tab_ko');
        await tab(t, '홈', '05b_home_again_ko');
        await open(t, '06_l0_sentences_ko', const L0CourseScreen());
      }
      await open(t, '${p}7_dialogue_levels_$lang', const DialogueHomeScreen());
      await open(t, '${p}8_dialogue_list_R1_culture_$lang', const DialogueListScreen(region: 'R1', island: 'culture'));
      await open(t, '${p}9_old_episode_${oldEp.id}_$lang', DialogueScreen(dialogue: oldEp, gated: false));
      if (!en) await open(t, '10_new_episode_${newEp.id}_ko', DialogueScreen(dialogue: newEp, gated: false));
      if (!en) await open(t, '11_vocab_hub_ko', const VocabHubScreen());
      await open(t, '${en ? '6' : '1'}2_vocab_list_$lang', const VocabScreen());
      if (en) {
        await openScrolled(t, '63c_sound_chart_compare_en', const ThaiSoundChartScreen(), 500);
        await open(t, '64_sense_course_en', const SenseCourseScreen());
        await open(t, '65_grammar_en', const GrammarHubScreen());
        await open(t, '68_opi_en', const OpiScreen());
        await open(t, '69_curriculum_en', const CurriculumScreen());
        await open(t, '69b_l0_course_en', const L0CourseScreen());
      }
      if (!en) {
        await open(t, '13_sound_chart_ko', const ThaiSoundChartScreen());
        await open(t, '14_sense_course_ko', const SenseCourseScreen());
        await open(t, '15_grammar_ko', const GrammarHubScreen());
        await open(t, '16_tone_drill_ko', const ToneDrillHubScreen());
        await open(t, '17_tones_ko', const TonesScreen());
        await open(t, '18_opi_ko', const OpiScreen());
        await open(t, '19_keyboard_ko', const KeyboardPracticeScreen());
        await open(t, '20_roots_ko', const ThaiRootsScreen());
        await open(t, '21_loanwords_ko', const LoanwordScreen());
        await open(t, '22_ui_lang_select_ko', const UiLangSelectScreen());
      }
      // 이용권 화면은 아래에서 올라오는 판 — 앱과 같은 방법으로 연다(위·아래 두 컷)
      PaywallScreen.show(nav(t).overlay!.context);
      await shot(t, '${en ? '6' : '2'}3_paywall_$lang');
      final sc = find.descendant(of: find.byType(PaywallScreen), matching: find.byType(Scrollable));
      if (sc.evaluate().isNotEmpty) {
        await t.drag(sc.first, const Offset(0, -900));
        await shot(t, '${en ? '6' : '2'}3b_paywall_bottom_$lang');
      }
      nav(t).popUntil((r) => r.isFirst);
      await wait(t, 800);
      // 이용권 두 길: 잠긴 편의 「이용권 보기」, 계정의 「이용권 보기」를 실제로 눌러 연다
      await viaButton(t, '${en ? '7' : '2'}7_paywall_from_locked_$lang', DialogueScreen(dialogue: newEp));
      await viaButton(t, '${en ? '7' : '2'}8_paywall_from_account_$lang', const AccountScreen());
      if (!en) {
        // 잠긴 편을 열었을 때(이용권 없음)
        await open(t, '24_locked_episode_${newEp.id}_ko', DialogueScreen(dialogue: newEp));
        await open(t, '25_login_ko', const LoginScreen());
        await open(t, '26_account_ko', const AccountScreen());
      }
    }
    await UiLang.set('ko');
  });
}
