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

# ---------------------------------------------------------------- the mechanisms, every interleaving
NOTE = 'Modelăm tema în mic: fiecare fir e un thread al temei, iar `x = x + 1` pe o variabilă partajată se execută în doi pași (citește, apoi scrie). '

outcomes(320, 'Comanda marcată prea devreme', CT, 'ușoară',
         NOTE + 'Agentul de nivel 1 `A` are o comandă cu 2 produse; `W1` și `W2` (nivelul 2) expediază câte unul. `A` scrie comanda în `orders_out.txt` fără să aștepte, iar `out` ține câte produse erau expediate atunci.',
         '''
shared shipped = 0, out = 0
lock m
thread A:
  out = shipped
thread W1:
  lock(m)
  shipped = shipped + 1
  unlock(m)
thread W2:
  lock(m)
  shipped = shipped + 1
  unlock(m)
''', 'out', [0, 1, 2],
         '`A` poate citi oricând: înainte de ambele, între ele sau după.',
         '`0`, `1` sau `2`. Doar `2` e corect: o comandă primește `,shipped` abia după ce toate produsele ei au fost expediate (altfel -20p). Lock-ul protejează contorul, dar nu îl face pe `A` să aștepte.', source=TEMA)

fix(321, 'Agentul află că s-au expediat toate', CT, 'medie',
    NOTE + 'Cele două produse ale comenzii lui `A` sunt expediate de `W1` și `W2`, fiecare scriind linia lui (`p1 = 1`, `p2 = 1`). `A` scrie comanda (`ord = p1 + p2`) doar după ce sunt scrise amândouă.',
    '''
shared p1 = 0, p2 = 0, ord = 0
thread A:
  ord = p1 + p2
thread W1:
  p1 = 1
thread W2:
  p2 = 1
''', {'ord': 2}, '''
shared p1 = 0, p2 = 0, ord = 0
sem done = 0
thread A:
  P(done)
  P(done)
  ord = p1 + p2
thread W1:
  p1 = 1
  V(done)
thread W2:
  p2 = 1
  V(done)
''', 'Un semafor pe comandă, pornit de la 0: fiecare sarcină face `V` după ce și-a scris linia, iar agentul face `P` de câte ori are produse (în Java: `new Semaphore(0)` și `acquire(nr_produse)`).',
    '',
    forbid=('lock',), source=TEMA)

fix(322, 'Contorul comenzii și semnalul', CT, 'grea',
    NOTE + 'De data asta produsele comenzii sunt numărate într-un singur contor, `shipped`, crescut de fiecare sarcină. `A` scrie `out = shipped` când comanda e gata.',
    '''
shared shipped = 0, out = 0
thread A:
  out = shipped
thread W1:
  shipped = shipped + 1
thread W2:
  shipped = shipped + 1
''', {'shipped': 2, 'out': 2}, '''
shared shipped = 0, out = 0
lock m
sem done = 0
thread A:
  P(done)
  P(done)
  out = shipped
thread W1:
  lock(m)
  shipped = shipped + 1
  unlock(m)
  V(done)
thread W2:
  lock(m)
  shipped = shipped + 1
  unlock(m)
  V(done)
''', 'Sunt două probleme: incrementările se pot pierde și `A` nu așteaptă. Fiecare cere alt mecanism.', source=TEMA)

schedule(323, 'Statistica pierde produse', CT, 'ușoară',
         NOTE + 'Trei thread-uri de nivel 2 cresc același contor `nr_produse` din statistici, fără sincronizare.',
         '''
shared nr_produse = 0
thread W1:
  nr_produse = nr_produse + 1
thread W2:
  nr_produse = nr_produse + 1
thread W3:
  nr_produse = nr_produse + 1
''', 'Toate trei trebuie să citească 0 înainte ca vreunul să scrie.',
         'O ordine: `W1 W2 W3 W1 W2 W3`: toate citesc 0, toate scriu 1. De aceea enunțul cere acces sincronizat la contoare (`synchronized` sau `AtomicInteger`).', goal={'nr_produse': 1}, source=TEMA)

