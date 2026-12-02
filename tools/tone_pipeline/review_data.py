#!/usr/bin/env python3
"""성조 리뷰 페이지 자료 → <out.json>. 페이지 = tools/tone_pipeline/review.html (메모는 아티팩트 db 의 notes/<id>).
  python3 tools/tone_pipeline/review_data.py <out.json>"""
import glob, hashlib, json, os, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
N = json.load(open(f'{R}/assets/data/vocab/th_tones.json', encoding='utf-8'))['entries']
h = lambda x: hashlib.sha1(x.encode()).hexdigest()[:10]
tone = lambda t: (N.get(t) or {}).get('ko', '')
secs = []
L0 = json.load(open(f'{R}/assets/data/sentences/th_l0_sentences.json', encoding='utf-8'))['sets']
secs.append({'key': 'l0', 'title': 'L0 자주 쓰는 문장', 'note': '앱에 들어간 204문장입니다. 여자판이 다른 문장은 아래 줄에 함께 보입니다.',
             'groups': [{'title': f'{i + 1}일차', 'rows': [{'id': 'l0-' + s['id'], 'th': s['th'], 'rd': tone(s['th']) or s['rd'], 'ko': s['ko'],
                                                          **({'th2': s['thF'], 'rd2': tone(s['thF']) or s['rdF']} if 'thF' in s else {})} for s in st['sentences']]} for i, st in enumerate(L0)]})
LZ = json.load(open(f'{R}/tools/tone_pipeline/tone_loose.json', encoding='utf-8'))
cut = [('많이 다른 줄 (닮은 정도 0.8 미만)', lambda r: r < 0.8), ('조금 다른 줄 (0.8~0.9)', lambda r: 0.8 <= r < 0.9), ('거의 같은 줄 (0.9 이상)', lambda r: r >= 0.9)]
secs.append({'key': 'lz', 'title': '독음이 달라진 줄', 'note': '새로 계산한 독음이 예전 독음과 글자까지 맞지 않는 줄입니다. 위가 새 독음(성조 포함), 아래 흐린 글자가 예전 독음입니다. 어느 쪽이 틀렸는지 봐 주세요.',
             'groups': [{'title': t, 'rows': [{'id': 'lz-' + h(x['th']), 'th': x['th'], 'rd': x['calc'], 'old': x['rd']} for x in LZ if f(x['sim'])]} for t, f in cut]})
TN = {'mid': '평성', 'low': '저성', 'falling': '하성', 'high': '고성', 'rising': '상성'}
D = json.load(open(f'{R}/assets/data/tone_drill.json', encoding='utf-8')); cells = next(v for v in D.values() if isinstance(v, list))
secs.append({'key': 'dr', 'title': '성조연습 낱말', 'note': '성조 조합 25칸의 낱말입니다. 칸 이름과 낱말의 성조가 맞는지 봐 주세요.',
             'groups': [{'title': ' + '.join(TN[x] for x in c['cell'].split('-')), 'rows': [{'id': 'dr-' + h(w['th']), 'th': w['th'], 'rd': w['rd'], 'ko': w['ko']} for r in c['rounds'] for w in r['words']]} for c in cells]})
g = []
for p in sorted(glob.glob(f'{R}/assets/data/dialogues/R*/*/*.json')):
    d = json.load(open(p, encoding='utf-8'))
    g.append({'title': f"{d['id']} · {d.get('title', '')}", 'rows': [{'id': f"dg-{d['id']}-{t['num']}", 'th': t['th'], 'rd': tone(t['th']) or t.get('rd', ''), 'ko': t.get('ko', '')} for t in d['turns']]})
secs.append({'key': 'dg', 'title': '회화 전체', 'note': '앱의 회화 250편 전부입니다. 편을 눌러 펼칩니다.', 'groups': g})
json.dump(secs, open(sys.argv[1], 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
print([(s['title'], len(s['groups']), sum(len(x['rows']) for x in s['groups'])) for s in secs], os.path.getsize(sys.argv[1]))
