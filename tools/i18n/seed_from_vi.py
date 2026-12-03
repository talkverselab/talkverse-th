#!/usr/bin/env python3
"""화면 문구 번역 준비·합치기 — 베트남어앱과 문구가 같은 것은 그 번역을 가져오고(uk 12-03), 남은 것만 번역시킨다.
  python3 tools/i18n/seed_from_vi.py todo <코드> <작업폴더>   → <작업폴더>/<코드>_todo.json = [[번호, 한국어, 영어], …]
  python3 tools/i18n/seed_from_vi.py merge <코드> <작업폴더>  → <작업폴더>/<코드>_out.json({"번호": "번역"})을 합쳐 data/i18n/tr/<코드>.json
키는 원본에서 번호로 짝짓는다(손으로 치지 않음). 끝나면 pack_ui.py --check."""
import json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
VI = os.path.expanduser('~/talkverse/vi/data/i18n/tr')
src = json.load(open(f'{R}/data/i18n/ui_src.json', encoding='utf-8'))['s']
en = json.load(open(f'{R}/data/i18n/tr/en.json', encoding='utf-8'))['s']
PH = re.compile(r'\{\d+\}')


def seed(code):
    p = f'{VI}/{code}.json'
    if not os.path.exists(p):
        return {}
    d = json.load(open(p, encoding='utf-8'))
    d = d.get('s', d)
    return {k: d[k] for k in src if isinstance(d.get(k), str) and d[k] and sorted(PH.findall(k)) == sorted(PH.findall(d[k]))}


mode, code, work = sys.argv[1:4]
have = seed(code)
tp = f'{R}/data/i18n/tr/{code}.json'
if os.path.exists(tp):   # 이미 옮긴 것이 먼저(다시 번역시키지 않는다)
    have.update({k: v for k, v in json.load(open(tp, encoding='utf-8'))['s'].items() if v and k in src})
if mode == 'todo':
    todo = [[i, k, en.get(k, '')] for i, k in enumerate(src) if k not in have and en.get(k, '') != '']
    os.makedirs(work, exist_ok=True)
    json.dump(todo, open(f'{work}/{code}_todo.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    print(code, '있음', len(have), '번역할 것', len(todo))
else:
    # 번호 → 한국어는 번역을 시킬 때의 todo 파일로 짝짓는다(그 사이 원본 문구가 늘어 번호가 밀려도 안전)
    num = {str(i): k for i, k, _ in json.load(open(f'{work}/{code}_todo.json', encoding='utf-8'))}
    out = {num[n]: v for n, v in json.load(open(f'{work}/{code}_out.json', encoding='utf-8')).items() if n in num}
    res, bad = {}, 0
    for k in src:
        v = have.get(k) or out.get(k, '')
        if v and (sorted(PH.findall(k)) != sorted(PH.findall(v)) or re.search('[가-힣]', v)):
            bad += 1
            print('어긋남', k[:40], '→', v[:40])
            v = ''
        res[k] = v if en.get(k, '') != '' else ''
    json.dump({'s': res}, open(tp, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    print(code, '넣음', sum(1 for v in res.values() if v), '/', len(src), '· 버림', bad)
