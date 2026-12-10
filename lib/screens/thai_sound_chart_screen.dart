import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../services/thai_phonetics.dart';
import '../widgets/thai_sound_sheet.dart';
import '../core/embed_env.dart';

/// 문자와 발음 — 일본어앱 「50음도와 발음」 기준(사용자 지시 2026-11-08, 모든 언어앱). 배우기 「기초」 첫 줄.
/// 자음 44(묶음: 전체·중·고·저 / 소리별) · 모음 25(단·장·복합) · 성조 5 격자 + 로마자 토글. 글자 탭 = 발음 시트(1초 뒤 자동 재생).
class ThaiSoundChartScreen extends StatefulWidget {
  const ThaiSoundChartScreen({super.key});

  @override
  State<ThaiSoundChartScreen> createState() => _ThaiSoundChartScreenState();
}

class _Cons {
  final String char, name, ko, cls;
  const _Cons(this.char, this.name, this.ko, this.cls);
}

class _Vow {
  final String form, ko, length;
  const _Vow(this.form, this.ko, this.length);
}

class _ThaiSoundChartScreenState extends State<ThaiSoundChartScreen> {
  List<_Cons> _cons = [];
  List<_Vow> _vows = [];
  bool _loading = true;
  bool _roman = false;
  String _part = 'cons'; // cons | vow | tone
  String _group = 'all';
  int _sel = 0; // 글자 띠에서 고른 칸
  bool _touched = false; // 처음 열 때는 소리를 내지 않는다

