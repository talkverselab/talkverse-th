#!/usr/bin/env python3
"""확정한 새 회화(data/review/shadow/<편>.json) → 앱 편 파일(assets/data/dialogues/R<n>/<주제>/<id>.json).
  ~/venvs/th/bin/python tools/para/to_app.py     # 51편을 쓰고, 녹음할 줄을 ~/talkverse/train/moss_pending/th.tsv 에 적는다
· 구간 L1→R1 · L2→R2 · L3→R3. 편 id = r<n>_<주제>_n<번호>(묶음 차례). 독음 = tools/rd_th.py, 낱말 칩 = tools/add_lemmas.py.
· 여자판: 학습자(A) 줄의 ผม→ฉัน · ครับ→ค่ะ/คะ 와, 상대가 학습자를 두고 하는 말(หล่อ→สวย·따라 말하라는 ครับ)을 바꿔 턴의 th_f·rd_f 로 넣는다.
  앱은 학습자 성별이 여자이고 녹음이 없으면 th_f 를 보여 준다(DialogueTurn.thF). 녹음은 아직 없다 — 기기 음성.
· 다시 돌리면 같은 파일을 덮어쓴다. 사용자 결정 2026-12-03: 리뷰 없이 51편 모두 넣음 · 기기 음성 먼저 · 여자판 따로."""
import json, os, re, sys
from pathlib import Path
R = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(R / 'tools'))
import rd_th
import add_lemmas
S = R / 'data/review/shadow'
# 묶음 → (주제, 형식, 이모지, 장면 한 줄, 상대 이름)
B = {
    'l1_rand': ('life', 'chat', '💬', '언어교류앱에서 알게 된 사람과 주고받는 채팅', 'ฝน'),
    'l1_sns': ('friends', 'chat', '📱', 'SNS 댓글과 디엠으로 나누는 짧은 말', 'มายด์'),
    'l1_text': ('friends', 'chat', '✉️', '친구와 주고받는 문자', 'แพร'),
    'l1_exch': ('study', 'chat', '🗣️', '언어교류 상대와 주고받는 채팅', 'ปลา'),
    'l2_love1': ('love', 'chat', '💗', '마음이 가는 사람과 주고받는 채팅', 'มิ้นต์'),
    'l2_love2': ('love', 'chat', '💞', '사귀는 사람과 주고받는 채팅', 'มิ้นต์'),
    'l2_love3': ('love', 'chat', '🗓️', '만날 약속을 잡는 채팅', 'มิ้นต์'),
    'l2_friend': ('friends', 'chat', '🤝', '친구에게 털어놓는 연애 고민', 'ฟ้า'),
    'l3_scene1': ('life', 'long', '🏪', '가게와 길에서 처음 보는 사람과 나누는 말', 'พนักงาน'),
    'l3_scene2': ('work', 'long', '💼', '직장 동료와 나누는 말', 'ฝ้าย'),
    'l3_scene3': ('love', 'long', '🏡', '사귀는 사람, 그 가족과 나누는 말', 'มิ้นต์'),
}
NAME = {'l3_scene1-3': 'คนแถวนั้น', 'l3_scene1-5': 'แม่ค้า', 'l3_scene3-1': 'คุณแม่', 'l3_scene3-3': 'ใบเตย', 'l3_scene3-4': 'คุณแม่'}
ORDER = list(B)
Q = r'(ไหม|มั้ย|เหรอ|หรอ|หรือเปล่า|หรือยัง|ล่ะ|อะไร|ที่ไหน|ไหน|ยังไง|เท่าไหร่|ใคร|เมื่อไหร่|กี่[ก-๙]+|ป่ะ)'


def female(th, sp, ko):
    """남자 학습자판 → 여자 학습자판."""
    s = th
    if sp == 'A':
        s = re.sub(r'(นะ|สิ|ซิ)ครับ', r'\1คะ', s)
        s = re.sub(Q + r'ครับ', r'\1คะ', s)
        s = s.replace('ครับ', 'ค่ะ')
        s = s.replace('ผม', 'ฉัน')
    else:
        s = re.sub(r'(?<!ทอง)หล่อ', 'สวย', s.replace('ครับ', 'ค่ะ'))
    return s


def main():
    pend = []; n_ep = 0; n_f = 0; made = []
    for b in ORDER:
        island, kind, emoji, scene, bname = B[b]
        region = 'R' + b[1]
        for f in sorted(S.glob(f'{b}-*.json'), key=lambda p: int(p.stem.rsplit('-', 1)[1])):
            d = json.load(open(f, encoding='utf-8')); k = int(f.stem.rsplit('-', 1)[1])
            eid = f'{region.lower()}_{island}_n{ORDER.index(b) + 1}{k}'
            turns = []
            for i, ln in enumerate(d['lines'], 1):
                th = ln['th']; t = {'num': i, 'speaker': ln['sp'], 'th': th, 'rd': rd_th.rd(th), 'ko': ln['ko'], 'note': '', 'tags': [], 'new': [], 'lemmas': add_lemmas.lemmas_of(th)}
                fth = female(th, ln['sp'], ln['ko'])
                if fth != th:
                    t['th_f'] = fth; t['rd_f'] = rd_th.rd(fth); n_f += 1
                    if 'สวย' in fth and 'สวย' not in th and '잘생겼' in ln['ko']: t['ko_f'] = ln['ko'].replace('잘생겼네', '예쁘네').replace('잘생겼', '예뻤')
                if kind == 'chat': t['ui'] = 'bubble'
                turns.append(t)
                pend.append((eid, i, 'm', th, 'new')); pend.append((eid, i, 'f', fth, 'new'))
            ep = {'id': eid, 'written_by': d.get('written_by', 'xcg'), 'src': d['id'], 'region': region, 'island': island, 'kind': kind, 'draft': True,
                  'purpose': [island], 'domain': [island], 'title': d['title'], 'emoji': emoji, 'scene': scene,
                  'where': '채팅' if kind == 'chat' else '', 'speakers': {'A': '{name}', 'B': NAME.get(d['id'], bname)},
                  'register': 'chat' if kind == 'chat' else 'polite', 'twist': 5, 'twist_type': 'reveal', 'flags': [], 'goal': '',
                  'expressions': [], 'stats': {}, 'free': False, 'turns': turns}
            out = R / 'assets/data/dialogues' / region / island / f'{eid}.json'
            out.write_text(json.dumps(ep, ensure_ascii=False, indent=1) + '\n', encoding='utf-8'); n_ep += 1; made.append(eid)
    dst = Path(os.path.expanduser('~/talkverse/train/moss_pending')); dst.mkdir(parents=True, exist_ok=True)
    old = []
    if (dst / 'th.tsv').exists():
        old = [l for l in (dst / 'th.tsv').read_text(encoding='utf-8').splitlines() if l and l.split('\t')[0] not in set(made)]
    with open(dst / 'th.tsv', 'w', encoding='utf-8') as o:
        for l in old: o.write(l + '\n')
        for r in pend: o.write('\t'.join(map(str, r)) + '\n')
    print(f'{n_ep}편 · {len(pend) // 2}줄 · 여자판이 다른 줄 {n_f} · 녹음할 조각 {len(pend)}')


if __name__ == '__main__':
    main()
