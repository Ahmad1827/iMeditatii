"""Construiește web/materiale/lfa-grile-teste.pdf: grilele de LR/LIC/APD din testele 2020–2022 (PDF-ul
„LFA grile distincte cu răspunsuri”, 328 de grile), explicate, grupate pe teme.

Fișierele pe teme (lim, er, af, cls, inch, gram, apd) au câte o grilă #g(nr)[…] fiecare; build.py le
sortează după nr, generează tabelul grilelor repetate (dup.txt) și lista celor sărite (Turing).
Needs the Typst compiler for Python (`pip install typst`). Rulează și check.py după modificări.
"""
import pathlib, re

import typst

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE.parents[2] / 'web' / 'materiale' / 'lfa-grile-teste.pdf'
TOPICS = ['lim', 'er', 'af', 'cls', 'inch', 'gram', 'apd']
TOTAL = 328
IMPORT = '#import "tpl.typ": *\n\n'

seen = {}
for t in TOPICS:
    src = (HERE / f'{t}.typ').read_text().replace(IMPORT, '')
    parts = re.split(r'\n(?=#g\()', '\n' + src.strip())
    parts = [p.strip() for p in parts if p.strip()]
    nums = [int(re.match(r'#g\((\d+)', p).group(1)) for p in parts]
    for n in nums:
        assert n not in seen, f'nr. {n} apare de două ori ({seen[n]}, {t})'
        seen[n] = t
    parts = [p for _, p in sorted(zip(nums, parts))]
    (HERE / f'{t}.typ').write_text(IMPORT + '\n'.join(parts) + '\n')

dups = []
for line in (HERE / 'dup.txt').read_text().splitlines():
    if line.strip():
        f = line.split('|')
        nr, ca, enunt, rasp = f[0], f[1], '|'.join(f[2:-1]), f[-1]
        dups.append((int(nr), int(ca), enunt, rasp))
for nr, ca, _, _ in dups:
    assert nr not in seen and ca in seen, (nr, ca)
dupn = {d[0] for d in dups}
NOENUNT = {78}  # captura are doar variantele, fără enunț
skipped = [n for n in range(1, TOTAL + 1) if n not in seen and n not in dupn and n not in NOENUNT]

rows = ''.join(f'  [{nr}], [{enunt}], [{rasp}], [nr. {ca}],\n' for nr, ca, enunt, rasp in sorted(dups))
(HERE / 'gen.typ').write_text(f'''#import "tpl.typ": *
#let nr-grile = {len(seen)}
#let nr-dup = {len(dups)}
#let nr-sarite = {len(skipped)}
#let tabel-dup = tabel(columns: (auto, 1fr, auto, auto),
  [*nr.*], [*grila*], [*răspuns*], [*explicată la*],
{rows})
#let lista-sarite = [{", ".join(map(str, skipped))}]
''')
OUT.parent.mkdir(parents=True, exist_ok=True)
typst.compile(str(HERE / 'main.typ'), output=str(OUT), root=str(HERE))
print(OUT, len(seen), 'grile,', len(dups), 'repetate,', len(skipped), 'sărite')
