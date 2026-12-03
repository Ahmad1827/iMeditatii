"""Builds the LFA multiple-choice guide (the 30 grile of course 12, explained, plus the
theory they test): web/materiale/lfa-grila-curs-12.pdf.

Needs the Typst compiler for Python (`pip install typst`).
"""
import pathlib

import typst

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE.parents[2] / 'web' / 'materiale' / 'lfa-grila-curs-12.pdf'

OUT.parent.mkdir(parents=True, exist_ok=True)
typst.compile(str(HERE / 'main.typ'), output=str(OUT), root=str(HERE))
print(OUT)
