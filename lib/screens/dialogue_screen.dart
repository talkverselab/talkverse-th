import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../data/entitlement.dart';
import '../services/dialogue_audio.dart';
import '../services/ko_reading.dart';
import '../widgets/episode_grammar_intro.dart';
import '../widgets/episode_word_intro.dart';
import '../widgets/lemma_text.dart';
import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/thai_font.dart';
import '../core/theme.dart';
import '../services/dialogue_service.dart';
import '../services/learner_prefs.dart';
import '../widgets/episode_play_pane.dart';
import '../widgets/thai_font_action.dart';
import 'dialogue_card_screen.dart';
import '../services/usage.dart';

/// 새 회화(R0~R4) 주제 목록 → 편 목록 → 편 화면 — Grok UXUI 시안 02 「만화책 읽기형」(일본어앱 이식 2026-11-03).
/// 아이패드: 편 화면 = 왼쪽 대화 스크립트 + 오른쪽 큰 장면 컷(말풍선) + 하단 재생 컨트롤.
/// 폰: 각 단계가 push, 재생은 전체 화면(컷 위·스크립트 아래).
class DialogueHomeScreen extends StatefulWidget {
  const DialogueHomeScreen({super.key});
  @override
  State<DialogueHomeScreen> createState() => _DialogueHomeScreenState();
}

class _DialogueHomeScreenState extends State<DialogueHomeScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    DialogueService.instance.ensureLoaded().then((_) {
      if (mounted) setState(() => _loading = false);
    });
    DialogueService.instance.revision.addListener(_onRevision); // 서버 원고가 바뀌면(필수 태그 포함) 목록을 다시 그린다
  }

  void _onRevision() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    DialogueService.instance.revision.removeListener(_onRevision);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final svc = DialogueService.instance;
    final level = svc.level;
    final hasR0 = svc.count('R0') > 0;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.khram,
        elevation: 0,
        title: Text(tr('회화'), style: const TextStyle(color: AppColors.khram, fontWeight: FontWeight.w800, fontSize: 16)),
        actions: [
          if (hasR0)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(visualDensity: VisualDensity.compact, textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                segments: [
                  ButtonSegment(value: 'R0', label: Text(tr('쉬운 초보'))),
                  ButtonSegment(value: 'R1', label: Text(tr('초보'))),
                ],
                selected: {level == 'R0' ? 'R0' : 'R1'},
                onSelectionChanged: (s) async {
                  await svc.setLevel(s.first);
                  if (mounted) setState(() {});
                },
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.kluayMai))
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset(context)),
              children: [
                // 맨 위 줄: 서버 원고에 묶음 태그(series)가 달린 편 — 「★ 필수」(편 id 는 코드에 없다, 2026-12-14)
                for (final e in svc.essentials.entries) ...[
                  _EssentialHeader(series: e.key, count: e.value.length),
                  for (final d in e.value) _EssentialTile(dialogue: d),
                  const SizedBox(height: 10),
                ],
                TodayCut(level: level),
                const SizedBox(height: 10),
                for (final lv in DialogueService.levels)
                  if (svc.count(lv) > 0 && (!hasR0 || (lv != 'R0' && lv != 'R1') || lv == level)) ...[
                    _LevelHeader(lv: lv, count: svc.count(lv)),
                    for (final isl in svc.islandsOf(lv))
                      _IslandRow(
                        island: isl,
                        count: svc.list(region: lv, island: isl).length,
                        onTap: () => openPane(context, (_) => DialogueListScreen(region: lv, island: isl)),
                      ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
    );
  }
}

/// 「오늘의 컷」 — 마지막으로 열었던 편(없으면 현재 레벨 첫 편)의 장면 컷 + 읽기 시작.
class TodayCut extends StatelessWidget {
  final String level;
  const TodayCut({super.key, required this.level});

