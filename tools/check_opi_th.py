#!/usr/bin/env python3
"""말하기 시험 실전연습 자료 검사 — assets/data/opi/practice_th.json (이 파일이 원본, 손으로 고친 뒤 돌린다).
  python3 tools/check_opi_th.py
보는 것: 주제 꼴 · 칸 이름이 태국어/독음/한국어 틀에서 같은가 · 보기마다 th·rd · 한국어 꼴(f)이 있는가 · 남자판 표기(ครับ) · 독음에 태국 글자·로마자가 없는가.
고친 뒤: python3 tools/script_publish.py --publish (서버 갱신) · python3 tools/usage_catalog_th.py (주제가 늘었을 때)."""
import json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = json.load(open(f'{R}/assets/data/opi/practice_th.json', encoding='utf-8'))['topics']
err = []
ids = [t['id'] for t in T]
if len(set(ids)) != len(ids): err.append('겹치는 주제 id')
for t in T:
    tid = t['id']
    if not re.fullmatch(r'[a-z0-9_]+', tid): err.append(f'{tid}: id 꼴')
    for k in ('th', 'rd', 'ko'):
        if not t['q'].get(k): err.append(f'{tid}: 질문 {k} 없음')
    slots = {s['id']: s for s in t['slots']}
    for s in t['slots']:
        for o in s.get('options', []):
            if not (o.get('ko') and o.get('th') and o.get('rd')): err.append(f"{tid}.{s['id']}: 보기 빠짐 {o}")
            if re.search(r'[฀-๿]', o.get('rd', '')): err.append(f"{tid}.{s['id']}: 독음에 태국 글자 {o['rd']}")
    used = set()
    for lv in ('basic', 'upgraded'):
        if not t.get(lv): err.append(f'{tid}: {lv} 없음')
        for l in t.get(lv, []):
            a, b, c = (set(re.findall(r'\{(\w+)', l[k])) for k in ('th', 'rd', 'ko'))
            if not (a == b == c): err.append(f"{tid}.{lv}: 칸이 다름 {l['ko']}")
            used |= a
            for x in a - set(slots): err.append(f'{tid}.{lv}: 없는 칸 {x}')
            for m in re.finditer(r'\{(\w+):([^}\]]+)\}', l['ko']):
                for o in slots.get(m.group(1), {}).get('options', []):
                    if m.group(2) not in (o.get('f') or {}): err.append(f"{tid}.{m.group(1)}: 꼴 「{m.group(2)}」 없음 — {o['ko']}")
            if not l['th'].rstrip().endswith('ครับ'): err.append(f"{tid}.{lv}: ครับ 로 끝나지 않음 {l['th']}")
            if re.search(r'[฀-๿]', l['rd']) or re.search(r'[A-Za-z]', re.sub(r'\{\w+\}', '', l['rd'])): err.append(f"{tid}.{lv}: 독음 글자 {l['rd']}")
            if 'ฉัน' in l['th'] or 'ค่ะ' in l['th']: err.append(f"{tid}.{lv}: 여자판 표기가 섞임 {l['th']}")
    for x in set(slots) - used: err.append(f'{tid}: 안 쓰는 칸 {x}')
print(f'주제 {len(T)} · 줄 {sum(len(t["basic"]) + len(t["upgraded"]) for t in T)} · 보기 {sum(len(s.get("options", [])) for t in T for s in t["slots"])}')
if err:
    print('\n'.join(err)); sys.exit(1)
print('이상 없음')
