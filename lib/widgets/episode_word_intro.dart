import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/art_service.dart';
import '../services/cliff_service.dart';
import '../services/dialogue_service.dart';
import '../services/ko_reading.dart';
import '../services/tts_service.dart';
import '../services/vocab_service.dart';

/// 새 단어 한 칸.
class IntroWord {
  final String th, reading, ko;
  final String? url;
  const IntroWord(this.th, this.reading, this.ko, this.url);
}

/// 회화 앞의 「새 단어」 — 이 편에 나오는 새 낱말을 한 칸씩 보여 주고 소리를 자동으로 들려준다(끄기·건너뛰기).
/// 새 낱말 = 편의 내용어 가운데 L0(자주 쓰는 문장으로 이미 배우는 구간)가 아니고 단어장에 뜻이 있는 것.
/// 베트남어앱 `episode_word_intro.dart` 를 옮김(사용자 2026-12-03).
class EpisodeWordIntro extends StatefulWidget {
  final Dialogue? dialogue;
  final VoidCallback onDone;
  /// 회화가 아닌 곳(L0 문장 묶음)은 낱말을 직접 넘긴다.
  final Future<List<IntroWord>> Function()? words;
  final String doneLabel;
  const EpisodeWordIntro({super.key, this.dialogue, required this.onDone, this.words, this.doneLabel = '다음'});

  static const _soundKey = 'word_intro_sound';

  /// L0 = 내부 구간 R1·R2(화면 이름 L0).
  static bool isL0(int? rank) => rank != null && CliffService.regionOfRank(rank) == 'R1';

  /// 이 편의 새 낱말(나오는 차례, 겹침 없이). [cumulative] 면 L0 낱말도 넣는다.
  static Future<List<IntroWord>> wordsOf(Dialogue d, {bool cumulative = false}) async {
    await VocabService.instance.ensureLoaded();
    await CliffService.instance.ensureLoaded();
    final seen = <String>{};
    final out = <IntroWord>[];
    for (final t in d.turns) {
      for (final l in t.lemmas) {
        final base = l.base.trim();
        if (base.isEmpty || !seen.add(base)) continue;
        final rank = CliffService.instance.rankOf(base);
        if (!cumulative && isL0(rank)) continue;
        final e = VocabService.instance.byLemma(base);
        if (e == null || e.ko.isEmpty) continue;
        out.add(IntroWord(base, e.reading.isNotEmpty ? e.reading : l.reading, l.ko.isNotEmpty ? l.ko : e.ko, await ArtService.instance.urlFor(base)));
      }
    }
    return out;
  }

  @override
  State<EpisodeWordIntro> createState() => _EpisodeWordIntroState();
}

class _EpisodeWordIntroState extends State<EpisodeWordIntro> {
  List<IntroWord>? _words;
  final _page = PageController();
  int _i = 0;
  bool _sound = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await Prefs.getInstance();
    List<IntroWord> words;
    try {
      words = widget.words != null ? await widget.words!() : await EpisodeWordIntro.wordsOf(widget.dialogue!);
    } catch (_) {
      words = const [];
    }
    if (!mounted) return;
    if (words.isEmpty) {
      widget.onDone();
      return;
    }
    setState(() {
      _sound = p.getBool(EpisodeWordIntro._soundKey) ?? true;
      _words = words;
    });
    _say(0);
  }

  void _say(int i) {
    final w = _words;
    if (_sound && w != null && i < w.length) TtsService.instance.speak(w[i].th);
  }

  Future<void> _toggleSound() async {
    setState(() => _sound = !_sound);
    (await Prefs.getInstance()).setBool(EpisodeWordIntro._soundKey, _sound);
    if (_sound) {
      _say(_i);
    } else {
      TtsService.instance.stop();
    }
  }

  void _next() {
    if (_i >= _words!.length - 1) {
      _finish();
    } else {
      _page.nextPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    }
  }

  void _finish() {
    TtsService.instance.stop();
    widget.onDone();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = _words;
    if (words == null) return const Center(child: CircularProgressIndicator(color: AppColors.kluayMai));
    final last = _i >= words.length - 1;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 10, 0),
        child: Row(children: [
          Text(trf('새 단어 {0} / {1}', [_i + 1, words.length]),
              key: const ValueKey('word-intro-count'), style: const TextStyle(color: AppColors.khram, fontSize: 14, fontWeight: FontWeight.w800)),
          const Spacer(),
          IconButton(
            key: const ValueKey('word-intro-sound'),
            tooltip: _sound ? tr('소리 끄기') : tr('소리 켜기'),
            onPressed: _toggleSound,
            icon: Icon(_sound ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: _sound ? AppColors.kluayMai : AppColors.khramLight),
          ),
          TextButton(
            key: const ValueKey('word-intro-skip'),
            onPressed: _finish,
            child: Text(tr('건너뛰기'), style: const TextStyle(color: AppColors.khramLight, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 2, 18, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(value: (_i + 1) / words.length, minHeight: 5, backgroundColor: AppColors.thong.withValues(alpha: 0.35), color: AppColors.kluayMai),
        ),
      ),
      Expanded(
        child: PageView.builder(
          controller: _page,
          itemCount: words.length,
          onPageChanged: (i) {
            setState(() => _i = i);
            _say(i);
          },
          itemBuilder: (context, i) => _WordCard(words[i], onTap: () => TtsService.instance.speak(words[i].th)),
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(18, 0, 18, 16 + bottomInset(context)),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            key: const ValueKey('word-intro-next'),
            onPressed: _next,
            style: FilledButton.styleFrom(backgroundColor: AppColors.khram, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            child: Text(tr(last ? widget.doneLabel : '다음'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ),
        ),
      ),
    ]);
  }
}

class _WordCard extends StatelessWidget {
  final IntroWord w;
  final VoidCallback onTap;
  const _WordCard(this.w, {required this.onTap});

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.thong), borderRadius: BorderRadius.circular(18)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (w.url != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(w.url!, height: 190, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox.shrink()),
                  ),
                if (w.url != null) const SizedBox(height: 16),
                Text(w.th, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.khram, fontSize: 34, fontWeight: FontWeight.w800, height: 1.3)),
                if (w.reading.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  KoReadingText(w.reading, th: w.th, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.kluayMai, fontSize: 16, fontWeight: FontWeight.w700)),
                ],
                const SizedBox(height: 12),
                Text(w.ko, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.khramLight, fontSize: 18, fontWeight: FontWeight.w700, height: 1.35)),
                const SizedBox(height: 14),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.touch_app_rounded, size: 14, color: AppColors.thongDeep),
                  const SizedBox(width: 4),
                  Text(tr('누르면 다시 들려줘요'), style: const TextStyle(color: AppColors.thongDeep, fontSize: 11.5)),
                ]),
              ]),
            ),
          ),
        ),
      );
}