  /// 이어서 읽을 편 — 이용권이 끝나 잠긴 편이면 없음.
  static Dialogue? lastOpen(DialogueService svc) {
    final d = svc.lastOpenedId == null ? null : svc.byId(svc.lastOpenedId!);
    return d != null && Entitlement.dialogueOpen(d) ? d : null;
  }

  /// 여기에 보일 편 — 첫 대사가 그대로 보이므로 열린 편만 고른다(2026-12-29).
  static Dialogue? pick(DialogueService svc, String level) =>
      lastOpen(svc) ?? svc.list(region: level).where(Entitlement.dialogueOpen).firstOrNull ?? svc.all.where(Entitlement.dialogueOpen).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final svc = DialogueService.instance;
    final last = lastOpen(svc);
    final d = pick(svc, level);
    if (d == null) return const SizedBox.shrink();
    final wide = isWide(context);
    final t = d.turns.first;
    final info = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(tr(last == null ? '오늘의 컷' : '이어서 읽기'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.kluayMai, letterSpacing: 1)),
      const SizedBox(height: 4),
      Text('${d.emoji} ${showText(d.title)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.khram)),
      const SizedBox(height: 2),
      Text('${DialogueService.levelLabel(d.region)} · ${tr(DialogueService.islandKo[d.island] ?? d.island)} · ${trf('{0}턴', [d.turns.length])}', style: const TextStyle(fontSize: 11, color: AppColors.thongDeep)),
      const SizedBox(height: 6),
      Text(d.sceneShown, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.khramLight, height: 1.4)),
      const SizedBox(height: 10),
      FilledButton.icon(
        onPressed: () async {
          // 회화 2단계(R2~) 편은 이용권(PAYWALL_SPEC)
          if (await Entitlement.gate(context, Entitlement.dialogueFree(d)) && context.mounted) openPane(context, (_) => DialogueScreen(dialogue: d));
        },
        style: FilledButton.styleFrom(backgroundColor: AppColors.kluayMai, foregroundColor: Colors.white, shape: const StadiumBorder(), visualDensity: VisualDensity.compact),
        icon: const Icon(Icons.menu_book_rounded, size: 18),
        label: Text(tr('읽기 시작'), style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
    ]);
    final cut = SizedBox(height: wide ? 230 : 196, child: SceneCut(dialogue: d, turn: t, bubble: true)); // 그림 + 아래 대사 띠(2026-11-04)
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.cream, border: Border.all(color: AppColors.thong), borderRadius: BorderRadius.circular(16), boxShadow: kCutShadow),
      child: wide
          ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [Expanded(flex: 5, child: cut), const SizedBox(width: 14), Expanded(flex: 6, child: info)])
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [cut, const SizedBox(height: 10), info]),
    );
  }
}

/// 「★ 필수」 뱃지.
class EssentialBadge extends StatelessWidget {
  const EssentialBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(color: AppColors.kluayMai, borderRadius: BorderRadius.circular(999)),
        child: Text('★ ${tr('필수')}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white)),
      );
}

class _EssentialHeader extends StatelessWidget {
  final String series;
  final int count;
  const _EssentialHeader({required this.series, required this.count});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
        child: Row(children: [
          Flexible(child: Text('★ ${tr(series)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.kluayMaiDeep))),
          const SizedBox(width: 8),
          Text(trf('{0}편', [count]), style: const TextStyle(fontSize: 11, color: AppColors.thongDeep)),
        ]),
      );
}

class _EssentialTile extends StatelessWidget {
  final Dialogue dialogue;
  const _EssentialTile({required this.dialogue});
  @override
  Widget build(BuildContext context) {
    final d = dialogue;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: AppColors.cream, border: Border.all(color: AppColors.kluayMai, width: 1.4), borderRadius: BorderRadius.circular(14), boxShadow: kCutShadow),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          onTap: () async {
            if (await Entitlement.gate(context, Entitlement.dialogueFree(d)) && context.mounted) openPane(context, (_) => DialogueScreen(dialogue: d));
          },
          leading: Text(d.emoji, style: const TextStyle(fontSize: 24)),
          title: Row(children: [
            const EssentialBadge(),
            const SizedBox(width: 6),
            Expanded(child: Text('${showText(d.title)}${DialogueService.instance.isDone(d.id) ? ' ✓' : ''}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.khram))),
          ]),
          subtitle: Text('${d.isChat ? '💬 ' : ''}${d.sceneShown}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppColors.thongDeep, height: 1.3)),
          trailing: !Entitlement.dialogueOpen(d) ? const LockBadge() : Text(trf('{0}턴', [d.turns.length]), style: const TextStyle(fontSize: 11, color: AppColors.thongDeep)),
        ),
      ),
    );
  }
}

