#!/usr/bin/env python3
"""역할로만 적힌 회화 조연에게 흔한 태국 이름을 붙인다 — 이름표(speakers)만 바꾸고 대사·장면은 그대로(사용자 지시 2026-12-25).
  python3 tools/newdlg/name_speakers.py           # 바뀔 것만 본다
  python3 tools/newdlg/name_speakers.py --write   # 편 파일 + 필수 회화 원고(data/review/tv)의 화자 이름
성별은 그 편의 말끝(ค่ะ/ครับ)·녹음 목소리·장면 그림에 맞추고, 셋이 엇갈리거나 편마다 다른 인물은 남녀가 다 쓰는 별명(เอ·หนึ่ง·นิว·นก)으로 한다. 새 편에 역할 이름표가 있으면 여기에 넣는다."""
import collections, glob, json, os, sys

R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
# 원래 이름이 있는 고정 인물
NAMED = {'{name}', 'ฟ้า', 'ต้น', 'มิ้นต์', 'มิ้นท์', 'แพร', 'มายด์', 'ฝน', 'ฝ้าย', 'ปลา', 'เจ', 'ส้ม', 'หมู', 'ใบเตย', 'พี่หนุ่ม'}
# 어느 편에서나 같은 사람
ALL = {'แม่ฟ้า': 'แม่นิด', 'พ่อฟ้า': 'พ่อชัย', 'แม่ต้น': 'แม่แดง', 'คุณแม่': 'แม่พร', 'พี่หัวหน้า': 'พี่เอ', 'นิติ': 'คุณหนึ่ง', 'อาจารย์': 'อาจารย์สมชาย', 'ครู': 'ครูแอน'}
# 편마다
EP = {
    'r2_culture_b4': {'เพื่อนร่วมงาน': 'พี่นิว'}, 'r2_work_b1': {'เพื่อนร่วมงาน': 'พี่นิว'},
    'r1_study_c1': {'อาจารย์': 'อาจารย์สุดา'},
    'r0_work_a2': {'เพื่อนร่วมงาน': 'นิว'}, 'r1_work_a2': {'เพื่อนร่วมงาน': 'จูน'}, 'r1_work_a3': {'เพื่อนร่วมงาน': 'นิว', 'เพื่อนร่วมงานอีกคน': 'อาร์ม'},
    'r2_work_b3': {'เพื่อนร่วมงาน': 'โอ๊ต'}, 'r2_work_b4': {'เพื่อนร่วมงาน': 'พี่ตั้ม'}, 'r3_work_b1': {'เพื่อนร่วมงาน': 'พี่นิว'}, 'r4_work_b2': {'เพื่อนร่วมงาน': 'พี่นิว'},
    # 점원·창구
    'r0_love_a11': {'พนักงาน': 'แนน'}, 'r0_survival_s1': {'พนักงาน': 'เมย์', 'รปภ.': 'ลุงสมหมาย', 'แม่บ้าน': 'ป้าสมศรี'}, 'r0_survival_s2': {'พนักงาน': 'กิ๊ฟ'},
    'r1_survival_s1': {'พนักงาน': 'หญิง'}, 'r1_survival_s2': {'พนักงาน': 'แนน'}, 'r2_life_b1': {'พนักงาน': 'คุณวิภา'}, 'r2_life_b7': {'พนักงาน': 'คุณอรุณี'},
    'r2_love_b12': {'พนักงาน': 'เมย์'}, 'r2_love_b8': {'พนักงาน': 'กิ๊ฟ'}, 'r2_travel_b5': {'พนักงาน': 'คุณมาลี'}, 'r3_life_n91': {'พนักงาน': 'แนน'},
    'r3_life_n92': {'พนักงาน': 'กิ๊ฟ'}, 'r3_life_n94': {'พนักงาน': 'เมย์'}, 'r3_love_b1': {'พนักงาน': 'หญิง'}, 'r4_love_b4': {'พนักงาน': 'แนน'},
    'r1_travel_a4': {'พนักงานโรงแรม': 'คุณวิภา'}, 'r2_survival_b1': {'เจ้าหน้าที่': 'คุณหนึ่ง'}, 'r3_life_b2': {'เจ้าหน้าที่': 'คุณมาลี', 'เจ้าของห้อง': 'คุณประเสริฐ'},
    'tv_07': {'น้องพนักงาน': 'แนน'},
    # 시장·노점
    'r0_life_a2': {'แม่ค้า': 'ป้าแจ๋ว'}, 'r0_survival_s3': {'แม่ค้า': 'ป้าน้อย'}, 'r1_friends_a2': {'แม่ค้า': 'ป้าติ๋ม'}, 'r1_love_a10': {'แม่ค้า': 'ป้าน้อย'},
    'r1_love_b1': {'แม่ค้า': 'ป้าติ๋ม'}, 'r1_travel_a5': {'แม่ค้า': 'ป้าสมจิตร'}, 'r2_travel_b1': {'แม่ค้า': 'ป้าคำ'}, 'r2_travel_b2': {'แม่ค้า': 'พี่เล็ก'},
    'r3_life_n95': {'แม่ค้า': 'พี่เล็ก'}, 'tv_04': {'ป้า': 'ป้าแจ๋ว'}, 'tv_08': {'แม่ค้า': 'พี่น้อย'}, 'tv_10': {'ป้า': 'ป้าติ๋ม'},
    'r4_friends_b2': {'เจ้าของร้าน': 'ป้าแต๋ว'},
    # 집·동네
    'r0_culture_a2': {'เพื่อนบ้าน': 'พี่หนึ่ง'}, 'r0_life_a1': {'แม่บ้าน': 'ป้าสมศรี'}, 'r0_life_a3': {'รปภ.': 'ลุงสมหมาย'}, 'r0_love_a9': {'รปภ.': 'ลุงสมหมาย'},
    'r1_life_a1': {'ป้าแม่บ้าน': 'ป้าสมศรี'}, 
    'r1_life_a2': {'ไรเดอร์': 'แบงค์'}, 'r1_life_a3': {'ช่างตัดผม': 'พี่โจ้', 'ลูกค้า': 'นิว'}, 'r2_life_b2': {'ช่างตัดผม': 'พี่แอ๋ว'},
    'r1_life_a4': {'ป้าเจ้าของห้อง': 'ป้าวันดี'}, 'r1_life_a5': {'พี่วิน': 'พี่นก'}, 'r1_survival_s3': {'พี่วิน': 'พี่ชาติ'},
    'r1_survival_s4': {'เภสัช': 'คุณหนึ่ง', 'ลูกค้า': 'นุ่น', 'ไรเดอร์': 'นก'}, 'r1_survival_s5': {'คุณลุง': 'ลุงบุญมี'},
    'r1_love_a4': {'คนโต๊ะข้างๆ': 'พี่หนึ่ง'}, 'r1_love_a6': {'คนแถวนั้น': 'นิว'}, 'r3_life_n93': {'คนแถวนั้น': 'คุณนก'}, 'r1_love_a7': {'แม่': 'แม่นิด'},
    'r2_life_b6': {'พยาบาล': 'คุณสุนีย์'}, 'r3_life_b1': {'ป้าชั้นบน': 'ป้าวันดี'}, 'r3_life_c1': {'คุณยาย': 'ยายบุญมา'}, 'r4_life_b3': {'ผู้ใหญ่บ้าน': 'ผู้ใหญ่สมบัติ', 'คุณยาย': 'ยายบุญมา'},
    'r4_life_b2': {'มิจฉาชีพ': 'คุณวีระ'}, 'r4_love_b5': {'คนแปลกหน้า': 'พี่โต้ง'},
    # 학교
    'r0_study_a2': {'เพื่อนร่วมห้อง': 'นิว'}, 'r1_study_a2': {'เพื่อนในกลุ่ม': 'โอ๊ต'},
    # 여행·문화
    'r0_travel_a1': {'คนขับเรือ': 'ลุงชู'}, 'r4_travel_b1': {'คนขับเรือ': 'ลุงชู'}, 'r0_travel_a4': {'คุณป้า': 'ป้าคำ'}, 'r1_travel_a1': {'คนขับ': 'ลุงอ้าย'}, 'r3_love_b4': {'คนขับรถ': 'พี่ชาติ'},
    'r2_travel_b6': {'ไกด์': 'พี่เล็ก'}, 'r2_travel_c2': {'เจ้าของที่พัก': 'คุณมาลี'}, 'r3_travel_b1': {'พระ': 'หลวงพ่อทอง'}, 'r3_travel_b2': {'ตำรวจ': 'หมวดธีระ'}, 'r4_travel_b2': {'ผู้ใหญ่บ้าน': 'ผู้ใหญ่อินทร์'},
    'r2_culture_b2': {'ครูมวย': 'ครูเดช'}, 'r2_culture_b3': {'อาม่า': 'อาม่าเฮียง'}, 'r3_culture_b1': {'นักร้อง': 'นิว', 'สตาฟ': 'พี่หนึ่ง'}, 'r3_culture_b2': {'ผู้ช่วยผู้กำกับ': 'พี่โจ้'}, 'r4_culture_b3': {'ครูสอนรำ': 'ครูนก'},
    # 회사 밖 손님
    'r3_work_b2': {'ผู้บริหาร': 'คุณประเสริฐ'}, 'r4_work_b3': {'พิธีกร': 'คุณธีระ'}, 'r4_work_b4': {'ทนาย': 'ทนายศิริ'},
    'tv_01': {'ลูกค้า 1': 'นัท', 'ลูกค้า 2': 'บอย'},
}


