#!/usr/bin/env python3
"""The Grile zone's questions: assets/data/grile.json, one set per module here
(dei.py, Divide et Impera; rec.py, Recursivitate; bac.py, BAC Subiectele I și II).

Checks every grilă (four distinct options, an explanation, a level) and, for
one with a main, compiles its code and runs it: the output must be exactly the
right option; one with py (bac.py) works its answer out in Python, which must
be the right option too. A grilă marked frag shows statements that its main
repeats, so its cod isn't compiled on its own; one with run compiles run
(cod with a call counter, say) in its place. A module may name its own
levels (NIVELURI). The right option's place is then spread over A–D (seeded,
so a rerun gives the same file); the app shuffles them again anyway.

  python3 tool/grile/build.py"""
import json, os, random, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..', '..')
sys.path.insert(0, HERE)
import bac, dei, rec  # noqa: E402

SETS = [dict(id='rec', materie='Informatică', clasa='10', capitol='3. Recursivitate', mod=rec),
        dict(id='dei', materie='Informatică', clasa='10', capitol='4. Divide et Impera', mod=dei),
        dict(id='bac', materie='Informatică', clasa='12', capitol='6. Probleme grele · în stilul Subiectului III', mod=bac)]
LEVELS = ('ușoară', 'medie', 'grea')


def run(cod, main, tmp, tag):
    src = os.path.join(tmp, tag + '.cpp')
    exe = os.path.join(tmp, tag)
    head = '#include <iostream>\n#include <algorithm>\n#include <sstream>\n#include <cstring>\nusing namespace std;\n'
    open(src, 'w').write(head + (cod or '') + '\n\nint main() {\n    ' + main + '\n    return 0;\n}\n')
    c = subprocess.run(['g++', '-std=c++17', '-O0', '-w', src, '-o', exe], capture_output=True, text=True)
    if c.returncode:
        return None, c.stderr
    r = subprocess.run([exe], capture_output=True, text=True, timeout=10)
    return r.stdout.strip(), ''


def main():
    tmp = tempfile.mkdtemp()
    out, bad = [], []
    for st in SETS:
        mod, rnd = st['mod'], random.Random(st['id'])
        levels = getattr(mod, 'NIVELURI', LEVELS)
        sections, k = [], 0
        for s in mod.S:
            qs = []
            for g in s['intrebari']:
                k += 1
                qid = f"{st['id']}-{k}"
                o = g['o']
                if len(o) != 4 or len(set(o)) != 4 or not all(x.strip() for x in o) or not 0 <= g['a'] < 4:
                    bad.append(f'{qid}: options')
                if not g['e'].strip() or g['n'] not in levels:
                    bad.append(f'{qid}: explanation or level')
                if g['main']:
                    got, err = run(g.get('run') or (None if g.get('frag') else g['cod']), g['main'], tmp, qid.replace('-', '_'))
                    if got != o[g['a']]:
                        bad.append(f'{qid}: {g["q"][:50]!r} runs to {got!r}, the key says {o[g["a"]]!r} {err[:300]}')
                    elif got in [x for i, x in enumerate(o) if i != g['a']]:
                        bad.append(f'{qid}: output equals a wrong option')
                if g.get('py'):
                    got = g['py']()
                    if got != o[g['a']]:
                        bad.append(f'{qid}: {g["q"][:50]!r} works out to {got!r}, the key says {o[g["a"]]!r}')
                    elif got in [x for i, x in enumerate(o) if i != g['a']]:
                        bad.append(f'{qid}: answer equals a wrong option')
                order = list(range(4))
                rnd.shuffle(order)
                q = {'id': qid, 'q': g['q'], 'o': [o[i] for i in order], 'a': order.index(g['a']), 'e': g['e'], 'nivel': g['n']}
                if g['cod']:
                    q['cod'] = g['cod'].replace('#include <algorithm>\n', '').strip('\n')
                if g['main'] or g.get('py'):
                    q['verificat'] = True
                qs.append(q)
            sections.append({'titlu': s['titlu'], 'descriere': s['descriere'], 'intrebari': qs})
        out.append({'id': st['id'], 'materie': st['materie'], 'clasa': st['clasa'], 'capitol': st['capitol'],
                    'titlu': mod.TITLU, 'descriere': mod.DESCRIERE, 'sectiuni': sections})
        print(st['id'], k, 'grile in', len(sections), 'sections,', sum(1 for s in mod.S for g in s['intrebari'] if g['main'] or g.get('py')), 'checked by running')
    if bad:
        print('\n'.join(bad))
        sys.exit(1)
    path = os.path.join(ROOT, 'assets', 'data', 'grile.json')
    open(path, 'w', encoding='utf-8').write(json.dumps({'seturi': out}, ensure_ascii=False, indent=1) + '\n')
    print('wrote', os.path.relpath(path, ROOT))


main()
