# -*- coding: utf-8 -*-
"""단어표 읽기 바로잡기(2026-12-26, uk WORDTABLE_FIX) — `word_respell.json` 의 낱말을 단어표 세 곳과 성조표에 같은 읽기로 넣는다.
  ~/.venvs/th/bin/python tools/vocab_pipeline/fix_readings.py
word_respell.json: {"낱말": {"syl": [소리 나는 대로 적은 철자…], "ko": 단어표 읽기(있으면 계산값 대신), "set": [[음절, 성조, 한글, 로마자]…](규칙이 틀리게 읽는 음절), "tone": true(성조표만)}}
rd_th.py(회화 읽기)·build_tones.py(성조표)도 이 파일을 읽어, 다시 만들어도 틀린 읽기로 돌아가지 않는다."""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools/tone_pipeline'))
import thai_phon  # noqa: E402

A = ROOT / 'assets/data'


def syllables(e):
    if 'set' in e:
        return [dict(s=s, t=t, ko=ko + thai_phon.TONE_KO_MARK[t], ro=ro) for s, t, ko, ro in e['set']]
    out = []
    for s in e['syl']:
        o = thai_phon.analyze(s)
        assert o is not None, s
        out.append(dict(s=s, t=o.tone, ko=thai_phon.to_hangul(o), ro=thai_phon.to_roman(o)))
    return out


def plain(rows):
    return [r['ko'].rstrip('ˋˆˊˇ') for r in rows]


def split_gloss():
    """글자가 같은 다른 말의 번역이 붙지 않게 가른 뜻(gloss_split.json)을 뜻이 적힌 자료 모두에 넣는다(2026-12-26, uk HOMOGRAPH)."""
    split = json.loads((Path(__file__).parent / 'gloss_split.json').read_text(encoding='utf-8'))
    n = set()

    def walk(o):
        if isinstance(o, dict):
            w = o.get('w') or o.get('th')
            if isinstance(w, str) and w in split and isinstance(o.get('ko'), str) and o['ko'].strip() and o['ko'] != split[w]:
                o['ko'] = split[w]
                n.add(w)
            for v in o.values(): walk(v)
        elif isinstance(o, list):
            for v in o: walk(v)

    for f in ('wordsets/th_cliff_words.json', 'vocab/th_vocab.json', 'wordsets/th_obec_basic.json', 'wordsets/th_loanwords.json', 'vocab/th_roots.json', 'tone_drill.json'):
        p = A / f
        raw = p.read_text(encoding='utf-8')
        d = json.loads(raw)
        for kw in (dict(indent=0), dict(indent=1), dict(indent=2), dict(separators=(',', ':')), {}):
            if json.dumps(d, ensure_ascii=False, **kw) == raw.rstrip('\n'): break
        else:
            raise SystemExit(f'모르는 꼴 {f}')
        walk(d)
        p.write_text(json.dumps(d, ensure_ascii=False, **kw) + ('\n' if raw.endswith('\n') else ''), encoding='utf-8')
    print('뜻을 가른 낱말', len(n))


def main():
    split_gloss()
    fix = json.loads((Path(__file__).parent / 'word_respell.json').read_text(encoding='utf-8'))
    n = {}

    def put(name, item, w, key):
        e = fix.get(w)
        if not e or e.get('tone') or key not in item:
            return
        syl = plain(syllables(e))
        new = e.get('ko') or ''.join(syl)
        if ' ' in item[key] and 'ko' not in e:
            new = ' '.join(syl)
        if new.replace(' ', '') != item[key].replace(' ', ''):
            item[key] = new
            n.setdefault(name, set()).add(w)

    def save(p, raw, d, **kw):
        p.write_text(json.dumps(d, ensure_ascii=False, **kw) + ('\n' if raw.endswith('\n') else ''), encoding='utf-8')

    def style(raw, d):
        for kw in (dict(indent=0), dict(indent=1), dict(indent=2), dict(separators=(',', ':')), {}):
            if json.dumps(d, ensure_ascii=False, **kw) == raw.rstrip('\n'):
                return kw
        raise SystemExit('모르는 꼴')

    for f, rows, w, r in (('wordsets/th_cliff_words.json', lambda d: d['words'] + d['conv'], 'w', 'rd'),
                          ('vocab/th_vocab.json', lambda d: d['entries'], 'th', 'reading'),
                          ('wordsets/th_obec_basic.json', lambda d: d['standard'], 'th', 'reading'),
                          ('wordsets/th_loanwords.json', lambda d: d['words'], 'th', 'reading')):
        p = A / f
        raw = p.read_text(encoding='utf-8')
        d = json.loads(raw)
        kw = style(raw, d)
        for x in rows(d):
            put(f, x, x[w], r)
        save(p, raw, d, **kw)
    p = A / 'vocab/th_tones.json'
    raw = p.read_text(encoding='utf-8')
    d = json.loads(raw)
    kw = style(raw, d)
    shown = set()
    for f, rows, w in (('wordsets/th_cliff_words.json', lambda d: d['words'] + d['conv'], 'w'), ('vocab/th_vocab.json', lambda d: d['entries'], 'th'),
                       ('wordsets/th_obec_basic.json', lambda d: d['standard'], 'th')):
        shown |= {x[w] for x in rows(json.loads((A / f).read_text(encoding='utf-8')))}
    for w, e in fix.items():
        if w not in shown and w not in d['entries']:
            continue
        rows = syllables(e)
        new = dict(ko=' '.join(r['ko'] for r in rows), ro=' '.join(r['ro'] for r in rows), syl=rows)
        if d['entries'].get(w) != new:
            d['entries'][w] = new
            n.setdefault('성조표', set()).add(w)
    d['meta']['count'] = len(d['entries'])
    save(p, raw, d, **kw)
    print({k: len(v) for k, v in n.items()}, '낱말 모두', len(set().union(*n.values())) if n else 0)


if __name__ == '__main__':
    main()
