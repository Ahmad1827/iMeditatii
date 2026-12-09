"""Builds the APD course-test guide (semaphores): web/materiale/apd-test-curs-semafoare.pdf.

Needs the Typst compiler for Python (`pip install 'typst<0.14'`). Run check.py after editing
the pseudocode: it runs every solution in the guide under thousands of random schedules.
"""
import pathlib

import typst

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE.parents[2] / 'web' / 'materiale' / 'apd-test-curs-semafoare.pdf'

OUT.parent.mkdir(parents=True, exist_ok=True)
typst.compile(str(HERE / 'main.typ'), output=str(OUT), root=str(HERE))
print(OUT)
