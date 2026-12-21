#!/usr/bin/env python3
"""토크버스 필수 회화 원고(초안 JSON) → 한 장짜리 열람 페이지(HTML).

  python3 tools/newdlg/tv_artifact.py            # data/review/tv/tv_th_artifact.html
한 화면에 한 편, 채팅형(화자·원문·한국어 뜻), 편 머리에 주제와 고른 까닭.
"""
import html
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
TV = ROOT / "data" / "review" / "tv"
SRC = [TV / "tv_th_draft.json", TV / "tv_th_draft_06_10.json"]
OUT = TV / "tv_th_artifact.html"

# 있던 5편은 초안에 주제·까닭 칸이 없어 여기서 채운다.
BASE = {
    "tv_01": ("숫자 0~9, 번호 주고받기", "전화번호·주문 번호처럼 숫자를 하나씩 끊어 읽는 일이 첫날부터 나온다."),
    "tv_02": ("시간 읽기", "태국어 시각은 하루를 여섯 시간씩 넷으로 나눠 읽어 숫자만 알아서는 못 읽는다."),
    "tv_03": ("요일", "약속을 잡으려면 요일 일곱 개와 「วัน…」 꼴이 먼저다."),
    "tv_04": ("돈, 값 묻기", "시장·가게에서 값을 묻고 듣는 말은 여행 첫날에 쓴다."),
    "tv_05": ("큰 숫자(만·십만·백만)", "태국어는 만(หมื่น)·십만(แสน)·백만(ล้าน)에 자리 이름이 따로 있어 한국어식으로 세면 틀린다."),
}

CSS = """
:root{
  /* 배치: 위에 편 고르는 줄, 아래는 옆으로 넘기는 한 화면 한 편. 왼쪽 상대, 오른쪽 학습자 */
  --bg:#f4f1f7; --panel:#ffffff; --ink:#221a33; --muted:#6b6280;
  --accent:#7a3fb0; --accent-soft:#eadcf6; --me:#2f6f73; --me-soft:#dcefee;
  --line:#ddd5e8; --note:#8a5a12; --note-bg:#fbf1dc;
  --f-th:'Sarabun','Noto Sans Thai',system-ui,sans-serif;
  --f-ko:'Noto Sans KR','Apple SD Gothic Neo',system-ui,sans-serif;
}
@media (prefers-color-scheme: dark){
  :root:not([data-theme="light"]){
    color-scheme:dark;
    --bg:#17131f; --panel:#221c2e; --ink:#eee8f7; --muted:#a79dbb;
    --accent:#c79bf0; --accent-soft:#3a2a52; --me:#7fd0cf; --me-soft:#1d3b3d;
    --line:#382f49; --note:#f0c877; --note-bg:#3a2f18;
  }
}
:root[data-theme="dark"]{
  color-scheme:dark;
  --bg:#17131f; --panel:#221c2e; --ink:#eee8f7; --muted:#a79dbb;
  --accent:#c79bf0; --accent-soft:#3a2a52; --me:#7fd0cf; --me-soft:#1d3b3d;
  --line:#382f49; --note:#f0c877; --note-bg:#3a2f18;
}
*{box-sizing:border-box}
html,body{height:100%;margin:0}
body{background:var(--bg);color:var(--ink);font-family:var(--f-ko);display:flex;flex-direction:column}
header.top{padding:12px 16px 8px;display:flex;flex-wrap:wrap;gap:8px 16px;align-items:center;border-bottom:1px solid var(--line)}
header.top h1{font-size:1.05rem;margin:0;font-weight:700}
nav{display:flex;gap:6px;flex-wrap:wrap;align-items:center}
nav button{font:inherit;font-size:.85rem;min-width:34px;padding:6px 8px;border-radius:8px;border:1px solid var(--line);background:var(--panel);color:var(--ink);cursor:pointer;font-variant-numeric:tabular-nums}
nav button[aria-current="true"]{background:var(--accent);border-color:var(--accent);color:var(--panel);font-weight:700}
nav button.new::after{content:"";display:inline-block;width:6px;height:6px;border-radius:50%;background:var(--me);margin-left:4px;vertical-align:middle}
nav button:focus-visible{outline:2px solid var(--accent);outline-offset:2px}
.legend{font-size:.75rem;color:var(--muted)}
.legend i{display:inline-block;width:6px;height:6px;border-radius:50%;background:var(--me);margin-right:4px;vertical-align:middle}
#deck{flex:1;min-height:0;display:flex;overflow-x:auto;scroll-snap-type:x mandatory}
#deck:focus-visible{outline:2px solid var(--accent);outline-offset:-2px}
section.ep{flex:0 0 100%;min-width:0;scroll-snap-align:start;overflow-y:auto;padding:16px}
.wrap{max-width:680px;margin:0 auto;display:flex;flex-direction:column;gap:14px;padding-bottom:32px}
.head{background:var(--panel);border:1px solid var(--line);border-radius:14px;padding:16px;display:flex;flex-direction:column;gap:8px}
.num{font-size:.75rem;color:var(--accent);font-weight:700;letter-spacing:.04em}
.head h2{margin:0;font-family:var(--f-th);font-size:1.35rem;line-height:1.35;text-wrap:balance}
.head .kt{font-size:.95rem;color:var(--muted)}
dl{margin:4px 0 0;display:grid;grid-template-columns:auto 1fr;gap:4px 12px;font-size:.88rem;line-height:1.55}
dt{color:var(--muted);white-space:nowrap}
dd{margin:0}
.chat{display:flex;flex-direction:column;gap:10px}
.row{display:flex;flex-direction:column;align-items:flex-start;gap:3px;max-width:86%}
.row.me{align-self:flex-end;align-items:flex-end}
.sp{font-size:.72rem;color:var(--muted);font-family:var(--f-th)}
.bub{background:var(--accent-soft);border-radius:4px 14px 14px 14px;padding:9px 12px}
.row.me .bub{background:var(--me-soft);border-radius:14px 4px 14px 14px}
.th{font-family:var(--f-th);font-size:1.12rem;line-height:1.55}
.ko{font-size:.86rem;color:var(--muted);line-height:1.5;margin-top:2px}
.note{font-size:.78rem;line-height:1.5;color:var(--note);background:var(--note-bg);border-radius:8px;padding:5px 9px}
.foot{font-size:.75rem;color:var(--muted)}
"""

