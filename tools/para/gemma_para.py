#!/usr/bin/env python3
"""회화 한 편씩 GB10 젬마에 보내 줄마다 바꿔 말한 문장 2개를 받는다(uk 공지 2026-12-03). 한 번에 한 편, 제한 30분, 실패하면 5분 뒤 다시(세 번까지).
  python3 tools/para/gemma_para.py [편 id ...]   → data/review/shadow/raw/<편 id>.json (있으면 건너뜀)
원문 = data/review/newconv/parsed_<묶음>.json(고친 판). 검토·저장은 tools/para/review_para.py."""
import json, sys, time, urllib.request
from pathlib import Path
R = Path(__file__).resolve().parents[2]; D = R / 'data/review/newconv'; OUT = R / 'data/review/shadow/raw'
URL = 'http://100.84.94.23:11434/api/chat'
ORDER = ['l1_rand', 'l1_sns', 'l1_text', 'l1_exch', 'l2_love1', 'l2_love2', 'l2_love3', 'l2_friend', 'l3_scene1', 'l3_scene2', 'l3_scene3']
SYS = ('You are a native Thai speaker from Bangkok helping build a Thai learning app. For each numbered line of a dialogue, write 2 paraphrases in natural spoken Bangkok Thai. '
       'Rules: same meaning, same speaker, same politeness and sentence-final particles style (if the line uses ครับ keep ครับ; if it has no polite particle, add none; keep ผม/เรา as the first-person pronoun used), '
       'similar length and difficulty (beginner level, common words), it must still fit the previous and next lines. Thai script only (no Latin letters, no romanization, no other languages). '
       'The two paraphrases must differ from the original and from each other. Reply with JSON only: {"lines":[{"n":1,"v":["...","..."]}, ...]} covering every line.')

def eps():
    for b in ORDER:
        for i, e in enumerate(json.load(open(D / f'parsed_{b}.json', encoding='utf-8')), 1):
            yield f'{b}-{i}', e

def ask(e):
    body = '\n'.join(f"{k}. {t['sp']}: {t['th']}   (meaning in Korean: {t['ko']})" for k, t in enumerate(e['lines'], 1))
    req = {'model': 'gemma4:31b-it-qat', 'stream': False, 'think': False, 'options': {'temperature': 0.7, 'num_ctx': 4096},
           'messages': [{'role': 'system', 'content': SYS}, {'role': 'user', 'content': f"Situation: {e['title']} (A is a foreign man learning Thai; B is Thai)\n\n{body}"}]}
    r = urllib.request.urlopen(urllib.request.Request(URL, json.dumps(req).encode(), {'Content-Type': 'application/json'}), timeout=1800)
    txt = json.load(r)['message']['content'].strip()
    if txt.startswith('```'): txt = txt.split('\n', 1)[1].rsplit('```', 1)[0]
    return json.loads(txt[txt.index('{'):txt.rindex('}') + 1])

def main():
    OUT.mkdir(parents=True, exist_ok=True); want = set(sys.argv[1:])
    for eid, e in eps():
        p = OUT / f'{eid}.json'
        if p.exists() or (want and eid not in want): continue
        for k in range(3):
            t0 = time.time()
            try:
                j = ask(e); assert len(j['lines']) == len(e['lines']), '줄 수'
                json.dump({'id': eid, 'para': j['lines']}, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
                print(time.strftime('%H:%M:%S'), eid, 'ok', round(time.time() - t0), '초', flush=True); break
            except Exception as x:
                print(time.strftime('%H:%M:%S'), eid, '실패', repr(x)[:160], flush=True); time.sleep(300)

if __name__ == '__main__':
    main()
