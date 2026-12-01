#!/usr/bin/env python3
"""절벽구간 분석 자료(2026-12-01 사용자 확정 방식) → JSON. 분석만 — 앱의 구간·단원·기록 키는 바꾸지 않는다.
  ~/venvs/th/bin/python tools/cliff_analysis.py <빈도표.csv> <out.json>
끝 순위는 ~/talkverse/vi/tools/freq/cliff_levels.py(공용 계산)와 같은 식. 회화는 빈도표를 만들 때와 같은 낱말 쪼개기로 맞춘다."""
import csv, glob, json, re, sys
from pathlib import Path
from pythainlp.tokenize import word_tokenize

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
import rd_th  # noqa: E402
TH = re.compile(r'[฀-๿]+')
NAMES = ['L0A', 'L0B', 'L1', 'L2', 'L3', 'L4']


def ends(f, start, targets):
    base, s, out, ti = sum(f[start:]), 0, [], 0
    for i in range(start, len(f)):
        s += f[i]
        while ti < len(targets) and s / base * 100 >= targets[ti]:
            out.append(i); ti += 1
    return out


def toks(s):
    s = re.sub(r'\{[^}]*\}', ' ', s)
    return [w for w in (x.strip() for x in word_tokenize(s, engine='newmm')) if TH.fullmatch(w) and w != 'ๆ']


def main(src, dst):
    rows = list(csv.DictReader(open(src, encoding='utf-8-sig')))
    words = [r['word'] for r in rows]; f = [int(r['freq']) for r in rows]; tot = sum(f)
    a, b = ends(f, 0, [55, 60]); (l1,) = ends(f, b, [55]); l2, l3, l4 = ends(f, l1, [60, 70, 80])
    E = [a, b, l1, l2, l3, l4]
    rank = {w: i + 1 for i, w in enumerate(words)}
    lv = lambda r: next((i for i, e in enumerate(E) if r <= e), 6)   # 6 = L4 밖
    # 뜻·독음: 앱 단어 자료에 있는 것만(새로 쓰지 않음)
    M = {}
    for p in sorted(glob.glob(str(ROOT / 'tools/vocab_pipeline/*meanings*.json')) + glob.glob(str(ROOT / 'tools/vocab_pipeline/obec/meanings*.json'))):
        for k, v in json.load(open(p, encoding='utf-8')).items():
            if isinstance(v, dict) and v.get('ko'):
                M.setdefault(k, {'ko': v['ko'].replace('❓', ''), 'rd': v.get('reading') or v.get('rd') or ''})
    for e in json.load(open(ROOT / 'assets/data/vocab/th_vocab.json', encoding='utf-8'))['entries']:
        if e.get('ko'):
            M[e['th']] = {'ko': e['ko'], 'rd': e.get('reading', '')}
    gloss = json.load(open(ROOT / 'tools/vocab_pipeline/cliff_meanings.json', encoding='utf-8'))
    drop = {w for w, g in gloss.items() if not g.get('keep')}
    # 회화
    turns = []   # (회화 단계, [낱말 순위 or 0])
    for p in sorted(glob.glob(str(ROOT / 'assets/data/dialogues/R*/*/*.json'))):
        d = json.load(open(p, encoding='utf-8'))
        for t in d.get('turns', []):
            tk = toks(t.get('th', ''))
            if tk:
                turns.append((d.get('region', ''), [rank.get(w, 0) for w in tk]))
    seen = {r for _, t in turns for r in t if r}
    ntok = sum(len(t) for _, t in turns)
    levels, prev = [], 0
    for i, e in enumerate(E):
        share = sum(f[prev:e]) / tot * 100
        known = sum(1 for _, t in turns for r in t if 0 < r <= e)
        whole = sum(1 for _, t in turns if all(0 < r <= e for r in t))
        levels.append({'level': NAMES[i], 'from': prev + 1, 'to': e, 'words': e - prev, 'share': round(share, 2),
                       'cum': round(sum(f[:e]) / tot * 100, 2), 'per100': round(share / (e - prev) * 100, 2),
                       'conv_known': round(known / ntok * 100, 1), 'conv_whole': round(whole / len(turns) * 100, 1),
                       'conv_has': round(sum(1 for r in range(prev + 1, e + 1) if r in seen) / (e - prev) * 100, 1),
                       'conv_has_n': sum(1 for r in range(prev + 1, e + 1) if r in seen),
                       'list': [[r, words[r - 1], (M.get(words[r - 1], {}).get('rd') or rd_th.rd(words[r - 1])),
                                 M.get(words[r - 1], {}).get('ko', ''), 1 if r in seen else 0, 1 if words[r - 1] in drop else 0]
                                for r in range(prev + 1, e + 1)]})
        prev = e
    by = {}
    for g in sorted({g for g, _ in turns}):
        T = [t for x, t in turns if x == g]; n = sum(len(t) for t in T)
        by[g] = {'turns': len(T), 'tokens': n,
                 'known': [round(sum(1 for t in T for r in t if 0 < r <= e) / n * 100, 1) for e in E],
                 'whole': [round(sum(1 for t in T if all(0 < r <= e for r in t)) / len(T) * 100, 1) for e in E]}
    # 그래프 점: 순위별 누적(전체 / L0 제외 / L0·L1 제외), L4 끝의 1.25배까지
    def curve(start, upto):
        base, s, pts = sum(f[start:]), 0, []
        for i in range(start, upto):
            s += f[i]; pts.append(round(s / base * 100, 2))
        return pts
    upto = min(len(f), int(l4 * 1.25))
    out = {'total_words': len(f), 'total_tokens': tot, 'ends': E, 'levels': levels,
           'conv': {'dialogues': len(glob.glob(str(ROOT / 'assets/data/dialogues/R*/*/*.json'))), 'turns': len(turns), 'tokens': ntok,
                    'unknown': round(sum(1 for _, t in turns for r in t if not r) / ntok * 100, 1), 'by': by},
           'curves': {'all': curve(0, upto), 'noL0': curve(b, upto), 'noL01': curve(l1, upto)}, 'starts': [0, b, l1]}
    json.dump(out, open(dst, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    for x in levels:
        print(x['level'], f"{x['from']}~{x['to']}", x['words'], x['share'], x['cum'], x['per100'], '| 회화 아는 낱말', x['conv_known'], '통째 줄', x['conv_whole'], '담은 낱말', x['conv_has'],
              '뜻 없음', sum(1 for r in x['list'] if not r[3]))
    print(out['conv']['dialogues'], '편', len(turns), '턴', ntok, '낱말', '표 밖', out['conv']['unknown'], by)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
