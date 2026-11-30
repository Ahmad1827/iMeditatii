"""APD: exercises on Tema 1 (Manager de comenzi de Black Friday în Java), exec'd by apd.py, before write_course.

Nothing here implements the homework: the outputs are worked out by hand on small inputs
(the model below, checked on the statement's two examples), the mechanisms the homework
asks for (the countdown per order, the waves, the ramp, the counters) are threads of the
app's small language, explored over every interleaving, and the rules, penalties and Java
tools are grile.
"""
from collections import Counter

CT = '10. Tema 1: Black Friday (Java)'
CHAPTERS.append(CT)
TEMA = 'Tema 1 APD (Black Friday)'
TIERS = ['EXPRESS', 'STANDARD', 'ECONOMY']


# ---------------------------------------------------------------- the outputs, by hand
def outputs(orders, lines):
    """orders: [(id, nr, tier)], lines: [(order, product)] -> what the four output files hold.
    order_products_out is given wave by wave (the order inside a wave is free)."""
    known = {o: (n, t) for o, n, t in orders}
    shipped = [(o, n, t) for o, n, t in orders if n > 0]
    per_order = {o: [p for oo, p in lines if oo == o] for o, _, _ in shipped}
    for o, n, _ in shipped:
        assert len(per_order[o]) == n, (o, n, per_order[o])
    waves = {t: [o for o, _, tt in shipped if tt == t] for t in TIERS}
    stats = []
    for t in TIERS:
        k = sum(known[o][0] for o in waves[t])
        stats.append(f'{t},{len(waves[t])},{k},{-(-k // 10)}')
    freq = Counter(p for o, _, _ in shipped for p in per_order[o])
    raport = [f'{p},{c}' for p, c in sorted(freq.items(), key=lambda e: (-e[1], e[0]))[:5]]
    abandoned = [(o, p) for o, p in lines if o not in known]
    ignored = [(o, p) for o, p in lines if o in known and known[o][0] == 0]
    return {'waves': waves, 'per_order': per_order, 'stats': stats, 'raport': raport, 'freq': freq,
            'orders_out': sum(len(w) for w in waves.values()), 'products_out': sum(n for _, n, _ in shipped),
            'abandoned': abandoned, 'ignored': ignored}


EX1_O = [('o_z1educ4', 6, 'EXPRESS'), ('o_lovfpw0', 3, 'ECONOMY'), ('o_dhms1d5', 7, 'STANDARD')]
EX1_P = [('o_z1educ4', 'p_fdj3mele6v'), ('o_dhms1d5', 'p_f4wa9o18ac'), ('o_z1educ4', 'p_l2rxrmr3iu'), ('o_dhms1d5', 'p_17u2b4v409'),
         ('o_lovfpw0', 'p_3jtg509396'), ('o_z1educ4', 'p_fdj3mele6v'), ('o_dhms1d5', 'p_9kbicwfs64'), ('o_z1educ4', 'p_rewpkndf37'),
         ('o_lovfpw0', 'p_vh6bwlkpd4'), ('o_z1educ4', 'p_w8veo5jlz5'), ('o_dhms1d5', 'p_w8veo5jlz5'), ('o_z1educ4', 'p_f4wa9o18ac'),
         ('o_lovfpw0', 'p_fdj3mele6v'), ('o_dhms1d5', 'p_4k1mnu1dvz'), ('o_dhms1d5', 'p_vh6bwlkpd4'), ('o_dhms1d5', 'p_vh6bwlkpd4')]
_e1 = outputs(EX1_O, EX1_P)
assert _e1['stats'] == ['EXPRESS,1,6,1', 'STANDARD,1,7,1', 'ECONOMY,1,3,1'], _e1['stats']
assert _e1['raport'] == ['p_fdj3mele6v,3', 'p_vh6bwlkpd4,3', 'p_f4wa9o18ac,2', 'p_w8veo5jlz5,2', 'p_17u2b4v409,1'], _e1['raport']
EX2_O = [('o_k2m8xq1', 2, 'EXPRESS'), ('o_e7wn0c3', 0, 'STANDARD'), ('o_r5tb9ua', 1, 'ECONOMY')]
EX2_P = [('o_k2m8xq1', 'p_c3v8n1x0qe'), ('o_zz91kpd', 'p_a7d2k9lm0w'), ('o_r5tb9ua', 'p_c3v8n1x0qe'),
         ('o_k2m8xq1', 'p_c3v8n1x0qe'), ('o_zz91kpd', 'p_h4q0w2s8re')]
_e2 = outputs(EX2_O, EX2_P)
assert _e2['stats'] == ['EXPRESS,1,2,1', 'STANDARD,0,0,0', 'ECONOMY,1,1,1'] and _e2['raport'] == ['p_c3v8n1x0qe,3']


