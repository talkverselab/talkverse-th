#!/usr/bin/env python3
"""화면 문구 뽑기 — lib/**/*.dart 의 tr('…')·trf('…') 한국어 키 + 옛 사전의 키 → 번역 원본 data/i18n/ui_src.json.

  python3 tools/i18n/extract_ui.py            # 원본만 다시 뽑는다
  python3 tools/i18n/extract_ui.py --seed     # 옛 사전(en·ja·zh)을 번역 원고 data/i18n/tr/{en,ja,zh-Hant}.json 의 빈 칸에 채운다

· 이 앱은 화면 문구를 tr()/trf() 로 감싼다(CLAUDE.md §5) — 그 괄호 안의 한국어 문자열이 키다. 보간은 `{0}` 자리표.
· 변수로 넘기는 문구(enum 라벨 등)는 괄호 안에 없으므로 옛 사전의 키를 합쳐 잡는다. 새로 그런 문구를 만들면 data/i18n/extra_keys.json 에 적는다.
· 중국어 옛 사전은 간체다 — --seed 는 macOS 글자 변환(Hans-Hant)으로 번체로 바꿔 넣는다(낱말 선택은 대만식이 아닐 수 있어 번역 담당이 다시 본다).
· 번역 묶음 = assets/data/i18n/<코드>.json {"s": {한국어: 번역}} — tools/i18n/pack_ui.py 가 만든다.
"""
import glob
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣]')
CALL = re.compile(r'(?<![A-Za-z0-9_.])trf?\(')


def lits(src, i):
    """i = 여는 괄호 다음 자리. 짝이 맞는 닫는 괄호까지의 문자열(붙여 쓴 것은 이어서)을 낸다."""
    n, depth, out, cur, last = len(src), 1, [], None, -1
    while i < n and depth:
        c = src[i]
        if src.startswith('//', i):
            i = src.find('\n', i); i = n if i < 0 else i; continue
        if c in '\'"':
            tri = src.startswith(c * 3, i); end = c * 3 if tri else c
            raw = i > 0 and src[i - 1] == 'r'
            i += len(end); buf = ''
            while i < n and not src.startswith(end, i):
                if src[i] == '\\' and not raw:
                    buf += {'n': '\n', 't': '\t'}.get(src[i + 1], src[i + 1]); i += 2
                else:
                    buf += src[i]; i += 1
            i += len(end)
            if cur is not None and not src[last:i - len(end) - len(buf) - len(end)].strip(' \n\tr'):
                cur += buf
            else:
                if cur is not None: out.append(cur)
                cur = buf
            last = i
            continue
        if c in '([{': depth += 1
        elif c in ')]}': depth -= 1
        i += 1
    if cur is not None: out.append(cur)
    return out


def scan():
    keys = {}
    for p in sorted(glob.glob(str(ROOT / 'lib/**/*.dart'), recursive=True)):
        if p.endswith('l10n_dict.dart'): continue
        src = Path(p).read_text(encoding='utf-8')
        for m in CALL.finditer(src):
            for s in lits(src, m.end()):
                if HAN.search(s) and '$' not in s: keys.setdefault(s, Path(p).name)
    return keys


def old_dicts():
    r = subprocess.run(['dart', 'run', 'tools/i18n/dump_dict.dart'], cwd=ROOT, capture_output=True, text=True)
    if r.returncode: sys.exit('옛 사전 읽기 실패\n' + r.stderr[-600:])
    return json.loads(r.stdout.strip().splitlines()[-1])


def to_hant(values):
    """간체 → 번체(글자 단위, macOS ICU)."""
    with tempfile.TemporaryDirectory() as d:
        a, b = Path(d) / 'a.json', Path(d) / 'b.json'
        a.write_text(json.dumps(values, ensure_ascii=False), encoding='utf-8')
        code = ('import Foundation\nlet a = CommandLine.arguments\nlet s = try! String(contentsOfFile: a[1], encoding: .utf8)\n'
                'try! s.applyingTransform(StringTransform(rawValue: "Hans-Hant"), reverse: false)!.write(toFile: a[2], atomically: true, encoding: .utf8)\n')
        sw = Path(d) / 't.swift'; sw.write_text(code)
        r = subprocess.run(['swift', str(sw), str(a), str(b)], capture_output=True, text=True)
        if r.returncode: sys.exit('번체 변환 실패\n' + r.stderr[-600:])
        out = json.loads(b.read_text(encoding='utf-8'))
    assert len(out) == len(values)
    return out


def main():
    keys, old = scan(), old_dicts()
    extra = ROOT / 'data/i18n/extra_keys.json'
    more = json.loads(extra.read_text(encoding='utf-8')) if extra.exists() else []
    # 커리큘럼 단계 제목·설명은 자료 파일에만 있어 tr() 괄호로 안 잡힌다 — 묶음 파일에서 직접 읽는다(2026-12-10 uk: 번역 화면에 한국어로 나옴)
    cur = json.loads((ROOT / 'assets/curriculum_th.json').read_text(encoding='utf-8'))
    more = list(more) + [x for st in cur.get('stages', []) for x in (st.get('title', ''), st.get('desc', '')) if HAN.search(x)]
    allk = sorted(set(keys) | {k for d in old.values() for k in d if HAN.search(k)} | set(more))
    out = ROOT / 'data/i18n/ui_src.json'
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps({'s': allk}, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    print('문구', len(allk), '(코드에서', len(keys), '· 옛 사전에만', len(set(allk) - set(keys)), ') 글자', sum(map(len, allk)), '→', out.relative_to(ROOT))
    for c in ('en', 'ja', 'zh'):
        print(f'  옛 사전 {c}: 원본 가운데 {sum(1 for k in allk if k in old[c])} 개 있음')
    if '--seed' not in sys.argv: return
    zh = old['zh']; zk = list(zh)
    hant = dict(zip(zk, to_hant([zh[k] for k in zk])))
    (ROOT / 'data/i18n/tr').mkdir(exist_ok=True)
    for code, d in (('en', old['en']), ('ja', old['ja']), ('zh-Hant', hant)):
        p = ROOT / f'data/i18n/tr/{code}.json'
        cur = json.loads(p.read_text(encoding='utf-8')).get('s', {}) if p.exists() else {}
        s = {k: (cur.get(k) or d.get(k, '')) for k in allk}
        p.write_text(json.dumps({'s': s}, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        print(f'  씨앗 {code}: 채움 {sum(1 for v in s.values() if v)} / {len(allk)}')


if __name__ == '__main__':
    main()
