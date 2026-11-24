#!/usr/bin/env python3
"""Puts the built OJI problems (tool/olimpiade/.build/olimpiade.json, from build.py)
into the app: Informatică → "Olimpiade" in assets/data/exercises.json, their
details in assets/data/details/ (through tool/details.py), then the summaries.

  python3 tool/olimpiade/install.py
"""
import json
import re
import os
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / 'tool'))
from details import merge, split  # noqa: E402

GRADE = 'Olimpiade'
ORDER = {'IX': 0, 'X': 1, 'XI-XII': 2}
DROP = ('an', 'clasa', 'nr')

built = json.loads((HERE / '.build' / 'olimpiade.json').read_text(encoding='utf-8'))
items = sorted(built.items(), key=lambda kv: (-kv[1]['an'], ORDER[kv[1]['clasa']], kv[1]['nr']))
years = sorted({v['an'] for _, v in items}, reverse=True)
chapter = {y: f'{i + 1}. OJI {y}' for i, y in enumerate(years)}

ex_path = ROOT / 'assets' / 'data' / 'exercises.json'
ex = json.loads(ex_path.read_text(encoding='utf-8'))
inf = ex['Informatică']
inf[GRADE] = {}
for pid, v in items:
    inf[GRADE].setdefault(chapter[v['an']], []).append(
        {'id': pid, 'title': v['title'], 'difficulty': v['difficulty'], 'sursa': v['sursa']})
ex_path.write_text(json.dumps(ex, ensure_ascii=False, indent=2), encoding='utf-8')

def app_tex(v):
    """TeX the app's formula renderer can't draw (colours, underline) left out."""
    if isinstance(v, str):
        v = re.sub(r'\\color\{[a-z]+\}', '', v)
        return re.sub(r'\\underline\{([^{}]*)\}', r'\1', v)
    if isinstance(v, list):
        return [app_tex(x) for x in v]
    if isinstance(v, dict):
        return {k: (x if k in ('tests', 'official_solution') else app_tex(x)) for k, x in v.items()}
    return v


det = merge()
det['Informatică'][GRADE] = {
    pid: app_tex({**{k: x for k, x in v.items() if k not in DROP}, 'category': chapter[v['an']]}) for pid, v in items}
split(det)

quiz_path = ROOT / 'assets' / 'data' / 'problem_quizzes.json'  # two questions per problem, written in quizzes.json
bank = json.loads(quiz_path.read_text(encoding='utf-8'))
bank['Informatică'][GRADE] = json.loads((HERE / 'quizzes.json').read_text(encoding='utf-8'))
quiz_path.write_text(json.dumps(bank, ensure_ascii=False, indent=1), encoding='utf-8')

subprocess.run([sys.executable, str(ROOT / 'tool' / 'summaries.py')], check=True)
print(f'{len(items)} problems in {len(years)} chapters')