def files(orders, lines):
    o = '\n'.join(f'{a},{n},{t}' for a, n, t in orders)
    p = '\n'.join(f'{a},{b}' for a, b in lines)
    return f'`orders.txt`:\n\n```\n{o}\n```\n\n`order_products.txt`:\n\n```\n{p}\n```'


def tc(id, title, diff, statement, fields, hint, solution):
    P.append(problem(id, title, CT, diff, statement, 'calc', {'fields': fields}, hint, solution, TEMA))


def tq(id, title, diff, st, right, wrong, hint, sol):
    P.append(quiz(id, title, CT, diff, st, right, wrong, hint, sol, TEMA))


def stats_fields(r):
    return [txt(t[:3].lower(), f'linia {t}', line, 'tier,nr_comenzi,nr_produse,nr_curse') for t, line in zip(TIERS, r['stats'])]


tc(300, 'Exemplul 1: stats_out.txt', 'ușoară',
   'Exemplul 1 din enunț (`input_a`):\n\n' + files(EX1_O, EX1_P) + '\n\nScrie cele trei linii din `stats_out.txt`.',
   stats_fields(_e1),
   'O linie pe tier, în ordinea EXPRESS, STANDARD, ECONOMY: comenzile expediate, produsele lor și dubele, câte o dubă la fiecare 10 produse începute.',
   'Fiecare tier are câte o comandă: `o_z1educ4` (6 produse), `o_dhms1d5` (7), `o_lovfpw0` (3). Fiecare val are sub 10 produse, deci pleacă o singură dubă, parțială: `EXPRESS,1,6,1`, `STANDARD,1,7,1`, `ECONOMY,1,3,1`.')
tc(301, 'Exemplul 1: raport_out.txt', 'medie',
   'Același Exemplul 1:\n\n' + files(EX1_O, EX1_P) + '\n\nScrie liniile din `raport_out.txt` (cele mai comandate 5 produse), de sus în jos.',
   [txt(f'r{i}', f'linia {i + 1}', l, 'id_produs,nr_bucati') for i, l in enumerate(_e1['raport'])],
   'Numără bucățile fiecărui produs din toate comenzile expediate. Descrescător după număr, la egalitate alfabetic după ID.',
   'Frecvențele: ' + ', '.join(f'`{p}` {c}' for p, c in sorted(_e1['freq'].items(), key=lambda e: (-e[1], e[0]))) +
   '. Primele cinci: `p_fdj3mele6v` și `p_vh6bwlkpd4` cu 3 (`f` < `v`), `p_f4wa9o18ac` și `p_w8veo5jlz5` cu 2, apoi dintre cele cu 1 alfabetic primul: `p_17u2b4v409` (`1` < `3` < `4` < `9` < `l` < `r`).')
tc(302, 'Exemplul 2: comenzi goale și coșuri abandonate', 'ușoară',
   'Exemplul 2 din enunț (`input_d`):\n\n' + files(EX2_O, EX2_P) + '\n\nCâte linii are fiecare fișier de ieșire?',
   [num('o', 'orders_out.txt', _e2['orders_out']), num('p', 'order_products_out.txt', _e2['products_out']), num('s', 'stats_out.txt', 3), num('r', 'raport_out.txt', len(_e2['raport']))],
   '`o_e7wn0c3` are 0 produse (Empty Order), `o_zz91kpd` nu există în `orders.txt` (Abandoned Cart). `stats_out.txt` are mereu trei linii.',
   '`orders_out.txt`: 2 (comanda goală lipsește). `order_products_out.txt`: 2 + 1 = 3 (liniile lui `o_zz91kpd` se ignoră). `stats_out.txt`: 3, cu `STANDARD,0,0,0`. `raport_out.txt`: un singur produs expediat, `p_c3v8n1x0qe` în 3 bucăți, deci o linie.')

D3_O = [('o_k1', 4, 'STANDARD'), ('o_k2', 0, 'EXPRESS'), ('o_k3', 12, 'EXPRESS'), ('o_k4', 3, 'ECONOMY'), ('o_k5', 2, 'EXPRESS')]
D3_P = [('o_k3', 'p_mouse'), ('o_k1', 'p_tv'), ('o_k3', 'p_cablu'), ('o_k9', 'p_tv'), ('o_k3', 'p_cablu'), ('o_k4', 'p_husa'),
        ('o_k3', 'p_mouse'), ('o_k2', 'p_tv'), ('o_k3', 'p_cablu'), ('o_k1', 'p_cablu'), ('o_k3', 'p_husa'), ('o_k5', 'p_tv'),
        ('o_k3', 'p_mouse'), ('o_k4', 'p_cablu'), ('o_k3', 'p_cablu'), ('o_k1', 'p_tv'), ('o_k3', 'p_boxa'), ('o_k5', 'p_mouse'),
        ('o_k3', 'p_cablu'), ('o_k9', 'p_boxa'), ('o_k3', 'p_tv'), ('o_k4', 'p_husa'), ('o_k3', 'p_cablu'), ('o_k1', 'p_boxa')]
