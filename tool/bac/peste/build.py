#!/usr/bin/env python3
"""Informatică XII, chapters 7 and 8: harder than the BAC papers but only on BAC
material and in the BAC format. Chapter 7 (Subiectul III · un pas peste BAC,
ids 3117–3146, dificil) is p1.py, p2.py, p3.py; chapter 8 (Subiectul III ·
doi pași peste BAC, ids 3147–3176, foarte dificil) is q1.py, q2.py, q3.py.
Each has III.1 (subprograms), III.2 (strings and matrices) and III.3
(efficient algorithms on bac.txt), ten of each.

Compiles every solution, runs it on its tests, checks each answer against an
independent Python brute force, then adds the problems to the details,
exercises.json and problem_quizzes.json and rebuilds summaries.json:

  python3 tool/bac/peste/build.py

The random tests are seeded, so a rerun gives the same files."""
import json, os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..', '..', '..')
sys.path.insert(0, os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
import details  # noqa: E402
import p1, p2, p3, q1, q2, q3  # noqa: E402

GRADE = '12'
SURSA = 'Exercițiu de antrenament (nu e dintr-o variantă BAC)'
DONE = 'Funcția `main`, care citește datele de intrare, apelează subprogramul și afișează rezultatul, este scrisă deja: tu scrii doar subprogramul.'
NORM = lambda s: '\n'.join(l.rstrip() for l in s.replace('\r', '').split('\n')).strip()


CHAPTERS = [
    ('7. Subiectul III · un pas peste BAC', 'dificil', (p1, p2, p3)),  # the first step above grea
    ('8. Subiectul III · doi pași peste BAC', 'foarte dificil', (q1, q2, q3)),
]


def build(CHAPTER, LEVEL, mods, tmp):
    recs, quizzes, bad = {}, {}, []
    P = [p for m in mods for p in m.P]
    ids = [p['id'] for p in P]
    assert len(set(ids)) == len(ids) == 30, 'thirty different ids'
    for p in P:
        pid = p['id']
        if p['kind'] == 'sub':
            main_body = '    ' + p['main'] + '\n    return 0;\n}'
            code = p['code'].rstrip() + '\nint main() {\n' + main_body
            harness = '#include <iostream>\nusing namespace std;\n\nint main() {\n' + main_body
            cerinta = p['cerinta'] + '\n\nScrie definiția completă a subprogramului:\n' + p['antet'] + '\n\n' + DONE
            assert p['antet'] in code, pid
        else:
            code, cerinta = p['code'], p['cerinta']
        src, exe = os.path.join(tmp, pid + '.cpp'), os.path.join(tmp, pid)
        open(src, 'w').write(code)
        c = subprocess.run(['g++', '-std=c++17', '-O2', '-Wall', '-Wextra', src, '-o', exe], capture_output=True, text=True)
        if c.returncode or c.stderr.strip():
            bad.append(f'{pid}: compile\n{c.stderr}')
            continue
        tests = []
        for t in p['tests']:
            if p['kind'] == 'prog' and '\n' not in t and len(t) > 255:
                bad.append(f'{pid}: text over 255 characters')
            r = subprocess.run([exe], input=t, capture_output=True, text=True, timeout=20)
            got, want = NORM(r.stdout), NORM(p['brute'](t))
            if r.returncode or got != want:
                bad.append(f'{pid}: {t[:60]!r} got {got[:80]!r} want {want[:80]!r}')
            tests.append({'input': t, 'output': got})
        assert len(tests) >= 11, pid
        assert len(p['quiz']) == 2, pid
        for q in p['quiz']:
            assert len(set(q['o'])) == len(q['o']) == 4 and 0 <= q['a'] < 4 and q['e'], pid
        rec = {
            'title': p['title'], 'category': CHAPTER, 'difficulty': LEVEL,
            'description': cerinta + ('\n\n' + mods[2].NOTE if p['kind'] == 'eff' else ''),
            'input': p['input'], 'output': p['output'], 'hint': p['hint'], 'constraints': p['constraints'],
            'examples': dict(tests[0]), 'official_solution': {'language': 'C++', 'code': code},
            'tests': tests, 'dificultate_motiv': p['motiv'], 'sursa': SURSA, 'cerinta': cerinta, 'explicatie': p['explicatie'],
        }
        if p['kind'] == 'sub':
            rec['antet'] = p['antet']
            rec['main_verificare'] = harness
        if p['kind'] == 'eff':
            rec['nota_examen'] = mods[2].NOTE
        recs[pid] = rec
        quizzes[pid] = p['quiz']
        print(pid, p['title'], len(tests), 'tests; example ->', tests[0]['output'].replace('\n', ' / ')[:70])
    return recs, quizzes, bad


def main():
    tmp = tempfile.mkdtemp()
    built, bad = [], []
    for chapter, level, mods in CHAPTERS:
        recs, quizzes, b = build(chapter, level, mods, tmp)
        built.append((chapter, recs, quizzes))
        bad += b
    if bad:
        print('\n'.join(bad))
        sys.exit(1)

    allp = details.merge()
    for _, recs, _ in built:
        allp['Informatică'][GRADE].update(recs)
    details.split(allp)

    ex_path = os.path.join(ROOT, 'assets', 'data', 'exercises.json')
    ex = json.load(open(ex_path, encoding='utf-8'))
    qz_path = os.path.join(ROOT, 'assets', 'data', 'problem_quizzes.json')
    qz = json.load(open(qz_path, encoding='utf-8'))
    for CHAPTER, recs, quizzes in built:
        ch = ex['Informatică'][GRADE].setdefault(CHAPTER, [])
        ch[:] = [e for e in ch if e['id'] not in recs] + [{'id': k, 'title': v['title'], 'difficulty': v['difficulty'], 'sursa': SURSA} for k, v in recs.items()]
        qz['Informatică'][GRADE].update(quizzes)
        print(f'all {len(recs)} problems pass and are in Informatică {GRADE} → {CHAPTER} ({len(ch)} problems)')
    open(ex_path, 'w', encoding='utf-8').write(json.dumps(ex, ensure_ascii=False, indent=2) + '\n')
    open(qz_path, 'w', encoding='utf-8').write(json.dumps(qz, ensure_ascii=False, indent=1) + '\n')
    subprocess.run([sys.executable, os.path.join(HERE, '..', '..', 'summaries.py')], check=True)


main()
