#!/usr/bin/python3
"""Gemini(M4 Chrome, GEMINI_CDP_PORT 기본 9226 — ssh -L 터널)에 프롬프트 파일을 보내고 답을 저장한다.
  /usr/bin/python3 tools/gemini_send.py <프롬프트> <저장>
건마다 전용 백그라운드 탭을 열고 끝나면 닫는다(새 창은 M4 화면을 가린다) — 그래서 여러 건을 동시에 돌릴 수 있다(tools/gemini_batch.py).
마지막 줄: OK <저장> | LOGOUT(구글 로그아웃 — 사용자가 M4 에서 로그인해야 함) | TIMEOUT | NOINPUT | BLOCKED(Google 로봇 확인) | NOSEND | BADMODEL <모델> | REFUSED <답 앞부분>
모델은 Pro 여야 한다(2026-11-06: 기본 Flash-Lite 는 거절·끊긴 답이 많았다 — 화면 왼쪽 아래 선택기에서 3.1 Pro). 저장 파일 첫 줄에 모델을 남긴다.
왜 전용 창인가(2026-11-06): 한 탭을 새 채팅으로 돌리면 옛 채팅이 남은 사이에 글을 넣었다가 화면이 바뀌며 글이 사라져, 질문 없이 5분을 기다리는 TIMEOUT 이 났다."""
import json, os, sys, time, urllib.request
sys.path.insert(0, '/Users/talkverse/Hanja/tools'); import grok_cdp as g
import websocket
PORT = os.environ.get('GEMINI_CDP_PORT', '9226'); g.PORT = PORT; g.BASE = 'http://127.0.0.1:' + PORT
src, dst = sys.argv[1], sys.argv[2]
ANS = "[...document.querySelectorAll('model-response')].map(e=>{const out=[];e.querySelectorAll('p,li,h1,h2,h3,h4,td,th,pre').forEach(x=>{if(!x.querySelector('p,li'))out.push(x.textContent.trim())});return out.join(String.fromCharCode(10))})"   # zh 12-14: innerText 는 백그라운드 탭에서 첫 단락만 나옴
BOX = "document.querySelector('rich-textarea .ql-editor, div[contenteditable=true]')"
BUSY = "!!document.querySelector('button[aria-label*=\"중지\"], button[aria-label*=\"Stop\"]')"
SEND = "(()=>{const b=document.querySelector('button.send-button, button[aria-label*=\"보내기\"], button[aria-label*=\"Send\"]');if(b)b.click()})()"
MODEL = "[...document.querySelectorAll('button')].map(b=>{const l=b.getAttribute('aria-label')||'';return l.includes('모드 선택')?(l+' '+b.innerText.trim()):b.innerText.trim()}).filter(t=>/Flash|Pro|Argon|Neon|Hydrogen|Carbon|카본|모드 선택/.test(t))[0]||''"  # 2026-11-23 새 화면: 단추 「모드 선택 …」, 글자 「Neon」(= 심층 분석 4)


def browser(method, **params):
    v = json.load(urllib.request.urlopen(g.BASE + '/json/version'))['webSocketDebuggerUrl']
    ws = websocket.create_connection(v.replace(':9222/', ':' + PORT + '/').replace('localhost', '127.0.0.1'), timeout=30, suppress_origin=True)
    ws.send(json.dumps({'id': 1, 'method': method, 'params': params}))
    while True:
        m = json.loads(ws.recv())
        if m.get('id') == 1:
            ws.close(); return m.get('result', m)


