r"""앱의 모든 태국어(단어·대화·바로 문장·영어유래·루트)에 대해 음절별 성조 DB 생성.

사용: python -X utf8 tools/tone_pipeline/build_tones.py
출력: assets/data/vocab/th_tones.json
  {"meta": {...},
   "entries": {"<태국어 문자열>": {"ko": "카우ˆ 남ˊ", "ro": "k{â}w nám",
                                 "syl": [{"s": "ข้าว", "t": "falling", "ko": "카우ˆ", "ro": "k{â}w"}, ...]}}}
  - ko: 한글 독음 + 성조 기호(평성 없음 · 저성 ˋ · 하성 ˆ · 고성 ˊ · 상성 ˇ), 음절은 공백으로 구분
  - ro: 우리 로마자(장음 {..} = 밑줄, 성조는 모음 위 악센트 à â á ǎ)
음절 분리: pythainlp syllable_tokenize(han_solo). 분석 실패 음절은 t="" 로 남긴다.
"""
import glob
import io
import json
import os
import re
import sys

sys.stdout.reconfigure(encoding='utf-8')
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
import thai_phon  # noqa: E402

from pythainlp.tokenize import syllable_tokenize  # noqa: E402

THAI = re.compile(r'[฀-๿]')


CHECK = {}     # 회화·음성·L0 문장: 본문 → 이미 있는 독음. 계산한 독음이 이것과 다르면(쪼개기·발음이 어긋남) 성조를 붙이지 않는다 — 틀린 성조보다 없는 편이 낫다


def collect():
    texts = set()

    def addc(t, rd):
        t = (t or '').strip()
        if t and THAI.search(t) and rd:
            texts.add(t); CHECK.setdefault(t, rd)

    def add(t):
        t = (t or '').strip()
        if t and THAI.search(t):
            texts.add(t)

    v = json.load(io.open(os.path.join(ROOT, 'assets/data/vocab/th_vocab.json'), encoding='utf-8'))
    for e in v['entries']:
        add(e['th'])
        for part in e['th'].split('/'):
            add(part)
    xp = os.path.join(ROOT, 'assets/data/vocab/th_expressions.json')
    if os.path.exists(xp):
        for e in json.load(io.open(xp, encoding='utf-8'))['entries']:
            add(e['th'])
            for part in e['th'].split('/'):
                add(part)
    r = json.load(io.open(os.path.join(ROOT, 'assets/data/vocab/th_roots.json'), encoding='utf-8'))
    for x in r['roots']:
        add(x['th'])
    for f in glob.glob(os.path.join(ROOT, 'assets/data/dialogues/L*.json')):
        d = json.load(io.open(f, encoding='utf-8'))
        for ep in (d.get('episodes') or d.get('dialogues') or []):
            for t in ep['turns']:
                add(t['th'])
    q = json.load(io.open(os.path.join(ROOT, 'assets/data/phrases/quick_phrases.json'), encoding='utf-8'))
    for c in q.get('categories', []):
        for p in c.get('phrases', []):
            add(p.get('th'))
    lw = json.load(io.open(os.path.join(ROOT, 'assets/data/wordsets/th_loanwords.json'), encoding='utf-8'))
    for w in lw['words']:
        add(w['th'])
    ob = os.path.join(ROOT, 'assets/data/wordsets/th_obec_basic.json')
    if os.path.exists(ob):
        for w in json.load(io.open(ob, encoding='utf-8'))['standard']:
            add(w['th'])
    # 회화(R0~R4)·L0 문장·성조연습·생성 음성의 본문 — 화면에 보이는 글 그대로가 열쇠(2026-12-02 「모든 회화에 성조표기」)
    for f in glob.glob(os.path.join(ROOT, 'assets/data/dialogues/R*/*/*.json')):
        for t in json.load(io.open(f, encoding='utf-8')).get('turns', []):
            addc(t.get('th'), t.get('rd'))
    sp = os.path.join(ROOT, 'assets/data/sentences/th_l0_sentences.json')
    if os.path.exists(sp):
        for st in json.load(io.open(sp, encoding='utf-8'))['sets']:
            for x in st['sentences']:
                addc(x['th'], x['rd']); addc(x.get('thF'), x.get('rdF'))
    lp = os.path.join(HERE, 'l0l1_words.json')       # 절벽구간 L0·L1 낱말과 그 낱말끼리 붙은 말(성조연습 자료) — tools/build_tone_drill.py --words 가 만든다
    if os.path.exists(lp):
        for x in json.load(io.open(lp, encoding='utf-8')):
            add(x['th'])
    mp = os.path.join(HERE, 'audio_texts.json')     # 서버 음성 목록의 본문(이름·여자판이 들어간 글) — python tools/tone_pipeline/build_tones.py --fetch 로 갱신
    if os.path.exists(mp):
        for t, rd in json.load(io.open(mp, encoding='utf-8')).items():
            addc(t, rd)
    a = json.load(io.open(os.path.join(ROOT, 'assets/data/alphabet/th_alphabet.json'), encoding='utf-8'))
    for c in a['consonants']:
        add(c.get('acrophonic', '').split(' ', 1)[-1])
    return sorted(texts)


