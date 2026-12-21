#!/usr/bin/env python3
"""화면 문구 번역 묶음 만들기 — data/i18n/tr/<코드>.json(번역 원고) → assets/data/i18n/<코드>.json(앱·서버 원고).

  python3 tools/i18n/pack_ui.py            # 검사하고 묶음을 쓴다
  python3 tools/i18n/pack_ui.py --check    # 검사만(번역 담당의 「스스로 검사」) — 어긋나면 끝값 1

검사: 키 집합이 원본(data/i18n/ui_src.json)과 같은가 · 자리표({0}…)가 원문과 같은가 · 번역에 한글이 남았는가 · 빈 값 수.
묶음에는 원본에 있는 키 가운데 값이 있고, 자리표가 맞고, 한글이 남지 않은 것만 넣는다(나머지는 앱에서 옛 사전 → 한국어로 나온다).
묶음 형식 {"s": {한국어: 번역}}. 28개 언어 코드마다 파일을 낸다(원고가 없으면 빈 묶음 — 앱이 읽다 실패하지 않게).
새 문구가 생기면 tools/i18n/extract_ui.py → 빠진 키만 번역해 tr/<코드>.json 에 더함 → 이 도구 → tools/script_publish.py --publish.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣]')
PH = re.compile(r'\{\d+\}')
CODES = ['en', 'ja', 'zh-Hant', 'vi', 'id', 'ms', 'fil', 'my', 'km', 'lo', 'hi', 'uz', 'kk', 'mn', 'es', 'pt', 'de', 'fr', 'it', 'nl',
         'zh-Hans', 'ru', 'tr', 'pl', 'hu', 'el', 'ar', 'fa']  # 뒤 8개 = 12-13 추가 화면 언어
# 한글이 남아도 되는 문구(언어 이름 「한국어」처럼 한글 자체를 보여 주는 것)
KEEP_HAN = {'한국어', '언어 / Language', '한', '한ˊ'}  # 뒤 둘 = 독음 표기 고르기의 보기 글자


def main():
    check = '--check' in sys.argv
    src = set(json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))['s'])
    out_dir = ROOT / 'assets/data/i18n'
    out_dir.mkdir(parents=True, exist_ok=True)
    fail = 0
    for code in CODES:
        p = ROOT / f'data/i18n/tr/{code}.json'
        d = json.loads(p.read_text(encoding='utf-8')).get('s', {}) if p.exists() else {}
        miss, extra = len(src - set(d)), len(set(d) - src)
        s, empty, badph, han = {}, 0, 0, 0
        for k in sorted(src):
            v = d.get(k, '')
            if not v: empty += 1; continue
            if sorted(PH.findall(k)) != sorted(PH.findall(v)): badph += 1; continue
            if HAN.search(v) and k not in KEEP_HAN: han += 1; continue
            if v != k: s[k] = v
        if p.exists() and (miss or extra or badph or han): fail += 1
        print(f'{code}: 넣음 {len(s)}/{len(src)} · 빈 값 {empty} · 빠진 키 {miss} · 남는 키 {extra} · 자리표 어긋남 {badph} · 한글 남음 {han}' + ('' if p.exists() else ' (원고 없음)'))
        if not check:
            (out_dir / f'{code}.json').write_text(json.dumps({'s': s}, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
    if check and fail: sys.exit(1)


if __name__ == '__main__':
    main()
