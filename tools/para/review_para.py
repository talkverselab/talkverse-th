#!/usr/bin/env python3
"""젬마가 바꿔 말한 문장을 기계로 거르고(글자·말끝·길이·겹침), 사람이(Claude) 읽을 표를 낸 뒤, 판정 파일을 반영해 저장한다(uk 공지·사용자 2026-12-03: 저장하는 문장은 젬마에서 나온 것, 조금 고치는 것은 괜찮음).
  python3 tools/para/review_para.py show [묶음…]   → 표(원문 | 변형1 | 변형2, 기계 탈락은 ✗이유)
  python3 tools/para/review_para.py save            → data/review/shadow/<편 id>.json  (판정 = data/review/shadow/verdict.json)
판정 verdict.json: {"<편 id>": {"<줄>": {"pick": 1|2, "fix": "고친 글"(선택), "drop": [1,2](선택)}}} — 적지 않은 줄은 기계를 통과한 첫 변형을 고르고 나머지 통과분은 alt."""
import json, re, sys
from pathlib import Path
R = Path(__file__).resolve().parents[2]; D = R / 'data/review/newconv'; S = R / 'data/review/shadow'
ORDER = ['l1_rand', 'l1_sns', 'l1_text', 'l1_exch', 'l2_love1', 'l2_love2', 'l2_love3', 'l2_friend', 'l3_scene1', 'l3_scene2', 'l3_scene3']
BAD = re.compile(r'[A-Za-z぀-ヿ一-鿿가-힣Ѐ-ӿ]')
POL = re.compile(r'ครับ|ค่ะ|คะ(?![฀-๿])|คะ$|จ้ะ|จ๊ะ')
nrm = lambda s: re.sub(r'[\s"“”…!?.,]', '', s)

def why(o, v, others):
    if not v or BAD.search(v): return '글자'
    if nrm(v) == nrm(o): return '같음'
    if any(nrm(v) == nrm(x) for x in others): return '겹침'
    if ('ครับ' in o) != ('ครับ' in v): return 'ครับ'
    if not POL.search(o) and re.search(r'ค่ะ|คะ(?![\u0e00-\u0e7f])|จ้ะ|จ๊ะ|จ้า', v): return '말끝'
    if re.search(r'\d', v) and not re.search(r'\d', o): return '숫자'
    if re.search(r'ฉัน|ดิฉัน', v) and not re.search(r'ฉัน', o): return '나'
    if not 0.5 <= len(v) / max(len(o), 1) <= 1.9: return '길이'
    return ''

def eps():
    for b in ORDER:
        for i, e in enumerate(json.load(open(D / f'parsed_{b}.json', encoding='utf-8')), 1):
            p = S / f'raw/{b}-{i}.json'
            if p.exists(): yield b, f'{b}-{i}', e, {x['n']: x['v'] for x in json.load(open(p, encoding='utf-8'))['para']}

ZT = lambda s: set()

def main():
    global ZT
    mode, only = sys.argv[1], set(sys.argv[2:])
    if mode == 'save':
        sys.path.insert(0, str(R / 'tools')); import newconv_th as NC
        words, end, rank, drop_, tk, M = NC.state(str(R / 'corpus/analysis_th_tiers.csv'))
        ZT = lambda s: {w for w in tk(s) if 0 < rank.get(w, 0) <= end['L4']}
    V = json.load(open(S / 'verdict.json', encoding='utf-8')) if (S / 'verdict.json').exists() else {}
    tot = collections = {'ok': 0, 'auto': 0, 'hand': 0, 'fix': 0, 'eps': 0}
    for b, eid, e, P in eps():
        if only and b not in only and eid not in only: continue
        if mode == 'show': print(f"\n## {eid} {e['title']}")
        out = []
        for n, t in enumerate(e['lines'], 1):
            vs = (P.get(n) or [])[:2]; ws = [why(t['th'], v, vs[:k]) for k, v in enumerate(vs)]
            if mode == 'show':
                print(f"{n} {t['sp']} {t['th']} ‖ " + ' ‖ '.join((f'✗{w} ' if w else '') + v for v, w in zip(vs, ws)) + f"   〔{t['ko']}〕"); continue
            J = V.get(eid, {}).get(str(n), {}); drop = set(J.get('drop', []))
            good = [k + 1 for k, w in enumerate(ws) if not w and k + 1 not in drop]
            good.sort(key=lambda k: -len(ZT(t['th']) & ZT(vs[k - 1])))      # 구간 낱말이 많이 남은 변형을 먼저(커버률, uk 공지 12-03)
            tot['auto'] += sum(bool(w) for w in ws); tot['hand'] += len(drop - {k + 1 for k, w in enumerate(ws) if w})
            pick = J.get('pick') or (good[0] if good else None)
            row = {'sp': t['sp'], 'src': t['th'], 'ko': t['ko']}
            if pick and (pick in good or J.get('fix')):      # 기계가 떨어뜨린 변형도 Claude 가 고쳐 살릴 수 있다(uk 공지 12-03 B)
                row['th'] = J.get('fix') or vs[pick - 1]; row['from'] = 'gemma' + ('+claude' if J.get('fix') else ''); tot['fix'] += bool(J.get('fix'))
                row['alt'] = [vs[k - 1] for k in good if k != pick]; tot['ok'] += len(good)
            else:
                row['th'] = t['th']; row['from'] = 'src'; row['alt'] = []     # 통과한 변형이 없는 줄은 원문을 둔다(표시해 둠)
            out.append(row)
        if mode == 'save':
            tot['eps'] += 1
            json.dump({'id': eid, 'level': b[:2].upper(), 'title': e['title'], 'twist': e['twist'], 'written_by': 'xcg', 'lines': out}, open(S / f'{eid}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    if mode == 'save': print(tot)

if __name__ == '__main__':
    main()