fix(324, 'Contoarele din stats', CT, 'ușoară',
    NOTE + 'Două sarcini cresc `nr_produse`, iar un curier crește `nr_curse`. La final trebuie `nr_produse = 2`, `nr_curse = 1`.',
    '''
shared nr_produse = 0, nr_curse = 0
thread W1:
  nr_produse = nr_produse + 1
thread W2:
  nr_produse = nr_produse + 1
thread C:
  nr_curse = nr_curse + 1
''', {'nr_produse': 2, 'nr_curse': 1}, '''
shared nr_produse = 0, nr_curse = 0
lock m
thread W1:
  lock(m)
  nr_produse = nr_produse + 1
  unlock(m)
thread W2:
  lock(m)
  nr_produse = nr_produse + 1
  unlock(m)
thread C:
  nr_curse = nr_curse + 1
''', 'Doar contorul scris de mai multe fire are nevoie de protecție.', source=TEMA)

WAVE = '''
shared log = 0
lock f
thread A:
  lock(f)
  log = log * 10 + 1
  unlock(f)
thread B:
  lock(f)
  log = log * 10 + 2
  unlock(f)
'''
outcomes(325, 'Scrierea sincronizată nu ține ordinea valurilor', CT, 'ușoară',
         NOTE + 'Agentul `A` scrie o comandă EXPRESS (cifra 1), agentul `B` una STANDARD (cifra 2), fiecare sub lock-ul fișierului. `log` păstrează cifrele în ordinea scrierii: `12` înseamnă EXPRESS, apoi STANDARD.',
         WAVE, 'log', [12, 21],
         'Lock-ul face ca scrierile să nu se amestece, dar nu spune cine scrie primul.',
         '`12` sau `21`. `21` încalcă ordinea valurilor: o comandă STANDARD apare înaintea uneia EXPRESS. Lipsește bariera dintre valuri.', source=TEMA)
schedule(326, 'STANDARD înaintea lui EXPRESS', CT, 'ușoară',
         NOTE + 'Același program: `A` scrie o comandă EXPRESS (1), `B` una STANDARD (2).',
         WAVE, '`B` trebuie să ia lock-ul primul.', 'O ordine: `B B B B A A A A`: `log = 2`, apoi `21`.', goal={'log': 21}, source=TEMA)
fix(327, 'Bariera dintre valuri', CT, 'medie',
    NOTE + 'Fă ca `B` (STANDARD) să scrie mereu după `A` (EXPRESS), așa cum trec agenții de nivel 1 de la un val la altul.',
    WAVE, {'log': 12}, '''
shared log = 0
lock f
barrier v = 2
thread A:
  lock(f)
  log = log * 10 + 1
  unlock(f)
  await(v)
thread B:
  await(v)
  lock(f)
  log = log * 10 + 2
  unlock(f)
''', 'Ambii agenți ajung la o barieră la sfârșitul valului EXPRESS; `B` nu are nimic în EXPRESS, dar trebuie să aștepte și el.', forbid=('sem',), source=TEMA)
fix(328, 'Trei valuri, doi agenți', CT, 'grea',
    NOTE + '`A` are o comandă EXPRESS (1) și una ECONOMY (3), `B` una STANDARD (2). Ordinea corectă e `123`. Bariera de aici nu se reia, deci declară câte una pentru fiecare închidere de val (în Java, același `CyclicBarrier` se reutilizează).',
    '''
shared log = 0
lock f
thread A:
  lock(f)
  log = log * 10 + 1
  unlock(f)
  lock(f)
  log = log * 10 + 3
  unlock(f)
thread B:
  lock(f)
  log = log * 10 + 2
  unlock(f)
''', {'log': 123}, '''
shared log = 0
lock f
barrier v1 = 2, v2 = 2
thread A:
  lock(f)
  log = log * 10 + 1
  unlock(f)
  await(v1)
  await(v2)
  lock(f)
  log = log * 10 + 3
  unlock(f)
thread B:
  await(v1)
  lock(f)
  log = log * 10 + 2
  unlock(f)
  await(v2)
''', 'Fiecare agent trece prin toate valurile și așteaptă la sfârșitul fiecăruia, chiar dacă nu are nicio comandă în el.', forbid=('sem',), source=TEMA)

