import 'speaking_practice_screen.dart';
import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/embed_env.dart';
import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/achievements.dart';
import '../services/art_service.dart';
import '../services/dialogue_audio.dart';
import '../services/dialogue_service.dart';
import '../services/ko_reading.dart';
import '../services/learner_prefs.dart';
import '../services/script_sync.dart';
import '../services/tts_service.dart';
import '../services/usage.dart';
import '../widgets/episode_grammar_intro.dart';
import '../widgets/episode_word_intro.dart';
import '../widgets/l0_map.dart';

/// L0 자주 쓰는 문장 — 태국 사람이 정말 많이 쓰는 문장을 하루 12개씩(사용자 지시 2026-12-02, 12문장 묶음은 12-03, 모든 언어앱 공통).
/// 2일차부터는 앞 날 문장을 먼저 복습해야 그날 문장이 열린다. 점수는 없고 달성률(아는 문장 / 전체)과 칭찬만 보인다.
/// 자료 = assets/data/sentences/th_l0_sentences.json(`tools/build_l0_th.py`). 음성 = 회화 음성과 같은 자리(편 'l0', 턴 = 문장 번호), 없으면 기기 TTS.
class L0Item {
  final String id, th, rd, ko;
  final int n;
  const L0Item(this.id, this.n, this.th, this.rd, this.ko);
}

class L0Data {
  static List<List<L0Item>>? _days;
  static List<List<IntroWord>> _words = const [];

  /// [day](0부터) 묶음에서 처음 나오는 낱말(`tools/l0_words.py`). 자료에 없으면 빈 목록.
  static List<IntroWord> wordsOf(int day) => day < _words.length ? _words[day] : const [];
  /// 묶음마다의 장소(map_places.json id)·상황 이름 — L0 상황 지도(12-13).
  static List<String> places = const [], titles = const [];

  static List<List<IntroWord>> parseWords(Map<String, dynamic> j) => [
        for (final st in (j['sets'] as List).cast<Map<String, dynamic>>())
          [for (final w in (st['words'] as List? ?? const []).cast<Map<String, dynamic>>()) IntroWord(w['th'] as String, w['rd'] as String? ?? '', w['ko'] as String? ?? '', null)],
      ];

  /// 하루치 묶음 목록. 말끝·1인칭은 학습자 성별 판(여자판이 따로 있는 문장만 바뀐다).
  static Future<List<List<L0Item>>> load() async {
    await ScriptSync.instance.init();
    final rev = ScriptSync.instance.shownRev; // 서버 원고가 늦게 와도 다시 읽는다
    if (_days != null && _female == LearnerPrefs.isFemale && _rev == rev) return _days!;
    _rev = rev;
    _female = LearnerPrefs.isFemale;
    // 서버 원고가 있으면 그것(심사·새 빌드 없이 문장을 고침), 없으면 앱 안 것.
    const a = 'assets/data/sentences/th_l0_sentences.json';
    final j = json.decode(await ScriptSync.instance.loadOr(a, () => tvBundle.loadString(a))) as Map<String, dynamic>;
    _words = parseWords(j);
    final sets = (j['sets'] as List).cast<Map<String, dynamic>>();
    places = [for (final st in sets) st['place'] as String? ?? ''];
    titles = [for (final st in sets) st['title'] as String? ?? ''];
    return _days = parse(j, female: _female);
  }

  static bool _female = false;
  static int _rev = -1;

  static List<List<L0Item>> parse(Map<String, dynamic> j, {required bool female}) => [
        for (final st in (j['sets'] as List).cast<Map<String, dynamic>>())
          [
            for (final s in (st['sentences'] as List).cast<Map<String, dynamic>>())
              L0Item(s['id'] as String, s['n'] as int, (female ? s['thF'] : null) as String? ?? s['th'] as String,
                  (female ? s['rdF'] : null) as String? ?? s['rd'] as String, s['ko'] as String),
          ],
      ];
}

/// 진도: 아는 문장(id) · 끝낸 날 · 복습을 마친 날.
class L0Progress {
  static const _kKnown = 'l0_known_v1', _kDays = 'l0_days_v2', _kReviewed = 'l0_reviewed_v2'; // v2 = 12문장 묶음(2026-12-03, 그 전 20문장 묶음 기록은 버림 — 아는 문장은 그대로)
  final Set<String> known;
  final Set<int> days, reviewed;
  L0Progress(this.known, this.days, this.reviewed);

  static Future<L0Progress> load() async {
    final p = await Prefs.getInstance();
    Set<int> ints(String k) => (p.getStringList(k) ?? const []).map(int.parse).toSet();
    return L0Progress((p.getStringList(_kKnown) ?? const []).toSet(), ints(_kDays), ints(_kReviewed));
  }