_d3 = outputs(D3_O, D3_P)
_f3 = sorted(_d3['freq'].items(), key=lambda e: (-e[1], e[0]))
tc(303, 'Cinci comenzi: câte linii', 'medie',
   'Intrarea:\n\n' + files(D3_O, D3_P) + '\n\nCâte linii are fiecare fișier? Câte linii din `order_products.txt` nu ajung în ieșire?',
   [num('o', 'orders_out.txt', _d3['orders_out']), num('p', 'order_products_out.txt', _d3['products_out']),
    num('a', 'linii de Abandoned Cart', len(_d3['abandoned'])), num('i', 'linii ale unei comenzi cu 0 produse (ignorate)', len(_d3['ignored']))],
   'Comenzile cu 0 produse nu apar nicăieri, nici produsele lor. Liniile cu o comandă care nu e în `orders.txt` sunt coșuri abandonate. Liniile identice se scriu de câte ori apar.',
   f'Comenzi expediate: `o_k1`, `o_k3`, `o_k4`, `o_k5` ({_d3["orders_out"]}). Produse: `4 + 12 + 3 + 2 = {_d3["products_out"]}`. `o_k9` nu există: {len(_d3["abandoned"])} linii abandonate. `o_k2` are 0 produse: linia lui (`o_k2,p_tv`) se ignoră. Verificare: `{_d3["products_out"]} + {len(_d3["abandoned"])} + {len(_d3["ignored"])} = {len(D3_P)}` linii în intrare.')
tc(304, 'Cinci comenzi: stats_out.txt', 'medie',
   'Aceeași intrare:\n\n' + files(D3_O, D3_P) + '\n\nScrie `stats_out.txt`.',
   stats_fields(_d3),
   'EXPRESS are trei comenzi, dar una e goală. O dubă duce 10 produse; restul pleacă într-o cursă parțială.',
   f'EXPRESS: `o_k3` (12) și `o_k5` (2) — `o_k2` nu se expediază, deci 2 comenzi, 14 produse, `14 = 10 + 4`, deci 2 curse: `{_d3["stats"][0]}`. STANDARD: `{_d3["stats"][1]}`. ECONOMY: `{_d3["stats"][2]}`.')
tc(305, 'Cinci comenzi: raport_out.txt', 'grea',
   'Aceeași intrare:\n\n' + files(D3_O, D3_P) + '\n\nScrie `raport_out.txt`, de sus în jos.',
   [txt(f'r{i}', f'linia {i + 1}', l, 'id_produs,nr_bucati') for i, l in enumerate(_d3['raport'])],
   'Doar bucățile expediate contează: nu și cele ale lui `o_k2` sau `o_k9`.',
   'Bucățile expediate: ' + ', '.join(f'`{p}` {c}' for p, c in _f3) + '. `p_tv` apare de 6 ori în fișier, dar `o_k2,p_tv` și `o_k9,p_tv` nu se expediază. La egalitate, alfabetic: `p_mouse` < `p_tv`. Raportul: ' + ', '.join(f'`{l}`' for l in _d3['raport']) + '.')
tc(306, 'Ordinea valurilor în orders_out.txt', 'ușoară',
   'Aceeași intrare:\n\n' + files(D3_O, D3_P) + '\n\nScrie ID-urile comenzilor din `orders_out.txt` în ordinea valurilor, despărțite prin virgulă. Într-un val ordinea e liberă.',
   [txt('w', 'comenzile, în ordine', 'o_k3,o_k5,o_k1,o_k4|o_k5,o_k3,o_k1,o_k4', 'o_a,o_b,...')],
   'Întâi valul EXPRESS, apoi STANDARD, apoi ECONOMY. Comanda goală nu apare.',
   'EXPRESS: `o_k3`, `o_k5` (oricare primul); STANDARD: `o_k1`; ECONOMY: `o_k4`. Checkerul verifică ordinea valurilor, apoi sortează liniile.')
tc(307, 'Câte curse', 'ușoară',
   'Câte curse (`nr_curse`) are un val cu numărul de produse dat? Exemplul din enunț: 21 de produse în EXPRESS, 0 în STANDARD și 10 în ECONOMY dau `3, 0, 1`.',
   [num('a', '35 de produse', 4), num('b', '40 de produse', 4), num('c', '9 produse', 1), num('d', '0 produse', 0), num('e', '101 produse', 11)],
   'Loturi de exact 10, plus o cursă parțială dacă rămân între 1 și 9.', 'O cursă la fiecare 10 produse începute: 35 → 3 pline + 1 parțială = 4; 40 → 4; 9 → 1; 0 → 0 (val gol, nicio cursă); 101 → 11.')
