#!/usr/bin/env python3
"""새 회화(절벽구간 낱말에 맞춰 Grok 이 쓰는 편) — 프롬프트 만들기와 답 재기. 사용자 2026-12-02 「새 회화 51편 쓰기는 Grok 풀렸어」.
  ~/venvs/th/bin/python tools/newconv_th.py plan  corpus/analysis_th_tiers.csv     → data/review/newconv/<묶음>_prompt.md (5편씩)
  ~/venvs/th/bin/python tools/newconv_th.py parse corpus/analysis_th_tiers.csv <묶음>  → <묶음>_grok.md 를 읽어 parsed_<묶음>.json, 편마다 낱말 범위
쓰는 법(uk 공지 12-02): 프롬프트는 짧게 — 누가 어디서 주고받는 글 · 줄 수 · 반전/심쿵 · 넣을 낱말 한 줄. 편당 넣을 낱말 L1 6 · L2 8 · L3 12.
사용자 2026-12-02(th 창): 「레벨별 낱말폭을 벗어나는건 괜찮아 자연스러움이 더 중요해」 — 낱말 비율은 재기만 하고 거르는 기준으로 쓰지 않는다.
편 수 = 옛 회화와 합쳐 L1 30 · L2 30 · L3 40 이 되게(새 19 · 17 · 15). 남자 학습자판(ผม·ครับ)으로 받고 여자판은 도구로."""
import glob, json, re, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import cliff_analysis as ca
ROOT = Path(__file__).resolve().parents[1]; OUT = ROOT / 'data/review/newconv'
# 묶음: (이름, 레벨, 편 수, 누가 어디서, 줄 수, 편당 낱말)
B = [('l1_rand', 'L1', 5, '외국인 남자 알렉스와 태국 사람이 언어교류앱에서 처음 만난 사이로 주고받는 글', '8줄', 6),   # 사용자 2026-12-02 「랜덤 챗방 → 언어교류앱」(묶음 이름 l1_rand 는 파일 이름이라 그대로)
     ('l1_sns', 'L1', 5, '외국인 남자 알렉스와 태국 사람이 SNS 댓글·디엠으로 주고받는 글', '8줄', 6),
     ('l1_text', 'L1', 5, '외국인 남자 알렉스가 태국 친구와 주고받는 문자', '8줄', 6),
     ('l1_exch', 'L1', 4, '외국인 남자 알렉스와 태국 사람이 언어교류앱에서 며칠째 이야기해 온 사이로 주고받는 글', '8줄', 6),
     ('l2_love1', 'L2', 5, '외국인 남자 알렉스와 태국 여자가 서로 호감이 있는 사이로 주고받는 채팅', '10~12줄', 8),
     ('l2_love2', 'L2', 5, '외국인 남자 알렉스와 태국 여자가 사귀기 시작한 사이로 주고받는 채팅', '10~12줄', 8),
     ('l2_love3', 'L2', 4, '외국인 남자 알렉스와 태국 여자가 처음 만나기로 약속하며 주고받는 채팅', '10~12줄', 8),
     ('l2_friend', 'L2', 3, '외국인 남자 알렉스와 친한 태국 친구가 연애 고민을 나누는 채팅', '10~12줄', 8),
     ('l3_scene1', 'L3', 5, '외국인 남자 알렉스가 방콕에서 생활하며 가게·식당·길에서 태국 사람과 나누는 대화(말로 하는 장면)', '12~14줄', 12),
     ('l3_scene2', 'L3', 5, '외국인 남자 알렉스가 태국 친구·동료와 직접 만나서 나누는 대화(말로 하는 장면)', '12~14줄', 12),
     ('l3_scene3', 'L3', 5, '외국인 남자 알렉스가 태국 여자친구·그 가족과 직접 만나서 나누는 대화(말로 하는 장면)', '12~14줄', 12)]


def state(src):
    A = ca.main(src, None); words, E, drop = A['words'], A['ends'], A['drop']
    end = {'L0': E[1], 'L1': E[2], 'L2': E[3], 'L3': E[4], 'L4': E[5]}
    rank = {w: i + 1 for i, w in enumerate(words)}
    tk = lambda s: [p for w in ca.toks(s) for p in ca.SPLIT.get(w, [w])]
    return words, end, rank, drop, tk, A['M']


