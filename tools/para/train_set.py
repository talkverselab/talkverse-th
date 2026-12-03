#!/usr/bin/env python3
"""젬마 바꿔 쓰기의 입력·출력을 학습셋으로 남긴다(uk 공지 2026-12-03, 사용자 「페러프레이징한거 학습셋으로 남겨놓아줘」).
  ~/venvs/th/bin/python tools/para/train_set.py  → data/train/paraphrase/th.jsonl · PROMPT_th.md, 같은 파일을 ~/talkverse/train/paraphrase/ 로 복사
한 줄 = 회화 한 턴: lang·dialogue·turn·level·speaker·base(Claude 밑글)·ko·variants(젬마 변형)·final(확정)·source(g|gc|d)·dropped([{text,why}])·review·model·date.
버린 변형의 why = 기계 검사 이유(같음·말끝·길이…) 또는 검토에서 버린 것(뜻 달라짐·비문·말씨 — verdict.json 의 drop)."""
import json, os, shutil, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import review_para as rp
import gemma_para as gp
R = Path(__file__).resolve().parents[2]; S = R / 'data/review/shadow'; OUT = R / 'data/train/paraphrase'
SRC = {'gemma': 'g', 'gemma+claude': 'gc', 'src': 'd'}
WHY = {'같음': '밑글과 같음', '겹침': '다른 변형과 같음', '글자': '태국 글자 아님', 'ครับ': '말씨(ครับ 넣고 뺌)', '말끝': '말씨(없던 높임 말끝)', '숫자': '숫자 표기', '나': '말씨(1인칭 바뀜)', '길이': '길이'}

def main():
    OUT.mkdir(parents=True, exist_ok=True)
    verdict = json.load(open(S / 'verdict.json', encoding='utf-8'))
    rows, cnt = [], {'g': 0, 'gc': 0, 'd': 0, 'dropped': 0}
    for f in sorted(S.glob('*.json')):
        if f.name == 'verdict.json': continue
        ep = json.load(open(f, encoding='utf-8')); raw = S / 'raw' / f.name
        para = {x['n']: x.get('v') or [] for x in json.load(open(raw, encoding='utf-8'))['para']} if raw.exists() else None
        date = __import__('time').strftime('%Y-%m-%d', __import__('time').localtime(raw.stat().st_mtime)) if raw.exists() else None
        for n, ln in enumerate(ep['lines'], 1):
            vs = para.get(n, []) if para is not None else None
            hand = set((verdict.get(ep['id'], {}).get(str(n), {}) or {}).get('drop', []))
            dropped = []
            for k, v in enumerate(vs or [], 1):
                w = rp.why(ln['src'], v, [x for j, x in enumerate(vs, 1) if j < k])
                if k in hand: dropped.append({'text': v, 'why': '검토에서 버림(뜻 달라짐·비문·말씨)'})
                elif w and v != ln['th'] and not (ln['from'] == 'gemma+claude' and k == (verdict.get(ep['id'], {}).get(str(n), {}) or {}).get('pick')):
                    dropped.append({'text': v, 'why': WHY.get(w, w)})
            s = SRC[ln['from']]; cnt[s] += 1; cnt['dropped'] += len(dropped)
            rows.append({'lang': 'th', 'dialogue': ep['id'], 'turn': n, 'level': ep.get('level'), 'speaker': ln['sp'], 'base': ln['src'], 'ko': ln['ko'],
                         'variants': vs, 'final': ln['th'], 'source': s, 'dropped': dropped, 'review': None, 'model': 'gemma4:31b-it-qat', 'date': date})
    with open(OUT / 'th.jsonl', 'w', encoding='utf-8') as o:
        for r in rows: o.write(json.dumps(r, ensure_ascii=False) + '\n')
    open(OUT / 'PROMPT_th.md', 'w', encoding='utf-8').write(
        '# 젬마 바꿔 쓰기 지시문 — 태국어 (2026-12-03)\n\n모델 `gemma4:31b-it-qat` · temperature 0.7 · 한 번에 회화 한 편(`tools/para/gemma_para.py`).\n\n## system\n\n' + gp.SYS +
        '\n\n## user\n\n```\nSituation: <편 제목> (A is a foreign man learning Thai; B is Thai)\n\n1. A: <태국어 밑글>   (meaning in Korean: <한국어 뜻>)\n2. B: …\n```\n')
    dst = Path(os.path.expanduser('~/talkverse/train/paraphrase')); dst.mkdir(parents=True, exist_ok=True)
    for n in ('th.jsonl', 'PROMPT_th.md'): shutil.copy(OUT / n, dst / n)
    print(len(rows), '줄', cnt, '편', len({r['dialogue'] for r in rows}))

if __name__ == '__main__':
    main()
