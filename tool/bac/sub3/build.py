"""Builds the five "Subiectul al III-lea, peste nivelul BAC" papers and their bareme:
web/materiale/bac/antrenament-sub3-<k>-subiect.pdf / -barem.pdf, listed in
assets/data/bac_antrenament.json (the Antrenament card of the Subiecte BAC tab).

Run check.py first: it tests every solution in sol/ against a brute force.
Needs the Typst compiler for Python (`pip install 'typst<0.14'`).
Usage: python3 tool/bac/sub3/build.py
"""
import json, pathlib, typst
HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parents[2]
OUT = REPO / 'web/materiale/bac'
NUME = ['Divizori primi · zone dreptunghiulare · indicele Hirsch',
        'Rearanjări de cifre · cuvinte compuse · perechi divizibile cu k',
        'Suma pătratelor cifrelor · trasee în tablou · cel mai mare multiplu de 3',
        'Completare la palindrom · ștergerea a k litere · cea mai scurtă perioadă',
        'Divizibil cu exact unul · câștigătorul pe tablă · media exactă']
lista = []
for k in range(1, 6):
    for fel in ('subiect', 'barem'):
        typst.compile(str(HERE / 'main.typ'), output=str(OUT / f'antrenament-sub3-{k}-{fel}.pdf'),
                      root=str(HERE), sys_inputs={'test': str(k), 'fel': fel})
    lista.append({'nume': f'Testul {k}', 'descriere': NUME[k - 1],
                  'subiect': f'/materiale/bac/antrenament-sub3-{k}-subiect.pdf',
                  'barem': f'/materiale/bac/antrenament-sub3-{k}-barem.pdf'})
json.dump(lista, open(REPO / 'assets/data/bac_antrenament.json', 'w'), ensure_ascii=False, indent=1)
print(len(lista), 'teste')