  Future<void> save() async {
    final p = await Prefs.getInstance();
    await p.setStringList(_kKnown, known.toList());
    await p.setStringList(_kDays, [for (final d in days) '$d']);
    await p.setStringList(_kReviewed, [for (final d in reviewed) '$d']);
  }

  /// [day](0부터)를 열 수 있는가 — 첫날은 언제나, 그 뒤는 앞 날을 끝냈을 때.
  bool open(int day) => day == 0 || days.contains(day - 1);

  /// [day] 문장을 보기 전에 누적 복습이 필요한가(2일차부터).
  bool needsReview(int day) => day > 0 && !reviewed.contains(day);

  static int pct(int known, int total) => total == 0 ? 0 : (known * 100 / total).round();

  /// 달성률에 맞춘 칭찬 한 줄(점수·등수 없음).
  static String cheer(int pct) => pct >= 100
      ? '전부 익혔어요. 대단해요!'
      : pct >= 70
          ? '거의 다 왔어요. 조금만 더!'
          : pct >= 40
              ? '절반 가까이 왔어요. 잘하고 있어요.'
              : pct >= 10
                  ? '좋은 출발이에요. 계속 가요.'
                  : '하루 12문장, 오늘부터 시작해요.';
}

Future<void> l0Speak(L0Item s) async {
  if (await DialogueAudio.instance.play('l0', s.n, scripts: [s.th])) return;
  await TtsService.instance.speakAs(s.th, gender: LearnerPrefs.gender.value);
}

class L0CourseScreen extends StatefulWidget {
  const L0CourseScreen({super.key});

  @override
  State<L0CourseScreen> createState() => _L0CourseScreenState();
}

