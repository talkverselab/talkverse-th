#!/usr/bin/python3
"""L0 「자주 쓰는 문장」 204줄 → 음성용 편 하나(id l0, 턴 = 문장 번호). 앱은 DialogueAudio.play('l0', n).
  python3 tools/tts/l0_ep.py   → data/tts/sense_ep/l0.json(회화 꼴, ttslib.EP 가 읽음) + data/tts/plan/l0.json
- 모든 줄이 학습자 말(A): 남성판 am · 여성판 af. 두 판 글이 같아도 목소리가 달라 m·f 를 따로 만든다.
- 감정은 전부 neutral(따라 말하기용, 또박또박)."""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ttslib as L
import make_plan as MP
R = L.R
src = json.load(open(f'{R}/data/tts/l0_th.json', encoding='utf-8'))['lines']
app = json.load(open(f'{R}/assets/data/sentences/th_l0_sentences.json', encoding='utf-8'))
rdf = {}
def walk(x):
    if isinstance(x, dict):
        if 'rdF' in x and 'n' in x: rdf[x['n']] = x['rdF']
        for v in x.values(): walk(v)
    elif isinstance(x, list):
        for v in x: walk(v)
walk(app)
turns, plan = [], {}
for s in src:
    n = s['turn']
    turns.append({'num': n, 'speaker': 'A', 'th': s['m'], 'rd': s['rd'], 'ko': s['ko']})
    plan[str(n)] = {'segs': [['neutral', s['m'], MP.reading(s['m'])]],
                    'f': {'text': s['f'], 'rd': rdf.get(n, s['rd']), 'ko': s['ko'], 'segs': [['neutral', s['f'], MP.reading(s['f'])]]}}
json.dump({'id': 'l0', 'title': 'L0 자주 쓰는 문장', 'speakers': {'A': '나'}, 'turns': turns}, open(f'{R}/data/tts/sense_ep/l0.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
json.dump({'ep': 'l0', 'cast': {}, 'turns': plan}, open(f'{R}/data/tts/plan/l0.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('l0', len(turns), '줄', '여성 독음 따로', len(rdf))
