"""Builds the 3 mock tests for LFA seminar test 2: web/materiale/lfa-testul-2-teste.pdf.

Needs the Typst compiler for Python (`pip install typst`); the automata are drawn with
the Typst packages @preview/finite and @preview/cetz, downloaded on the first build.
Run check.py after editing the .typ files: it brute-forces every grammar and APD in them.
"""
import pathlib

import typst

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE.parents[2] / 'web' / 'materiale' / 'lfa-testul-2-teste.pdf'

OUT.parent.mkdir(parents=True, exist_ok=True)
typst.compile(str(HERE / 'main.typ'), output=str(OUT), root=str(HERE))
print(OUT)
