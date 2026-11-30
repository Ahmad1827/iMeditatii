"""Builds the short EGC Tema 1 guide, by requirement: web/materiale/egc-tema-1-pe-cerinte.pdf.

The code shown is tool/acs/ghid_egc_t1/src (the Tema 1 as handed in). Before compiling, it
checks that every non-empty line of every source file is shown by some pas("file", a, b) in
main.typ, so no line of the homework is left out.

Needs the Typst compiler for Python (`pip install typst`).
"""
import pathlib
import re
import sys

import typst

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
SRC = ROOT / 'ghid_egc_t1' / 'src'
OUT = HERE.parents[2] / 'web' / 'materiale' / 'egc-tema-1-pe-cerinte.pdf'


def check_coverage():
    shown = {}
    for f, a, b in re.findall(r'#pas\("([^"]+)",\s*(\d+),\s*(\d+)\)', (HERE / 'main.typ').read_text(encoding='utf-8')):
        shown.setdefault(f, set()).update(range(int(a), int(b) + 1))
    missing = []
    for path in sorted(SRC.iterdir()):
        lines = path.read_text(encoding='utf-8').split('\n')
        for i, line in enumerate(lines, 1):
            if line.strip() and i not in shown.get(path.name, set()):
                missing.append(f'{path.name}:{i}: {line.strip()}')
    if missing:
        sys.exit('lines not shown in the guide:\n' + '\n'.join(missing))


def main():
    check_coverage()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    typst.compile(str(HERE / 'main.typ'), output=str(OUT), root=str(ROOT))
    print(OUT)


if __name__ == '__main__':
    main()
