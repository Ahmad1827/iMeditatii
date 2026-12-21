#!/usr/bin/env python3
"""The Olimpiade section: OJI problems solved for every amount of points.

Each problem is a folder in problems/ (e.g. problems/2026_posta/):

  problem.json   id, year, class, name, file, limits, the subtasks, the sources
  statement.md   the statement (Kilonova's Markdown, with $TeX$)
  *.cpp          one program per score, annotated for the guide:
                   //# text        a paragraph of the guide before the next lines
                   code  //> text  what this line does (Typst markup)
                 The annotations are comments, so the file compiles as it is;
                 the guide and the app show the code without them.
  gen.py         def teste(r): [(subtask, input), ...]  (r: random.Random)
  guide.typ      the guide's prose; #cod(g, "name") puts an annotated source in

Every source is compiled and run on every test; the outputs are those of the
official source ("oficiala"), and a source must pass every test of the
subtasks it claims, and its points must be the sum of theirs. Then:

  web/materiale/oji/<year>-<file>.pdf      the guide
  .build/olimpiade.json                    the app's entries (see tool/olimpiade/install.py)

  python3 tool/olimpiade/build.py [name ...]   # every problem, or those named
Needs g++ and the Typst compiler for Python (pip install typst).
"""
import concurrent.futures as cf
import json
import os
import pathlib
import random
import re
import shutil
import subprocess
import sys
import tempfile
import time

from fixmath import fix as fix_math

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[1]
PROBS = HERE / 'problems'
BUILD = HERE / '.build'
PDF_DIR = ROOT / 'web' / 'materiale' / 'oji'
CLASA = {'IX': 'clasa a IX-a', 'X': 'clasa a X-a', 'XI-XII': 'clasele XI–XII'}


# ---------------------------------------------------------------- sources

def parse_source(path):
    """(clean code, blocks): blocks = [{'text': prose, 'randuri': [[nr, code, note]]}]."""
    blocks = [{'text': '', 'randuri': []}]
    clean = []
    prose = []
    for raw in path.read_text(encoding='utf-8').rstrip('\n').split('\n'):
        s = raw.strip()
        if s.startswith('//#'):
            prose.append(fix_math(s[3:].strip()))
            continue
        if prose:
            blocks.append({'text': '\n'.join(prose), 'randuri': []})
            prose = []
        m = re.search(r'\s*//>\s?(.*)$', raw)
        code, note = (raw[:m.start()].rstrip(), m.group(1).strip()) if m else (raw.rstrip(), '')
        clean.append(code)
        blocks[-1]['randuri'].append([len(clean), code, fix_math(note)])
    if prose:
        blocks.append({'text': '\n'.join(prose), 'randuri': []})
    blocks = [b for b in blocks if b['text'] or b['randuri']]
    return '\n'.join(clean) + '\n', blocks


def compile_cpp(src, out):
    if out.exists() and out.stat().st_mtime > src.stat().st_mtime:
        return
    r = subprocess.run(['g++', '-O2', '-std=c++17', '-o', str(out), str(src)], capture_output=True, text=True)
    if r.returncode:
        sys.exit(f'{src}: does not compile\n{r.stderr}')


def run(binary, fisier, inp, tl):
    """(output or None, seconds, verdict)"""
    with tempfile.TemporaryDirectory() as d:
        pathlib.Path(d, fisier + '.in').write_text(inp)
        t = time.perf_counter()
        try:
            r = subprocess.run([str(binary)], cwd=d, capture_output=True, timeout=tl * 3 + 1)
        except subprocess.TimeoutExpired:
            return None, tl * 3 + 1, 'TLE'
        dt = time.perf_counter() - t
        if r.returncode:
            return None, dt, 'RE'
        out = pathlib.Path(d, fisier + '.out')
        txt = out.read_text() if out.exists() else ''
        return txt, dt, ('TLE' if dt > tl else 'OK')


def same(a, b):
    return a is not None and a.split() == b.split()


# ---------------------------------------------------------------- statement

