#!/usr/bin/env python3
"""진행률 페이지(레벨별 회화·낱말, 회화별 절벽구간 낱말 커버율) → HTML(아티팩트로 올린다). 분류·집계만 — 회화 파일과 앱은 바꾸지 않는다.
  ~/venvs/th/bin/python tools/progress_th.py corpus/analysis_th_tiers.csv <out.html>
구간 = 사용자 확정 2026-12-01·02(L0 1~106 · L1 ~419 · L2 ~661 · L3 ~1,139 · L4 ~1,423, 붙은 말은 풀어서 셈). 옛 회화 남길 기준·목표 95% = uk 공지 12-02."""
import collections, datetime, glob, html, json, re, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import cliff_analysis as ca

ROOT = Path(__file__).resolve().parents[1]
e = html.escape
LV = ['L0', 'L1', 'L2', 'L3', 'L4']
MERGE = {'culture': 'friends', 'chat': 'friends', 'study': 'work', 'survival': 'life'}
DK = {'travel': '여행', 'life': '생활', 'love': '연애', 'friends': '친구·문화', 'work': '일·공부'}
GOAL = {'L0': ('화자들이 가장 많이 쓰는 문장', '자주 쓰는 문장'), 'L1': ('챗으로 갈 수 있는 교두보', '짧은 채팅(8줄)'), 'L2': ('친구를 만들 수 있는 교두보', '연애 위주의 긴 채팅·대화(8~12줄)'),
        'L3': ('일상 회화 가능', '장면 회화'), 'L4': ('원하는 분야의 이야기 가능', '다섯 주제로 나눔')}
PCT = 95
FEAT = '''<h3>구간별 특징</h3><div class="scroll"><table><thead><tr><th>구간</th><th style="text-align:left">성격</th><th style="text-align:left">어떤 낱말인가</th><th style="text-align:left">보기</th></tr></thead><tbody>
<tr><td>L0A</td><td class="tx">말의 뼈대</td><td class="tx">부정·의문·대답, 말끝(ครับ·ค่ะ·นะ), 호칭과 대명사, 문장을 잇는 말. 거의 다 한 음절입니다.</td><td class="tx">ไม่ · ได้ · อะไร · ครับ · นะ · พี่ · แล้ว</td></tr>
<tr><td>L0B</td><td class="tx">뼈대 마무리</td><td class="tx">부탁·금지를 말하는 틀과 가족, 집. 여기까지가 「자주 쓰는 문장」으로 배우는 범위입니다.</td><td class="tx">อย่า · ช่วย · หน่อย · ยังไง · พ่อ · บ้าน · กลับ</td></tr>
<tr><td>L1</td><td class="tx">기본 동사·형용사</td><td class="tx">자주 하는 동작, 시간·수, 맞장구와 말끝의 변형. 채팅에서 바로 쓰는 낱말입니다.</td><td class="tx">จริง · เวลา · ทุก · เร็ว · โอเค · ตาม · น้ำ · โอกาส</td></tr>
<tr><td>L2</td><td class="tx">사람 사이의 말</td><td class="tx">바람·생각·조심 같은 마음을 말하는 동사, 가족 호칭, 하루의 때.</td><td class="tx">หวัง · นึก · ระวัง · พัก · อ่าน · เช้า · ตั้งใจ · อายุ</td></tr>
<tr><td>L3</td><td class="tx">장면의 낱말</td><td class="tx">일터·가게·관공서에서 쓰는 말, 생김새와 상태, 이유를 대는 말.</td><td class="tx">เจ้าหน้าที่ · เหตุผล · ยิ้ม · อ้วน · ปฏิเสธ · รายงาน · สถานการณ์</td></tr>
<tr><td>L4</td><td class="tx">주제의 낱말</td><td class="tx">먹고 마시는 것, 병원, 감정의 결을 가르는 말처럼 주제가 정해져야 나오는 낱말.</td><td class="tx">เบียร์ · อิจฉา · กอด · ยืนยัน · คนไข้ · พอใจ · พัฒนา</td></tr>
</tbody></table></div>'''
TOTAL = {'L1': 30, 'L2': 30, 'L3': 40}   # 옛 + 새 합쳐 100편쯤(사용자 2026-12-02, th 창 「옛과 새거를 합쳐서 100개정도」) — 새로 쓸 편 수 = 이 수 − 남긴 옛 회화


