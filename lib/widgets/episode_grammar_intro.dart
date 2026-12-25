import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/dialogue_service.dart';
import '../services/ko_reading.dart';
import '../services/script_sync.dart';
import '../services/tts_service.dart';

class GrammarPoint {
  final String form, name, desc;
  final List<String> words; // 대사에서 찾는 꼴
  const GrammarPoint(this.form, this.name, this.desc, this.words);
}

/// 그 편에서 뽑은 문법 사항 하나 + 그 말이 든 대사.
class GrammarHit {
  final GrammarPoint point;
  final DialogueTurn turn;
  final int count;
  const GrammarHit(this.point, this.turn, this.count);
}

/// 회화 앞의 「문법 한 장」 — 이 편 대사에 나오는 문법 사항을 짧게 보여 준다(새 단어 → 문법 한 장 → 회화).
/// 문법 사항 = 문법 코스(`grammar/lessons.json`)의 항목 가운데 표제 꼴이 대사에 그대로 나오는 것. 많이 나오는 것부터 [max]개.
/// 같은 사항이 편마다 되풀이해 나오는 것이 뜻한 바다. 베트남어앱 `episode_grammar_intro.dart` 를 옮김(사용자 2026-12-03).
class EpisodeGrammarIntro extends StatefulWidget {
  final Dialogue? dialogue;
  final List<DialogueTurn>? turns; // 회화가 아닌 곳(L0 문장 묶음)
  final VoidCallback onDone;
  final String nextLabel;
  const EpisodeGrammarIntro({super.key, this.dialogue, this.turns, required this.onDone, this.nextLabel = '회화 보기'});

  static const max = 5;
  static List<GrammarPoint>? _points;
  static int _rev = -1;
  static final _thai = RegExp(r'[฀-๿]+');

  static Future<List<GrammarPoint>> points() async {
    await ScriptSync.instance.init();
    final rev = ScriptSync.instance.shownRev; // 서버 원고가 늦게 와도 다시 읽는다
    if (_points != null && _rev == rev) return _points!;
    _rev = rev;
    const a = 'assets/data/grammar/lessons.json';
    final j = json.decode(await ScriptSync.instance.load(a.replaceFirst('assets/data/', ''))) as Map<String, dynamic>;
    return _points = parse(j);
  }

  @visibleForTesting
  static List<GrammarPoint> parse(Map<String, dynamic> j) {
    final out = <GrammarPoint>[];
    final seen = <String>{};
    for (final ls in (j['lessons'] as List? ?? const []).cast<Map<String, dynamic>>()) {
      for (final it in (ls['items'] as List? ?? const []).cast<Map<String, dynamic>>()) {
        final form = it['form'] as String? ?? '';
        // 「…」로 끊긴 틀·여러 낱말 나열은 그대로 찾을 수 없다 — 「A / B」 꼴의 낱말 하나짜리만 쓴다
        if (form.contains('…') || form.contains('+')) continue;
        final words = [for (final p in form.split('/')) p.trim()].where((w) => _thai.stringMatch(w) == w && w.length >= 2).toList();
        if (words.isEmpty || !seen.add(words.first)) continue;
        out.add(GrammarPoint(form, it['nameKo'] as String? ?? '', it['desc'] as String? ?? '', words));
      }
    }
    return out;
  }

  /// 이 대사들의 문법 사항 — 나온 횟수가 많은 것부터, 같으면 문법 코스 차례대로.
  static List<GrammarHit> hitsOf(List<DialogueTurn> turns, List<GrammarPoint> points) {
    final hits = <GrammarHit>[];
    for (final p in points) {
      DialogueTurn? first;
      var n = 0;
      for (final t in turns) {
        if (p.words.any(t.th.contains)) {
          n++;
          first ??= t;
        }
      }
      if (first != null) hits.add(GrammarHit(p, first, n));
    }
    final order = {for (var i = 0; i < points.length; i++) points[i]: i};
    hits.sort((a, b) => a.count != b.count ? b.count.compareTo(a.count) : order[a.point]!.compareTo(order[b.point]!));
    return hits.take(max).toList();
  }

  @override
  State<EpisodeGrammarIntro> createState() => _EpisodeGrammarIntroState();
}

class _EpisodeGrammarIntroState extends State<EpisodeGrammarIntro> {
  List<GrammarHit>? _hits;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    List<GrammarHit> hits;
    try {
      hits = EpisodeGrammarIntro.hitsOf(widget.turns ?? widget.dialogue!.turns, await EpisodeGrammarIntro.points());
    } catch (_) {
      hits = const [];
    }
    if (!mounted) return;
    if (hits.isEmpty) {
      widget.onDone();
      return;
    }
    setState(() => _hits = hits);
  }

  void _done() {
    TtsService.instance.stop();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final hits = _hits;
    if (hits == null) return const Center(child: CircularProgressIndicator(color: AppColors.kluayMai));
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 10, 0),
        child: Row(children: [
          Text(tr('문법 한 장'), key: const ValueKey('grammar-intro-title'), style: const TextStyle(color: AppColors.khram, fontSize: 14, fontWeight: FontWeight.w800)),
          const Spacer(),
          TextButton(key: const ValueKey('grammar-intro-skip'), onPressed: _done, child: Text(tr('건너뛰기'), style: const TextStyle(color: AppColors.khramLight, fontWeight: FontWeight.w700))),
        ]),
      ),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 4, 18, 12), children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.thong.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
            child: Text(tr('외우지 마세요. 이 편에 이런 말이 나온다는 것만 보고 넘어가면 됩니다. 같은 말이 다른 편에도 계속 나와서 저절로 익습니다.'),
                style: const TextStyle(color: AppColors.khram, fontSize: 12.5, height: 1.5)),
          ),
          for (final h in hits)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.thong), borderRadius: BorderRadius.circular(14)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Flexible(child: Text(h.point.form, style: const TextStyle(color: AppColors.kluayMai, fontSize: 20, fontWeight: FontWeight.w800))),
                  const SizedBox(width: 8),
                  Flexible(child: Text(h.point.name, style: const TextStyle(color: AppColors.khram, fontSize: 13.5, fontWeight: FontWeight.w800))),
                ]),
                const SizedBox(height: 4),
                Text(h.point.desc, style: const TextStyle(color: AppColors.khramLight, fontSize: 12.5, height: 1.45)),
                const Divider(height: 16, color: AppColors.thong),
                InkWell(
                  onTap: () => TtsService.instance.speak(h.turn.th),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Padding(padding: EdgeInsets.only(top: 3, right: 6), child: Icon(Icons.volume_up_rounded, size: 16, color: AppColors.kluayMai)),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(h.turn.th, style: const TextStyle(color: AppColors.khram, fontSize: 16, fontWeight: FontWeight.w700, height: 1.4)),
                        if (h.turn.rd.isNotEmpty) KoReadingText(h.turn.rd, th: h.turn.th, style: const TextStyle(color: AppColors.thongDeep, fontSize: 12)),
                        Text(h.turn.ko, style: const TextStyle(color: AppColors.khramLight, fontSize: 12.5)),
                      ]),
                    ),
                  ]),
                ),
              ]),
            ),
        ]),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(18, 0, 18, 16 + bottomInset(context)),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            key: const ValueKey('grammar-intro-next'),
            onPressed: _done,
            style: FilledButton.styleFrom(backgroundColor: AppColors.khram, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            child: Text(tr(widget.nextLabel), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ),
        ),
      ),
    ]);
  }
}