def md_sections(md):
    """[(heading or '', level, text)] of the statement."""
    out = [['', 0, []]]
    for line in md.replace('\r', '').split('\n'):
        m = re.match(r'^(#{1,3})\s+(.*)$', line)
        if m:
            out.append([m.group(2).strip(), len(m.group(1)), []])
        else:
            out[-1][2].append(line)
    return [(h, l, '\n'.join(t).strip()) for h, l, t in out]


def subtask_table(text):
    rows = []
    for line in text.split('\n'):
        cells = [c.strip() for c in line.strip().strip('|').split('|')]
        if len(cells) >= 3 and re.fullmatch(r'\d+', cells[0]):
            rows.append((int(cells[0]), int(cells[1]), ' | '.join(cells[2:])))
    return rows


def code_blocks(text):
    return [m.group(1).strip('\n') for m in re.finditer(r'```[^\n]*\n(.*?)```', text, re.S)]


def to_app(text, fig=None):
    """Kilonova Markdown -> the app's markup: bullets as •, tables dropped, a
    figure (~[file]) as a line of its own, ![WxH](asset), through [fig]."""
    out = []
    for line in text.split('\n'):
        im = re.match(r'^\s*~\[([^|\]]+)', line)
        if im:
            if fig:
                out += ['', fig(im.group(1)), '']
            continue
        if re.match(r'^\s*\|', line):
            continue
        line = re.sub(r'^(\s*)[-*]\s+', r'\1• ', line)
        out.append(line)
    t = '\n'.join(out)
    t = re.sub(r'\n{3,}', '\n\n', t)
    return t.strip()


def figure_line(d, pid):
    """A figure of problem [pid] (its files in [d]) in the app's markup."""
    from PIL import Image

    def line(name):
        with Image.open(d / name) as im:
            return f'![{im.width}x{im.height}](assets/olimpiade/{pid}_{name})'
    return line


def app_fields(md, pj, fig=None):
    secs = md_sections(md)
    f = {'context': '', 'cerinta': '', 'input': '', 'output': '', 'constraints': [], 'examples': [], 'explicatie': ''}
    for i, (h, lvl, t) in enumerate(secs):
        k = re.sub(r'[ăâ]', 'a', h.lower()).replace('ș', 's').replace('ț', 't').replace('î', 'i')
        if h == '':
            f['context'] = to_app(t, fig)
        elif k.startswith('cerint'):
            f['cerinta'] = to_app(t, fig)
        elif k.startswith('date de intrare'):
            f['input'] = to_app(t, fig)
        elif k.startswith('date de iesire'):
            f['output'] = to_app(t, fig)
        elif k.startswith('restrict'):
            for line in t.split('\n'):
                m = re.match(r'^\s*[-*]\s+(.*)$', line)
                if m:
                    f['constraints'].append(m.group(1).strip().rstrip(';').rstrip('.'))
                elif line.strip() and not line.strip().startswith('|'):
                    f['constraints'].append(line.strip())
            for nr, pts, txt in subtask_table(t):
                f['constraints'].append(f'**Subtaskul {nr}** ({pts} de puncte): {txt}')
        elif k.startswith('exempl'):
            cb = code_blocks(t)
            if len(cb) >= 2:
                f['examples'].append({'input': cb[0], 'output': cb[1]})
        elif k.startswith('explica') and len(f['examples']) == 1 and not f['explicatie']:
            f['explicatie'] = to_app(t, fig)
        elif t:  # a section of its own (a note, a figure's text): with the task
            f['cerinta'] += f'\n\n**{h}**\n\n{to_app(t, fig)}'
    return f


def typ_text(s):
    """Plain Markdown text -> Typst markup, with $TeX$ through mitex and `code` as raw."""
    parts = re.split(r'(\$[^$]+\$|`[^`]+`|\*\*[^*]+\*\*)', s)
    out = []
    for p in parts:
        if p.startswith('$') and p.endswith('$') and len(p) > 1:
            out.append('#mi(' + json.dumps(p[1:-1]) + ')')
        elif p.startswith('`') and p.endswith('`') and len(p) > 1:
            out.append('#raw(' + json.dumps(p[1:-1]) + ')')
        elif p.startswith('**') and p.endswith('**') and len(p) > 4:
            out.append('#strong[' + typ_text(p[2:-2]) + ']')
        else:
            out.append(re.sub(r'([\\#*_<>@\[\]~=/+`$"-])', r'\\\1', p))
    return ''.join(out)