# 말할 때 성조가 철자와 다르거나 발음 모델이 틀리는 낱말 — 소리 나는 대로 다시 적은 철자(이 철자를 규칙으로 읽는다)
RESPELL = {'ก็': ['ก้อ'], 'ไหม': ['มั้ย'], 'เขา': ['เค้า'], 'ฉัน': ['ชั้น'], 'ดิฉัน': ['ดิ', 'ชั้น'], 'เหรอ': ['เหรอ'], 'ภูมิ': ['พูม'], 'หรือ': ['หรือ'],
           'เปล่า': ['เปล่า'], 'ครับ': ['ครับ'], 'ค่ะ': ['ค่ะ'], 'คะ': ['คะ'], 'จ้ะ': ['จ้ะ'], 'จ๊ะ': ['จ๊ะ'], 'เหรอ': ['เหรอ'], 'อะไร': ['อะ', 'ไร'], 'ทำไม': ['ทำ', 'ไม']}
NAMES_RE = re.compile('(อเล็กซ์|เอ็มม่า)')      # 낱말 쪼개기가 앞 낱말에 붙여 버리는 외국 이름 — 먼저 떼어 낸다


def _words(part):
    from pythainlp.tokenize import word_tokenize
    out = []
    for x in NAMES_RE.split(part):
        if x:
            out += [x] if NAMES_RE.fullmatch(x) else word_tokenize(x, engine='newmm')
    return out


RESPELL.update({'พร': ['พอน'], 'ขอพร': ['ขอ', 'พอน'], 'อเล็กซ์': ['อะ', 'เล็ก'], 'เอ็มม่า': ['เอ็ม', 'ม่า'], 'สำเร็จ': ['สำ', 'เหร็ด'], 'กรุงเทพ': ['กรุง', 'เทพ'], 'จมูก': ['จะ', 'หมูก'], 'นู่น': ['นู่น'], 'ขรุขระ': ['ขรุ', 'ขระ']})
RESPELL.update({w: e['syl'] for w, e in json.load(io.open(os.path.join(ROOT, 'tools/vocab_pipeline/word_respell.json'), encoding='utf-8')).items() if 'syl' in e and THAI.search(w) and ' ' not in w})  # 2026-12-26
CLUSTER = set('กร กล กว ขร ขล ขว คร คล คว ตร ปร ปล พร พล'.split())
# 끝의 소리 안 나는 모음(ชาติ = 찻) — 음절 철자를 소리대로
SYL_FIX = {'ก็': 'ก้อ', 'ไหม': 'มั้ย', 'ชาติ': 'ชาด', 'ภูมิ': 'พูม', 'เหตุ': 'เหด', 'ญาติ': 'ยาด', 'ธาตุ': 'ทาด', 'บัติ': 'บัด', 'วัติ': 'หวัด'}
_PRON = {}


def _syl_split(w):
    try:
        return syllable_tokenize(w, engine='han_solo')
    except ImportError:
        return syllable_tokenize(w, engine='dict')