  static const _clsColor = {'mid': AppColors.classMid, 'high': AppColors.classHigh, 'low': AppColors.classLow};
  static const _toneColor = {'mid': AppColors.toneMid, 'low': AppColors.toneLow, 'falling': AppColors.toneFalling, 'high': AppColors.toneHigh, 'rising': AppColors.toneRising};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await ThaiPhonetics.instance.ensureLoaded();
    final j = json.decode(await tvBundle.loadString('assets/data/alphabet/th_alphabet.json')) as Map<String, dynamic>;
    final cons = [
      for (final c in (j['consonants'] as List).cast<Map<String, dynamic>>())
        _Cons(c['char'] as String, c['acrophonic'] as String, c['ko'] as String, c['cls'] as String),
    ];
    final vows = [for (final v in (j['vowels'] as List).cast<Map<String, dynamic>>()) _Vow(v['form'] as String, v['ko'] as String, v['length'] as String)];
    if (!mounted) return;
    setState(() {
      _cons = cons;
      _vows = vows;
      _loading = false;
    });
  }

  Map<String, String> get _groups => switch (_part) {
        'cons' => {'all': tr('전체 44'), 'mid': tr('중자음 9'), 'high': tr('고자음 11'), 'low': tr('저자음 24'), 'sound': tr('소리별')},
        'vow' => {'all': tr('전체 25'), 'short': tr('단모음'), 'long': tr('장모음'), 'complex': tr('복합 모음')},
        _ => {'all': tr('성조 5')},
      };

  @override
  Widget build(BuildContext context) {
    final ph = ThaiPhonetics.instance;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(tr('문자와 발음'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(tr('자음 44 · 모음 · 성조 — 띠에서 고르면 소리·입모양'), style: const TextStyle(fontSize: 10, letterSpacing: 1)),
        ]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(tr('로마자')),
              selected: _roman,
              onSelected: (v) => setState(() => _roman = v),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.kluayMai))
          : Column(children: [
              Container(
                color: AppColors.creamDeep,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                child: Column(children: [
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(value: 'cons', label: Text(tr('자음'))),
                      ButtonSegment(value: 'vow', label: Text(tr('모음'))),
                      ButtonSegment(value: 'tone', label: Text(tr('성조'))),
                    ],
                    selected: {_part},
                    onSelectionChanged: (s) => setState(() {
                      _part = s.first;
                      _group = 'all';
                      _sel = 0;
                    }),
                  ),
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, runSpacing: 4, children: [
                    for (final e in _groups.entries)
                      ChoiceChip(
                        label: Text(e.value),
                        visualDensity: VisualDensity.compact,
                        selected: _group == e.key,
                        onSelected: (_) => setState(() {
                          _group = e.key;
                          _sel = 0;
                        }),
                      ),
                  ]),
                ]),
              ),
              ..._stripAndDetail(ph),
            ]),
    );
  }

  /// 글자 띠(사용자 2026-12-03 「글자 띠 화면으로 바꿈」): 위 띠에서 글자를 고르면 아래 설명이 바뀐다.
  List<Widget> _stripAndDetail(ThaiPhonetics ph) {
    final items = switch (_part) { 'cons' => _consItems(ph), 'vow' => _vowItems(ph), _ => _toneItems(ph) };
    if (items.isEmpty) return const [Expanded(child: SizedBox())];
    final i = _sel.clamp(0, items.length - 1), it = items[i];
    final hint = switch (_part) {
      'cons' => tr('색 = 자음 등급(중·고·저) — 성조 규칙이 등급마다 다르다. 띠를 옆으로 밀어 고른다.'),
      'vow' => tr('– 자리에 자음이 들어간다. 단모음은 짧게, 장모음은 두 배쯤 길게 — 길이로 뜻이 바뀐다.'),
      _ => tr('같은 「카」도 음높이에 따라 뜻이 다르다. 탭해서 들어 보세요.'),
    };
    return [
      SizedBox(
        height: 76,
        child: ListView.separated(
          key: const ValueKey('sound-strip'),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 6),
          itemBuilder: (_, n) => SizedBox(
            width: _part == 'tone' ? 92 : 58,
            child: _Tile(
              glyph: items[n].glyph,
              sub: items[n].sub,
              color: items[n].color,
              selected: n == i,
              onTap: () => setState(() {
                _sel = n;
                _touched = true;
              }),
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
        child: Text(hint, style: const TextStyle(fontSize: 11.5, color: AppColors.khramLight, height: 1.4)),
      ),
      Expanded(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
          child: ThaiSoundDetail(
            key: ValueKey('$_part/${it.glyph}'),
            glyph: it.glyph,
            speak: it.speak,
            color: it.color,
            sound: it.sound,
            tone: it.tone,
            subtitle: it.subtitle,
            autoPlay: _touched,
          ),
        ),
      ),
    ];
  }

  List<_Item> _consItems(ThaiPhonetics ph) {
    var list = _group == 'all' || _group == 'sound' ? [..._cons] : _cons.where((c) => c.cls == _group).toList();
    if (_group == 'sound') {
      // 같은 소리끼리(초성 IPA) 붙여서 — 짝이 되는 고·저자음이 나란히 온다
      final order = <String>[];
      for (final c in _cons) {
        final k = ph.consonants[c.char]?.ipa ?? '?';
        if (!order.contains(k)) order.add(k);
      }
      int at(_Cons c) => order.indexOf(ph.consonants[c.char]?.ipa ?? '?');
      list = [for (var k = 0; k < order.length; k++) ...list.where((c) => at(c) == k)];
    }
    return [
      for (final c in list)
        _Item(c.char, _roman || _group == 'sound' ? (ph.consonants[c.char]?.roman ?? '') : c.ko, _clsColor[c.cls]!, c.name, c.name, sound: ph.consonants[c.char]),
    ];
  }

  List<_Item> _vowItems(ThaiPhonetics ph) {
    bool complex(_Vow v) => ph.vowels[v.form]?.pos == null;
    final list = switch (_group) {
      'short' => _vows.where((v) => v.length == 'short' && !complex(v)).toList(),
      'long' => _vows.where((v) => v.length == 'long' && !complex(v)).toList(),
      'complex' => _vows.where(complex).toList(),
      _ => _vows,
    };
    return [
      for (final v in list)
        _Item(v.form, _roman ? (ph.vowels[v.form]?.roman ?? '') : v.ko, complex(v) ? AppColors.badges[6] : (v.length == 'long' ? AppColors.kluayMaiDeep : AppColors.kluayMai),
            ph.vowels[v.form]?.say ?? v.form.replaceAll('–', 'อ'), v.length == 'long' ? tr('장모음') : tr('단모음'),
            sound: ph.vowels[v.form]),
    ];
  }

  List<_Item> _toneItems(ThaiPhonetics ph) => [
        for (final t in ph.tones) _Item(t.sample, _roman ? t.ipa : '${showText(t.name)} · ${showText(t.gloss)}', _toneColor[t.id]!, t.sample, '${showText(t.name)} (${t.th}) · ${showText(t.gloss)}', tone: t),
      ];
}

class _Item {
  final String glyph, sub, speak, subtitle;
  final Color color;
  final ThaiSound? sound;
  final ThaiTone? tone;
  const _Item(this.glyph, this.sub, this.color, this.speak, this.subtitle, {this.sound, this.tone});
}

class _Tile extends StatelessWidget {
  final String glyph, sub;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  const _Tile({required this.glyph, required this.sub, required this.color, required this.onTap, this.selected = false});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            color: selected ? color : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color, width: 1.4),
          ),
          padding: const EdgeInsets.all(4),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Expanded(child: FittedBox(child: Text(glyph, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: selected ? AppColors.onFill(color) : color)))),
            Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, color: selected ? AppColors.onFill(color) : AppColors.khramLight)),
          ]),
        ),
      );
}
