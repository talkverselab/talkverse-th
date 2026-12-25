import 'package:csv/csv.dart';
import '../core/embed_env.dart';

/// 단어 정보 (구어 코퍼스 빈도 기반).
class ThaiWordInfo {
  final int rank;
  final String word;
  final double freq;
  final String tier; // R1..R4
  final String domain;

  const ThaiWordInfo({
    required this.rank,
    required this.word,
    required this.freq,
    required this.tier,
    required this.domain,
  });
}

/// 상위 빈도 단어 사전 + 낱말 분절.
///
/// 태국어는 띄어쓰기가 없으므로 낱말 목록(th_seg_words.txt)을 기준으로 자른다.
class ThaiDictService {
  ThaiDictService._();
  static final ThaiDictService instance = ThaiDictService._();

  final Map<String, ThaiWordInfo> _words = {};
  final Set<String> _seg = {}; // 자를 때 쓰는 낱말(tools/vocab_pipeline/build_seg_words.py)
  final Set<String> _glossed = {}; // 그 가운데 단어장·교육부 낱말에 뜻이 있는 것
  int _maxLen = 1;
  bool _loaded = false;

  int get wordCount => _words.length;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    try {
      final raw =
          await tvBundle.loadString('assets/data/wordsets/th_top1000.csv');
      final rows = const CsvToListConverter(eol: '\n').convert(raw);
      for (var i = 1; i < rows.length; i++) {
        final row = rows[i];
        if (row.length < 5) continue;
        final word = '${row[1]}'.trim();
        if (word.isEmpty) continue;
        _words[word] = ThaiWordInfo(
          rank: int.tryParse('${row[0]}') ?? 0,
          word: word,
          freq: double.tryParse('${row[2]}') ?? 0,
          tier: '${row[3]}',
          domain: '${row[4]}',
        );
      }
    } catch (_) {
      // 사전 없이도 동작 (분절 없이 통짜 토큰)
    }
    try {
      final raw = await tvBundle.loadString('assets/data/wordsets/th_seg_words.txt');
      for (final line in raw.split('\n')) {
        final w = line.replaceAll('*', '').trim();
        if (w.length < 2) continue;
        _seg.add(w);
        if (line.contains('*')) _glossed.add(w);
      }
    } catch (_) {}
    if (_seg.isEmpty) _seg.addAll(_words.keys);
    for (final w in _seg) {
      if (w.length > _maxLen) _maxLen = w.length;
    }
    _loaded = true;
  }

  ThaiWordInfo? lookup(String word) => _words[word];

  static bool isThaiCode(int code) => code >= 0x0E00 && code <= 0x0E7F;
  static bool isThai(String s) =>
      s.isNotEmpty && s.runes.every(isThaiCode);

  /// [i] 자리에서 글자를 갈라도 되는지 — 앞 자음에 붙는 모음·성조 앞이나 앞모음 뒤는 안 된다.
  static bool _canCut(String s, int i) {
    if (i <= 0 || i >= s.length) return true;
    final c = s.codeUnitAt(i), p = s.codeUnitAt(i - 1);
    if (c >= 0x0E30 && c <= 0x0E3A || c == 0x0E45 || c >= 0x0E47 && c <= 0x0E4E) return false;
    return !(p >= 0x0E40 && p <= 0x0E44);
  }

  /// 낱말 분절. [{text, compound}] 반환. compound=true 는 눌러 볼 수 있는 낱말(빈도 사전이나 단어장에 있는 것).
  /// 모르는 글자가 가장 적고, 그다음 낱말 수가 가장 적은 쪽으로 자른다. 앞에서부터 가장 긴 것만 집으면
  /// หมา 의 มา, ข้าว 의 ข้า 처럼 낱말 속 조각이 눌려 엉뚱한 뜻이 나온다(2026-12-26).
  List<Map<String, dynamic>> segment(String text) {
    final tokens = <Map<String, dynamic>>[];
    for (var i = 0; i < text.length;) {
      final thai = isThaiCode(text.codeUnitAt(i));
      var j = i + 1;
      while (j < text.length && isThaiCode(text.codeUnitAt(j)) == thai) {
        j++;
      }
      final run = text.substring(i, j);
      thai ? _cut(run, tokens) : tokens.add({'text': run, 'compound': false});
      i = j;
    }
    return tokens;
  }

  /// 가장 좋은 자르기 — (모르는 덩이 수, 자리마다 다음 자리, 자리마다 아는 낱말인지).
  (int, List<int>, List<bool>) _plan(String s) {
    final n = s.length;
    final cost = List<int>.filled(n + 1, 1 << 30), next = List<int>.filled(n + 1, n), known = List<bool>.filled(n + 1, false);
    cost[n] = 0;
    for (var i = n - 1; i >= 0; i--) {
      if (!_canCut(s, i)) continue;
      for (var j = i + 1; j <= n && j - i <= _maxLen; j++) {
        if (!_canCut(s, j) || j - i < 2 || !_seg.contains(s.substring(i, j))) continue;
        if (cost[j] + 1 <= cost[i]) {
          cost[i] = cost[j] + 1;
          next[i] = j;
          known[i] = true;
        }
      }
      // 모르는 글자 한 덩이(자음 + 붙은 모음·성조)
      var j = i + 1;
      while (!_canCut(s, j)) {
        j++;
      }
      if (cost[j] + 1000 < cost[i]) {
        cost[i] = cost[j] + 1000;
        next[i] = j;
        known[i] = false;
      }
    }
    return (cost[0] ~/ 1000, next, known);
  }

  /// 태국 글자 구간들에서 낱말로 풀리지 않는 덩이 수.
  int _unknown(String text) {
    var n = 0;
    for (final m in _thaiRun.allMatches(text)) {
      n += _plan(m[0]!).$1;
    }
    return n;
  }

  static final _thaiRun = RegExp('[\u0E00-\u0E7F]+');

  void _cut(String s, List<Map<String, dynamic>> out) {
    final (_, next, known) = _plan(s);
    final n = s.length;
    final pending = StringBuffer();
    void flush() {
      if (pending.isEmpty) return;
      out.add({'text': pending.toString(), 'compound': false});
      pending.clear();
    }

    for (var i = 0; i < n; i = next[i]) {
      final w = s.substring(i, next[i]);
      if (!known[i]) {
        pending.write(w);
        continue;
      }
      flush();
      out.add({'text': w, 'compound': _words.containsKey(w) || _glossed.contains(w)});
    }
    flush();
  }

  /// [text] 에서 낱말 [word] 가 낱말로 서 있는 첫 자리([from] 부터). 다른 낱말 속 글자면 건너뛰고, 없으면 -1.
  int wordIndex(String text, String word, [int from = 0]) {
    if (word.isEmpty) return -1;
    if (_seg.isEmpty) return text.indexOf(word, from); // 목록을 못 읽었을 때
    final all = _unknown(text);
    for (var i = text.indexOf(word, from); i >= 0; i = text.indexOf(word, i + 1)) {
      final end = i + word.length;
      if (!_canCut(text, i) || !_canCut(text, end)) continue;
      // 이 자리를 떼어 내도 앞뒤가 낱말로 풀리면 낱말이다(หมา 의 มา 를 떼면 ห 가 남는다)
      if (_unknown(text.substring(0, i)) + _unknown(word) + _unknown(text.substring(end)) <= all) return i;
    }
    return -1;
  }
}
