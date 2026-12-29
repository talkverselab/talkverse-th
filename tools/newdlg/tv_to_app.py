#!/usr/bin/env python3
"""토크버스 필수 회화 원고(data/review/tv/tv_th_draft.json) → 앱 편 파일(assets/data/dialogues/R1/<주제>/tv_0N.json).
  ~/.venvs/th/bin/python tools/newdlg/tv_to_app.py
· 태그 "series": "토크버스 필수 회화" — 앱은 이 값이 있는 편을 회화 목록 맨 위 줄에 「★ 필수」와 함께 보인다(편 id 는 코드에 없다). 서버 원고에서 값을 빼면 주제 목록으로 내려간다.
· 학습자(อเล็กซ์) = A({name}). 여자판은 A 줄만 ผม→ฉัน · ครับ→ค่ะ/คะ (상대 남자 인물의 ครับ 은 그대로).
· ⚠ 이미 앱에 있는 편에 다시 돌리지 말 것 — 12-26 에 편 파일에서 직접 고친 낱말 뜻(lemmas)·읽기(rd)가 옛것으로 돌아간다. 풀이·뜻만 바꿀 때는 편 파일의 note·ko 만 고친다(12-29)."""
import json, re, sys
from pathlib import Path
R = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(R / 'tools'))
import rd_th, add_lemmas
META = {'tv_01': ('life', 'short', '🔢', '카페 계산대. 손님들이 직원 민트에게 전화번호를 묻는다.', 'Must-know numbers dialogue: counting 1-10 and reading phone numbers'),
        'tv_02': ('friends', 'chat', '⏰', '저녁, 카페 앞에서 친구 제이를 기다리며 주고받는 메시지.', 'Must-know time dialogue: โมง · ทุ่ม · บ่าย'),
        'tv_03': ('friends', 'short', '📅', '친구 프래에게 데이트한 사람을 언제 다시 만나는지 묻는다. 프래는 요일마다 핑계가 있다.', 'Must-know days dialogue: วันจันทร์ to วันอาทิตย์'),
        'tv_04': ('survival', 'short', '💵', '야시장 노점. 태국 돈이 낯선 A와 아주머니.', 'Must-know money dialogue: บาท · สิบ ร้อย พัน · ยี่สิบ'),
        'tv_05': ('life', 'short', '🏢', '방을 구하러 온 A와 중개인 눔.', 'Must-know big numbers dialogue: พัน หมื่น แสน ล้าน'),
        # 06~10: 장면은 원고의 scene 을 쓴다(None)
        'tv_06': ('friends', 'short', '🍊', None, 'Must-know nicknames dialogue: ชื่อจริง · ชื่อเล่น'),
        'tv_07': ('life', 'short', '🙋', None, 'Must-know pronouns dialogue: พี่ · น้อง · ผม · ฉัน · หนู · เรา'),
        'tv_08': ('survival', 'short', '🛍️', None, 'Must-know classifiers dialogue: noun + number + แก้ว · อัน · ใบ · ตัว · คน · คัน'),
        'tv_09': ('life', 'short', '🍛', None, 'Must-know time markers dialogue: แล้ว · กำลัง · จะ · เคย · ยัง'),
        'tv_10': ('survival', 'short', '👕', None, 'Must-know tones dialogue: เสื้อ/เสือ · ข้าว/ขาว · ใกล้/ไกล · หมา/ม้า · สวย/ซวย')}
DRAFTS = ['tv_th_draft.json', 'tv_th_draft_06_10.json']
# 여자판을 바꾸기 규칙으로 만들면 뜻이 어긋나는 줄(따옴표 안 ผม 을 설명하는 줄)
FEMALE = {('tv_07', 6): 'พี่แพรคะ! แล้วทำไมผู้ชายพูดว่า "ผม" แต่พี่แพรพูดว่า "ฉัน" ล่ะคะ'}
Q = r'(ไหม|มั้ย|เหรอ|หรอ|หรือเปล่า|หรือยัง|ล่ะ|อะไร|ที่ไหน|ไหน|ยังไง|เท่าไร|เท่าไหร่|ใคร|เมื่อไหร่|กี่[ก-๙]+)'