def plan(src):
    import csv
    words, end, rank, drop, tk, M = state(src)
    lv = {r['id']: r['level'] for r in csv.DictReader(open(ROOT / 'data/review/cliff_classify_th.csv', encoding='utf-8-sig'))}
    seen = set()
    for st in json.load(open(ROOT / 'assets/data/sentences/th_l0_sentences.json', encoding='utf-8'))['sets']:
        for x in st['sentences']: seen |= set(tk(x['th']))
    by = {'L1': set(), 'L2': set(), 'L3': set()}
    for p in glob.glob(str(ROOT / 'assets/data/dialogues/R*/*/*.json')):
        d = json.load(open(p, encoding='utf-8'))
        if lv.get(d['id']) in by:
            for t in d['turns']: by[lv[d['id']]] |= set(tk(t['th']))
    prev = {'L1': end['L0'], 'L2': end['L1'], 'L3': end['L2']}
    cum = set(seen); todo = {}
    for l in ('L1', 'L2', 'L3'):
        cum |= by[l]
        todo[l] = [w for w in words[prev[l]:end[l]] if w not in drop and w not in cum and M.get(w, {}).get('ko')]   # 자주 나오는 순
    used = {l: 0 for l in todo}
    for name, l, n, who, lines, per in B:
        ws = todo[l][used[l]:used[l] + n * per]; used[l] += n * per
        kind = '채팅 대화' if l != 'L3' else '회화'
        txt = (f"태국어 학습 앱에 넣을 {kind} {n}편을 써 주세요.\n{who}입니다. 방콕 표준 말투, 편마다 {lines}(A·B 번갈아, A가 알렉스), 한 줄은 짧게, 쉬운 낱말로. A는 자기를 ผม 이라 하고 필요한 곳에 ครับ 을 씁니다. 알렉스가 어느 나라 사람인지, 무슨 말을 쓰는지는 대사에 넣지 마세요(글로벌 앱).\n"
               f"회화 공부가 재밌도록 편마다 반전이나 심쿵 포인트를 넣고, {n}편의 상황이 서로 다르게 연출해 주세요. 일상에서 실제로 있을 법한 상황으로, 12세 이용가입니다.\n"
               f"태국 사람이 실제로 쓰는 자연스러운 말이 가장 중요합니다. 아래 낱말은 자연스럽게 들어갈 때만 쓰고, 어색해지면 빼 주세요. 이 밖의 낱말을 써도 됩니다: {', '.join(ws)}\n\n형식:\n## 제목(한국어)\n반전: 한 줄\nA: 태국어 | 한국어\nB: 태국어 | 한국어\n")
        (OUT / f'{name}_prompt.md').write_text(txt, encoding='utf-8')
        json.dump(ws, open(OUT / f'{name}_words.json', 'w', encoding='utf-8'), ensure_ascii=False)
        print(name, l, n, '편', len(ws), '낱말')
    print({l: (len(todo[l]), used[l]) for l in todo})


def parse(src, name):
    words, end, rank, drop, tk, M = state(src)
    l = next(b[1] for b in B if b[0] == name); cap = end[l]; want = set(json.load(open(OUT / f'{name}_words.json', encoding='utf-8')))
    ed = OUT / f'edit/{name}.md'      # Claude 가 고친 판이 있으면 그것(사용자 2026-12-02 「초안은 그록이 하고 그걸 고치는건 니가 해」)
    L = [x.strip() for x in (ed if ed.exists() else OUT / f'{name}_grok.md').read_text(encoding='utf-8').split('\n')]
    eps = []
    for i, x in enumerate(L):
        if not re.match(r'^\**반전\**\s*[:：]', x): continue
        j = i - 1
        while j >= 0 and not L[j]: j -= 1
        turns = []
        for m in L[i + 1:]:
            if re.match(r'^\**반전\**\s*[:：]', m): break
            g = re.match(r'^\**([AB])\**\s*[:：]\**\s*(.+?)\s*\|\s*(.+)$', m)
            if g: turns.append({'sp': g.group(1), 'th': g.group(2).strip(), 'ko': g.group(3).strip()})
        T = [w for t in turns for w in tk(t['th'])]
        eps.append({'title': re.sub(r'^[#\d.\s*]+|\*+$', '', L[j]), 'twist': re.sub(r'^\**반전\**\s*[:：]\s*', '', x), 'lines': turns, 'words': len(T),
                    'cov': round(sum(0 < rank.get(w, 0) <= cap for w in T) / max(len(T), 1) * 100),
                    'hit': sorted(want & set(T)), 'out': sorted({w for w in T if not 0 < rank.get(w, 0) <= cap})})
    eps = [e for e in eps if len(e['lines']) >= 4]      # Grok 이 답 끝에 붙이는 「이어서 물어볼 말」 줄은 편이 아니다
    json.dump(eps, open(OUT / f'parsed_{name}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    allhit = set().union(*[set(e['hit']) for e in eps] or [set()])
    for e in eps:
        alt = [t['sp'] for t in e['lines']]
        print(len(e['lines']), '줄', 'AB' if all(a != b for a, b in zip(alt, alt[1:])) and alt[:1] == ['A'] else '순서X', f"{e['cov']}%", e['title'], '| 넣은', len(e['hit']), '| 밖', ' '.join(e['out']))
    print(len(eps), '편 · 넣어 달라고 한 낱말', len(allhit), '/', len(want))


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    plan(sys.argv[2]) if sys.argv[1] == 'plan' else parse(sys.argv[2], sys.argv[3])