schedule(329, 'Curierul așteaptă cu lock-ul luat', CT, 'medie',
         NOTE + 'Rampa are loc pentru un produs (`free = 1`). Agenții din depozit și curierul folosesc toți lock-ul `r` al rampei, iar așteptarea pe semafoare se face cu lock-ul luat.',
         '''
shared ramp = 0
lock r
sem free = 1, full = 0
thread W1:
  lock(r)
  P(free)
  ramp = ramp + 1
  V(full)
  unlock(r)
thread W2:
  lock(r)
  P(free)
  ramp = ramp + 1
  V(full)
  unlock(r)
thread C:
  lock(r)
  P(full)
  ramp = ramp - 1
  V(free)
  unlock(r)
''', 'Ce se întâmplă dacă un thread adoarme pe un semafor ținând lock-ul de care are nevoie cel care l-ar trezi?',
         'O ordine: `C C`: curierul ia lock-ul și adoarme în `P(full)`; agenții nu mai pot lua lock-ul ca să pună produsul. Altă ordine: `W1` pune produsul, `W2` ia lock-ul și așteaptă loc, curierul așteaptă lock-ul. Regula: nu aștepta pe o condiție ținând lock-ul (în Java `wait()` eliberează monitorul, un `Semaphore` nu).', deadlock=True, source=TEMA)

outcomes(330, 'Curierul numără rampa fără sincronizare', CT, 'medie',
         NOTE + 'Două sarcini pun câte un produs pe rampă; curierul se uită o singură dată cât e pe rampă (`seen`).',
         '''
shared ramp = 0, seen = 0
lock r
thread W1:
  lock(r)
  ramp = ramp + 1
  unlock(r)
thread W2:
  lock(r)
  ramp = ramp + 1
  unlock(r)
thread C:
  seen = ramp
''', 'seen', [0, 1, 2],
         'Curierul nu ia lock-ul și nu așteaptă nimic.',
         '`0`, `1` sau `2`: un curier care „se uită” nu știe când lotul e complet. De aici cele două semafoare ale producător–consumator: locuri libere și produse puse.', source=TEMA)

fix(331, 'Rampa: producător–consumator', CT, 'grea',
    NOTE + 'O rampă în mic: încap **2** produse, un curier ia lotul de 2, iar la închiderea valului, ultimul produs. Trei agenți din depozit pun câte un produs (`ramp = ramp + 1`). Curierul notează câte produse găsește când pleacă cu lotul (`got`) și la ultima cursă (`last`). La final trebuie `got = 2` (lot plin, rampa n-a depășit capacitatea), `last = 1` și `ramp = 0`.',
    '''
shared ramp = 0, got = 0, last = 0
thread W1:
  ramp = ramp + 1
thread W2:
  ramp = ramp + 1
thread W3:
  ramp = ramp + 1
thread C:
  got = ramp
  ramp = ramp - 2
  last = ramp
  ramp = ramp - 1
''', {'got': 2, 'last': 1, 'ramp': 0}, '''
shared ramp = 0, got = 0, last = 0
lock m
sem free = 2, full = 0
thread W1:
  P(free)
  lock(m)
  ramp = ramp + 1
  unlock(m)
  V(full)
thread W2:
  P(free)
  lock(m)
  ramp = ramp + 1
  unlock(m)
  V(full)
thread W3:
  P(free)
  lock(m)
  ramp = ramp + 1
  unlock(m)
  V(full)
thread C:
  P(full)
  P(full)
  lock(m)
  got = ramp
  ramp = ramp - 2
  unlock(m)
  V(free)
  V(free)
  P(full)
  lock(m)
  last = ramp
  ramp = ramp - 1
  unlock(m)
''', 'Semaforul `free` (capacitatea) oprește al treilea produs până pleacă lotul, `full` îl ține pe curier până lotul e complet, iar lock-ul protejează rampa. Fără `free`, curierul ar putea găsi 3.', source=TEMA)