class _LevelHeader extends StatelessWidget {
  final String lv;
  final int count;
  const _LevelHeader({required this.lv, required this.count});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
        child: Row(children: [
          Text(DialogueService.levelLabel(lv), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.kluayMaiDeep)),
          const SizedBox(width: 8),
          Text(tr(DialogueService.levelKo[lv] ?? lv), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.khram)),
          const SizedBox(width: 8),
          Text(trf('{0}편', [count]), style: const TextStyle(fontSize: 11, color: AppColors.thongDeep)),
        ]),
      );
}

class _IslandRow extends StatelessWidget {
  final String island;
  final int count;
  final VoidCallback onTap;
  const _IslandRow({required this.island, required this.count, required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(color: AppColors.cream, border: Border.all(color: AppColors.thong), borderRadius: BorderRadius.circular(14), boxShadow: kCutShadow),
        child: Material(
          color: Colors.transparent,
          child: ListTile(
            onTap: onTap,
            leading: Text(DialogueService.islandEmoji[island] ?? '💬', style: const TextStyle(fontSize: 26)),
            title: Text(tr(DialogueService.islandKo[island] ?? island), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.khram)),
            subtitle: Text(trf('{0}편', [count]), style: const TextStyle(fontSize: 11, color: AppColors.thongDeep)),
            trailing: const Icon(Icons.chevron_right, color: AppColors.thongDeep),
          ),
        ),
      );
}

/// 주제의 편 목록.
class DialogueListScreen extends StatelessWidget {
  final String region;
  final String island;
  const DialogueListScreen({super.key, required this.region, required this.island});

  /// 서버 원고가 늦게 와도 열려 있는 목록이 새것으로 바뀐다(2026-12-25).
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(valueListenable: DialogueService.instance.revision, builder: (context, _, _) => _page(context));