def word_syllables(w):
    """낱말 → 규칙으로 읽을 음절 철자 목록. 숨은 모음이 있는 낱말(ตลาด·สวัสดี)은 발음 모델(w2p)의 다시 적은 철자를 쓴다."""
    if w in RESPELL:
        return RESPELL[w]
    if w not in _PRON:
        try:
            from pythainlp.transliterate import pronunciate
            p = [re.sub('็(?=[่-๋])', '', x.replace('ฺ', '')) for x in pronunciate(w, engine='w2p').split('-') if x]
        except Exception:
            p = []
        ok = lambda xs: bool(xs) and all(thai_phon.analyze(x) is not None for x in xs)
        one = [SYL_FIX.get(w, w)]
        if len(p) > 1 and re.fullmatch('[เแโใไ]ห', p[0]) and ok(one):
            p = []                           # เหมือน·เหรอ·แหย่ — 모델이 앞 모음+ห 를 떼어 내면 틀린 것(한 음절이다)
        if len(p) <= 1:                      # 모델이 한 음절이라 함 → 원래 철자를 규칙으로(기능어는 모델 철자가 자주 틀림)
            r = one if ok(one) else (p if ok(p) else [SYL_FIX.get(x, x) for x in _syl_split(w)])
        else:
            base = [SYL_FIX.get(x, x) for x in _syl_split(w)]
            good = ok(p) and all(len(x) > 1 for x in p)                      # 낱글자 음절 = 모델이 틀린 것(แบบ → แบ-บ)
            split_cluster = w[:2] in CLUSTER and len(p[0]) == 2 and p[0].endswith('ะ')   # 진짜 겹자음을 쪼갬(กลับ → กะ-หลับ) = 틀린 것
            if len(base) == len(p) and ok(base):
                r = base                      # 음절 수가 같으면 원래 철자(모델은 쉬운 낱말도 가끔 틀림)
            elif good and not split_cluster:
                r = p                         # 숨은 모음(ตลาด = ตะ-หลาด)
            else:
                r = one if ok(one) else (base if ok(base) else p)
        _PRON[w] = r
    return _PRON[w]


def _ko(xs):
    out = ''
    for x in xs:
        o = thai_phon.analyze(x)
        if o is None:
            return None
        out += thai_phon.to_hangul(o, tone=False)
    return NORM(out)


def _cands(w):
    """낱말 하나를 읽는 후보들(음절 철자 목록) — 첫 후보가 기본 읽기. 독음이 이미 있는 줄은 그 독음에 맞는 후보를 고른다."""
    c = [word_syllables(w)]
    try:
        from pythainlp.transliterate import pronunciate
        c.append([re.sub('็(?=[่-๋])', '', x.replace('ฺ', '')) for x in pronunciate(w, engine='w2p').split('-') if x])
    except Exception:
        pass
    base = _syl_split(w)
    c += [[SYL_FIX.get(w, w)], [w], [SYL_FIX.get(x, x) for x in base], base]
    out = []
    for x in c:
        if x and x not in out and _ko(x) is not None:
            out.append(x)
    return out


def fit(text, target):
    """이미 있는 독음(target)에 글자까지 맞는 음절 읽기를 찾는다. 낱말 쪼개기 → 안 되면 음절 쪼개기. 못 찾으면 None."""
    from pythainlp.tokenize import word_tokenize
    tgt = NORM(target)
    for mode in ('word', 'syl'):
        toks = []          # ('t', 낱말) | ('r',) 반복 부호 | ('x', 태국 글자 아닌 것)
        for chunk in re.split(r'([฀-๿]+)', text):
            if not chunk:
                continue
            if not THAI.search(chunk):
                toks.append(('x', ' ' if chunk.isspace() else chunk.strip() or ' ')); continue
            for part in re.split('(ๆ+)', chunk.replace('ฯ', '')):
                if not part:
                    continue
                if part[0] == 'ๆ':
                    toks.append(('r',)); continue
                toks += [('t', w) for w in (_words(part) if mode == 'word' else _syl_split(part))]
        dead = set()

        def go(i, pos, prev):
            if i == len(toks):
                return [] if pos == len(tgt) else None
            if (i, pos, tuple(prev)) in dead:
                return None
            k = toks[i]
            if k[0] == 'x':
                r = go(i + 1, pos, prev)
                return None if r is None else [k[1]] + r
            for c in ([prev] if k[0] == 'r' else _cands(k[1])):
                h = _ko(c) if c else None
                if h is not None and tgt.startswith(h, pos):
                    r = go(i + 1, pos + len(h), c)
                    if r is not None:
                        return c + r
            dead.add((i, pos, tuple(prev)))
            return None
        try:
            r = go(0, 0, [])
        except RecursionError:
            r = None
        if r is not None:
            return r
    return None


def syllables_of(text):
    from pythainlp.tokenize import word_tokenize
    out = []
    prev = []
    for chunk in re.split(r'([฀-๿]+)', text):
        if not chunk:
            continue
        if not THAI.search(chunk):
            out.append(' ' if chunk.isspace() else chunk.strip() or ' ')
            continue
        for part in re.split('(ๆ+)', chunk.replace('ฯ', '')):
            if not part:
                continue
            if part[0] == 'ๆ':
                out.extend(prev)        # 반복 부호 = 앞 낱말을 한 번 더
                continue
            for w in _words(part):
                prev = word_syllables(w)
                out.extend(prev)
    return out