# ---------------------------------------------------------------- grile: the rules
tq(340, 'Când e o comandă shipped', 'ușoară', 'Când primește o comandă linia `,shipped` în `orders_out.txt`?',
   'după ce toate produsele ei au fost scrise în `order_products_out.txt` și puse pe rampă', ['când primul ei produs a fost expediat', 'când curierul a plecat cu ultimul ei produs', 'imediat ce agentul de nivel 1 a creat sarcinile ei'],
   'O sarcină se consideră încheiată după scriere și după depunerea pe rampă.', 'Comanda e scrisă de agentul ei de nivel 1, abia după ce s-au terminat toate sarcinile create pentru ea. Marcarea mai devreme: -20p.')
tq(341, 'Comanda cu 0 produse', 'ușoară', 'Ce se întâmplă cu o comandă din `orders.txt` cu `nr_produse = 0`?',
   'nu apare în fișierele de ieșire, iar liniile ei din `order_products.txt` se ignoră', ['apare în `orders_out.txt` cu `0,shipped`', 'produsele ei se expediază, dar comanda nu', 'programul se termină cu eroare'],
   'Empty Order.', 'Comanda goală lipsește din `orders_out.txt` și nu se numără în `stats_out.txt`; liniile ei, dacă există, nu se expediază.')
tq(342, 'Coșul abandonat', 'ușoară', 'O linie din `order_products.txt` are un ID de comandă care nu există în `orders.txt`. Ce faci cu ea?',
   'nu apare în nicio ieșire (Abandoned Cart)', ['o expediezi în valul ECONOMY', 'o numeri doar în raport', 'o expediezi, dar fără comandă în `orders_out.txt`'],
   'Produsul a fost pus în coș, dar comanda nu a fost trimisă.', 'Coșurile abandonate nu se expediază și nu intră nici în raport, nici în statistici.')
tq(343, 'Linii identice', 'ușoară', 'În `order_products.txt` linia `o_a,p_x` apare de 3 ori. Câte linii `o_a,p_x,shipped` trebuie să apară în `order_products_out.txt`?',
   '3', ['1', '0, liniile duplicate sunt invalide', 'depinde de câte thread-uri le-au preluat'],
   'Fiecare linie e un produs separat.', 'Produsul a fost comandat în 3 bucăți; fiecare bucată se expediază separat (de unde și cele 3 bucăți în raport).')
tq(344, 'Ce verifică checkerul', 'medie', 'Cum compară checkerul `orders_out.txt` și `order_products_out.txt` cu referința?',
   'verifică ordinea valurilor, apoi sortează liniile și le compară', ['linie cu linie, exact', 'doar numărul de linii', 'sortează liniile, fără să verifice ordinea valurilor'],
   'Într-un val ordinea liniilor e liberă.', '`stats_out.txt` și `raport_out.txt` se compară exact, linie cu linie; celelalte două: ordinea valurilor, apoi conținutul sortat.')
tq(345, 'Fișierele de intrare', 'ușoară', 'Cum citesc agenții de nivel 1 `orders.txt`?',
   'în paralel: fiecare citește o parte a fișierului, iar fiecare comandă e preluată de exact un thread', ['`main` îl citește și împarte comenzile prin argumente', 'fiecare agent citește tot fișierul și ia comenzile cu ID-ul potrivit', 'un singur agent îl citește și pune comenzile într-o coadă'],
   'Pasul 1: Citirea comenzilor.', 'Fiecare thread se ocupă de o parte a fișierului, aproximativ egală; în `order_products.txt` caută apoi produsele comenzilor lui (poate indexa totul într-o singură parcurgere).')
tq(346, 'Valul gol', 'medie', 'Niciun agent nu are comenzi STANDARD. Ce se întâmplă cu valul STANDARD?',
   'se încheie cu zero curse, iar `stats_out.txt` are linia `STANDARD,0,0,0`', ['se sare, iar `stats_out.txt` nu are linie pentru STANDARD', 'curierii fac o cursă goală', 'programul trece direct la raport'],
   'Un val fără produse se încheie cu zero curse.', '`stats_out.txt` are mereu exact trei linii. Agenții trec totuși prin val și așteaptă închiderea lui.')
