#!/usr/bin/env python3
"""뜻풀이 번역 작업 조각 — 번역 담당이 번호만 보고 옮기게 하고, 끝난 조각을 검사해 원고로 합친다.

  python3 tools/i18n/content_work.py split              # content_src 의 회화·낱말 → build/tr_work/src/<갈래>_NN.tsv (번호·한국어·태국어)
  python3 tools/i18n/content_work.py status <코드>      # 조각마다 끝남/어긋남
  python3 tools/i18n/content_work.py merge <코드>       # build/tr_work/<코드>/<갈래>_NN.tsv (번호·번역) → data/i18n/content_tr/<코드>/<갈래>.json

글 안의 줄바꿈은 \\n, 탭은 공백으로 적는다. 검사: 번호가 빠짐없이 · 자리표({…})와 줄바꿈 수가 같음 · 한글이 남지 않음.
어긋난 줄은 원고에 넣지 않고 알린다.
"""
import json
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'data/i18n/content_src'
WORK = ROOT / 'build/tr_work'
# 갈래를 바꿔 돌릴 때: TR_AREAS=grammar,course,… (적지 않으면 회화·단어장·낱말 묶음). 합치기는 적은 갈래 파일만 다시 쓴다.
AREAS = os.environ.get('TR_AREAS', 'dialogues,vocab,wordsets').split(',')
SIZE = 600
HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]')
PH = re.compile(r'\{[^{}]*\}')


def enc(x):
    return x.replace('\t', ' ').replace('\r', '').replace('\n', '\\n')


def dec(x):
    return x.replace('\\n', '\n')


def chunks():
    for a in AREAS:
        rows = json.loads((SRC / f'{a}.json').read_text(encoding='utf-8'))
        for i in range(0, len(rows), SIZE):
            yield a, f'{a}_{i // SIZE:02d}', rows[i:i + SIZE]


def ph_key(x):
    return '|' + x.rsplit('|', 1)[1] if '|' in x else x


def check(rows, path):
    got = {}
    if path.exists():
        for line in path.read_text(encoding='utf-8').split('\n'):
            n, sep, v = line.partition('\t')
            if sep and n.strip().isdigit(): got[int(n)] = v.strip()
    good, bad = {}, []
    for i, r in enumerate(rows, 1):
        ko, v = r['ko'], dec(got.get(i, ''))
        why = ('빠짐' if not v else '한글 남음' if HAN.search(PH.sub('', v))
               else '자리표 다름' if sorted(map(ph_key, PH.findall(ko))) != sorted(map(ph_key, PH.findall(v)))
               else '')
        if why: bad.append((i, why))
        else: good[ko] = v
    return good, bad


def main():
    cmd = sys.argv[1]
    if cmd == 'split':
        (WORK / 'src').mkdir(parents=True, exist_ok=True)
        for a, name, rows in chunks():
            (WORK / f'src/{name}.tsv').write_text(''.join(f'{i}\t{enc(r["ko"])}\t{enc(r.get("th", ""))}\n' for i, r in enumerate(rows, 1)), encoding='utf-8')
        print(len(list(chunks())), '조각')
        return
    code = sys.argv[2]
    merged, total, wrong = {a: {} for a in AREAS}, 0, 0
    for a, name, rows in chunks():
        good, bad = check(rows, WORK / f'{code}/{name}.tsv')
        merged[a].update(good)
        total += len(rows); wrong += len(bad)
        if cmd == 'status': print(f'{name}: {len(good)}/{len(rows)}' + (f' · 어긋남 {len(bad)} 예: {bad[:5]}' if bad else ''))
    print(f'{code}: {total - wrong}/{total} · 어긋남·빠짐 {wrong}')
    if cmd == 'merge':
        out = ROOT / f'data/i18n/content_tr/{code}'
        out.mkdir(parents=True, exist_ok=True)
        for a, d in merged.items():
            (out / f'{a}.json').write_text(json.dumps(d, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