FIX = [('옴리까 노', '아메리까노'), ('꽤', '깨우'), ('쏫러버리', '싸뜨러버리'), ('버 톤', '버토'), ('완 짯', '완 짠'), ('포핫바디', '프르핫싸버디'), ('포핫', '프르핫'),
       ('헝 남나', '헝남 나'), ('다우 캐', '다운 캐'), ('카 쑤안 끌랑드안 라', '카 쑤안끌랑 드안 라'), ('카 쑤안끌랑', '카쑤안끌랑'),
       ('터 나 끄러', '타나껀'), ('차우땅차 ', '차우땅찻 '), ('뚜아렉 뚜아렉', '뚜아 렉 렉'), ('란남', '락싸나남'), ('씨리랏', '씨리락')]   # 06~10 (2026-12-25)   # 독음 도구가 틀리게 읽는 낱말(눈으로 확인 2026-12-14)
LFIX = {'จันทร์': '짠', 'แก้ว': '깨우', 'พฤหัส': '프르핫', 'พฤหัสบดี': '프르핫싸버디', 'ดาวน์': '다운', 'อเมริกาโน่': '아메리까노', 'สตรอว์เบอร์รี': '싸뜨러버리',
        'อเล็กซ์': '알렉', 'ธนากร': '타나껀', 'ลักษณนาม': '락싸나남', 'ศิริลักษณ์': '씨리락', 'ต่างชาติ': '땅찻'}


def fix(r):
    for a, b in FIX: r = r.replace(a, b)
    return re.sub(r'(?<![가-힣])옥(?![가-힣])', '알렉', r)   # อเล็กซ์ 를 독음 도구가 「옥」으로 읽음


def lem(th):
    out = add_lemmas.lemmas_of(th.replace('ห้องน้ำหน้าปากซอย', 'ห้องน้ำ หน้า ปากซอย'))
    return [[a, b, LFIX.get(a, c)] for a, b, c in out]


def female(s):
    s = re.sub(r'(นะ|สิ)ครับ', r'\1คะ', s); s = re.sub(Q + r'ครับ', r'\1คะ', s)
    return s.replace('ครับ', 'ค่ะ').replace('ผม', 'ฉัน')


ONLY = set(sys.argv[1:])   # 편 id 를 적으면 그 편만
for e in [x for f in DRAFTS for x in json.load(open(R / 'data/review/tv' / f, encoding='utf-8'))]:
    if ONLY and e['id'] not in ONLY: continue
    island, kind, emoji, scene, goal = META[e['id']]
    scene = scene or e['scene']
    sp = {'อเล็กซ์': 'A'}; names = {'A': '{name}'}
    for l in e['lines']:
        if l['sp'] not in sp:
            sp[l['sp']] = 'BCDE'[len(sp) - 1]; names[sp[l['sp']]] = l['sp']
    turns = []
    for i, l in enumerate(e['lines'], 1):
        th = l['th']; t = {'num': i, 'speaker': sp[l['sp']], 'th': th, 'rd': fix(rd_th.rd(th)), 'ko': l['ko'], 'note': l.get('note', ''), 'tags': [], 'new': [], 'lemmas': lem(th)}
        fth = FEMALE.get((e['id'], i)) or female(th)
        if sp[l['sp']] == 'A' and fth != th:
            t['th_f'] = fth; t['rd_f'] = fix(rd_th.rd(fth))
        if kind == 'chat': t['ui'] = 'bubble'
        turns.append(t)
    ep = {'id': e['id'], 'written_by': 'c', 'region': 'R1', 'island': island, 'kind': kind, 'draft': False, 'purpose': [island], 'domain': [island],
          'title': e['ko_title'], 'emoji': emoji, 'scene': scene, 'where': '채팅' if kind == 'chat' else '', 'speakers': names,
          'register': 'chat' if kind == 'chat' else 'polite', 'twist': len(turns), 'twist_type': 'reveal', 'flags': [], 'goal': goal,
          'expressions': [], 'stats': {}, 'series': '토크버스 필수 회화', 'free': True, 'turns': turns}
    out = R / 'assets/data/dialogues/R1' / island / f"{e['id']}.json"
    out.write_text(json.dumps(ep, ensure_ascii=False, indent=1) + '\n', encoding='utf-8'); print(out.relative_to(R), len(turns), names)
