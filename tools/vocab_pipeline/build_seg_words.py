# -*- coding: utf-8 -*-
"""문장을 낱말로 자를 때 쓰는 낱말 목록(assets/data/wordsets/th_seg_words.txt)을 만든다(2026-12-26).
  ~/.venvs/th/bin/python tools/vocab_pipeline/build_seg_words.py
빈도 1000 낱말만으로 자르면 หมา 의 มา, ข้าว 의 ข้า 가 눌려 엉뚱한 뜻이 나온다. 앱에 든 문장(회화·예문)을 형태소 분석기로 자른 낱말을
모두 적어 앱(ThaiDictService.segment)이 같은 자리에서 자르게 한다. 뒤에 * 가 붙은 것은 단어장·절벽 단어표·교육부 낱말에 뜻이 있는 말(누르면 뜻이 나옴).
회화를 고치거나 더하면 다시 돌린다(시험 word_tap_test 가 빠진 것을 잡는다)."""
import glob
import json
import re
from pathlib import Path

from pythainlp.corpus import thai_words
from pythainlp.tokenize import Tokenizer

ROOT = Path(__file__).resolve().parents[2]
A = ROOT / 'assets/data'
THAI = re.compile('[\u0e00-\u0e7f]')
TRAIL = re.compile('^[\u0e30-\u0e3a\u0e45\u0e47-\u0e4e]')


def load(p):
    return json.loads((A / p).read_text(encoding='utf-8'))


def main():
    hidden = set(re.findall(r"'([\u0e00-\u0e7f]+)'", (ROOT / 'lib/data/age_hidden.dart').read_text(encoding='utf-8')))
    gloss = {v.strip() for e in load('vocab/th_vocab.json')['entries'] for v in e['th'].split('/')}
    gloss |= {m['th'].strip() for m in load('wordsets/th_obec_basic.json')['standard'] if str(m.get('ko', '')).strip() and m['th'] not in hidden}
    c = load('wordsets/th_cliff_words.json')
    gloss |= {m['w'] for m in c['words'] + c['conv'] if m['ko'].strip() and m['w'] not in hidden}
    gloss = {w for w in gloss if len(w) > 1 and ' ' not in w}
    # 표에 잘려 들어온 조각이 다시 문장을 자르지 않게, 앱이 보태는 낱말은 회화 칩에서 고친 것까지만
    sents, chips = [], set()

    def walk(o):
        if isinstance(o, dict):
            if isinstance(o.get('th'), str): sents.append(o['th'])
            for x in o.get('lemmas') or []: chips.add(x[0])
            for v in o.values(): walk(v)
        elif isinstance(o, list):
            for v in o: walk(v)

    for f in sorted(glob.glob(str(A / 'dialogues/**/*.json'), recursive=True)) + [str(A / 'grammar/sfp.json')]:
        walk(json.loads(Path(f).read_text(encoding='utf-8')))
    tk = Tokenizer(set(thai_words()) | gloss | chips, engine='newmm')
    words = set(gloss) | chips
    for s in sents:
        words |= {w for w in tk.word_tokenize(s) if THAI.match(w)}
    words = {w for w in words if len(w) > 1 and re.fullmatch('[\u0e00-\u0e7f]+', w) and not TRAIL.match(w)}
    (A / 'wordsets/th_seg_words.txt').write_text('\n'.join(w + ('*' if w in gloss else '') for w in sorted(words)) + '\n', encoding='utf-8')
    print('문장', len(sents), '낱말', len(words), '뜻 있는 것', len(words & gloss))


if __name__ == '__main__':
    main()