JS = """
const deck=document.getElementById('deck'),eps=[...deck.children],btns=[...document.querySelectorAll('nav button[data-i]')];
let cur=0;
function mark(i){cur=i;btns.forEach((b,k)=>b.setAttribute('aria-current',k===i?'true':'false'))}
function go(i,smooth){i=Math.max(0,Math.min(eps.length-1,i));deck.scrollTo({left:eps[i].offsetLeft,behavior:smooth?'smooth':'auto'});mark(i);try{history.replaceState(null,'','#'+eps[i].id)}catch(e){}}
btns.forEach((b,i)=>b.addEventListener('click',()=>go(i,true)));
document.getElementById('prev').addEventListener('click',()=>go(cur-1,true));
document.getElementById('next').addEventListener('click',()=>go(cur+1,true));
addEventListener('keydown',e=>{if(e.key==='ArrowLeft')go(cur-1,true);if(e.key==='ArrowRight')go(cur+1,true)});
let t;deck.addEventListener('scroll',()=>{clearTimeout(t);t=setTimeout(()=>mark(Math.round(deck.scrollLeft/deck.clientWidth)),80)});
function fromHash(){const i=eps.findIndex(s=>'#'+s.id===location.hash);if(i>=0)go(i,false)}
addEventListener('hashchange',fromHash);fromHash();
"""


def e(s):
    return html.escape(str(s or ""), quote=True)


def main():
    eps = []
    for p in SRC:
        if p.exists():
            eps += json.loads(p.read_text())
    eps.sort(key=lambda d: d["id"])
    nav, body = [], []
    for i, d in enumerate(eps):
        n = int(d["id"].split("_")[1])
        new = n > 5
        topic = d.get("topic") or BASE.get(d["id"], ("", ""))[0]
        why = d.get("why") or BASE.get(d["id"], ("", ""))[1]
        title = d["title"].replace("필수 다이얼로그", "").replace("  ", " ").strip()
        nav.append(f'<button type="button" data-i="{i}"{" class=\"new\"" if new else ""} '
                   f'aria-current="{"true" if i == 0 else "false"}" aria-label="{n}편 {e(topic)}">{n}</button>')
        rows = []
        for l in d["lines"]:
            me = l["sp"] == d.get("learner")
            note = f'<div class="note">{e(l["note"])}</div>' if l.get("note") else ""
            rows.append(
                f'<div class="row{" me" if me else ""}"><div class="sp">{e(l["sp"])}</div>'
                f'<div class="bub"><div class="th" lang="th">{e(l["th"])}</div>'
                f'<div class="ko">{e(l["ko"])}</div></div>{note}</div>')
        body.append(
            f'<section class="ep" id="tv-{n:02d}"><div class="wrap"><div class="head">'
            f'<div class="num">{n}편 · {"새로 쓴 편" if new else "앱에 있는 편"}</div>'
            f'<h2 lang="th">{e(title)}</h2><div class="kt">{e(d.get("ko_title"))}</div>'
            f'<dl><dt>주제</dt><dd>{e(topic)}</dd><dt>고른 까닭</dt><dd>{e(why)}</dd>'
            f'<dt>장면</dt><dd>{e(d.get("scene"))}</dd></dl></div>'
            f'<div class="chat">{"".join(rows)}</div>'
            f'<div class="foot">{len(d["lines"])}줄 · {e(d.get("review"))}</div></div></section>')
    page = f"""<!DOCTYPE html>
<html lang="ko"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>태국어 필수 회화</title>
<meta name="claude:search" content="태국어 학습 앱의 토크버스 필수 회화 {len(eps)}편 원고를 한 화면에 한 편씩 보는 페이지. 번호 단추나 좌우 화살표로 편을 넘기며 채팅 모양으로 화자, 태국어 원문, 한국어 뜻, 학습 메모를 읽는다. 편 머리에 주제와 고른 까닭이 있다. Thai essential dialogues script viewer.">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@400;700&family=Sarabun:wght@400;600&display=swap">
<style>{CSS}</style></head><body>
<header class="top"><h1>태국어 필수 회화</h1>
<nav aria-label="편 고르기"><button type="button" id="prev" aria-label="앞 편">‹</button>{"".join(nav)}<button type="button" id="next" aria-label="다음 편">›</button></nav>
<span class="legend"><i></i>새로 쓴 편</span></header>
<main id="deck" tabindex="0">{"".join(body)}</main>
<script>{JS}</script></body></html>
"""
    OUT.write_text(page)
    print(OUT, len(eps), "편", len(page), "bytes")


if __name__ == "__main__":
    main()