class _L0CourseScreenState extends State<L0CourseScreen> {
  List<List<L0Item>>? _days;
  L0Progress? _p;
  List<L0Place> _places = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await L0Data.load();
    final p = await L0Progress.load();
    final pl = await L0Place.load();
    if (!mounted) return;
    setState(() {
      _places = pl;
      _days = d;
      _p = p;
    });
  }

  Future<void> _openDay(int day) async {
    final days = _days!, p = _p!;
    if (!p.open(day)) return;
    if (p.needsReview(day)) {
      final ok = await openFull<bool>(context, (_) => L0ReviewScreen(items: [for (final d in days.take(day)) ...d], progress: p, day: day));
      if (ok != true || !mounted) return _load();
    }
    if (!mounted) return;
    await openFull(context, (_) => L0DayScreen(day: day, items: days[day], progress: p));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final days = _days, p = _p;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: Text(tr('L0 자주 쓰는 문장'))),
      body: days == null || p == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 24 + bottomInset(context)),
              children: [
                _meter(days, p),
                const SizedBox(height: 14),
                if (_places.isNotEmpty) ...[_map(days, p), const SizedBox(height: 14)],
                for (var i = 0; i < days.length; i++) _dayTile(i, days[i], p),
              ],
            ),
    );
  }

  Widget _meter(List<List<L0Item>> days, L0Progress p) {
    final total = days.fold<int>(0, (a, d) => a + d.length);
    final pct = L0Progress.pct(p.known.length, total);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.thong)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('태국 사람이 정말 많이 쓰는 문장을 하루 12개씩 익혀요. 새 단어 → 문법 한 장 → 문장 → 플래시카드 차례예요. 2일차부터는 앞 날 문장을 먼저 복습해요.'),
            style: const TextStyle(fontSize: 13, color: AppColors.khramLight, height: 1.5)),
        const SizedBox(height: 12),
        Row(children: [
          Text(trf('달성률 {0}%', [pct]), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.khram)),
          const SizedBox(width: 8),
          Text(trf('아는 문장 {0}/{1}', [p.known.length, total]), style: const TextStyle(fontSize: 12, color: AppColors.khramLight)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: pct / 100, minHeight: 8, backgroundColor: AppColors.cream, color: AppColors.thongDeep),
        ),
        const SizedBox(height: 8),
        Text(tr(L0Progress.cheer(pct)), style: const TextStyle(fontSize: 13, color: AppColors.thongDeep, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  /// 동네 지도 — 장소 핀을 누르면 그 장소의 묶음 목록(uk 12-13 L0 상황 지도).
  Widget _map(List<List<L0Item>> days, L0Progress p) {
    final done = <String, int>{}, total = <String, int>{};
    for (var i = 0; i < days.length && i < L0Data.places.length; i++) {
      final pl = L0Data.places[i];
      if (pl.isEmpty) continue;
      total[pl] = (total[pl] ?? 0) + 1;
      if (p.days.contains(i)) done[pl] = (done[pl] ?? 0) + 1;
    }
    return L0PlaceMap(
      places: _places,
      done: done,
      total: total,
      onTap: (place) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        backgroundColor: AppColors.cream,
        builder: (c) => SafeArea(
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
            Text('${place.emoji} ${tr(place.name)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.khram)),
            const SizedBox(height: 10),
            for (var i = 0; i < days.length && i < L0Data.places.length; i++)
              if (L0Data.places[i] == place.id)
                _dayTile(i, days[i], p, before: () => Navigator.pop(c)),
          ]),
        ),
      ),
    );
  }

  Widget _dayTile(int i, List<L0Item> items, L0Progress p, {VoidCallback? before}) {
    final open = p.open(i), done = p.days.contains(i);
    final known = items.where((s) => p.known.contains(s.id)).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          key: ValueKey('l0-day-$i'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          enabled: open,
          onTap: open
              ? () {
                  before?.call();
                  _openDay(i);
                }
              : null,
          leading: Icon(done ? Icons.check_circle : (open ? Icons.play_circle_outline : Icons.lock_outline),
              color: done ? AppColors.morakot : (open ? AppColors.khram : AppColors.khramLight)),
          title: Text(i < L0Data.titles.length && L0Data.titles[i].isNotEmpty ? '${trf('{0}일차', [i + 1])} · ${tr(L0Data.titles[i])}' : trf('{0}일차', [i + 1]),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(
              open ? '${trf('문장 {0}개', [items.length])} · ${trf('아는 문장 {0}', [known])}${p.needsReview(i) ? ' · ${tr('복습 먼저')}' : ''}' : tr('앞 날을 끝내면 열려요'),
              style: const TextStyle(fontSize: 12)),
          trailing: Text(items.first.th, style: const TextStyle(fontSize: 13, color: AppColors.khramLight), overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}

/// 문장 카드 — 누르면 소리, 오른쪽 체크 = 아는 문장.
class L0Card extends StatelessWidget {
  final L0Item item;
  final bool known;
  final VoidCallback onToggle;
  const L0Card({super.key, required this.item, required this.known, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => l0Speak(item),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.th, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.khram, height: 1.4)),
                const SizedBox(height: 2),
                KoReadingText(item.rd, th: item.th, style: const TextStyle(fontSize: 13, color: AppColors.khramLight)),
                const SizedBox(height: 4),
                Text(item.ko, style: const TextStyle(fontSize: 14, color: AppColors.khram)),
              ]),
            ),
            IconButton(
              tooltip: tr('아는 문장'),
              onPressed: onToggle,
              icon: Icon(known ? Icons.check_circle : Icons.radio_button_unchecked, color: known ? AppColors.morakot : AppColors.khramLight),
            ),
          ]),
        ),
      ),
    );
  }
}

class L0DayScreen extends StatefulWidget {
  final int day;
  final List<L0Item> items;
  final L0Progress progress;
  const L0DayScreen({super.key, required this.day, required this.items, required this.progress});

  @override
  State<L0DayScreen> createState() => _L0DayScreenState();
}

class _L0DayScreenState extends State<L0DayScreen> {
  int _step = 0; // 0 새 단어 → 1 문법 한 장 → 2 문장(회화와 같은 차례, 2026-12-03)

