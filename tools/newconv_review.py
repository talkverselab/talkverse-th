#!/usr/bin/env python3
"""새 회화 리뷰 페이지 자료 — 아직 리뷰 페이지에 안 올린 편을 10편씩(사용자 방침: 안 본 편만, 10편 완성될 때마다).
  python3 tools/newconv_review.py <out/review_th.json> [편 수=10]   올린 편은 data/review/newconv/shown.json 에 적는다. 페이지 = tools/tone_pipeline/review.html 과 같은 틀."""
import json, sys
from pathlib import Path
R = Path(__file__).resolve().parents[1]; D = R / 'data/review/newconv'
ORDER = ['l1_rand', 'l1_sns', 'l1_text', 'l1_exch', 'l2_love1', 'l2_love2', 'l2_love3', 'l2_friend', 'l3_scene1', 'l3_scene2', 'l3_scene3']
KIND = {'l1_rand': 'L1 · 언어교류앱(처음 만난 사이)', 'l1_sns': 'L1 · SNS 댓글·디엠', 'l1_text': 'L1 · 친구와 문자', 'l1_exch': 'L1 · 언어교류앱(며칠째)', 'l2_love1': 'L2 · 호감 있는 사이', 'l2_love2': 'L2 · 사귀기 시작한 사이',
        'l2_love3': 'L2 · 첫 만남 약속', 'l2_friend': 'L2 · 친구와 연애 고민', 'l3_scene1': 'L3 · 가게·식당·길', 'l3_scene2': 'L3 · 친구·동료', 'l3_scene3': 'L3 · 여자친구·가족'}
sp = D / 'shown.json'; shown = json.load(open(sp)) if sp.exists() else []
n = int(sys.argv[2]) if len(sys.argv) > 2 else 10
groups = []
for b in ORDER:
    for i, e in enumerate(json.load(open(D / f'parsed_{b}.json', encoding='utf-8')), 1):
        eid = f'{b}-{i}'
        if eid in shown or len(groups) >= n: continue
        rows = [{'id': f'nc-{eid}-0', 'th': '편 전체', 'rd': f"반전: {e['twist']}", 'ko': '이 편 전체에 대한 메모는 여기에'}]
        rows += [{'id': f'nc-{eid}-{k}', 'th': f"{t['sp']}  {t['th']}", 'rd': '', 'ko': t['ko']} for k, t in enumerate(e['lines'], 1)]
        groups.append({'title': f"{KIND[b]} — {e['title']}", 'rows': rows, 'eid': eid})
json.dump([{'key': 'nc', 'title': f'새 회화 {len(groups)}편', 'note': 'Grok 이 초안을 쓰고 Claude 가 고친 새 회화입니다. A 가 학습자 알렉스(남)입니다. 편마다 맨 위에서 판정(통과·고침·뺌)을 고를 수 있습니다. 어색한 줄이나 빼야 할 편에 메모를 남겨 주세요. 메모가 없는 편은 이상 없음으로 봅니다.', 'groups': groups}],
          open(sys.argv[1], 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
json.dump(shown + [g['eid'] for g in groups], open(sp, 'w'), indent=0)
print([g['eid'] for g in groups])