tq(347, 'Agentul fără comenzi în val', 'medie', 'Un agent de nivel 1 nu are nicio comandă EXPRESS. Ce face în valul EXPRESS?',
   'așteaptă și el ca toți ceilalți agenți să termine valul, apoi trece la STANDARD', ['trece direct la valul STANDARD', 'se termină și e repornit în valul următor', 'preia comenzi de la alt agent'],
   '„Un thread care nu are nicio comandă într-un val trebuie să aștepte și el.”', 'Altfel ar putea scrie comenzi STANDARD cât timp alții încă scriu EXPRESS. Thread-urile nu se repornesc între valuri (-20p).')
tq(348, 'Linia se scrie imediat', 'medie', 'De ce nu e voie să păstrezi liniile într-o colecție și să le scrii la final, în ordinea valurilor?',
   'ordinea valurilor trebuie să vină din momentul expedierii; asta ar fi „valuri simulate” (-30p)', ['ar fi prea lent pentru limita de 60 s', 'colecțiile Java nu sunt thread-safe', 'checkerul nu citește fișiere scrise la final'],
   'Penalizarea: produsele expediate amestecat, liniile scrise la final în ordine.', 'Fiecare linie se scrie imediat după ce produsul sau comanda a fost expediat(ă); ordinea în fișier trebuie să fie o consecință a sincronizării pe valuri.')
tq(349, 'Thread-urile de nivel 2 nu verifică', 'medie', 'Ce n-ar trebui să facă un thread de nivel 2 înainte să scrie linia unui produs?',
   'să verifice dacă produsul a fost deja marcat `,shipped`', ['să ia lock-ul fișierului', 'să aștepte un loc liber pe rampă', 'să preia sarcina din coadă'],
   'Sarcinile trebuie împărțite astfel încât niciun produs să nu fie preluat de două ori.', 'Dacă fiecare produs e într-o singură sarcină, preluată de un singur thread, verificarea e inutilă: -10p. Scrierea în fișier rămâne sincronizată.')
tq(350, 'Rampa plină', 'ușoară', 'Rampa are 20 de produse. Ce face un agent din depozit care vrea să pună încă unul?',
   'se blochează până se eliberează un loc', ['îl pune oricum, rampa se mărește', 'îl dă direct unui curier', 'renunță și pune sarcina înapoi'],
   'Producător–consumator cu buffer limitat.', 'Așteaptă un loc fără busy waiting: un `Semaphore` cu 20 de permise, o coadă blocantă de capacitate 20, sau `wait()`/`notifyAll()` pe monitorul rampei.')
tq(351, 'Curierii în timpul valului', 'medie', 'Pe rampă sunt 7 produse și valul nu s-a închis. Ce face un curier?',
   'așteaptă: în timpul valului pleacă doar cu loturi de exact 10', ['pleacă cu cele 7', 'ia 7 și așteaptă încă 3 în dubă', 'pleacă cu cele 7 doar dacă rampa e plină'],
   'Cursa parțială e doar la închiderea valului.', 'Cât valul e deschis, un lot are exact 10 produse. După ce toate produsele valului au ajuns pe rampă, curierii iau loturile pline rămase și, dacă rămân 1–9 produse, unul face o cursă parțială.')
tq(352, 'Dubele nu amestecă valuri', 'medie', 'La închiderea valului EXPRESS pe rampă rămân 4 produse EXPRESS. Pot pleca împreună cu 6 produse STANDARD?',
   'nu: fiecare cursă transportă produse dintr-un singur val; pleacă o cursă parțială cu 4', ['da, dacă dubele sunt pline', 'da, cursa se numără la STANDARD', 'da, cursa se numără la amândouă'],
   'Cursele se numără o singură dată, pe tier.', 'Cele 4 pleacă într-o cursă parțială numărată la EXPRESS. Abia apoi agenții pot trimite sarcinile valului STANDARD.')
tq(353, 'Când se trimit sarcinile următorului val', 'medie', 'Când pot agenții de nivel 1 să creeze sarcinile valului STANDARD?',
   'după ce valul EXPRESS s-a închis: comenzile scrise și toate produsele plecate de pe rampă', ['imediat ce și-au creat sarcinile EXPRESS', 'când rampa are loc', 'după ce primul curier EXPRESS a plecat'],
   'Un val se încheie după ce comenzile lui au fost scrise în `orders_out.txt` și toate produsele au plecat în curse.', 'Altfel produsele STANDARD ar putea fi expediate înaintea celor EXPRESS.')
