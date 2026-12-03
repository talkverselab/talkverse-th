#!/usr/bin/env python3
"""공용 화면 문구 번역표를 번역 원고에 얹는다 — ../_shared/menu/{shared,app/th}/<코드>.json → data/i18n/tr/<코드>.json.

  python3 tools/i18n/apply_table.py [--dry]

원문이 같으면 표의 번역으로 바꾼다(shared 먼저, app 이 우선). 표의 값이 빈 칸이면 지금 번역을 그대로 둔다.
자리표({0}…)가 원문과 다르거나 한글이 남은 표 값은 쓰지 않고 알린다. 이어서 tools/i18n/pack_ui.py.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MENU = ROOT.parent / '_shared/menu'
PH = re.compile(r'\{\d+\}')
HAN = re.compile('[가-힣]')


def load(p):
    return json.loads(p.read_text(encoding='utf-8')) if p.exists() else {}


for p in sorted((ROOT / 'data/i18n/tr').glob('*.json')):
    table = {**load(MENU / f'shared/{p.name}'), **load(MENU / f'app/th/{p.name}')}
    doc = load(p)
    s = doc['s']
    hit = changed = empty = 0
    bad = []
    for k in s:
        if k not in table: continue
        v = table[k]
        hit += 1
        if not v: empty += 1; continue
        if sorted(PH.findall(k)) != sorted(PH.findall(v)) or (HAN.search(v) and not HAN.search(s[k])):
            bad.append((k, v)); continue
        if s[k] != v: s[k] = v; changed += 1
    print(f'{p.stem}: 문구 {len(s)} · 표에 있음 {hit} · 바뀜 {changed} · 표가 빈 칸 {empty} · 안 씀 {len(bad)}')
    for k, v in bad[:5]: print('   안 씀:', repr(k), '→', repr(v))
    if '--dry' not in sys.argv:
        raw = p.read_text(encoding='utf-8')
        indent = None if raw.count('\n') < 3 else len(raw.split('\n')[1]) - len(raw.split('\n')[1].lstrip(' '))
        p.write_text(json.dumps(doc, ensure_ascii=False, indent=indent, separators=None if indent is not None else (',', ':')) + '\n', encoding='utf-8')
