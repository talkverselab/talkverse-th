#!/usr/bin/env python3
"""절벽구간 분석 자료(2026-12-01 사용자 확정 방식) → JSON. 분석만 — 앱의 구간·단원·기록 키는 바꾸지 않는다.
  ~/venvs/th/bin/python tools/cliff_analysis.py <빈도표.csv> <out.json>
끝 순위는 ~/talkverse/vi/tools/freq/cliff_levels.py(공용 계산)와 같은 식. 회화는 빈도표를 만들 때와 같은 낱말 쪼개기로 맞춘다."""
import csv, glob, json, re, sys
from pathlib import Path
from pythainlp.corpus import thai_words
from pythainlp.tokenize import word_tokenize

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
import rd_th  # noqa: E402
TH = re.compile(r'[฀-๿]+')
# 거친 말이지만 사전에 있는 진짜 낱말 — 앱 목록에서는 뺐어도 빈도 셈에는 넣는다(그 밖의 keep=false 는 이름·조각)
CRUDE = set('มึง กู ไอ้ เหี้ย อี ห่า สัด ตายห่า ตอแหล ส้นตีน ควย กะหรี่ เย็ด ชิบหาย เฮงซวย ระยำ'.split())
norm = lambda w: w.replace('\u0e4d\u0e32', '\u0e33')   # ํ+า 로 적힌 것을 ำ 한 글자로(같은 낱말)
NAMES = ['L0A', 'L0B', 'L1', 'L2', 'L3', 'L4']   # 사용자 2026-12-02: L2A→L2 · L2B→L3 · L3→L4


def ends(f, start, targets):
    base, s, out, ti = sum(f[start:]), 0, [], 0
    for i in range(start, len(f)):
        s += f[i]
        while ti < len(targets) and s / base * 100 >= targets[ti]:
            out.append(i); ti += 1
    return out


# 풀면 안 되는 말 — 뜻이 조각의 합이 아니거나(หัวใจ 심장) 조각이 낱말이 아닌 것(วินาที 초). 흔한 것 400개를 눈으로 보고 고름(그 뒤 순위는 안 봄).
KEEP_WHOLE = set("""ดิฉัน อาการ วินาที วิดีโอ คะแนน ชาติ เหล่า ชัดเจน อันดับ ล่าสุด ทันที แน่นอน ต้องการ หัวหน้า หัวใจ หน้าที่ แต่งงาน รับผิดชอบ ตื่นเต้น
ผู้ใหญ่ นางเอก เด็ดขาด น้ำมัน จำเป็น ตัวอย่าง ข้อความ ไข่มุก ยังไง ตั้งแต่ ตั้งใจ เสียใจ ดีใจ ตกใจ แน่ใจ ไว้ใจ พอใจ ใจดี ใจเย็น สนใจ เข้าใจ เชื่อใจ ทำใจ
สบายใจ คิดถึง ตัวเอง น่ารัก พอดี เท่านั้น ดังนั้น ทั้งหมด ติดต่อ ติดตาม ตรวจสอบ ช่วยเหลือ ยอมรับ เริ่มต้น ถูกต้อง จริงจัง ทำร้าย เดินทาง วางแผน นำเสนอ
ส่วนตัว ส่วนใหญ่ ออกแบบ ได้รับ เกิดขึ้น แยกย้าย ขอร้อง เป็นห่วง หายใจ ลูกน้อง เจ้านาย เจ้าของ ผลงาน วงการ หน้าตา สายตา คู่แข่ง อย่างไร ที่รัก""".split())
SPLIT = {}


def split(w, T):
    n = len(w); best = [None] * (n + 1); best[0] = []
    for i in range(n):
        if best[i] is None:
            continue
        for j in range(i + 2, n + 1):
            p = w[i:j]
            if p != w and p in T and (best[j] is None or len(best[i]) + 1 < len(best[j])):
                best[j] = best[i] + [p]
    return best[n]


def toks(s):
    s = re.sub(r'\{[^}]*\}', ' ', s)
    return [norm(w) for w in (x.strip() for x in word_tokenize(s, engine='newmm')) if TH.fullmatch(w) and not set(w) <= set('ๆฯ')]


