#!/usr/bin/env python3
"""태국어앱의 공통 코드를 라오어앱(~/talkverse/lo)으로 옮긴다. 목록 = tools/shared_lo.txt.

  python3 tools/sync_lo.py           # 다른 파일만 라오어 폴더에 복사
  python3 tools/sync_lo.py --check   # 보기만 — 어긋난 것이 있으면 끝값 1

옮기기 전에 막는 것
· 라오어 쪽에 커밋 안 된 고침이 있는 공통 파일 — 거기서 고친 것을 덮을 수 있다. 태국어로 옮겨 적은 뒤 --force.
· 공통 파일에 태국·라오 글자(화면 언어 이름은 빼고) — 언어 값은 lib/core/lang.dart 로.
· 두 앱에 다 있는데 목록 어디에도 없는 파일 — 공통인지 따로인지 정해서 목록에 적는다.
"""
import re
import subprocess
import sys
from pathlib import Path

TH = Path(__file__).resolve().parents[1]
LO = TH.parent / 'lo'
LETTERS = re.compile('[\u0E00-\u0E7F\u0E80-\u0EFF]')
LANG_NAMES = ('ภาษาไทย', 'ພາສາລາວ', 'ไทย', 'ລາວ')


def lists():
    shared, own, now = [], [], None
    for line in (TH / 'tools/shared_lo.txt').read_text(encoding='utf-8').splitlines():
        if line.startswith('#'):
            now = own if '언어마다 다른 파일' in line else shared
        elif line.strip():
            now.append(line.strip())
    return shared, own


def main():
    check, force = '--check' in sys.argv, '--force' in sys.argv
    shared, own = lists()
    bad = []
    for f in shared:
        s = (TH / 'lib' / f).read_text(encoding='utf-8')
        for n in LANG_NAMES:
            s = s.replace(n, '')
        if LETTERS.search(s):
            bad.append(f'태국·라오 글자가 있음: {f}')
    both = {str(p.relative_to(TH / 'lib')) for p in (TH / 'lib').rglob('*.dart')} & {str(p.relative_to(LO / 'lib')) for p in (LO / 'lib').rglob('*.dart')}
    bad += [f'목록에 없음: {f}' for f in sorted(both - set(shared) - set(own))]
    diff = [f for f in shared if not (LO / 'lib' / f).exists() or (LO / 'lib' / f).read_bytes() != (TH / 'lib' / f).read_bytes()]
    if not check and not force and diff:
        st = subprocess.run(['git', '-C', str(LO), 'status', '--porcelain', '--', *[f'lib/{f}' for f in diff]], capture_output=True, text=True, check=True).stdout
        bad += [f'라오어 쪽에 커밋 안 된 고침: {x[3:]}' for x in st.splitlines()]
    for b in bad:
        print(b)
    if bad:
        sys.exit(1)
    for f in diff:
        print(('다름: ' if check else '옮김: ') + f)
        if not check:
            (LO / 'lib' / f).parent.mkdir(parents=True, exist_ok=True)
            (LO / 'lib' / f).write_bytes((TH / 'lib' / f).read_bytes())
    print(f'공통 {len(shared)}개 · 다른 것 {len(diff)}개')
    sys.exit(1 if check and diff else 0)


if __name__ == '__main__':
    main()