  Widget _page(BuildContext context) {
    final svc = DialogueService.instance;
    final list = svc.list(region: region, island: island);
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.khram,
        elevation: 0,
        title: Text('${DialogueService.islandEmoji[island] ?? ''} ${tr(DialogueService.islandKo[island] ?? island)} · ${DialogueService.levelLabel(region)}',
            style: const TextStyle(color: AppColors.khram, fontWeight: FontWeight.w800, fontSize: 15)),
      ),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset(context)),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final d = list[i];
          return Container(
            decoration: BoxDecoration(color: AppColors.cream, border: Border.all(color: AppColors.thong), borderRadius: BorderRadius.circular(14), boxShadow: kCutShadow),
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                onTap: () async {
                  if (await Entitlement.gate(context, Entitlement.dialogueFree(d)) && context.mounted) openPane(context, (_) => DialogueScreen(dialogue: d));
                },
                leading: Text(d.emoji, style: const TextStyle(fontSize: 24)),
                title: Text('${showText(d.title)}${svc.isDone(d.id) ? ' ✓' : ''}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.khram)),
                subtitle: Text('${d.isChat ? '💬 ' : ''}${d.sceneShown}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppColors.thongDeep, height: 1.3)),
                trailing: !Entitlement.dialogueOpen(d)
                    ? const LockBadge()
                    : Text(trf('{0}턴', [d.turns.length]), style: const TextStyle(fontSize: 11, color: AppColors.thongDeep)),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 편 화면 — 아이패드: 왼쪽 대화 스크립트 + 오른쪽 큰 장면 컷(▶ 로 순차 재생).
/// 폰: 버블 목록 + 맨 위 「▶ 모든 문장 듣기」(전체 화면 재생).
class DialogueScreen extends StatefulWidget {
  final Dialogue dialogue;
  /// 이용권 잠금을 보는가 — 「내 코스」로 만든 편은 따로 세므로 끈다.
  final bool gated;
  const DialogueScreen({super.key, required this.dialogue, this.gated = true});
  @override
  State<DialogueScreen> createState() => _DialogueScreenState();
}

class _DialogueScreenState extends State<DialogueScreen> {
  Dialogue get d => widget.dialogue;
  bool get _locked => widget.gated && !Entitlement.dialogueOpen(d);
  int _step = 0; // 0 새 단어 → 1 문법 한 장 → 2 회화(사용자 2026-12-03, 베트남어앱과 같게)

  @override
  void initState() {
    super.initState();
    if (_locked) return; // 잠긴 편은 이어 읽기·열람 기록에 남기지 않는다
    DialogueService.instance.setLastOpened(d.id);
    Usage.dialogue(d.id);
  }

  @override
  void dispose() {
    DialogueAudio.instance.stop();
    super.dispose();
  }

  void _openPlay({int at = 0}) => openFull(context, (_) => _PlayFull(dialogue: d, at: at));

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.khram,
        elevation: 0,
        title: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${d.emoji} ${showText(d.title)}', style: const TextStyle(color: AppColors.khram, fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 2),
          Text('${DialogueService.levelLabel(d.region)} · ${tr(DialogueService.islandKo[d.island] ?? d.island)} · ${trf('{0}턴', [d.turns.length])}',
              style: const TextStyle(color: AppColors.thongDeep, fontSize: 10, letterSpacing: 1)),
        ]),
        actions: [
          const ThaiFontAction(),
          if (!_locked) IconButton(
            tooltip: tr('그림 카드(글자 없이)'),
            icon: const Icon(Icons.style_outlined, color: AppColors.kluayMai),
            onPressed: () => openFull(context, (_) => DialogueCardScreen(dialogue: d)),
          ),
        ],
      ),
      body: ValueListenableBuilder<String>(
        valueListenable: ThaiFontPrefs.id,
        builder: (context, _, _) => _locked
            ? _LockedEpisode(onBought: () => setState(() {}))
            : _step == 0
            ? EpisodeWordIntro(key: ValueKey('w${d.id}'), dialogue: d, onDone: () => setState(() => _step = 1))
            : _step == 1
                ? EpisodeGrammarIntro(key: ValueKey('g${d.id}'), dialogue: d, onDone: () => setState(() => _step = 2))
                : wide
            ? EpisodePlayPane(key: ValueKey(d.id), dialogue: d, autoPlay: false)
            : Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openPlay(),
                      style: FilledButton.styleFrom(backgroundColor: AppColors.kluayMai, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12), shape: const StadiumBorder()),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(tr('모든 문장 듣기'), style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  child: Text(d.sceneShown, style: const TextStyle(fontSize: 12, color: AppColors.khramLight, height: 1.4)),
                ),
                const Divider(height: 2, color: AppColors.thong),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset(context)),
                    itemCount: d.turns.length,
                    itemBuilder: (context, i) => _Bubble(d: d, t: d.view(d.turns[i]), onPlayFrom: () => _openPlay(at: i)),
                  ),
                ),
              ]),
      ),
    );
  }
}