def main(src, dst):
    rows = list(csv.DictReader(open(src, encoding='utf-8-sig')))
    gloss = json.load(open(ROOT / 'tools/vocab_pipeline/cliff_meanings.json', encoding='utf-8'))
    vocab_th = {e['th'] for e in json.load(open(ROOT / 'assets/data/vocab/th_vocab.json', encoding='utf-8'))['entries']}
    D = set(thai_words()) | vocab_th | {w for w, g in gloss.items() if g.get('keep')}
    raw_tot, cnt, rm = sum(int(r['freq']) for r in rows), {}, {'mark': [0, 0], 'frag': [0, 0], 'name': [0, 0]}
    for r in rows:
        w, n = norm(r['word']), int(r['freq'])
        why = ('mark' if set(w) <= set('ๆฯ') else 'frag' if len(w) == 1 or w not in D
               else 'name' if (w in gloss and not gloss[w].get('keep') and w not in CRUDE) else '')
        if why:
            rm[why][0] += 1; rm[why][1] += n
        else:
            cnt[w] = cnt.get(w, 0) + n
    # 붙은 말 풀기(사용자 2026-12-01 「풀어서 세는 쪽」): 두 낱말이 붙은 말을 따로 세지 않고 조각 낱말에 더한다.
    # 조건 = 모든 조각이 2글자 이상이고 표에 있으며 붙은 말보다 흔할 것. KEEP_WHOLE(뜻이 조각의 합이 아닌 말)은 풀지 않는다.
    global SPLIT
    SPLIT, base, raw_types = {}, dict(cnt), len(cnt)
    for w, k in base.items():
        parts = None if w in KEEP_WHOLE else split(w, base)
        if parts and all(base[p] >= k for p in parts):
            SPLIT[w] = parts
    cnt = {}
    for w, k in base.items():
        for p in SPLIT.get(w, [w]):
            cnt[p] = cnt.get(p, 0) + k
    split_share = round(sum(base[w] for w in SPLIT) / sum(base.values()) * 100, 1)
    order = sorted(cnt.items(), key=lambda x: -x[1])
    words = [w for w, _ in order]; f = [n for _, n in order]; tot = sum(f)
    a, b = ends(f, 0, [55, 60]); (l1,) = ends(f, b, [55]); l2a, l2, l3 = ends(f, l1, [30, 60, 70])   # 공용 식의 L2(60%)·L3(70%). 사용자 2026-12-01(th): L2 를 둘로(30% 자리) 나누고 L3 끝에서 마침, 그 뒤는 그 외(낱말은 남김)
    E = [a, b, l1, l2a, l2, l3]
    rank = {w: i + 1 for i, w in enumerate(words)}
    lv = lambda r: next((i for i, e in enumerate(E) if r <= e), 6)   # 6 = 그 외
    # 뜻·독음: 앱 단어 자료에 있는 것만(새로 쓰지 않음)
    M = {}
    for p in sorted(glob.glob(str(ROOT / 'tools/vocab_pipeline/*meanings*.json')) + glob.glob(str(ROOT / 'tools/vocab_pipeline/obec/meanings*.json'))):
        for k, v in json.load(open(p, encoding='utf-8')).items():
            if isinstance(v, dict) and v.get('ko'):
                M.setdefault(k, {'ko': v['ko'].replace('❓', ''), 'rd': v.get('reading') or v.get('rd') or ''})
    for e in json.load(open(ROOT / 'assets/data/vocab/th_vocab.json', encoding='utf-8'))['entries']:
        if e.get('ko'):
            M[e['th']] = {'ko': e['ko'], 'rd': e.get('reading', '')}
    drop = {w for w, g in gloss.items() if not g.get('keep')}
    # 회화
    turns = []   # (회화 단계, [낱말 순위 or 0])
    for p in sorted(glob.glob(str(ROOT / 'assets/data/dialogues/R*/*/*.json'))):
        d = json.load(open(p, encoding='utf-8'))
        for t in d.get('turns', []):
            tk = [p for w in toks(t.get('th', '')) for p in SPLIT.get(w, [w])]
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
    upto = min(len(f), 3000)   # 그래프 가로축 = 3,000 낱말까지(전 언어 같은 모양)
    rest = [[r, words[r - 1], (M.get(words[r - 1], {}).get('rd') or rd_th.rd(words[r - 1])), M.get(words[r - 1], {}).get('ko', ''),
             1 if r in seen else 0, 1 if words[r - 1] in drop else 0] for r in range(E[-1] + 1, len(words) + 1)]
    out = {'rest': rest, 'total_words': len(f), 'total_tokens': tot, 'raw_words': len(rows), 'raw_tokens': raw_tot, 'split': {'words': len(SPLIT), 'share': split_share, 'before': raw_types},
           'removed': {k: {'words': v[0], 'share': round(v[1] / raw_tot * 100, 2)} for k, v in rm.items()}, 'ends': E, 'levels': levels,
           'conv': {'dialogues': len(glob.glob(str(ROOT / 'assets/data/dialogues/R*/*/*.json'))), 'turns': len(turns), 'tokens': ntok,
                    'unknown': round(sum(1 for _, t in turns for r in t if not r) / ntok * 100, 1), 'by': by},
           'curves': {'all': curve(0, upto), 'noL0': curve(b, upto), 'noL01': curve(l1, upto)}, 'starts': [0, b, l1]}
    if dst:
        json.dump(out, open(dst, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    else:
        return {'words': words, 'ends': E, 'M': M, 'drop': drop, 'f': f, 'base': base}
    for x in levels:
        print(x['level'], f"{x['from']}~{x['to']}", x['words'], x['share'], x['cum'], x['per100'], '| 회화 아는 낱말', x['conv_known'], '통째 줄', x['conv_whole'], '담은 낱말', x['conv_has'],
              '뜻 없음', sum(1 for r in x['list'] if not r[3]))
    if '--splits' in sys.argv:
        for w in sorted(SPLIT, key=lambda x: -base[x])[:400]:
            print(w + '=' + '+'.join(SPLIT[w]), end='  ')
        print()
    print('푼 말', out['split'])
    print('뺀 것', out['removed'], '남은 낱말', len(f))
    print(out['conv']['dialogues'], '편', len(turns), '턴', ntok, '낱말', '표 밖', out['conv']['unknown'], by)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