def run(c):
    for _ in range(40):  # 입력창·모델 단추가 뜰 때까지
        time.sleep(0.5)
        model = (c.ev(MODEL) or '').strip()
        if model and c.ev("!!" + BOX): break
    else:
        return 'BLOCKED' if 'google.com/sorry' in (c.ev('location.href') or '') else 'NOINPUT'
    # 로그인 판정(uk 11-23): 계정 단추가 있고 「로그인」 단추가 0개일 때만. 로그아웃이면 재시도 없이 멈춘다(gemini_batch 가 LOGOUT 에서 전부 멈춤)
    if c.ev("[...document.querySelectorAll('a,button')].filter(e=>/^(로그인|Sign in)$/.test((e.innerText||'').trim())).length") or not c.ev("[...document.querySelectorAll('a,button')].some(e=>/Google 계정|Google Account|계정:|Account:/.test(e.getAttribute('aria-label')||'')||/SignOutOptions|myaccount/.test(e.getAttribute('href')||''))"):
        return 'LOGOUT'
    AUTO = os.environ.get('GEMINI_AUTO') == '1'   # 사용자 2026-11-25 「심층 분석 안해도 충분히 분석해줘」 — 구독이 없어 「심층 분석」이 안 골라질 때 자동 모드 그대로 보낸다(고르려 들면 결제 안내 창이 뜬다)
    if not AUTO and ('Lite' in model or ('모드 선택' in model and not any(k in model for k in ('심층 분석', 'Neon')))):  # 검수는 Pro / 새 화면은 「심층 분석」 — 이 탭에서 고른다(한도면 안 골라져 BADMODEL)
        c.ev("[...document.querySelectorAll('button')].find(b=>(b.getAttribute('aria-label')||'').includes('모드 선택')||(/Flash|Pro|Argon/.test(b.innerText.trim())&&b.innerText.length<20))?.click()"); time.sleep(2)
        c.ev("[...document.querySelectorAll('[role=menuitem],[role=option],[role=menuitemradio],.mat-mdc-menu-item')].find(e=>(/심층 분석/.test(e.innerText)||(/Pro/.test(e.innerText)&&!/Flash/.test(e.innerText)))&&!/한도/.test(e.innerText))?.click()"); time.sleep(2)
        model = (c.ev(MODEL) or '').strip()
    if not AUTO and ('Lite' in model or ('모드 선택' in model and not any(k in model for k in ('심층 분석', 'Neon')))): return 'BADMODEL ' + model
    if not AUTO and 'Lite' in model: return 'BADMODEL ' + model
    c.ev(BOX + ".focus()")
    c.call('Input.insertText', text=open(src, encoding='utf-8').read().strip()); time.sleep(1)
    for _ in range(5):
        c.ev(SEND); time.sleep(3)
        if c.ev("document.querySelectorAll('user-query').length"): break
    else:
        return 'NOSEND'
    last, stable, blank = '', 0, 0
    for k in range(60):
        time.sleep(5)
        path = c.ev('location.pathname') or ''
        busy = c.ev(BUSY)
        els = [x for x in (c.ev(ANS) or []) if len(x.strip()) > 40]
        cur = els[-1] if els else ''
        # 생성이 끝났는데 본문이 비면 바로 새로 고친다. 채팅 주소(/app/…)가 생기기 전에 고치면 채팅이 사라진다.
        blank = blank + 1 if not busy and not cur and '/app/' in path else 0
        if blank >= 2:
            blank = 0; c.call('Page.reload'); time.sleep(6); continue
        if cur and cur == last and not busy:
            stable += 1
            # 항목(①~⑤)이 다 나오기 전에 글이 잠깐 멈추는 일이 잦다 — 덜 찬 답은 30초 더 지켜본다(2026-11-28)
            full = os.environ.get('GEMINI_RAW') == '1' or sum(m in cur for m in '①②③④⑤') >= 5 or ('[m]' in cur and '[f]' in cur)
            if stable >= (int(os.environ.get('GEMINI_STABLE', '2')) if full else 8): break   # GEMINI_STABLE: 긴 답이 중간에 잠깐 멈출 때 잘리지 않게 늘린다
        else: stable = 0
        last = cur
    if not last:
        return 'TIMEOUT %s q %s r %s' % (c.ev('location.pathname'), c.ev("document.querySelectorAll('user-query').length"), c.ev("document.querySelectorAll('model-response').length"))
    # 40초 동안 더 늘지 않은 긴 답은 항목 번호를 다르게 달았을 뿐 다 쓴 답이다 — 그대로 받는다(2026-11-29)
    if os.environ.get('GEMINI_RAW') != '1' and sum(m in last for m in '①②③④⑤') < 5 and not ('[m]' in last and '[f]' in last) and not (stable >= 8 and len(last) > 400 and '①' in last):   # GEMINI_RAW=1: 꼴을 따지지 않고 그대로 저장(문장 다시 쓰기)  # 검수 항목(또는 북부 재작성 [m]·[f])이 없는 답은 저장하지 않는다
        return 'REFUSED ' + last.strip()[:60].replace('\n', ' ')
    open(dst, 'w', encoding='utf-8').write(f'<!-- Gemini 모델: {model} -->\n' + last.strip() + '\n')
    return 'OK ' + dst


tid = browser('Target.createTarget', url='https://gemini.google.com/app', background=True)['targetId']
try:
    r = run(g.CDP({'webSocketDebuggerUrl': f'ws://127.0.0.1:{PORT}/devtools/page/{tid}'}))
finally:
    urllib.request.urlopen(g.BASE + '/json/close/' + tid).read()
print(r); sys.exit(0 if r.startswith('OK') else 1)