/// 잠긴 편 — 본문 대신 자물쇠 안내와 「이용권 보기」. 어느 길로 들어와도 여기서 막힌다(12-03).
class _LockedEpisode extends StatelessWidget {
  final VoidCallback onBought;
  const _LockedEpisode({required this.onBought});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const LockBadge(size: 44),
            const SizedBox(height: 14),
            Text(tr('이용권이 있으면 열리는 회화예요'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.khram)),
            const SizedBox(height: 16),
            FilledButton(
              key: const ValueKey('locked-paywall'),
              onPressed: () async {
                await Entitlement.showPaywall(context);
                onBought();
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.kluayMai, foregroundColor: Colors.white, shape: const StadiumBorder()),
              child: Text(tr('이용권 보기'), style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ]),
        ),
      );
}

class _PlayFull extends StatelessWidget {
  final Dialogue dialogue;
  final int at;
  const _PlayFull({required this.dialogue, required this.at});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.cream,
        appBar: AppBar(
          backgroundColor: AppColors.cream,
          foregroundColor: AppColors.khram,
          elevation: 0,
          title: Text('${dialogue.emoji} ${showText(dialogue.title)}', style: const TextStyle(color: AppColors.khram, fontWeight: FontWeight.w800, fontSize: 15)),
          actions: const [KoReadingToggleAction(), ThaiFontAction()],
        ),
        body: ValueListenableBuilder<String>(
          valueListenable: ThaiFontPrefs.id,
          builder: (context, _, _) => EpisodePlayPane(dialogue: dialogue, initialIndex: at),
        ),
      );
}

class _Bubble extends StatelessWidget {
  final Dialogue d;
  final DialogueTurn t;
  final VoidCallback onPlayFrom;
  const _Bubble({required this.d, required this.t, required this.onPlayFrom});

  @override
  Widget build(BuildContext context) {
    final me = t.speaker == 'A';
    final name = d.speakerName(t.speaker);
    final silent = t.th.replaceAll('…', '').trim().isEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: me ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!me) _avatar(name),
          Flexible(
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              decoration: BoxDecoration(
                color: me ? AppColors.bubbleA : AppColors.bubbleB,
                border: Border.all(color: AppColors.thong),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(me ? 16 : 4),
                  bottomRight: Radius.circular(me ? 4 : 16),
                ),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('$name${t.at != null ? ' · ${t.at}' : ''}', style: TextStyle(fontSize: 10, color: AppColors.thongDeep, fontFamily: ThaiFontPrefs.family, fontFamilyFallback: AppTheme.fontFallback)),
                  if (!silent) ...[
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => speakTurn(d, t),
                      child: const Icon(Icons.volume_up, size: 16, color: AppColors.kluayMai),
                    ),
                  ],
                  const SizedBox(width: 4),
                  InkWell(onTap: onPlayFrom, child: const Icon(Icons.play_circle_outline, size: 16, color: AppColors.sunset)),
                ]),
                const SizedBox(height: 4),
                LemmaText(turn: t, text: LearnerPrefs.fill(t.th), style: thStyle(fontSize: 18, color: me ? AppColors.bubbleAText : AppColors.bubbleBText, height: 1.4)),
                if (t.rd.isNotEmpty && !silent) KoReadingText(LearnerPrefs.fill(t.rd, ko: true), th: t.th, style: const TextStyle(fontSize: 12, color: AppColors.thongDeep)),
                const SizedBox(height: 3),
                Text(LearnerPrefs.fill(showText(t.ko), ko: true), style: const TextStyle(fontSize: 13, color: AppColors.khramLight, height: 1.35)),
                if (t.note.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('💡 ${showNote(t.note)}', style: const TextStyle(fontSize: 11, color: AppColors.kluayMaiDeep, height: 1.35)),
                ],
                if (t.stamp != null) Text(t.stamp!, style: const TextStyle(fontSize: 28)),
              ]),
            ),
          ),
          if (me) _avatar(name),
        ],
      ),
    );
  }

  Widget _avatar(String name) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: CircleAvatar(
          radius: 14,
          backgroundColor: AppColors.creamDeep,
          child: Text(name.isEmpty ? '?' : name.characters.first, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.khram, fontFamily: ThaiFontPrefs.family, fontFamilyFallback: AppTheme.fontFallback)),
        ),
      );
}
