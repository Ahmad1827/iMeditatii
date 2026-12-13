"""Builds the beginner's APD course-test guide: web/materiale/apd-test-curs-de-la-zero.pdf.

Same chapters and section numbers as tool/acs/ghid_apd_test, rewritten for someone who
learns the subject from zero: every problem has the statement, the full code with numbered
lines, a table that explains the lines, and the traps and scoring.

The chapters in src/ are Typst with one extension, used inside ```c blocks:
    P(mutex);            @@ explanation of this line
    count++;             @@^ (same row as the line above: the row covers both lines)
A line with no marker (a brace, a blank line) gets no row. build.py strips the markers,
and puts a table "Rândul | Ce face și de ce" right after every block that had any.

Needs the Typst compiler for Python (`pip install 'typst<0.14'`). The pseudocode is checked
by ../ghid_apd_test/check.py (same solutions) and check_extra.py (the ones added here).
"""
import pathlib
import re
import shutil
import sys
import tempfile
import textwrap

import typst

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE.parents[2] / 'web' / 'materiale' / 'apd-test-curs-de-la-zero.pdf'
MARK = re.compile(r'\s*@@(.*)$')


def expand(text, name):
    out, rows, code, in_code, lang = [], [], [], False, ''
    for raw_line in text.split('\n'):
        if not in_code:
            m = re.match(r'^(\s*)```(\w*)\s*$', raw_line)
            if m and m.group(2):
                in_code, lang, code, rows = True, m.group(2), [], []
                continue
            out.append(raw_line)
            continue
        end = re.match(r'^\s*```(.*)$', raw_line)
        if end:
            out.append('```' + lang)
            out.extend(textwrap.dedent('\n'.join(code)).split('\n'))
            out.append('```' + end.group(1))
            if rows:
                cells = []
                for a, b, t in rows:
                    nr = f'{a}' if a == b else f'{a}–{b}'
                    cells.append(f'("{nr}", [{t.strip()}])')
                out.append('#linii(' + ', '.join(cells) + ')')
            in_code = False
            continue
        m = MARK.search(raw_line)
        line = raw_line[:m.start()].rstrip() if m else raw_line.rstrip()
        code.append(line)
        n = len(code)
        if m:
            t = m.group(1)
            if t.startswith('^'):
                if not rows:
                    sys.exit(f'{name}: "@@^" with no row above, line {n}: {raw_line}')
                a, _, old = rows[-1]
                more = t[1:].strip()
                if more and old.rstrip().endswith('…') and more.startswith('…'):
                    old, more = old.rstrip()[:-1], more[1:]
                rows[-1] = (a, n, old + (' ' + more if more else ''))
            else:
                rows.append((n, n, t))
    if in_code:
        sys.exit(f'{name}: unclosed code block')
    return '\n'.join(out)


def main():
    with tempfile.TemporaryDirectory() as tmp:
        tmp = pathlib.Path(tmp)
        for f in HERE.glob('*.typ'):
            shutil.copy(f, tmp / f.name)
        for f in sorted((HERE / 'src').glob('*.typ')):
            (tmp / f.name).write_text(expand(f.read_text(encoding='utf-8'), f.name), encoding='utf-8')
        if '--dump' in sys.argv:
            dump = HERE / '_gen'
            shutil.rmtree(dump, ignore_errors=True)
            shutil.copytree(tmp, dump)
        OUT.parent.mkdir(parents=True, exist_ok=True)
        typst.compile(str(tmp / 'main.typ'), output=str(OUT), root=str(tmp))
    print(OUT)


main()