tc(308, 'Comenzile împărțite între P agenți', 'medie',
   '`orders.txt` are `N = 10` comenzi (liniile 0..9), iar `P = 4`. Fiecare agent de nivel 1 cu ID-ul `id` ia liniile `[start, end)`, cu `start = id · N / P`, `end = min((id + 1) · N / P, N)` (împărțire întreagă), ca în laboratoare. Câte comenzi ia fiecare?',
   [num(f'a{i}', f'agentul {i}', (min((i + 1) * 10 // 4, 10)) - i * 10 // 4) for i in range(4)],
   'Calculează capetele: `0, 10/4, 20/4, 30/4, 10`.',
   'Capetele: `0, 2, 5, 7, 10`, deci 2, 3, 2, 3 comenzi: aproximativ egal, fiecare comandă la exact un agent. Pentru fișier, același calcul se poate face pe octeți (cu ajustarea la început de linie) sau pe linii.')
tc(309, 'Rampa: cât așteaptă depozitul', 'medie',
   'Într-un val trebuie expediate 47 de produse. Rampa ține cel mult 20, un curier ia exact 10 dintr-o dată, iar la închiderea valului restul pleacă într-o cursă parțială.',
   [num('p', 'câte curse pline', 4), num('r', 'câte produse are cursa parțială', 7), num('c', 'nr_curse în stats_out.txt', 5), num('m', 'câte produse sunt cel mult pe rampă în același timp', 20)],
   'Curierii pornesc doar cu dube pline cât timp valul e deschis.', '47 = 4 · 10 + 7: patru curse pline, apoi, la închiderea valului, una parțială cu 7. `nr_curse = 5`. Pe rampă stau cel mult 20 de produse: un agent care găsește rampa plină așteaptă un loc (fără busy waiting).')
tc(310, 'Câte thread-uri', 'ușoară',
   'Programul rulează cu `P = 4`. Fiecare nivel are cel mult `P` thread-uri, la fel pool-ul ForkJoin al raportului.',
   [num('n', 'thread-uri de lucru, cel mult, pe cele trei niveluri', 12), num('t', 'cu pool-ul ForkJoin', 16), num('c', 'de câte ori se creează grupul de pe nivelul 2 pentru trei valuri', 1)],
   'Thread-urile se pornesc o singură dată, la început, și se termină o singură dată, la final.',
   '`3 · 4 = 12` pe niveluri, plus cel mult 4 în ForkJoinPool: 16 (fără `main`). Grupurile nu se recreează între valuri (-20p): același set de thread-uri trece prin toate trei.')


def fj_leaves(n, t):
    if n <= t:
        return 1, 0
    a, b = fj_leaves(n // 2, t), fj_leaves(n - n // 2, t)
    return a[0] + b[0], a[1] + b[1] + 1


_l100, _s100 = fj_leaves(100, 10)
tc(311, 'RecursiveTask pentru raport', 'medie',
   'Frecvențele produselor se agregă cu un `RecursiveTask` pe lista celor `N = 100` de linii expediate: dacă intervalul are cel mult `T = 10` linii, le numără direct; altfel îl împarte în două jumătăți (`n / 2` și `n - n / 2`), face `fork()` pe una, `compute()` pe cealaltă, `join()` și combină hărțile.',
   [num('f', 'câte sarcini numără direct (frunze)', _l100), num('s', 'câte sarcini se împart', _s100), num('d', 'adâncimea arborelui (nivelul rădăcinii 0)', 4)],
   'Urmărește dimensiunile: 100 → 50, 50 → 25, 25 → 12, 13 → ...',
   f'100 → 50 + 50 → câte 25 + 25 → 12 + 13 → 6 + 6 și 6 + 7: fiecare 25 dă 4 frunze, deci `{_l100}` frunze și `{_s100}` sarcini împărțite (un arbore binar: frunze - 1). Adâncimea: 100, 50, 25, 12/13, 6/7 — nivelul 4.')
tc(312, 'Punctajul', 'ușoară',
   'O temă trece 31 din cele 40 de subteste (2p fiecare), iar README-ul și codul primesc 15p din 20. La corectare se găsește busy waiting. Câte puncte primește?',
   [num('t', 'testele automate', 62), num('b', 'înainte de penalizări', 77), num('f', 'final', 57)],
   '10 teste × 4 subteste × 2p = 80p; claritatea 20p; busy waiting: -20p.', '`31 · 2 = 62`, `62 + 15 = 77`, `77 - 20 = 57`.')