def new(ep, v):
    return EP.get(ep, {}).get(v) or ALL.get(v, v)


def role_of(ep, name):
    """붙인 이름 → 원래 역할(목소리 배역 tools/tts/make_plan.py · 그림 배역 tools/make_scene_prompt.py 가 씀). 모르면 이름 그대로."""
    back = {v: k for k, v in EP.get(ep, {}).items()}
    return back.get(name) or {v: k for k, v in ALL.items()}.get(name, name)


def main():
    write = '--write' in sys.argv; n = 0; left = []; used = collections.Counter(); values = {x for m in EP.values() for x in m.values()} | set(ALL.values())
    for p in sorted(glob.glob(f'{R}/assets/data/dialogues/R*/*/*.json')):
        raw = open(p, encoding='utf-8').read(); d = json.loads(raw); sp = d['speakers']
        nsp = {k: new(d['id'], v) for k, v in sp.items()}
        if len(set(nsp.values())) != len(nsp): print('같은 이름 겹침', d['id'], nsp)
        left += [(d['id'], v) for v in nsp.values() if v not in NAMED and v not in values]
        used.update(nsp.values())
        if nsp == sp: continue
        n += 1
        if write:
            d['speakers'] = nsp
            for f in ({'indent': 1}, {'indent': 2}, {'indent': 0}, {'separators': (',', ':')}, {}):   # 원래 적힌 꼴 그대로
                if json.dumps(json.loads(raw), ensure_ascii=False, **f) == raw.rstrip('\n'): break
            else: print('꼴 다름', d['id']); f = {'indent': 1}
            open(p, 'w', encoding='utf-8').write(json.dumps(d, ensure_ascii=False, **f) + ('\n' if raw.endswith('\n') else ''))
    for f in ('tv_th_draft.json', 'tv_th_draft_06_10.json'):
        p = f'{R}/data/review/tv/{f}'; d = json.load(open(p, encoding='utf-8'))
        for e in d:
            for l in e['lines']: l['sp'] = new(e['id'], l['sp'])
        if write: open(p, 'w', encoding='utf-8').write(json.dumps(d, ensure_ascii=False, indent=1) + '\n')
    print('바뀐 편' if write else '바뀔 편', n, '· 이름 없는 채 남음', left, '· 이름표 종류', len(used))


if __name__ == '__main__':
    main()
