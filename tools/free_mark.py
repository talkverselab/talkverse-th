#!/usr/bin/env python3
"""회화 편의 무료 표시(`free`)를 매긴다 — 사용자 2026-12-03 「베트남어와 같게」.

무료 = L1 의 절반(R0 전부 + R1 에서 모자라는 만큼) · L2~L4(R2·R3·R4) 다섯 편씩. 나머지는 이용권.
앱은 편 파일의 `free` 만 본다(lib/data/entitlement.dart) — 서버 원고로 바꿀 수 있다.
R1~R4 에서 고르는 차례: 주제(island)를 돌아가며 id 순 첫 편부터(주제가 한쪽에 몰리지 않게). 이미 매긴 뒤 다시 돌려도 같은 결과.

  python3 tools/free_mark.py          # 무엇이 바뀌는지만
  python3 tools/free_mark.py --write  # 파일에 씀(그 뒤 tools/script_publish.py --publish, 기준표 커밋)
"""
import glob, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
D = ROOT / 'assets/data/dialogues'
ISLANDS = ['survival', 'friends', 'life', 'travel', 'love', 'culture', 'work', 'study']


def pick(region, n):
    by = {i: sorted(glob.glob(str(D / region / i / '*.json'))) for i in ISLANDS}
    out = []
    while len(out) < n and any(by.values()):
        for i in ISLANDS:
            if by[i] and len(out) < n:
                out.append(by[i].pop(0))
    return set(out)


def main():
    r0 = set(glob.glob(str(D / 'R0/*/*.json')))
    r1 = glob.glob(str(D / 'R1/*/*.json'))
    half = (len(r0) + len(r1) + 1) // 2
    free = r0 | pick('R1', max(0, half - len(r0))) | pick('R2', 5) | pick('R3', 5) | pick('R4', 5)
    ch = 0
    for p in sorted(glob.glob(str(D / 'R[0-4]/*/*.json'))):
        s = Path(p).read_text(encoding='utf-8')
        j = json.loads(s)
        want = p in free
        if (j.get('free') is True) == want:
            continue
        ch += 1
        j.pop('free', None)
        if want:
            j['free'] = True      # 표시가 없으면 이용권 편
        if '--write' in sys.argv:
            ind = 1 if s.startswith('{\n "') else (2 if s.startswith('{\n  "') else None)
            Path(p).write_text(json.dumps(j, ensure_ascii=False, indent=ind) + ('\n' if s.endswith('\n') else ''), encoding='utf-8')
    n = {r: sum(1 for p in free if f'/{r}/' in p) for r in ['R0', 'R1', 'R2', 'R3', 'R4']}
    print('무료', n, '합', len(free), '· 바뀜', ch, '(씀)' if '--write' in sys.argv else '(보기만)')


main()
