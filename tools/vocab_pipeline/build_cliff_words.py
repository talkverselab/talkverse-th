#!/usr/bin/env python3
"""절벽 단어 화면 데이터 → assets/data/wordsets/th_cliff_words.json (사용자 지시 2026-11-07, 모든 언어앱 공통).
  thvenv python tools/vocab_pipeline/build_cliff_words.py
입력: corpus/analysis_th_tiers.csv(로컬 전용, 단어·빈도 통계) · 단어장·뜻 모음 · cliff_meanings.json(keep=false 는 조각·인물 이름·비속어라 뺀다) · 회화 레마.
출력: words = 2,000위 안 단어 {r 순위, w, rd, ko, g 구간} · conv = 회화 전 편 레마 중 2,000위 밖이면서 단어장에 있는 것(등장 횟수순). 순위는 원래 순위를 그대로 둔다."""
import collections
import csv
import glob
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools'))
import rd_th  # noqa: E402

import cliff_analysis as ca  # noqa: E402

# 2026-12-03 사용자 「새 경계로 바꿈」: 12-02 확정 방식의 끝 순위(L0 106 · L1 419 · L2 661 · L3 1139 · L4 1423)를 그대로 쓴다.
# 순위 = cliff_analysis 의 낱말 순서(회화와 같은 낱말 쪼개기). 내부 키 R1~R5 = L0~L4, L4 밖은 학습 범위 밖(회화에 나오면 conv).
# 12세 등급·문화 점검으로 뺀 낱말(2026-12-25, 앱은 lib/data/age_hidden.dart)
OUT_CONV = {'ร์อลาร์ม'}  # 잘못 잘린 조각
OUT = {'นิ', 'รี', 'เห', 'เดอะ', 'โรคจิต', 'ฉิบหาย', 'แดก', 'เสือก', 'ยัย', 'ตีน', 'เมา', 'สารเสพติด', 'ทางเพศ'}
# 2026-12-26 단어표 고침 — 다시 만든 뒤 tools/vocab_pipeline/fix_readings.py 도 돌린다(읽기)
RENAME = {'แอ': 'แอป', 'นคะ': 'นะคะ', 'วาว': 'ว้าว'}  # วาว 는 「반짝이다」 — 감탄사는 ว้าว
GLOSS = {'มิ': '~않다(문어 부정)', 'รา': '곰팡이', 'โค': '소(문어)'}
NAMES = {'ฟ้า', 'ต้น', 'สุภา', 'วดี', 'ภรณ์'}
VP = ROOT / 'tools/vocab_pipeline'


def region(rank, cliffs):
    return next(g for end, g in cliffs if rank <= end)


def main():
    A = ca.main(str(ROOT / 'corpus/analysis_th_tiers.csv'), None)
    E = A['ends']   # [55% 자리, L0, L1, L2, L3, L4]
    cliffs = list(zip(E[1:], ['R1', 'R2', 'R3', 'R4', 'R5']))
    rows = [{'word': w, 'rank': i + 1} for i, w in enumerate(A['words'][:E[5]]) if w not in A['drop']]
    gloss = json.load(open(VP / 'cliff_meanings.json', encoding='utf-8'))
    M = {}
    for f in sorted(glob.glob(str(VP / '*meanings*.json')) + glob.glob(str(VP / 'obec/meanings*.json'))):
        if f.endswith('cliff_meanings.json'):
            continue
        for k, v in json.load(open(f, encoding='utf-8')).items():
            if v.get('ko'):
                M.setdefault(k, {'ko': v['ko'], 'rd': v.get('reading', '')})
    vocab = {}
    for e in json.load(open(ROOT / 'assets/data/vocab/th_vocab.json', encoding='utf-8'))['entries']:
        if e.get('ko'):
            vocab[e['th']] = {'ko': e['ko'], 'rd': e.get('reading', '')}
    M.update(vocab)
    drop = {w for w, g in gloss.items() if not g.get('keep')} | OUT
    words = []
    for x in rows:
        w, r = RENAME.get(x['word'], x['word']), int(x['rank'])
        if w in drop or any(x['w'] == w for x in words):  # 바꾼 철자가 이미 있으면 앞 순위만
            continue
        m = M.get(w) or {'ko': gloss.get(w, {}).get('ko', ''), 'rd': ''}
        if not m['ko'] or m['ko'] in ('(이름)', '(조각)'):  # 사람 이름·낱말 조각은 학습 낱말이 아니다(2026-12-26)
            continue
        words.append({'r': r, 'w': w, 'rd': m['rd'] or rd_th.rd(w), 'ko': GLOSS.get(w) or m['ko'].replace('❓', ''), 'g': region(r, cliffs)})
    top = {x['word'] for x in rows}
    cnt = collections.Counter()
    for f in glob.glob(str(ROOT / 'assets/data/dialogues/R*/*/*.json')):
        for t in json.load(open(f, encoding='utf-8')).get('turns', []):
            for lem in t.get('lemmas', []):
                if len(lem) >= 2 and lem[1] not in top and lem[1] not in NAMES | OUT_CONV and lem[1] in vocab:
                    cnt[lem[1]] += 1
    conv = [{'w': w, 'rd': vocab[w]['rd'] or rd_th.rd(w), 'ko': vocab[w]['ko'], 'n': c} for w, c in cnt.most_common()]
    out = ROOT / 'assets/data/wordsets/th_cliff_words.json'
    json.dump({'_meta': '절벽 단어 화면용 · tools/vocab_pipeline/build_cliff_words.py', 'ends': E[1:], 'words': words, 'conv': conv},
              open(out, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    print(len(words), collections.Counter(w['g'] for w in words), 'conv', len(conv), out.stat().st_size)


if __name__ == '__main__':
    main()
