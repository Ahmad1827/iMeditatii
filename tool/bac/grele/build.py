#!/usr/bin/env python3
"""Informatică XII, chapter 6 (Probleme grele · în stilul Subiectului III): 30
problems, ids 3050–3079. p1.py holds III.1 (subprograms), p2.py III.2 (strings
and matrices), p3.py III.3 (efficient algorithms on bac.txt).

Compiles every solution, runs it on its tests, checks each answer against an
independent Python brute force and writes the records and questions as JSON:

  python3 tool/bac/grele/build.py OUT.json

Then add OUT.json's "problems" to Informatică/12 (tool/details.py merge/split),
list them in exercises.json, add "quizzes" to problem_quizzes.json and run
tool/summaries.py. The random tests are seeded, so a rerun gives the same files."""
import json, os, subprocess, sys, tempfile

sys.set_int_max_str_digits(0)
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import p1, p2, p3  # noqa: E402

CHAPTER = '6. Probleme grele · în stilul Subiectului III'
SURSA = 'Exercițiu de antrenament (nu e dintr-o variantă BAC)'
DONE = 'Funcția `main`, care citește datele de intrare, apelează subprogramul și afișează rezultatul, este scrisă deja: tu scrii doar subprogramul.'
# each problem's step above grea: dificil, foarte dificil, extrem de dificil
D, F, E = 'dificil', 'foarte dificil', 'extrem de dificil'
TREAPTA = {
    '3050': F, '3051': E, '3052': D, '3053': D, '3054': F, '3055': F, '3056': E, '3057': F, '3058': E, '3059': E,
    '3060': F, '3061': F, '3062': D, '3063': D, '3064': E, '3065': D, '3066': E, '3067': F, '3068': D, '3069': F,
    '3070': F, '3071': F, '3072': F, '3073': D, '3074': E, '3075': D, '3076': E, '3077': E, '3078': F, '3079': F,
}
NORM = lambda s: '\n'.join(l.rstrip() for l in s.replace('\r', '').split('\n')).strip()

out, quizzes, bad = {}, {}, []
tmp = tempfile.mkdtemp()
for p in p1.P + p2.P + p3.P:
    pid = p['id']
    if p['kind'] == 'sub':
        main_body = '    ' + p['main'] + '\n    return 0;\n}'
        code = p['code'].rstrip() + '\nint main() {\n' + main_body
        harness = '#include <iostream>\nusing namespace std;\n\nint main() {\n' + main_body
        cerinta = p['cerinta'] + '\n\nScrie definiția completă a subprogramului:\n' + p['antet'] + '\n\n' + DONE
        assert p['antet'] in code
    else:
        code = p['code']
        cerinta = p['cerinta']
    src = os.path.join(tmp, pid + '.cpp')
    exe = os.path.join(tmp, pid)
    open(src, 'w').write(code)
    c = subprocess.run(['g++', '-std=c++17', '-O2', '-Wall', '-Wextra', src, '-o', exe], capture_output=True, text=True)
    if c.returncode != 0 or c.stderr.strip():
        bad.append(f'{pid}: compile\n{c.stderr}')
        continue
    tests = []
    for t in p['tests']:
        if p['kind'] in ('prog',) and ('\n' not in t and len(t) > 255):
            bad.append(f'{pid}: text over 255 characters')
        r = subprocess.run([exe], input=t, capture_output=True, text=True, timeout=20)
        got = NORM(r.stdout)
        want = NORM(p['brute'](t))
        if r.returncode != 0 or got != want:
            bad.append(f'{pid}: {t[:60]!r} got {got[:80]!r} want {want[:80]!r}')
        tests.append({'input': t, 'output': got})
    rec = {
        'title': p['title'],
        'category': CHAPTER,
        'difficulty': TREAPTA[pid],
        'description': cerinta + ('\n\n' + p3.NOTE if p['kind'] == 'eff' else ''),
        'input': p['input'],
        'output': p['output'],
        'hint': p['hint'],
        'constraints': p['constraints'],
        'examples': dict(tests[0]),
        'official_solution': {'language': 'C++', 'code': code},
        'tests': tests,
        'dificultate_motiv': p['motiv'],
        'sursa': SURSA,
        'cerinta': cerinta,
        'explicatie': p['explicatie'],
    }
    if p['kind'] == 'sub':
        rec['antet'] = p['antet']
        rec['main_verificare'] = harness
    if p['kind'] == 'eff':
        rec['nota_examen'] = p3.NOTE
    out[pid] = rec
    for q in p['quiz']:
        assert len(set(q['o'])) == len(q['o']) and 0 <= q['a'] < len(q['o']), pid
    quizzes[pid] = p['quiz']
    print(pid, p['title'], len(tests), 'tests; example ->', tests[0]['output'].replace('\n', ' / ')[:70])

print('\n'.join(bad) if bad else f'all {len(out)} problems pass')
json.dump({'problems': out, 'quizzes': quizzes}, open(sys.argv[1], 'w'), ensure_ascii=False, indent=1)
sys.exit(1 if bad else 0)
