#!/usr/bin/env python3
"""학습 자료 뜻풀이 뽑기 — assets/data 의 한국어 뜻풀이·설명을 번역 원본 `data/i18n/content_src/<갈래>.json` 으로.

  python3 tools/i18n/extract_content.py

· 갈래 차례 = 배우는 차례(L0 문장 → 문법 → … → 회화). 앞 갈래에 나온 문장은 뒤 갈래에서 뺀다.
· 한글 독음(rd·read·reading 등)·도구 메모(_meta)·낱말 칩(lemmas, 넷째 칸의 뜻만 뽑음)·제외 사유(x)는 뽑지 않는다.
· 항목 = {"ko": 한국어, "th": 같은 칸의 태국어(있으면 — 번역할 때 뜻을 잡는 데 쓴다)}.
· 번역 원고 data/i18n/content_tr/<코드>/<갈래>.json {한국어: 번역} → tools/i18n/pack_content.py 가 서버 묶음으로.
"""
import glob
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / 'assets/data'
HAN = re.compile('[가-힣]')
TH = re.compile('[\u0e00-\u0e7f]')
SKIP = {'rd', 'rd_n', 'rd_f', 'read', 'reading', 'roman', '_meta', 'lemmas', 'lemmas_f', 'x', 'south', 'north'}
CTX = ('th', 'th_f', 'word', 'w', 'text', 'phrase', 'q', 'a')
AREAS = ['sentences', 'grammar', 'alphabet', 'tones', 'tone_drill.json', 'phrases', 'vocab', 'wordsets', 'course', 'opi', 'dialogues']


def walk(o, out, key=''):
    if isinstance(o, dict):
        ctx = next((o[k] for k in CTX if isinstance(o.get(k), str) and TH.search(o[k]) and not HAN.search(o[k])), '')
        for l in o.get('lemmas') or []:  # 칩 넷째 칸 = 이 문장에서의 뜻
            if len(l) > 3 and HAN.search(l[3]): out.append((l[3], l[0]))
        for k, v in o.items():
            if k in SKIP: continue
            if isinstance(v, str):
                if HAN.search(v): out.append((v, ctx))
            else:
                walk(v, out, k)
    elif isinstance(o, list):
        for v in o:
            if isinstance(v, str):
                if HAN.search(v): out.append((v, ''))
            else:
                walk(v, out, key)


def main():
    seen, dst = set(), ROOT / 'data/i18n/content_src'
    dst.mkdir(parents=True, exist_ok=True)
    for a in AREAS:
        files = [DATA / a] if a.endswith('.json') else sorted(Path(p) for p in glob.glob(str(DATA / a / '**/*.json'), recursive=True))
        out = []
        for p in files:
            if p.name == 'th_tones.json' and a == 'vocab': continue  # 낱말별 한글 독음표
            walk(json.loads(p.read_text(encoding='utf-8')), out)
        rows = []
        for ko, th in out:
            if ko in seen: continue
            seen.add(ko); rows.append({'ko': ko, 'th': th} if th else {'ko': ko})
        name = a.replace('.json', '')
        (dst / f'{name}.json').write_text(json.dumps(rows, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        print(f'{name}: {len(rows)}문장 · {sum(len(r["ko"]) for r in rows):,}글자 · 태국어 짝 {sum("th" in r for r in rows)}')


if __name__ == '__main__':
    main()