def to_typst(md, pdir=''):
    out = []
    lines = md.replace('\r', '').split('\n')
    i = 0
    label = None
    while i < len(lines):
        line = lines[i]
        s = line.strip()
        im = re.fullmatch(r'~\[([^|\]]+)([^\]]*)\]', s)
        m = re.match(r'^(#{1,3})\s+(.*)$', s)
        if im:
            w = re.search(r'width=(\d+)%', im.group(2))
            width = f'{min(70, max(25, int(w.group(1)) * 2))}%' if w else ('30%' if 'right' in im.group(2) else '45%')
            out.append(f'#align(center, image("/problems/{pdir}/{im.group(1)}", width: {width}))')
        elif m:
            size = {1: '11.5pt', 2: '10.5pt', 3: '10.5pt'}[len(m.group(1))]
            out.append(f'\n#block(above: 1.1em, below: 0.5em, sticky: true, text({size}, weight: "bold", fill: albastru.darken(15%))[{typ_text(m.group(2))}])\n')
        elif s.startswith('```'):
            box = []
            i += 1
            while i < len(lines) and not lines[i].strip().startswith('```'):
                box.append(lines[i])
                i += 1
            out.append(f'#fisier({json.dumps(label or "")}, {json.dumps(chr(10).join(box))})')
            label = None
        elif re.fullmatch(r'`[^`]+\.(in|out|txt)`', s):
            label = s.strip('`')
        elif s.startswith('|'):
            rows = []
            while i < len(lines) and lines[i].strip().startswith('|'):
                cells = [c.strip() for c in lines[i].strip().strip('|').split('|')]
                if not all(re.fullmatch(r':?-+:?', c) for c in cells):
                    rows.append(cells)
                i += 1
            i -= 1
            n = max(len(r) for r in rows)
            cells = ', '.join(f'[{typ_text(c)}]' for r in rows for c in (r + [''] * (n - len(r))))
            out.append(f'#tabel(columns: {n}, {cells})')
        elif re.match(r'^\s*[-*]\s+', line):
            ind = len(line) - len(line.lstrip())
            out.append(' ' * ind + '- ' + typ_text(re.sub(r'^\s*[-*]\s+', '', line)))
        elif re.match(r'^\s*\d+\.\s+', line):
            out.append('+ ' + typ_text(re.sub(r'^\s*\d+\.\s+', '', line)))
        elif re.fullmatch(r'\$\$(.+)\$\$', s):
            out.append('#align(center, mi(' + json.dumps(s[2:-2]) + '))')
        else:
            out.append(typ_text(line))
        i += 1
    return '\n'.join(out)


# ---------------------------------------------------------------- the app's tests

APP_TEST_MAX = 400_000  # bytes of one test, input and output
APP_TOTAL_MAX = 1_500_000  # bytes of all of a problem's tests
ANY_ANSWER = 'Orice răspuns corect (programul tău e verificat, nu comparat cu un răspuns anume).'


def app_tests(pj, tests, outs, check):
    """The tests the app gets: all but the biggest. Every test checks the sources here; the
    app downloads a problem's tests when its page opens, so they are kept to about 1.5 MB.
    With a checker, a long expected output is not kept: any right answer passes."""
    items = []
    for k, ((st, inp), o) in enumerate(zip(tests, outs)):
        if check and (pj.get('fara_iesire') or len(o) > 2000):
            o = pj.get('fara_iesire') or ANY_ANSWER
        items.append((len(inp) + len(o), k, {'input': inp, 'output': o}))
    keep, total = set(), 0
    for size, k, _ in sorted(items):
        if size <= APP_TEST_MAX and total + size <= APP_TOTAL_MAX:
            keep.add(k)
            total += size
    return [t for size, k, t in items if k in keep]