tq(354, 'Raportul', 'ușoară', 'Cu ce trebuie calculate frecvențele din raport?',
   '`ForkJoinPool` și `RecursiveTask`, în afara metodei `main`', ['un `ExecutorService` cu `Future`-uri', 'secvențial, în `main`, după închiderea ultimului val', 'de thread-urile de nivel 2, în timpul expedierii'],
   'Penalizare de -20p altfel.', 'Agregarea se face cu ForkJoin; sortarea și selecția primelor 5 pot fi secvențiale, într-un thread de lucru, dar nu în `main`.')
tq(355, 'Egalitate în raport', 'ușoară', 'Produsele `p_b` și `p_a` au câte 4 bucăți, `p_c` are 5. Care e ordinea în raport?',
   '`p_c`, `p_a`, `p_b`', ['`p_c`, `p_b`, `p_a`', '`p_a`, `p_b`, `p_c`', '`p_b`, `p_a`, `p_c`'],
   'Descrescător după bucăți, apoi alfabetic.', '5 > 4, iar între cele cu 4: `p_a` < `p_b`.')
tq(356, 'Thread-uri pentru fiecare comandă', 'ușoară', 'Ce penalizare are o temă care creează câte un thread nou pentru fiecare comandă?',
   'depășește limita de P thread-uri (-30p)', ['niciuna, dacă rezultatele sunt corecte', '-10p', '-100p'],
   '„Nu creați câte un thread nou pentru fiecare comandă, pentru fiecare produs sau pentru fiecare val.”', 'Fiecare nivel are cel mult `P` thread-uri, pornite o singură dată la început; munca se împarte între ele.')
tq(357, 'Recrearea între valuri', 'ușoară', 'O temă pornește cele trei grupuri de thread-uri din nou pentru fiecare val. Cât pierde?',
   '-20p', ['-10p', '-30p', '-100p'], 'Thread-urile se pornesc o singură dată și se termină o singură dată.', 'Recrearea grupurilor de thread-uri între valuri: -20p.')
tq(358, 'Nedeterminism', 'medie', 'O temă trece testele doar la unele rulări. Ce penalizare primește?',
   '-100p', ['-20p', 'pierde doar punctele testelor picate la rularea oficială', '-30p'], 'Blocajele și rezultatele nedeterministe se tratează la fel.',
   'Deadlock sau rezultate nedeterministe: -100p, ca și implementarea secvențială.')
tq(359, 'Busy waiting', 'medie', 'Care dintre următoarele e așteptare activă (busy waiting)?',
   '`while (remaining.get() > 0) { }` în agentul de nivel 1', ['`semaphore.acquire(n)`', '`barrier.await()`', '`wait()` într-un bloc `synchronized`, în buclă cu condiția'],
   'Firul ocupă procesorul cât timp așteaptă.', 'Bucla goală consumă CPU (-20p). `acquire`, `await` și `wait()` adorm firul până e trezit; bucla din jurul lui `wait()` doar re-verifică condiția după trezire.')
tq(360, 'Ce înseamnă secvențial', 'medie', 'Care implementare primește -100p ca „secvențială”?',
   'thread-urile pornesc, dar `main` scrie singur toate fișierele de ieșire', ['nivelul 2 are un singur thread pentru `P = 1`', 'sortarea raportului e secvențială', 'agenții de nivel 1 citesc fișierul pe rând, câte o linie'],
   'Output scris direct, fără prelucrarea produselor de către thread-uri.', 'Cu `P = 1` fiecare nivel are un thread: e o rulare legitimă. Sortarea finală poate fi secvențială. Penalizarea e pentru ocolirea celor trei niveluri.')
tq(361, 'Mecanisme permise', 'medie', 'Care dintre acestea NU e un mecanism din laboratoarele de Java, potrivit pentru temă?',
   'o bibliotecă externă de cozi de mesaje (de exemplu Kafka)', ['`Semaphore`', '`CyclicBarrier`', '`ForkJoinPool` cu `RecursiveTask`'],
   '„Vom accepta doar rezolvări construite exclusiv cu conceptele studiate la laboratoarele de Java.”', 'Altfel tema nu e acceptată, chiar dacă trece testele.')