def main(src, dst):
    A = ca.main(src, None)
    words, E, M, drop, FQ = A['words'], A['ends'], A['M'], A['drop'], A['f']
    end = {'L0': E[1], 'L1': E[2], 'L2': E[3], 'L3': E[4], 'L4': E[5]}          # L0 = L0A+L0B
    rank = {w: i + 1 for i, w in enumerate(words)}
    band = lambda r: next((l for l in LV if r and r <= end[l]), '밖')
    eps = []
    for p in sorted(glob.glob(str(ROOT / 'assets/data/dialogues/R*/*/*.json'))):
        d = json.load(open(p, encoding='utf-8'))
        tk = [w for t in d.get('turns', []) for x in ca.toks(t.get('th', '')) for w in ca.SPLIT.get(x, [x])]
        if not tk:
            continue
        b = [band(rank.get(w, 0)) for w in tk]; n = len(tk)
        types = {w: band(rank.get(w, 0)) for w in tk}
        lvl = 'L4'
        for i, l in enumerate(LV[1:4], 1):           # 남길 기준: 그 레벨까지 낱말 90%↑ + 레벨 밖 낱말 4종 이하 + 그 구간 낱말 L2 3종·L3 4종 이상
            inl = set(LV[:i + 1])
            if (sum(x in inl for x in b) / n >= 0.9 and sum(1 for v in types.values() if v not in inl) <= 4
                    and sum(1 for v in types.values() if v == l) >= {'L1': 0, 'L2': 3, 'L3': 4}[l]):
                lvl = l; break
        dom = d.get('island') or (d.get('domain') or ['life'])[0]
        eps.append({'id': d['id'], 'title': d.get('title', d['id']), 'old': d.get('region', ''), 'lv': lvl, 'dom': MERGE.get(dom, dom), 'n': n, 'turns': len(d.get('turns', [])),
                    'share': [sum(x == k for x in b) / n * 100 for k in LV + ['밖']], 'types': set(types)})
    D = collections.Counter(x['lv'] for x in eps)
    NEW = {l: max(TOTAL[l] - D[l], 0) for l in TOTAL}
    seen = {l: set().union(*[x['types'] for x in eps if x['lv'] == l] or [set()]) for l in LV}
    l0p = ROOT / 'data/review/l0/th_l0_draft.json'; l0n = 0     # L0 「자주 쓰는 문장」 초안(검수 전)
    if l0p.exists():
        for st in json.load(open(l0p, encoding='utf-8'))['sets']:
            for x in st['sentences']:
                l0n += 1; seen['L0'] = seen.get('L0', set()) | {w for t in ca.toks(x['th']) for w in ca.SPLIT.get(t, [t])}
    seen.setdefault('L0', set())
    allseen = set().union(*seen.values()); cum = set(); WS = {}
    prev = 0
    for l in LV:
        ws = words[prev:end[l]]; prev = end[l]; learn = [w for w in ws if w not in drop]; cum |= seen.get(l, set())
        WS[l] = dict(total=len(ws), learn=len(learn), ex=len(ws) - len(learn), upto=sum(w in cum for w in learn), any=sum(w in allseen for w in learn))
    meter = lambda a, b, c: f'<div class="mt"><span class="{c}" style="width:{(a / b * 100 if b else 0):.0f}%"></span></div><span class="mv">{a:,}/{b:,} · {(a / b * 100 if b else 0):.0f}%</span>'
    col = {'L0': 'c0', 'L1': 'c1', 'L2': 'c2', 'L3': 'c3', 'L4': 'c4', '밖': 'cx'}
    dot = lambda l: f'<span class="dot {col[l]}"></span>'
    rng = {l: (f'1~{end[l]:,}위' if l == 'L0' else f'~{end[l]:,}위') for l in LV}
    dr = ''
    for l in LV:
        g = GOAL[l]
        have = (f'문장 {l0n}개<span class="sub">앱에 넣음 · 검수 전</span>' if l0n else '문장 0개 — 아직 없음') if l == 'L0' else f'{D[l]}편<span class="sub">옛 {D[l]} · 새 0</span>'
        new = meter(0, NEW[l], col[l]) if l in NEW else '—'
        note = ('앱에 넣었습니다(검수 없이 바로 게시). 음성은 만들기 전이라 기기 음성으로 읽습니다' if l == 'L0' else '옛 회화 가운데 낱말 기준에 드는 편' if l != 'L4' else ' · '.join(f'{nm} {sum(x["lv"] == "L4" and x["dom"] == k for x in eps)}' for k, nm in DK.items()))
        dr += f'<tr><th>{dot(l)}{l}</th><td class="tx">{g[0]}</td><td class="tx">{g[1]}</td><td>{have}</td><td class="m">{new}</td></tr>'
    wr = ''
    for l in LV:
        now_n = f'문장 {l0n}개' if l == 'L0' else f'{D[l]}편'
        plan = now_n if l == 'L0' else (f'{D[l]}편<span class="sub">그대로</span>' if l == 'L4' else f'{D[l] + NEW[l]}편<span class="sub">옛 {D[l]} + 새 {NEW[l]}</span>')
        w = WS[l]; goal = round(w['learn'] * PCT / 100); left = max(goal - w['upto'], 0)
        if l == 'L4':   # L4 는 주제별로 골라 배우는 단계라 낱말 목표를 두지 않는다
            wr += (f'<tr><th>{dot(l)}{l}</th><td>{now_n}</td><td>{plan}</td><td>{w["learn"]:,}</td><td>{w["ex"]}</td><td>—</td><td class="m"><span class="mv">{w["upto"]}개 · 목표 없음</span></td><td>—</td><td class="m">{meter(w["any"], w["learn"], col[l])}</td></tr>')
            continue
        wr += (f'<tr><th>{dot(l)}{l}</th><td>{now_n}</td><td>{plan}</td><td>{w["learn"]:,}</td><td>{w["ex"]}</td><td>{goal:,}</td>'
               f'<td class="m">{meter(w["upto"], goal, col[l])}</td><td>{left:,}</td><td class="m">{meter(w["any"], w["learn"], col[l])}</td></tr>')

    def eprow(x):
        bar = ''.join(f'<span class="{col[k]}" style="width:{v:.1f}%" title="{k} {v:.0f}%"></span>' for k, v in zip(LV + ['밖'], x['share']) if v > 0)
        return (f'<tr><th>{e(x["title"])}<span class="sub">{x["turns"]}줄 · 낱말 {x["n"]}개 · 옛 {x["old"]}</span></th><td class="bw"><div class="sb">{bar}</div></td>'
                + ''.join(f'<td>{v:.0f}</td>' for v in x['share']) + '</tr>')
    TH = '<thead><tr><th>편</th><th style="text-align:left">낱말이 속한 구간</th><th>L0</th><th>L1</th><th>L2</th><th>L3</th><th>밖</th></tr></thead>'
    tbl = lambda xs: f'<div class="tw"><table class="ep">{TH}<tbody>{"".join(eprow(x) for x in sorted(xs, key=lambda z: z["share"][4]))}</tbody></table></div>'
    secs = ''
    for l in LV[1:] + ['L4']:
        xs = [x for x in eps if x['lv'] == l]
        if l != 'L4':
            secs += f'<details class="lv"><summary>{dot(l)}<b>{l} 회화</b><span class="sm">{len(xs)}편</span></summary>{tbl(xs) if xs else ""}</details>'
            continue
        inner = ''.join(f'<details class="lv in"><summary><b>{nm}</b><span class="sm">{len(y)}편</span></summary>{tbl(y)}</details>'
                        for k, nm in DK.items() for y in [[x for x in xs if x['dom'] == k]] if y)
        secs += f'<details class="lv" open><summary>{dot(l)}<b>{l} 회화</b><span class="sm">{len(xs)}편</span></summary>{inner}</details>'
    legend = '<div class="leg">' + ''.join(f'<span>{dot(k)}{k if k != "밖" else "학습범위 밖·이름"}</span>' for k in LV + ['밖']) + '</div>'
    now = datetime.datetime.now().strftime('%Y년 %-m월 %-d일 %H:%M')
    kept = sum(D[l] for l in LV[1:4])
    page = f'''<title>태국어 진행률</title>
<meta name="claude:viewport-fit-sides" content="cover">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@400;500;700&family=Noto+Sans+Thai:wght@400;600&display=swap">
<style>
/* 배치: 한 단 보고서 — 요약 → 레벨 뜻·회화 → 낱말 목표 → 절벽구간 표 → 그래프 → 낱말 목록 */
:root{{--bg:#f7f8fa;--surface:#fff;--ink:#191c22;--mut:#5f6672;--line:#dfe3ea;--c0:#d9363e;--c0b:#e07a1c;--c1:#b58a00;--c2:#1f8a6b;--c3:#2f6fb5;--c4:#7a55b8;--cx:#7d8a94;--sans:"Noto Sans KR","Noto Sans Thai",system-ui,sans-serif}}
@media (prefers-color-scheme:dark){{:root:not([data-theme="light"]){{--bg:#14161a;--surface:#1c1f25;--ink:#eceef2;--mut:#9aa2b0;--line:#30353f;--c0:#f0646b;--c0b:#f09a4a;--c1:#d9b23a;--c2:#4fc3a0;--c3:#6aa5e6;--c4:#ab8be6;--cx:#93a1ab;color-scheme:dark}}}}
:root[data-theme="dark"]{{--bg:#14161a;--surface:#1c1f25;--ink:#eceef2;--mut:#9aa2b0;--line:#30353f;--c0:#f0646b;--c0b:#f09a4a;--c1:#d9b23a;--c2:#4fc3a0;--c3:#6aa5e6;--c4:#ab8be6;--cx:#93a1ab;color-scheme:dark}}
body{{background:var(--bg);color:var(--ink);font-family:var(--sans);font-size:15px;line-height:1.65}}
main{{max-width:940px;margin:0 auto;padding-block:28px 56px;padding-left:max(16px,env(safe-area-inset-left,0px));padding-right:max(16px,env(safe-area-inset-right,0px));display:flex;flex-direction:column;gap:30px}}
h1{{font-size:26px;margin:0 0 8px;font-weight:700}}h2{{font-size:18px;margin:0 0 10px;font-weight:700}}p{{margin:0;max-width:68ch}}.mut{{color:var(--mut);font-size:13.5px}}
section{{min-width:0}}.tw{{overflow-x:auto;background:var(--surface);border:1px solid var(--line);border-radius:8px}}
table{{border-collapse:collapse;width:100%;font-size:13.5px;font-variant-numeric:tabular-nums}}th,td{{padding:8px 10px;text-align:right;border-bottom:1px solid var(--line);white-space:nowrap}}
thead th{{font-weight:500;color:var(--mut);font-size:12px;white-space:normal}}tbody th,thead th:first-child{{text-align:left}}tr:last-child>*{{border-bottom:0}}td.tx{{text-align:left;white-space:normal;min-width:150px}}
.dot{{display:inline-block;width:10px;height:10px;border-radius:2px;margin-right:6px}}.c0{{background:var(--c0)}}.c1{{background:var(--c1)}}.c2{{background:var(--c2)}}.c3{{background:var(--c3)}}.c4{{background:var(--c4)}}.cx{{background:var(--cx)}}.c0b{{background:var(--c0b)}}
.fig{{background:var(--surface);border:1px solid var(--line);border-radius:8px;padding:12px}}.fig svg{{width:100%;height:auto;display:block}}.g{{stroke:var(--line);stroke-width:1}}.cut{{stroke:var(--ink);stroke-width:1;stroke-dasharray:3 3}}.ax{{fill:var(--mut);font-size:11px;font-family:var(--sans)}}
.mt{{display:inline-block;width:70px;height:8px;border-radius:4px;background:var(--line);overflow:hidden;vertical-align:middle;margin-right:6px}}.mt span{{display:block;height:100%}}.mv{{font-size:12px;color:var(--mut)}}td.m{{text-align:left}}
.sb{{display:flex;gap:2px;height:12px;border-radius:3px;overflow:hidden;min-width:160px}}.sb span{{display:block;height:100%}}td.bw{{width:38%;min-width:170px}}
table.ep tbody th{{font-weight:500;white-space:normal;min-width:150px}}.sub{{display:block;font-size:11px;color:var(--mut);font-weight:400}}
details.lv{{background:var(--surface);border:1px solid var(--line);border-radius:8px;margin-top:8px}}details.in{{margin:0 10px 8px;background:transparent}}details.lv .tw{{border:0;border-top:1px solid var(--line);border-radius:0}}
summary{{cursor:pointer;padding:10px 14px;display:flex;gap:8px;align-items:center}}summary:focus-visible{{outline:2px solid var(--c2);outline-offset:2px}}.sm{{color:var(--mut);font-size:13px}}
.leg{{display:flex;flex-wrap:wrap;gap:14px;font-size:12.5px;color:var(--mut);margin-top:8px}}
/* 절벽구간 부분(.cl) */
:root{{--muted:var(--mut);--grid:var(--line);--series:var(--c2);--cut:var(--mut);--mark:#0f9d6b;--thai:"Noto Sans Thai","Noto Sans KR",sans-serif;--mono:ui-monospace,monospace}}
.cl{{display:flex;flex-direction:column;gap:30px}}.cl section{{display:flex;flex-direction:column;gap:10px}}.cl h3{{font-size:14px;margin:8px 0 2px}}.cl .sub{{display:block;color:var(--mut);font-size:13px}}
.cl .scroll{{overflow-x:auto;background:var(--surface);border:1px solid var(--line);border-radius:8px}}.cl td:first-child,.cl th:first-child{{text-align:left;font-weight:700}}.cl tr.out td{{color:var(--mut);font-weight:400}}
.cl ul{{margin:0;padding-left:20px;max-width:68ch;font-size:13.5px}}.cl li{{margin:3px 0}}
.chart{{background:var(--surface);border:1px solid var(--line);border-radius:8px;padding:14px 12px 8px;position:relative}}.chart svg{{display:block;width:100%;height:auto;touch-action:pan-y}}
.tip{{position:absolute;pointer-events:none;background:var(--ink);color:var(--bg);font-size:12px;line-height:1.45;padding:6px 9px;border-radius:6px;white-space:nowrap}}
.cl details{{background:var(--surface);border:1px solid var(--line);border-radius:8px}}.cl summary{{font-weight:700;flex-wrap:wrap}}.cl summary span{{font-weight:400;color:var(--mut);font-size:13px}}
.words{{display:grid;grid-template-columns:repeat(auto-fill,minmax(210px,1fr));gap:0 18px;padding:4px 14px 14px;font-size:13px}}
.w{{display:grid;grid-template-columns:42px minmax(0,auto) minmax(0,1fr);gap:8px;padding:3px 0;border-bottom:1px solid var(--line);align-items:baseline}}
.w i{{font-style:normal;font-family:var(--mono);font-size:11px;color:var(--mut)}}.w b{{font-family:var(--thai);font-weight:600}}.w b.in::after{{content:"●";color:var(--mark);font-size:8px;margin-left:4px;vertical-align:middle}}
.w b.frag{{color:var(--mut);font-weight:400}}.w span{{color:var(--mut);overflow-wrap:anywhere}}.w em{{font-style:normal;color:var(--ink)}}.legend{{font-size:12.5px;color:var(--mut)}}.legend b{{color:var(--mark)}}
</style>
<main>
<header><h1>태국어 진행률</h1>
<p class="mut">{now} 기준입니다. 확정한 절벽구간(L0 1~{end["L0"]}위 · L1 ~{end["L1"]}위 · L2 ~{end["L2"]}위 · L3 ~{end["L3"]:,}위 · L4 ~{end["L4"]:,}위)으로 지금 있는 회화 {len(eps)}편과 낱말이 어디까지 됐는지 정리했습니다. 분류만 한 것이고 앱과 회화 파일은 바꾸지 않았습니다.</p></header>
<section><h2>레벨의 뜻과 회화 목표</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th style="text-align:left">뜻</th><th style="text-align:left">형식</th><th>지금 있는 것</th><th style="text-align:left">새로 쓰는 회화 / 목표</th></tr></thead><tbody>{dr}</tbody></table></div>
<p class="mut" style="margin-top:10px">옛 회화 {len(eps)}편은 장면을 먼저 정하고 쓴 것입니다. 그 가운데 {kept}편만 낱말 기준에 들어 L1~L3에 남고, 나머지 {D["L4"]}편은 L4로 넘겨 주제 다섯으로 나눴습니다. 남길 기준은 그 레벨까지의 낱말이 90% 이상이고, 레벨 밖 낱말이 4종류 이하이며, 그 레벨 구간 낱말을 L2는 3종류 이상, L3는 4종류 이상 쓰는 것입니다. 형식(채팅인지, 줄 수)은 보지 않았습니다. L4 {D["L4"]}편은 {" · ".join(f"{nm} {sum(x['lv'] == 'L4' and x['dom'] == k for x in eps)}" for k, nm in DK.items())}편입니다. L1~L3의 나머지는 절벽구간 낱말에 맞춰 새로 씁니다. L1~L3은 옛 회화와 새 회화를 합쳐 100편쯤(L1 {TOTAL["L1"]} · L2 {TOTAL["L2"]} · L3 {TOTAL["L3"]})으로 잡았습니다. 그래서 새로 쓸 편 수는 L1 {NEW["L1"]} · L2 {NEW["L2"]} · L3 {NEW["L3"]}편, 모두 {sum(NEW.values())}편이고 아직 한 편도 쓰지 않았습니다. 이 수는 기준일 뿐이라 조금 적거나 많아도 됩니다. 다 쓰면 L1 {D["L1"] + NEW["L1"]} · L2 {D["L2"] + NEW["L2"]} · L3 {D["L3"] + NEW["L3"]} · L4 {D["L4"]}편, 모두 {len(eps) + sum(NEW.values())}편이 됩니다.</p></section>
<section><h2>레벨별 낱말 목표</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th>회화 편 수(지금)</th><th>회화 편 수(예정)</th><th>학습 낱말</th><th>제외</th><th>목표({PCT}%)</th><th style="text-align:left">그 레벨까지 배우면서 만나는 낱말 / 목표</th><th>더 넣을 낱말</th><th style="text-align:left">전체 회화 어디에든 나오는 낱말</th></tr></thead><tbody>{wr}</tbody></table></div>
<p class="mut" style="margin-top:10px">「그 레벨까지 배우면서 만나는 낱말」은 그 레벨까지의 회화를 모두 공부한 사람이 그 레벨 낱말 가운데 한 번이라도 본 수입니다. L0는 「자주 쓰는 문장」(남자판·여자판)으로 잰 값입니다. L4는 주제별로 골라 배우는 단계라 낱말 목표가 없습니다. 「제외」는 거친 말이라 가르치지 않는 낱말입니다. 두 낱말이 붙은 말은 풀어서 셌습니다.</p></section>
</main>'''
    # 리뷰 진행률(사용자 2026-12-02 「진행률 아티팩트에 리뷰진행률도 올려 아티팩트 링크도」)
    NC = ROOT / 'data/review/newconv'
    BL = {'L1': ['l1_rand', 'l1_sns', 'l1_text', 'l1_exch'], 'L2': ['l2_love1', 'l2_love2', 'l2_love3', 'l2_friend'], 'L3': ['l3_scene1', 'l3_scene2', 'l3_scene3']}
    ld = lambda f, d: json.load(open(NC / f, encoding='utf-8')) if (NC / f).exists() else d
    shown, done = set(ld('shown.json', [])), set(ld('reviewed.json', []))
    rv = ''; tot = [0] * 5
    for l in ('L1', 'L2', 'L3'):
        got = {b: len(ld(f'parsed_{b}.json', [])) for b in BL[l]}
        v = [NEW[l], sum(got.values()), sum(n for b, n in got.items() if (NC / f'edit/{b}.md').exists()), sum(1 for x in shown if x.rsplit('-', 1)[0] in BL[l]), sum(1 for x in done if x.rsplit('-', 1)[0] in BL[l])]
        tot = [a + b for a, b in zip(tot, v)]
        rv += f'<tr><th>{dot(l)}{l}</th><td>{v[0]}편</td><td>{v[1]}편</td><td>{v[2]}편</td><td>{v[3]}편</td><td class="m">{meter(v[4], v[0], col[l])}</td><td>0편</td></tr>'
    rv += f'<tr><th>합계</th><td>{tot[0]}편</td><td>{tot[1]}편</td><td>{tot[2]}편</td><td>{tot[3]}편</td><td class="m"><span class="mv">{tot[4]}/{tot[0]}</span></td><td>0편</td></tr>'
    LINKS = [('태국어 새 회화 리뷰', 'https://claude.ai/artifact/AHfZs37G3MUJJje5KjeUTX', '새로 쓴 회화를 10편씩 보고 메모를 남기는 곳'),
             ('태국어 성조 리뷰', 'https://claude.ai/artifact/C13T3bJ9ZJ1ZRYNgSeFJcu', 'L0 문장 · 독음이 달라진 줄 · 성조연습 낱말 · 회화 전체의 독음과 성조'),
             ('태국어 성조 빨리 읽기', 'https://claude.ai/artifact/4eQjtNSdCgbkBz1VxGF3Mj', '성조를 가장 빨리 판단하는 법')]
    lk = ''.join(f'<li><a href="{u}" style="color:var(--c3)">{e(t)}</a> — {e(d)}<br><span class="mut">{u}</span></li>' for t, u, d in LINKS)
    review = (f'<section><h2>새 회화 리뷰 진행</h2><div class="tw"><table><thead><tr><th>레벨</th><th>새로 쓸 편</th><th>초안 받음</th><th>고쳐 씀</th><th>리뷰에 올림</th><th style="text-align:left">리뷰 끝 / 새로 쓸 편</th><th>앱에 넣음</th></tr></thead><tbody>{rv}</tbody></table></div>'
              f'<p class="mut" style="margin-top:10px">초안은 Grok 이 쓰고 Claude 가 고쳐 씁니다. 리뷰 페이지에는 아직 안 본 편만 10편씩 올리고, 메모가 없는 편은 이상 없음으로 봅니다. 「리뷰 끝」은 리뷰 메모를 반영한 편 수입니다. 앱에는 리뷰가 끝난 편만 넣습니다. L0 「자주 쓰는 문장」 {l0n}개는 리뷰 없이 바로 앱에 넣었고, 독음과 성조는 성조 리뷰 페이지에서 볼 수 있습니다.</p>'
              f'<h3 style="font-size:14px;margin:14px 0 4px">리뷰 페이지</h3><ul style="margin:0;padding-left:20px;font-size:14px">{lk}</ul></section>')
    page = page.replace('<section><h2>레벨별 낱말 목표</h2>', review + '<section><h2>레벨별 낱말 목표</h2>')
    # 한 페이지로(uk 공지 12-02 「아티팩트는 언어마다 한 개」): 절벽구간 페이지(tools/cliff_analysis.html)의 표·그래프·목록을 뒤에 붙인다. 자료는 cliff_th.json(같이 올림).
    c = open(ROOT / 'tools/cliff_analysis.html', encoding='utf-8').read()
    body = c[c.index('<main>') + 6:c.index('</main>')]; script = c[c.index('<script>'):]
    sec = ['<section' + x for x in body.split('<section')[1:]]          # 합친 안 · 그래프 · 회화 · 낱말 · 계산법
    lead = '<p id="lead" class="mut" style="margin-bottom:10px"></p>'
    s4 = sec[0].replace('<h2>합친 안</h2>', '<h2>구간 — L0 · L1 · L2 · L3 · L4</h2>' + lead) + FEAT + sec[4].replace('<h2>계산법과 한계</h2>', '<h3>끊는 법과 한계</h3>')
    g = sec[1].replace('<h2>누적 그래프</h2>', '').replace('<div><h3>① L0 포함 — 전체 누적</h3>', '<div><h2>그래프 1 — L0 포함, 전체 낱말로</h2>').replace('<div><h3>② L0 제외 — 나머지를 100%로</h3>', '<div><h2>그래프 2 — L0 제외, 남은 낱말로</h2>').replace('<div><h3>③ L0·L1 제외 — 나머지를 100%로</h3>', '<div><h2>그래프 3 — L0 · L1 제외, 남은 낱말로</h2>').replace('「그 외」', '「학습범위 밖」')
    XM = 3000   # 그래프는 3,000 낱말까지, 모양·색은 vi 페이지와 같게(구간별 색 띠 + 끊는 자리 점선 + 「순위 · %」)

    def chart(x0, cuts, cols, lab):
        base = sum(FQ[x0:]); cum = []; t_ = 0
        for x in FQ[x0:XM]:
            t_ += x; cum.append(t_ / base * 100)
        Wd, H, l, r, t, b = 720, 300, 44, 14, 16, 34; pw = Wd - l - r; ph = H - t - b
        X = lambda rk: l + (rk - x0) / (XM - x0) * pw; Y = lambda q: t + ph - q / 100 * ph
        o = f'<svg viewBox="0 0 {Wd} {H}" role="img" aria-label="{lab}">'
        for q in (0, 20, 40, 60, 80, 100):
            o += f'<line x1="{l}" x2="{Wd - r}" y1="{Y(q):.1f}" y2="{Y(q):.1f}" class="g"/><text x="{l - 6}" y="{Y(q) + 4:.1f}" class="ax" text-anchor="end">{q}%</text>'
        prev = x0
        for i, c in enumerate(cuts + [XM]):
            pts = [(X(prev), Y(0))] + [(X(k), Y(cum[k - x0 - 1] if k > x0 else 0)) for k in range(prev, c + 1, 2)] + [(X(c), Y(cum[c - x0 - 1])), (X(c), Y(0))]
            o += f'<polygon points="{" ".join(f"{a:.1f},{q:.1f}" for a, q in pts)}" fill="var(--{cols[i]})" opacity=".8"/>'
            if i < len(cuts):
                up = 22 + 14 * (i % 2)      # 끊는 자리가 가까울 때 글자가 겹치지 않게 번갈아 올림
                o += f'<line x1="{X(c):.1f}" x2="{X(c):.1f}" y1="{Y(cum[c - x0 - 1]) - up:.1f}" y2="{Y(0):.1f}" class="cut"/><text x="{X(c):.1f}" y="{Y(cum[c - x0 - 1]) - up - 4:.1f}" class="ax" text-anchor="middle">{c:,}위 · {cum[c - x0 - 1]:.0f}%</text>'
            prev = c
        o += f'<polyline points="{" ".join(f"{X(k):.1f},{Y(cum[k - x0 - 1]):.1f}" for k in range(x0 + 1, XM + 1, 3))}" fill="none" stroke="var(--ink)" stroke-width="1.6"/>'
        for xt in (x0 + 1, 1000, 2000, XM):
            if xt > x0:
                o += f'<text x="{X(xt):.1f}" y="{H - 12}" class="ax" text-anchor="middle">{xt:,}위</text>'
        return o + '</svg>'
    leg = lambda xs: '<div class="leg">' + ''.join(f'<span><span class="dot {c}"></span>{n}</span>' for c, n in xs) + '</div>'
    figs = iter([
        f'<div class="fig">{chart(0, [E[0], E[1]], ["c0", "c0b", "cx"], "L0 포함")}{leg([("c0", "L0A"), ("c0b", "L0B"), ("cx", "그 뒤")])}</div><p class="mut" style="margin-top:8px">세로는 전체 대사에서 차지하는 누적 몫입니다. 낱말 {E[1]}개가 60%를 덮습니다.</p>',
        f'<div class="fig">{chart(E[1], [E[2]], ["c1", "cx"], "L0 제외")}{leg([("c1", "L1"), ("cx", "그 뒤")])}</div><p class="mut" style="margin-top:8px">L0가 덮는 60%를 빼고 남은 40%를 100%로 놓았습니다. 그 55%에 닿는 {E[2]}위가 L1의 끝입니다.</p>',
        f'<div class="fig">{chart(E[2], [E[3], E[4], E[5]], ["c2", "c3", "c4", "cx"], "L0·L1 제외")}{leg([("c2", "L2"), ("c3", "L3"), ("c4", "L4"), ("cx", "학습범위 밖")])}</div><p class="mut" style="margin-top:8px">L0 · L1이 덮는 82%를 빼고 남은 18%를 100%로 놓았습니다. 30%와 60%에서 끊어 L2 · L3가 되고, 70%까지가 L4입니다.</p>'])
    g = re.sub(r'<div class="chart" id="c\d"></div>', lambda m: next(figs), g)
    g = re.sub(r'<p class="sub">세로선이 끊는 자리입니다.*?</p>', '', g, flags=re.S)
    lst = sec[3].replace('<h2>구간별 낱말</h2>', f'<h2>낱말 목록 — {end["L4"]:,}위가 기준</h2>')
    script = (script.replace('$=s=>document.querySelector(s)', "$=s=>document.querySelector(s)||document.createElement('div')").replace('<th>통째로 읽히는 줄 (누적)</th>', '').replace('<td>${l.conv_whole.toFixed(1)}%</td>', '').replace('<td>—</td></tr>`;', '</tr>`;')
              .replace('<th>회화에서 아는 낱말 (누적)</th>', f'<th>지금 회화 {len(eps)}편에서 아는 낱말(누적)</th>').replace('<th>낱말 100개당</th>', '<th>낱말 100개당 %p</th>').replace('<td>그 외</td>', '<td>학습범위 밖</td>').replace('그 뒤는 「그 외」입니다', '그 뒤는 「학습범위 밖」입니다'))
    page = page.replace('</main>', f'<div class="cl">{s4}{g}{lst}</div></main>') + script
    page = page.replace('<title>태국어 진행률</title>', '<title>태국어 절벽구간과 진행률</title>').replace('<h1>태국어 진행률</h1>', '<h1>태국어 절벽구간과 진행률</h1>')
    open(dst, 'w', encoding='utf-8').write(page)
    # 편 분류 자료는 페이지에서만 빼고 파일로 남긴다(사용자 12-02 「회화별 커버율은 삭제」)
    import csv
    with open(ROOT / 'data/review/cliff_classify_th.csv', 'w', encoding='utf-8-sig', newline='') as fh:
        w = csv.writer(fh); w.writerow(['id', 'title', 'old', 'level', 'theme', 'turns', 'words', 'L0%', 'L1%', 'L2%', 'L3%', 'L4%', 'out%'])
        for x in sorted(eps, key=lambda z: (z['lv'], z['id'])):
            w.writerow([x['id'], x['title'], x['old'], x['lv'], x['dom'], x['turns'], x['n']] + [f'{v:.1f}' for v in x['share']])
    print({l: D[l] for l in LV[1:]}, {k: sum(x['lv'] == 'L4' and x['dom'] == k for x in eps) for k in DK})
    print({l: (WS[l]['learn'], WS[l]['ex'], WS[l]['upto'], WS[l]['any']) for l in LV})
    print('옛 단계별', {r: dict(collections.Counter(x['lv'] for x in eps if x['old'] == r)) for r in ['R0', 'R1', 'R2', 'R3', 'R4']})


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
