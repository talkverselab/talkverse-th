import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../data/entitlement.dart';
import '../services/ko_reading.dart';
import '../services/learner_prefs.dart';
import '../services/script_sync.dart';
import '../services/tts_service.dart';
import '../services/usage.dart';

/// 말하기 시험(OPI · OPIc) 실전연습(2026-12-03): 기본/업그레이드를 고르고 → 한국어 질문에 답하면 →
/// 그 사람에게 맞는 답안 원고가 만들어지고 → 그 원고를 외운다.
/// 자료 `opi/practice_th.json` = {topics:[{id,group,title,q,slots,basic,upgraded}]} — 서버 갱신(ScriptSync), 검사 tools/check_opi_th.py.
/// 답안 틀은 남자판(ผม·ครับ)으로 쓰고, 여자 학습자에게는 [OpiPractice.voice] 가 ฉัน·ค่ะ 로 바꿔 보인다.
class OpiPractice {
  static Future<List<Map<String, dynamic>>>? _f;
  static Future<List<Map<String, dynamic>>> load() async {
    await ScriptSync.instance.init();
    final rev = ScriptSync.instance.shownRev; // 서버 원고가 늦게 와도 다시 읽는다
    if (_rev != rev) _f = null;
    _rev = rev;
    return _f ??= ScriptSync.instance
        .load('opi/practice_th.json')
        .then((raw) => ((jsonDecode(raw) as Map<String, dynamic>)['topics'] as List).cast<Map<String, dynamic>>());
  }

  static int _rev = -1;
  static void clear() => _f = null;

  static final _ref = RegExp(r'\{(\w+)(?::([^}\]]+))?\}(?:\[([^\]]+)\])?');
  static final _slot = RegExp(r'\{(\w+)\}');

  /// 받침이 있는가 — 한글은 종성으로, 숫자는 읽는 소리로, 그 밖(로마자 이름 등)은 없는 것으로 본다. 반환 = 종성 번호(없으면 0).
  static int batchim(String w) {
    final t = w.replaceAll(RegExp(r'[)\s]+$'), '');
    if (t.isEmpty) return 0;
    final c = t.codeUnitAt(t.length - 1);
    if (c >= 0xAC00 && c <= 0xD7A3) return (c - 0xAC00) % 28;
    return '013678'.contains(t[t.length - 1]) ? 1 : 0;
  }

  /// 태국어(또는 독음) 틀 채우기 — {칸} 에 고른 보기의 [key](`th` · `rd`). 보기가 없는 칸(이름)은 적은 글자 그대로.
  static String fill(String tpl, Map<String, dynamic> slots, Map<String, String> ans, {String key = 'th'}) => tpl.replaceAllMapped(_slot, (m) {
        final o = option(slots[m.group(1)], ans[m.group(1)]);
        return o == null ? (ans[m.group(1)] ?? '') : o[key] as String;
      });

  /// 한국어 틀 채우기 — {칸} = 보기 이름, {칸:꼴} = 그 꼴, 뒤의 [이/가] 는 받침에 맞춰.
  /// 번역 화면에서는 틀의 번역을 먼저 찾아 그 안의 칸을 보기 이름의 번역으로 채운다(꼴·조사는 한국어에만 있다).
  static String fillKo(String tpl, Map<String, dynamic> slots, Map<String, String> ans) {
    if (!UiLang.isKo) {
      final t = UiLang.content(tpl);
      if (t != null) {
        return t.replaceAllMapped(_ref, (m) {
          final o = option(slots[m.group(1)], ans[m.group(1)]);
          if (o == null) return ans[m.group(1)] ?? '';
          // 틀이 꼴을 가리키면(`{칸:을}`) 그 꼴의 번역을 쓴다 — 번역 담당이 꼴마다 문장에 맞춰 옮겼다
          final form = m.group(2) == null ? null : (o['f'] as Map?)?[m.group(2)] as String?;
          final ft = form == null ? null : UiLang.content(form);
          return ft ?? showText(o['ko'] as String);
        });
      }
    }
    return _fillKo(tpl, slots, ans);
  }

  static String _fillKo(String tpl, Map<String, dynamic> slots, Map<String, String> ans) => tpl.replaceAllMapped(_ref, (m) {
        final o = option(slots[m.group(1)], ans[m.group(1)]);
        var w = o == null ? (ans[m.group(1)] ?? '') : ((m.group(2) == null ? null : (o['f'] as Map?)?[m.group(2)] as String?) ?? o['ko'] as String);
        final josa = m.group(3);
        if (josa != null) {
          final p = josa.split('/'), b = batchim(w);
          w += (b == 0 || (josa == '으로/로' && b == 8)) ? p[1] : p[0];
        }
        return w;
      });

