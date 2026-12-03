#!/usr/bin/env python3
"""L0 문장 묶음마다 그 묶음에서 처음 나오는 낱말(`words`)을 넣는다 — 앱의 L0 「새 단어」 칸(2026-12-03).

낱말 = 문장을 낱말로 가른 것 가운데 앱 단어장(th_vocab.json)이나 절벽 낱말 뜻풀이에 뜻이 있는 것. 앞 묶음에 나온 낱말은 다시 넣지 않는다.
  ~/venvs/th/bin/python tools/l0_words.py     # assets/data/sentences/th_l0_sentences.json 을 고쳐 씀(그 뒤 script_publish)
build_l0_th.py 로 문장을 다시 만들면 이것도 다시 돌릴 것.
"""
import json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tools'))
import newconv_th as NC

P = ROOT / 'assets/data/sentences/th_l0_sentences.json'
words, end, rank, drop, tk, M = NC.state(str(ROOT / 'corpus/analysis_th_tiers.csv'))
V = {}
for e in json.load(open(ROOT / 'assets/data/vocab/th_vocab.json', encoding='utf-8'))['entries']:
    V.setdefault(e['th'], e)
d = json.load(open(P, encoding='utf-8'))
PER = 12   # build_l0_th.py 와 같은 값 — 옛 20문장 묶음 자료면 여기서 다시 나눈다
rows = [s for st in d['sets'] for s in st['sentences']]
d['sets'] = [{'id': f'l0_{i // PER + 1}', 'title': f'자주 쓰는 문장 {i // PER + 1}', 'sentences': rows[i:i + PER]} for i in range(0, len(rows), PER)]
BAD = {'แล้', 'วจะ', 'ไห', 'นคะ', 'บอ'}   # 낱말 가르기가 틀린 조각(눈으로 보고 뺌)
RD = {'ครับ': '크랍', 'ค่ะ': '카', 'คะ': '카', 'อะไร': '아라이', 'นี่': '니', 'ที่': '티', 'ผม': '폼', 'เขา': '카오', 'แก': '깨', 'มัน': '만'}   # 뜻풀이 표에 독음이 빈 것
seen, n = set(), 0
for st in d['sets']:
    ws = []
    for s in st['sentences']:
        for w in tk(s['th']) + tk(s.get('thF', '')):
            if w in seen:
                continue
            seen.add(w)
            e, m = V.get(w) or {}, M.get(w) or {}
            ko, rd = e.get('ko') or m.get('ko'), e.get('reading') or m.get('rd') or RD.get(w, '')
            if ko and w not in BAD:
                ws.append({'th': w, 'rd': rd, 'ko': ko})
    st['words'] = ws
    n += len(ws)
    print(st['id'], len(ws), ' '.join(w['th'] for w in ws))
P.write_text(json.dumps(d, ensure_ascii=False, separators=(',', ':')), encoding='utf-8')
print('낱말', n)