# ---------------------------------------------------------------- one problem

def build(name, pdf=True):
    d = PROBS / name
    pj = json.loads((d / 'problem.json').read_text(encoding='utf-8'))
    md = (d / 'statement.md').read_text(encoding='utf-8')
    bd = BUILD / name
    bd.mkdir(parents=True, exist_ok=True)
    tl = pj.get('tl', 1.0)
    fis = pj['fisier']

    surse = {}
    for s in pj['surse']:
        src = d / s['fisier']
        cod, blocuri = parse_source(src)
        compile_cpp(src, bd / s['nume'])
        surse[s['nume']] = {**s, 'cod': cod, 'blocuri': blocuri, 'linii': cod.count('\n')}

    sys.path.insert(0, str(d))
    import importlib
    import importlib.util
    gen = importlib.import_module('gen')
    importlib.reload(gen)
    sys.path.pop(0)
    tests = gen.teste(random.Random(int(pj['id'])))
    del sys.modules['gen']

    # a problem with many right answers has a checker: check.py, ok(input, expected, output)
    check = None
    if (d / 'check.py').exists():
        spec = importlib.util.spec_from_file_location(f'check_{name}', d / 'check.py')
        check = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(check)

    off = pj['oficiala']
    outs = []
    with cf.ThreadPoolExecutor(pj.get('fire', 8)) as ex:
        res = list(ex.map(lambda t: run(bd / off, fis, t[1], tl), tests))
    for k, ((st, inp), (o, dt, v)) in enumerate(zip(tests, res)):
        if v != 'OK':
            sys.exit(f'{name}: official source {v} on test {k} (subtask {st}, {dt:.2f}s)')
        if check and not check.ok(inp, o, o):
            sys.exit(f'{name}: the checker rejects the official output on test {k}')
        outs.append(o)

    def right(k, o):
        if o is None:
            return False
        return check.ok(tests[k][1], outs[k], o) if check else same(o, outs[k])

    pts = {s['nr']: s['puncte'] for s in pj['subtaskuri']}
    report = []
    for n, s in surse.items():
        with cf.ThreadPoolExecutor(pj.get('fire', 8)) as ex:
            rr = list(ex.map(lambda t: run(bd / n, fis, t[1], tl), tests))
        good = [right(k, o) for k, (o, dt, v) in enumerate(rr)]
        ok = [g and v == 'OK' for g, (o, dt, v) in zip(good, rr)]
        wa = sum(1 for g, (o, dt, v) in zip(good, rr) if v == 'OK' and not g)
        tle = sum(1 for (o, dt, v) in rr if v == 'TLE')
        re_ = sum(1 for (o, dt, v) in rr if v == 'RE')
        full = sorted({st for st in pts if all(ok[k] for k, (t, _) in enumerate(tests) if t == st)})
        got = sum(pts[st] for st in full)
        for st in s['subtaskuri']:
            bad = [k for k, (t, _) in enumerate(tests) if t == st and not ok[k]]
            if bad:
                k = bad[0]
                sys.exit(f'{name}/{n}: fails subtask {st}, test {k}: {rr[k][2]} {rr[k][1]:.2f}s')
        if got != s['puncte']:
            print(f'  ! {name}/{n}: claims {s["puncte"]} points, gets {got} (subtasks {full})')
        why = []
        if tle:
            why.append(f'timp depășit pe {tle} {"test" if tle == 1 else "teste"}')
        if wa:
            why.append(f'răspuns greșit pe {wa} {"test" if wa == 1 else "teste"}')
        if re_:
            why.append(f'eroare la rulare pe {re_} {"test" if re_ == 1 else "teste"}')
        s['trecute'] = sum(ok)
        s['oprita'] = s.get('oprita') or (', '.join(why) if why else '—')
        slow = max(dt for (o, dt, v) in rr if v == 'OK') if any(v == 'OK' for (o, dt, v) in rr) else 0
        report.append(f'{n}: {sum(ok)}/{len(tests)}, subtasks {full} = {got}p, slowest ok {slow:.2f}s')
    print(f'{name}: {len(tests)} tests; ' + '; '.join(report))

    apt = app_tests(pj, tests, outs, check)
    titlu = pj['titlu']
    sub = f'OJI {pj["an"]} · {CLASA[pj["clasa"]]} · problema {pj["nr"]}'
    g = {
        'titlu': titlu, 'titlu_doc': f'{titlu} · OJI {pj["an"]} · rezolvare pe puncte', 'antet': f'{titlu} · OJI {pj["an"]} · {CLASA[pj["clasa"]]}',
        'concurs': f'Olimpiada de Informatică · etapa județeană {pj["an"]}', 'subtitlu': f'{CLASA[pj["clasa"]][0].upper()}{CLASA[pj["clasa"]][1:]} · problema {pj["nr"]} · rezolvată pe puncte, linie cu linie',
        'fisier': fis, 'timp': pj['timp'], 'memorie': pj['memorie'], 'autor': pj.get('autor', ''),
        'subtaskuri': [{**s, 'text': typ_text(s['text'])} for s in pj['subtaskuri']],
        'surse': surse, 'ordine': [s['nume'] for s in pj['surse']], 'teste': len(tests),
        'teste_app': len(apt), 'enunt': to_typst(md, name), 'per_subtask': {str(st): sum(1 for t, _ in tests if t == st) for st in pts},
    }
    (d / 'gen.json').write_text(json.dumps(g, ensure_ascii=False, indent=1), encoding='utf-8')
    pdf_name = f'{pj["an"]}-{fis}.pdf'
    if pdf:
        import typst
        PDF_DIR.mkdir(parents=True, exist_ok=True)
        try:
            typst.compile(str(d / 'guide.typ'), output=str(PDF_DIR / pdf_name), root=str(HERE))
        except typst.TypstError as e:
            sys.exit(f'{name}: typst\n{getattr(e, 'diagnostic', e)}')

    pics = []
    for pic in re.findall(r'~\[([^|\]]+)', md):
        dst = ROOT / 'assets' / 'olimpiade' / f'{pj["id"]}_{pic}'
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(d / pic, dst)
        pics.append(f'assets/olimpiade/{pj["id"]}_{pic}')

    f = app_fields(md, pj, figure_line(d, pj['id']))
    desc = (f['context'] + '\n\n' + f['cerinta']).strip()
    entry = {
        'title': titlu, 'category': f'{pj["an"]}', 'difficulty': pj['dificultate'],
        'sursa': f'OJI {pj["an"]} · {CLASA[pj["clasa"]]} · problema {pj["nr"]}',
        'description': desc, 'context': f['context'], 'cerinta': f['cerinta'],
        'fisier': fis, 'input': f['input'], 'output': f['output'], 'constraints': f['constraints'],
        'examples': f['examples'][0] if len(f['examples']) == 1 else f['examples'],
        'explicatie': f['explicatie'], 'limita_timp': pj['timp'], 'hint': pj.get('indiciu', ''),
        'official_solution': {'language': 'C++', 'code': surse[off]['cod']},
        'tests': apt,
        'ghid': f'/materiale/oji/{pdf_name}',
        **({'imagine_originala': pics} if pics else {}),
        **({'verificare': pj['checker']} if pj.get('checker') else {}),
    }
    return pj, entry


def main():
    names = sys.argv[1:] or sorted(p.name for p in PROBS.iterdir() if (p / 'problem.json').exists())
    nopdf = '--no-pdf' in names
    names = [n for n in names if not n.startswith('--')]
    allp = BUILD / 'olimpiade.json'
    data = json.loads(allp.read_text(encoding='utf-8')) if allp.exists() else {}
    for n in names:
        pj, entry = build(n, pdf=not nopdf)
        data[pj['id']] = {'an': pj['an'], 'clasa': pj['clasa'], 'nr': pj['nr'], **entry}
    BUILD.mkdir(exist_ok=True)
    allp.write_text(json.dumps(data, ensure_ascii=False), encoding='utf-8')


if __name__ == '__main__':
    main()