  @override
  void initState() {
    super.initState();
    Usage.l0Day(widget.day + 1);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.progress;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: Text(trf('{0}일차', [widget.day + 1])), actions: const [KoReadingToggleAction()]),
      body: _step == 0
          ? EpisodeWordIntro(
              onDone: () => setState(() => _step = 1),
              words: () async => [
                for (final w in L0Data.wordsOf(widget.day)) IntroWord(w.th, w.reading, w.ko, await ArtService.instance.urlFor(w.th)),
              ])
          : _step == 1
              ? EpisodeGrammarIntro(
                  turns: [for (final s in widget.items) DialogueTurn.fromJson({'num': s.n, 'th': s.th, 'rd': s.rd, 'ko': s.ko})],
                  nextLabel: '문장 보기',
                  onDone: () => setState(() => _step = 2))
              : ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        itemCount: widget.items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, i) {
          final s = widget.items[i];
          return L0Card(
            key: ValueKey('l0-${s.id}'),
            item: s,
            known: p.known.contains(s.id),
            onToggle: () {
              setState(() => p.known.contains(s.id) ? p.known.remove(s.id) : p.known.add(s.id));
              p.save();
            },
          );
        },
      ),
      bottomNavigationBar: _step < 2 ? null : Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + bottomInset(context)),
        child: FilledButton(
          key: const ValueKey('l0-day-done'),
          onPressed: () async {
            // 문장 다음은 플래시카드 — 뜻을 보고 떠올려 본 뒤 끝낸다(중간에 나오면 끝낸 것으로 치지 않는다)
            final ok = await openFull<bool>(context, (_) => L0ReviewScreen(items: widget.items, progress: p, day: widget.day, daily: true));
            if (ok != true) return;
            p.days.add(widget.day);
            await p.save();
            Achieve.touch();
            // 마지막 차례 = 문장 말하기(한국어 보고 태국어로). 건너뛰거나 중간에 나와도 그날은 끝낸 것으로 친다.
            if (context.mounted) {
              await openL0Speaking(context, title: trf('{0}일차', [widget.day + 1]), items: [for (final s in widget.items) (s.n, s.th, s.ko)]);
            }
            if (context.mounted) Navigator.of(context).pop();
          },
          child: Text(tr('플래시카드로')),
        ),
      ),
    );
  }
}

/// 누적 복습 — 뜻을 보고 떠올린 뒤 넘겨 본다. 「알아요」만 아는 문장으로 센다. 끝나면 달성률과 칭찬.
class L0ReviewScreen extends StatefulWidget {
  final List<L0Item> items;
  final L0Progress progress;
  final int day;
  /// 그날 문장의 플래시카드로 쓸 때(누적 복습이 아님) — 제목·끝 버튼이 다르고 복습 기록을 남기지 않는다.
  final bool daily;
  const L0ReviewScreen({super.key, required this.items, required this.progress, required this.day, this.daily = false});

  @override
  State<L0ReviewScreen> createState() => _L0ReviewScreenState();
}

class _L0ReviewScreenState extends State<L0ReviewScreen> {
  int _i = 0;
  bool _shown = false;

  void _answer(bool know) {
    final p = widget.progress, s = widget.items[_i];
    know ? p.known.add(s.id) : p.known.remove(s.id);
    setState(() {
      _i++;
      _shown = false;
    });
    if (_i >= widget.items.length && !widget.daily) p.reviewed.add(widget.day);
    p.save();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.items.length, end = _i >= n;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: Text(end ? tr(widget.daily ? '플래시카드 끝' : '복습 끝') : '${tr(widget.daily ? '플래시카드' : '복습')} ${_i + 1}/$n'), actions: const [KoReadingToggleAction()]),
      body: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset(context)),
        child: end ? _result() : _card(widget.items[_i]),
      ),
    );
  }

  Widget _result() {
    final known = widget.items.where((s) => widget.progress.known.contains(s.id)).length;
    final pct = L0Progress.pct(known, widget.items.length);
    return Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(trf('달성률 {0}%', [pct]), textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.khram)),
      const SizedBox(height: 6),
      Text(trf('아는 문장 {0}/{1}', [known, widget.items.length]), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.khramLight)),
      const SizedBox(height: 14),
      Text(tr(L0Progress.cheer(pct)), textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: AppColors.thongDeep, fontWeight: FontWeight.w600)),
      const SizedBox(height: 28),
      FilledButton(key: const ValueKey('l0-review-next'), onPressed: () => Navigator.of(context).pop(true), child: Text(tr(widget.daily ? '오늘 문장 끝' : '오늘 문장 보기'))),
    ]);
  }

  Widget _card(L0Item s) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            key: const ValueKey('l0-review-card'),
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              setState(() => _shown = true);
              l0Speak(s);
            },
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(s.ko, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, color: AppColors.khram, fontWeight: FontWeight.w600)),
                const SizedBox(height: 22),
                if (_shown) ...[
                  Text(s.th, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: AppColors.khram, height: 1.4)),
                  const SizedBox(height: 6),
                  KoReadingText(s.rd, th: s.th, style: const TextStyle(fontSize: 15, color: AppColors.khramLight)),
                ] else
                  Text(tr('태국어로 떠올린 뒤 눌러 보세요'), style: const TextStyle(fontSize: 13, color: AppColors.khramLight)),
              ]),
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: OutlinedButton(key: const ValueKey('l0-review-no'), onPressed: () => _answer(false), child: Text(tr('아직')))),
        const SizedBox(width: 12),
        Expanded(child: FilledButton(key: const ValueKey('l0-review-yes'), onPressed: () => _answer(true), child: Text(tr('알아요')))),
      ]),
    ]);
  }
}
