#!/usr/bin/env python3
"""Informatică X, chapter 4 (Divide et Impera): 30 more problems, ids 3087–3116
(problems_a.py, problems_b.py): binary search on vectors and on the answer,
fast multiplication and powers, MergeSort counting, the closest pair, fractals,
folds, Hanoi, divide et impera on strings and bits.

Compiles every solution, runs it on its tests, checks each answer against a
Python brute force, then adds the problems to the details, exercises.json and
problem_quizzes.json and rebuilds summaries.json:

  python3 tool/dei/build.py

The random tests are seeded, so a rerun gives the same files."""
import json, os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..', '..')
sys.path.insert(0, os.path.join(HERE, '..'))
sys.path.insert(0, HERE)
import details  # noqa: E402
import problems_a, problems_b  # noqa: E402

CHAPTER = '4. Divide et Impera'
GRADE = '10'
NORM = lambda s: '\n'.join(l.rstrip() for l in s.replace('\r', '').split('\n')).strip()
P = problems_a.P + problems_b.P


def main():
    tmp = tempfile.mkdtemp()
    recs, quizzes, bad = {}, {}, []
    ids = [p['id'] for p in P]
    assert len(set(ids)) == len(ids), 'an id twice'
    for p in P:
        pid = p['id']
        src, exe = os.path.join(tmp, pid + '.cpp'), os.path.join(tmp, pid)
        open(src, 'w').write(p['code'])
        c = subprocess.run(['g++', '-std=c++17', '-O2', '-Wall', '-Wextra', src, '-o', exe], capture_output=True, text=True)
        if c.returncode or c.stderr.strip():
            bad.append(f'{pid}: compile\n{c.stderr}')
            continue
        tests = []
        for t in p['tests']:
            r = subprocess.run([exe], input=t, capture_output=True, text=True, timeout=20)
            got, want = NORM(r.stdout), NORM(p['brute'](t))
            if r.returncode or got != want:
                bad.append(f'{pid}: {t[:50]!r} got {got[:60]!r} want {want[:60]!r}')
            tests.append({'input': t, 'output': got})
        assert 2 <= len(p['quiz']) <= 5, pid
        for q in p['quiz']:
            assert len(set(q['o'])) == len(q['o']) and 0 <= q['a'] < len(q['o']) and q['e'], pid
        recs[pid] = {
            'title': p['title'], 'category': CHAPTER, 'difficulty': p['difficulty'],
            'description': p['cerinta'], 'input': p['input'], 'output': p['output'],
            'hint': p['hint'], 'constraints': p['constraints'], 'examples': dict(tests[0]),
            'official_solution': {'language': 'C++', 'code': p['code'].rstrip() + '\n'},
            'tests': tests, 'cerinta': p['cerinta'], 'explicatie': p['explicatie'],
        }
        quizzes[pid] = p['quiz']
        print(pid, p['title'], len(tests), 'tests; example ->', tests[0]['output'].replace('\n', ' / ')[:60])
    if bad:
        print('\n'.join(bad))
        sys.exit(1)

    allp = details.merge()
    allp['Informatică'][GRADE].update(recs)
    details.split(allp)

    ex_path = os.path.join(ROOT, 'assets', 'data', 'exercises.json')
    ex = json.load(open(ex_path, encoding='utf-8'))
    ch = ex['Informatică'][GRADE][CHAPTER]
    ch[:] = [e for e in ch if e['id'] not in recs] + [{'id': k, 'title': v['title'], 'difficulty': v['difficulty']} for k, v in recs.items()]
    open(ex_path, 'w', encoding='utf-8').write(json.dumps(ex, ensure_ascii=False, indent=2) + '\n')

    qz_path = os.path.join(ROOT, 'assets', 'data', 'problem_quizzes.json')
    qz = json.load(open(qz_path, encoding='utf-8'))
    qz['Informatică'][GRADE].update(quizzes)
    open(qz_path, 'w', encoding='utf-8').write(json.dumps(qz, ensure_ascii=False, indent=1) + '\n')

    subprocess.run([sys.executable, os.path.join(HERE, '..', 'summaries.py')], check=True)
    print(f'all {len(recs)} problems pass and are in Informatică {GRADE} → {CHAPTER} ({len(ch)} problems)')


main()