  static Map<String, dynamic>? option(dynamic slot, String? key) {
    final opts = ((slot as Map?)?['options'] as List?)?.cast<Map<String, dynamic>>();
    if (opts == null || key == null) return null;
    return opts.where((o) => o['ko'] == key).firstOrNull;
  }

  /// 여자 화자판 — 1인칭 ผม → ฉัน, 어미 ครับ → ค่ะ(นะ 뒤는 คะ). 남자면 그대로.
  static String voice(String th, bool female) =>
      female ? th.replaceAll('นะครับ', 'นะคะ').replaceAll('ครับ', 'ค่ะ').replaceAll('ผม', 'ฉัน') : th;

  /// 여자 화자판 독음 — 폼 → 찬, 크랍 → 카(낱말 단위).
  static String voiceRd(String rd, bool female) =>
      female ? rd.split(' ').map((w) => w == '폼' ? '찬' : (w == '크랍' ? '카' : w)).join(' ') : rd;

  /// 이 단계 원고에 쓰이는 칸만 묻는다(기본은 질문이 더 적다).
  static List<Map<String, dynamic>> asked(Map<String, dynamic> topic, String level) {
    final used = <String>{};
    for (final l in (topic[level] as List)) {
      for (final m in RegExp(r'\{(\w+)').allMatches('${l['th']} ${l['ko']}')) {
        used.add(m.group(1)!);
      }
    }
    return [for (final s in (topic['slots'] as List).cast<Map<String, dynamic>>()) if (used.contains(s['id'])) s];
  }

  /// 답안 원고 — (태국어, 독음, 한국어) 줄.
  static List<({String th, String rd, String ko})> script(Map<String, dynamic> topic, String level, Map<String, String> ans, {bool female = false}) {
    final slots = {for (final s in (topic['slots'] as List).cast<Map<String, dynamic>>()) s['id'] as String: s};
    return [
      for (final l in (topic[level] as List).cast<Map<String, dynamic>>())
        (
          th: voice(fill(l['th'] as String, slots, ans), female),
          rd: voiceRd(fill(l['rd'] as String, slots, ans, key: 'rd'), female),
          ko: fillKo(l['ko'] as String, slots, ans),
        ),
    ];
  }
}

/// OPI · OPIc 메뉴 — 실전연습 주제 목록. 첫 주제만 맛보기, 나머지는 시험 권한([Entitlement.exam]).
class OpiScreen extends StatefulWidget {
  const OpiScreen({super.key});
  @override
  State<OpiScreen> createState() => _OpiScreenState();
}

class _OpiScreenState extends State<OpiScreen> {
  List<Map<String, dynamic>>? _topics;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    OpiPractice.load().then((t) {
      if (mounted) setState(() => _topics = t);
    }).catchError((_) {
      OpiPractice.clear();
      if (mounted) setState(() => _failed = true);
    });
  }

  Future<void> _open(int i) async {
    final t = _topics![i];
    if (!Entitlement.opiOpen(i)) {
      await Entitlement.showPaywall(context);
      if (!mounted) return;
      setState(() {});
      if (!Entitlement.opiOpen(i)) return;
    }
    await openPane(context, (_) => OpiPracticeScreen(topic: t));
  }

  @override
  Widget build(BuildContext context) {
    final topics = _topics;
    final rows = <Widget>[];
    if (topics != null) {
      rows.add(Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.kluayMaiLight, borderRadius: BorderRadius.circular(14)),
        child: Text(
          tr('주제를 고르면 한국어 질문 몇 개로 내 답안을 만들어 드려요. 만든 답안을 소리 내어 외우세요. 첫 주제는 맛보기로 열려 있습니다.'),
          style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.khram),
        ),
      ));
      String? group;
      for (var i = 0; i < topics.length; i++) {
        final t = topics[i];
        if (t['group'] != group) {
          group = t['group'] as String?;
          rows.add(Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
            child: Text(group ?? '', style: const TextStyle(color: AppColors.thongDeep, fontSize: 12.5, fontWeight: FontWeight.w800)),
          ));
        }
        final locked = !Entitlement.opiOpen(i);
        rows.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: AppColors.thong)),
            child: ListTile(
              key: ValueKey('opi-topic-${t['id']}'),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              title: Text(_cap(showText(t['title'] as String)), style: const TextStyle(color: AppColors.khram, fontSize: 14.5, fontWeight: FontWeight.w800)),
              subtitle: Text((t['q'] as Map)['ko'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.thongDeep, fontSize: 12.5)),
              trailing: locked ? const LockBadge(size: 18) : const Icon(Icons.chevron_right, color: AppColors.thongDeep),
              onTap: () => _open(i),
            ),
          ),
        ));
      }
    }
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('OPI · OPIc')),
      body: topics == null
          ? Center(child: _failed ? Text(tr('자료를 읽지 못했어요. 잠시 뒤 다시 열어 주세요.'), style: const TextStyle(color: AppColors.khramLight)) : const CircularProgressIndicator(color: AppColors.kluayMai))
          : ListView(padding: EdgeInsets.fromLTRB(16, 10, 16, 24 + bottomInset(context)), children: rows),
    );
  }
}

