import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../core/backend.dart';
import '../data/account.dart';
import '../usage_log.dart';

/// 화면 열람 기록(~/talkverse/_shared/talkverse_usage/USAGE_LOG.md, 2026-11-28) — 학습 화면 한 단위를 열 때 한 줄.
/// 화면 ID 는 `tools/usage_catalog_th.py(라오어는 usage_catalog.py)` 가 내보내는 목록(tool/usage_catalog.json)과 글자까지 같아야 한다 — 여기를 고치면 그 도구도 함께.
///   회화 편 = 편 id(r1_life_a1) · 언어감각 = sense/<회 id> · 문법 = grammar/<과 id>(어조사 과 = grammar/sfp) · 자주 쓰는 문장 = l0/day<일차> · 말하기 시험 = opi/<주제 id>
class Usage {
  Usage._();

  /// 환불 규정의 열람률 기준(%) — 서버가 rule 을 주면 그 값을 쓴다.
  static const refundCutPct = 30;
  static const refundUrl = 'https://talkverse.uk/refund/';

  static bool _on = false;

  /// 앱 시작 때 한 번. 실패해도 앱에는 영향이 없다.
  static Future<void> init() async {
    if (_on) return;
    _on = true;
    int? build;
    try {
      build = int.tryParse((await PackageInfo.fromPlatform()).buildNumber);
    } catch (_) {}
    UsageLog.init(lang: Backend.appLang, token: () async => Account.signedIn ? await Account.accessToken() : null, appBuild: build);
    WidgetsBinding.instance.addObserver(_Flush());
  }

  static void dialogue(String id) => UsageLog.view(id);
  static void sense(String lessonId) => UsageLog.view('sense/$lessonId');
  static void grammar(String lessonId) => UsageLog.view('grammar/$lessonId');

  /// 말하기 시험 실전연습 주제.
  static void opi(String topicId) => UsageLog.view('opi/$topicId');

  /// [day] = 1부터.
  static void l0Day(int day) => UsageLog.view('l0/day$day');

  /// 유료 화면 중 연 수·전체(로그인했고 서버가 답할 때만). 못 받으면 null.
  static Future<({int viewed, int total, int cut})?> summary() async {
    try {
      if (!Account.signedIn) return null;
      final at = await Account.accessToken();
      if (at == null || at.isEmpty) return null;
      await UsageLog.flush();
      final r = await http
          .get(Uri.parse('${Account.base}/v1/usage/summary?lang=${Backend.appLang}'), headers: {'Authorization': 'Bearer $at'})
          .timeout(const Duration(seconds: 8));
      if (r.statusCode != 200) return null;
      final j = json.decode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      var viewed = 0, total = 0;
      for (final t in (j['tiers'] as List? ?? const [])) {
        if (t is! Map || t['tier'] == 'free') continue;
        viewed += (t['viewed'] as num?)?.toInt() ?? 0;
        total += (t['total'] as num?)?.toInt() ?? 0;
      }
      if (total <= 0) return null;
      final rule = j['rule'];
      final cut = rule is Map ? rule['none_from'] : null; // 비율(0~1)
      return (viewed: viewed, total: total, cut: cut is num && cut > 0 && cut <= 1 ? (cut * 100).round() : refundCutPct);
    } catch (_) {
      return null;
    }
  }
}

class UsagePause {
  static void add(void Function() f) => _Flush.onPause.add(f);
}

class _Flush with WidgetsBindingObserver {
  /// 앱이 뒤로 갈 때 부를 멈춤 함수들 — embed.dart 가 소리·녹음 서비스를 넣는다.
  static final List<void Function()> onPause = [];

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      UsageLog.flush();
      // 뒤로 가면 소리·녹음을 멈춘다(외부 리뷰 12-13 — 이용 기록만 보내고 재생은 계속되던 것)
      for (final f in onPause) {
        try {
          f();
        } catch (_) {}
      }
    }
  }
}