tq(362, 'CyclicBarrier pentru valuri', 'medie', 'De ce se potrivește `CyclicBarrier` mai bine decât un `CountDownLatch` pentru trecerea agenților de la un val la altul?',
   'se reutilizează: aceeași barieră închide toate cele trei valuri', ['e mai rapid', 'permite unui thread să treacă fără ceilalți', 'numără produsele expediate'],
   'Thread-urile se întâlnesc de trei ori.', 'Un `CountDownLatch` nu se poate reseta; ar trebui trei. `CyclicBarrier` revine la starea inițială după ce trec toți.')
tq(363, 'Cine scrie comanda', 'ușoară', 'Ce thread scrie linia unei comenzi în `orders_out.txt`?',
   'agentul de nivel 1 care s-a ocupat de comandă', ['ultimul thread de nivel 2 care i-a expediat un produs', 'curierul care a dus ultimul produs', '`main`, la finalul valului'],
   'Pasul 4: Expedierea comenzii.', 'Agentul află, printr-un mecanism de sincronizare (nu prin busy waiting), că toate sarcinile comenzii lui s-au încheiat, apoi scrie linia.')
tq(364, 'Sarcinile, indiferent de comandă', 'ușoară', 'Pot două produse ale aceleiași comenzi să fie expediate de două thread-uri de nivel 2 diferite, în același timp?',
   'da: thread-urile de nivel 2 preiau sarcinile indiferent de comanda din care provin', ['nu, o comandă aparține unui singur thread de nivel 2', 'doar dacă sunt produse diferite', 'doar în valul EXPRESS'],
   'Figura 1: produsele lui `o_A` pot fi expediate de agenți diferiți.', 'Asta e paralelismul pe produs din aceeași comandă; de aceea agentul comenzii are nevoie de un semnal la sfârșit.')
tq(365, 'Scrierea în fișier', 'ușoară', 'De ce trebuie sincronizată scrierea în `order_products_out.txt`?',
   'mai multe thread-uri de nivel 2 scriu în același fișier și liniile s-ar putea amesteca', ['ca liniile să iasă sortate', 'ca să se păstreze ordinea din `order_products.txt`', 'nu trebuie, fiecare thread are fișierul lui'],
   'Un singur fișier de ieșire, multe thread-uri.', 'Fără sincronizare, două scrieri se pot întrepătrunde și pot produce linii corupte. Ordinea din interiorul valului rămâne liberă.')
tq(366, 'Statisticile și raportul', 'ușoară', 'Când se scriu `stats_out.txt` și `raport_out.txt`?',
   'după închiderea valului ECONOMY, chiar dacă valul e gol', ['după fiecare val', 'la începutul programului, după citire', 'când s-a expediat ultima comandă, înainte ca ultima dubă să plece'],
   'Pasul 6.', 'Contoarele se actualizează pe parcurs (sincronizat); fișierele se scriu o dată, la final, în afara metodei `main`.')
tq(367, 'Limita de timp', 'ușoară', 'Un test rulează mai mult de 60 de secunde, din cauza unui deadlock. Ce se întâmplă?',
   'testul primește 0p, iar rezultatele lui nu se mai verifică', ['primește punctele subtestelor deja scrise', 'se rulează din nou cu `P = 1`', 'checkerul așteaptă până se termină'],
   'Pașii checkerului.', 'Testul e 0p; în plus, un blocaj observat poate aduce -100p la corectare.')
tq(368, 'Arhiva', 'ușoară', 'Ce trebuie să conțină, în rădăcină, arhiva ZIP de pe Moodle?',
   'sursele `.java` fără pachete (cu clasa `Tema1`), `Makefile` cu `build` și `clean`, `README.pdf`', ['doar `Tema1.class`', 'folderul `src` cu un proiect Maven', 'sursele și fișierele de ieșire generate'],
   'Secțiunea Predare pe Moodle.', '`make build` trebuie să genereze `Tema1.class` în rădăcină; README-ul explică împărțirea comenzilor, trecerea între valuri, sarcinile, rampa și curierii, sincronizarea și cum află un agent că o comandă e gata.')