class OpiPracticeScreen extends StatefulWidget {
  final Map<String, dynamic> topic;
  const OpiPracticeScreen({super.key, required this.topic});
  @override
  State<OpiPracticeScreen> createState() => _OpiPracticeScreenState();
}

class _OpiPracticeScreenState extends State<OpiPracticeScreen> {
  String? _level; // basic | upgraded
  int _step = 0; // 몇 번째 질문
  final Map<String, String> _ans = {};
  final _text = TextEditingController();
  bool _loaded = false;
  bool _memo = false; // 외우기 — 한국어만 보이고 누르면 태국어
  final Set<int> _shown = {};

  String get _key => 'opi_practice_${widget.topic['id']}';
  List<Map<String, dynamic>> get _asked => OpiPractice.asked(widget.topic, _level!);
  String get _gender => LearnerPrefs.isFemale ? 'female' : 'male';

  @override
  void initState() {
    super.initState();
    Usage.opi(widget.topic['id'] as String);
    Prefs.getInstance().then((p) {
      final raw = p.getString(_key);
      if (raw != null) {
        try {
          final j = jsonDecode(raw) as Map<String, dynamic>;
          _level = j['level'] as String?;
          _ans.addAll((j['ans'] as Map).cast<String, String>());
          if (_level != null) _step = _asked.length; // 저장된 원고가 있으면 바로 원고로
        } catch (_) {
          _level = null;
          _ans.clear();
        }
      }
      if (mounted) setState(() => _loaded = true);
    });
  }