LOOSE = []
NORM = lambda x: re.sub(r'[ˋˆˊˇ\s.,!?~…·"\'{}a-zA-Z0-9()|-]', '', x)


def main():
    texts = collect()
    entries = {}
    n_fail = 0
    n_skip = 0
    n_syl = 0
    for t in texts:
        syls = (fit(t, CHECK[t]) if t in CHECK else None) or syllables_of(t)
        rows = []
        ko_parts, ro_parts = [], []
        for s in syls:
            if s == ' ':
                ko_parts.append('|')
                ro_parts.append('|')
                continue
            if not THAI.search(s):
                rows.append(dict(s=s, t='', ko=s, ro=s))
                ko_parts.append(s)
                ro_parts.append(s)
                continue
            o = thai_phon.analyze(s)
            n_syl += 1
            if o is None:
                n_fail += 1
                rows.append(dict(s=s, t='', ko='', ro=''))
                continue
            ko = thai_phon.to_hangul(o)
            ro = thai_phon.to_roman(o)
            rows.append(dict(s=s, t=o.tone, ko=ko, ro=ro))
            ko_parts.append(ko)
            ro_parts.append(ro)
        ko = ' '.join(ko_parts).replace(' | ', '  ').strip()
        ro = ' '.join(ro_parts).replace(' | ', '  ').strip()
        if t in CHECK and NORM(ko) != NORM(CHECK[t]):
            # 독음이 글자까지 맞지는 않는 줄(외국 이름·표기 차이): 사용자 2026-12-02 「성조 만들어」 — 계산한 읽기를 그대로 넣고, 얼마나 다른지 적어 둔다
            import difflib
            r = difflib.SequenceMatcher(None, NORM(ko), NORM(CHECK[t])).ratio()
            n_skip += 1
            LOOSE.append((round(r, 2), t, CHECK[t], ko))
        entries[t] = dict(ko=ko, ro=ro, syl=rows)
    out = os.path.join(ROOT, 'assets/data/vocab/th_tones.json')
    doc = dict(meta=dict(
        note='음절별 성조 DB — 철자 규칙으로 자동 계산(tools/tone_pipeline). ko=한글+성조기호(ˋ저 ˆ하 ˊ고 ˇ상), ro=우리 로마자({}=장음 밑줄, 악센트=성조)',
        tones=dict(mid='평성', low='저성 ˋ', falling='하성 ˆ', high='고성 ˊ', rising='상성 ˇ'),
        count=len(entries)), entries=entries)
    io.open(out, 'w', encoding='utf-8', newline='\n').write(json.dumps(doc, ensure_ascii=False, separators=(',', ':')))
    print(f'독음이 글자까지 맞지는 않는 줄 {n_skip} / 견준 줄 {len(CHECK)} — 닮은 정도 0.9↑ {sum(r >= 0.9 for r, *_ in LOOSE)} · 0.8~0.9 {sum(0.8 <= r < 0.9 for r, *_ in LOOSE)} · 0.8↓ {sum(r < 0.8 for r, *_ in LOOSE)}')
    json.dump([dict(sim=r, th=t, rd=a, calc=k) for r, t, a, k in sorted(LOOSE)], io.open(os.path.join(HERE, 'tone_loose.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    print(f'texts {len(texts)}  syllables {n_syl}  unparsed {n_fail}  → {out} ({os.path.getsize(out):,} bytes)')
    for k in ['สวัสดีครับ ผมชื่อมินโฮครับ', 'น้ำแข็ง', 'แท็กซี่', 'ไม่เป็นไร', 'อร่อยมาก']:
        if k in entries:
            print(' ', k, '→', entries[k]['ko'], '|', entries[k]['ro'])


if __name__ == '__main__':
    if '--fetch' in sys.argv:
        import urllib.request
        r = urllib.request.Request('https://auth.talkverse.uk/art/th/audio/manifest', headers={'User-Agent': 'curl/8'})
        items = json.load(urllib.request.urlopen(r)).get('items', [])
        json.dump({x['text']: x.get('rd') or '' for x in items if x.get('text')}, io.open(os.path.join(HERE, 'audio_texts.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
        print('audio texts', len(items))
    main()
    sys.path.insert(0, os.path.join(ROOT, 'tools/vocab_pipeline'))
    import fix_readings  # 규칙이 틀리게 읽는 낱말(แก้ว·หวง …)을 덮는다
    fix_readings.main()