  @override
  void dispose() {
    _text.dispose();
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _save() async => (await Prefs.getInstance()).setString(_key, jsonEncode({'level': _level, 'ans': _ans}));

  void _answer(String id, String v) {
    setState(() {
      _ans[id] = v;
      _step++;
      _text.clear();
    });
    _save();
  }

  void _restart() => setState(() {
        _level = null;
        _step = 0;
        _ans.clear();
        _memo = false;
        _shown.clear();
      });

  @override
  Widget build(BuildContext context) {
    final t = widget.topic;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: Text('${tr('실전연습')} · ${_cap(showText(t['title'] as String))}')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator(color: AppColors.kluayMai))
          : ListView(padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset(context)), children: [
              _question(t),
              const SizedBox(height: 14),
              if (_level == null) ..._pickLevel() else if (_step < _asked.length) ..._ask(_asked[_step]) else ..._result(),
            ]),
    );
  }

  Widget _question(Map<String, dynamic> t) {
    final q = t['q'] as Map;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.thong)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('시험관의 질문'), style: const TextStyle(color: AppColors.thongDeep, fontSize: 12, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(q['th'] as String, style: const TextStyle(color: AppColors.khram, fontSize: 18, fontWeight: FontWeight.w800, height: 1.5))),
          IconButton(
            key: const ValueKey('opi-q-speak'),
            visualDensity: VisualDensity.compact,
            tooltip: tr('듣기'),
            icon: const Icon(Icons.volume_up, color: AppColors.kluayMaiDeep),
            onPressed: () => TtsService.instance.speak(q['th'] as String),
          ),
        ]),
        KoReadingText(q['rd'] as String, th: q['th'] as String, style: const TextStyle(color: AppColors.kluayMaiDeep, fontSize: 13, height: 1.4)),
        const SizedBox(height: 2),
        Text(q['ko'] as String, style: const TextStyle(color: AppColors.khramLight, fontSize: 13.5, height: 1.4)),
      ]),
    );
  }

  List<Widget> _pickLevel() => [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
          child: Text(tr('어떤 답안으로 연습할까요?'), style: const TextStyle(color: AppColors.khram, fontSize: 15, fontWeight: FontWeight.w800)),
        ),
        _choice('opi-level-basic', tr('기본 문장'), tr('짧고 쉬운 문장으로 빠짐없이 답하기'), null, () => setState(() => _level = 'basic')),
        _choice('opi-level-upgraded', tr('업그레이드 문장'), tr('이유와 연결하는 말을 넣어 길게 답하기'), null, () => setState(() => _level = 'upgraded')),
      ];

  List<Widget> _ask(Map<String, dynamic> s) {
    final opts = (s['options'] as List?)?.cast<Map<String, dynamic>>();
    final female = LearnerPrefs.isFemale;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
        child: Text(trf('질문 {0}/{1}', [_step + 1, _asked.length]), style: const TextStyle(color: AppColors.thongDeep, fontSize: 12, fontWeight: FontWeight.w700)),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
        child: Text(s['ask'] as String, style: const TextStyle(color: AppColors.khram, fontSize: 16, fontWeight: FontWeight.w800)),
      ),
      if (opts != null)
        for (final o in opts)
          _choice('opi-opt-${s['id']}-${o['ko']}', o['ko'] as String, OpiPractice.voice(o['th'] as String, female), OpiPractice.voiceRd(o['rd'] as String, female),
              () => _answer(s['id'] as String, o['ko'] as String))
      else ...[
        TextField(
          key: const ValueKey('opi-text'),
          controller: _text,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (v) => v.trim().isEmpty ? null : _answer(s['id'] as String, v.trim()),
          decoration: InputDecoration(
            hintText: tr('예: Minsu'),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.thong)),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 48,
          child: FilledButton(
            key: const ValueKey('opi-text-ok'),
            onPressed: () => _text.text.trim().isEmpty ? null : _answer(s['id'] as String, _text.text.trim()),
            child: Text(tr('다음')),
          ),
        ),
      ],
      if (_step > 0) TextButton(onPressed: () => setState(() => _step--), child: Text(tr('앞 질문으로'))),
    ];
  }

  List<Widget> _result() {
    final lines = OpiPractice.script(widget.topic, _level!, _ans, female: LearnerPrefs.isFemale);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
        child: Text(
          _memo ? tr('외우기 — 한국어를 보고 태국어로 말한 뒤 눌러서 확인') : '${tr('내 답안')} · ${_level == 'basic' ? tr('기본 문장') : tr('업그레이드 문장')}',
          style: const TextStyle(color: AppColors.khram, fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
      for (var i = 0; i < lines.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.thong)),
            child: InkWell(
              key: ValueKey('opi-line-$i'),
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                if (_memo && !_shown.contains(i)) setState(() => _shown.add(i));
                TtsService.instance.speakAs(lines[i].th, gender: _gender);
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (!_memo || _shown.contains(i)) ...[
                        Text(lines[i].th, style: const TextStyle(color: AppColors.khram, fontSize: 17, fontWeight: FontWeight.w800, height: 1.5)),
                        KoReadingText(lines[i].rd, th: lines[i].th, style: const TextStyle(color: AppColors.kluayMaiDeep, fontSize: 12.5, height: 1.4)),
                        const SizedBox(height: 3),
                      ],
                      Text(lines[i].ko, style: const TextStyle(color: AppColors.khramLight, fontSize: 13.5, height: 1.45)),
                    ]),
                  ),
                  const Padding(padding: EdgeInsets.only(left: 6, top: 2), child: Icon(Icons.volume_up, size: 18, color: AppColors.thongDeep)),
                ]),
              ),
            ),
          ),
        ),
      const SizedBox(height: 6),
      SizedBox(
        height: 50,
        child: FilledButton.icon(
          key: const ValueKey('opi-memorize'),
          icon: Icon(_memo ? Icons.visibility : Icons.style, size: 18),
          label: Text(_memo ? tr('답안 전부 보기') : trf('이 답안 외우기 · {0}문장', [lines.length])),
          onPressed: () => setState(() {
            _memo = !_memo;
            _shown.clear();
          }),
        ),
      ),
      const SizedBox(height: 8),
      OutlinedButton(key: const ValueKey('opi-restart'), onPressed: _restart, child: Text(tr('처음부터 다시 만들기'))),
    ];
  }

  Widget _choice(String key, String title, String sub, String? rd, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: AppColors.thong)),
          child: ListTile(
            key: ValueKey(key),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            title: Text(title, style: const TextStyle(color: AppColors.khram, fontSize: 15, fontWeight: FontWeight.w800)),
            subtitle: rd == null
                ? Text(sub, style: const TextStyle(color: AppColors.thongDeep, fontSize: 12.5))
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(sub, style: const TextStyle(color: AppColors.khramLight, fontSize: 14, height: 1.4)),
                    KoReadingText(rd, th: sub, style: const TextStyle(color: AppColors.thongDeep, fontSize: 12)),
                  ]),
            trailing: const Icon(Icons.chevron_right, color: AppColors.thongDeep),
            onTap: onTap,
          ),
        ),
      );
}

/// 주제 제목 첫 글자를 대문자로 — 번역 사전이 같은 낱말(「가족」→ family)을 소문자 뜻풀이로 갖고 있어서(2026-12-10 uk 3차 검토)
String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
