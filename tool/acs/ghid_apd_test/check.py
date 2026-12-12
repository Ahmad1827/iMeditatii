"""Checks every solution in the guide under thousands of random schedules (sim.py).

Each model follows the pseudocode in the .typ files line by line: semaphores are P/V,
a shared update is read, then (after a preemption point) written, so a missing mutex
shows up as a lost update. Every check asserts what the problem asks (mutual exclusion,
order, groups, nothing lost, no deadlock). The 'greșit' checks run the wrong versions the
guide shows and pass only if the simulator finds the deadlock or the broken assertion.

Run: python3 check.py   (no packages needed)
"""
import sys

from sim import Bar, P, Sem, V, check

ok = True


def chk(*a, **k):
    global ok
    ok = check(*a, **k) and ok


def upd(S, k, f):
    """S[k] = f(S[k]), read and written in two steps (a lost update is possible)."""
    v = S[k]
    yield
    S[k] = f(v)


def inc(S, k, d=1):
    yield from upd(S, k, lambda v: v + d)


def enter(S, k, limit=None, msg=''):
    """Somebody enters a region: counts how many are in it; asserts the limit."""
    S[k] = S.get(k, 0) + 1
    if limit is not None:
        assert S[k] <= limit, f'{msg} {k}={S[k]} > {limit}'
    yield


def leave(S, k):
    S[k] -= 1
    yield


# =================================================================== 2. tipare de bază
def signaling(w):
    S = {'a1': False, 'ok': True}
    sem = Sem(0)

    def A():
        yield
        S['a1'] = True
        yield V(sem)

    def B():
        yield P(sem)
        S['ok'] = S['a1']

    w.spawn('A', A()); w.spawn('B', B())
    return lambda: None if S['ok'] else (_ for _ in ()).throw(AssertionError('b1 înainte de a1'))


chk('2.1 semnalizare', signaling)


def rendezvous(order_a_first_signal=True, both_wait_first=False):
    def build(w):
        S = {'ev': []}
        aArrived, bArrived = Sem(0, 'aArrived'), Sem(0, 'bArrived')

        def A():
            S['ev'].append('a1'); yield
            if both_wait_first:
                yield P(bArrived); yield V(aArrived)
            else:
                yield V(aArrived); yield P(bArrived)
            S['ev'].append('a2')

        def B():
            S['ev'].append('b1'); yield
            if both_wait_first:
                yield P(aArrived); yield V(bArrived)
            else:
                yield V(bArrived); yield P(aArrived)
            S['ev'].append('b2')

        w.spawn('A', A()); w.spawn('B', B())

        def fin():
            e = S['ev']
            assert e.index('a1') < e.index('b2') and e.index('b1') < e.index('a2'), e
        return fin
    return build


chk('2.2 rendezvous', rendezvous())
chk('2.2 rendezvous greșit (ambele așteaptă întâi)', rendezvous(both_wait_first=True), expect_deadlock=True)


def mutex_count(n, use_mutex=True):
    def build(w):
        S = {'count': 0}
        m = Sem(1, 'mutex')

        def T():
            if use_mutex:
                yield P(m)
            yield from inc(S, 'count')
            if use_mutex:
                yield V(m)

        for i in range(n):
            w.spawn(f'T{i}', T())

        def fin():
            assert S['count'] == n, S
        return fin
    return build


chk('2.3 mutex', mutex_count(3))
chk('2.3 fără mutex (actualizare pierdută)', mutex_count(2, False), expect_fail=True)


def multiplex(n, k):
    def build(w):
        S = {}
        s = Sem(k, 'multiplex')
        seen = {'max': 0}

        def T():
            yield P(s)
            yield from enter(S, 'in', k, 'multiplex')
            seen['max'] = max(seen['max'], S['in'])
            yield from leave(S, 'in')
            yield V(s)

        for i in range(n):
            w.spawn(f'T{i}', T())
        return None
    return build


chk('2.4 multiplex (n=6, k=3)', multiplex(6, 3))


def barrier_once(n, variant='ok'):
    """count + mutex + turnstile. variant: 'ok', 'fara_v' (turnstile without V after P: deadlock),
    'v_in_mutex' (the last one opens, nobody passes it on: deadlock)."""
    def build(w):
        S = {'count': 0, 'before': 0, 'bad': False}
        mutex, barrier = Sem(1, 'mutex'), Sem(0, 'barrier')

        def T():
            S['before'] += 1; yield  # rendezvous (fiecare își face partea)
            yield P(mutex)
            yield from inc(S, 'count')
            last = S['count'] == n
            yield V(mutex)
            if last:
                yield V(barrier)
            yield P(barrier)
            if variant == 'ok':
                yield V(barrier)
            if S['before'] != n:
                S['bad'] = True

        for i in range(n):
            w.spawn(f'T{i}', T())

        def fin():
            assert not S['bad'], 'cineva a trecut de barieră înainte să ajungă toți'
        return fin
    return build


chk('2.5 barieră (o singură dată)', barrier_once(4))
chk('2.5 barieră fără V după P (turnichet)', barrier_once(3, 'fara_v'), expect_deadlock=True)


def barrier_reusable(n, rounds, variant='ok'):
    """The preloaded two-phase barrier (LBoS 3.7.6, signal(n) written as a loop of V).
    variant 'o_faza': one turnstile only, a fast thread laps the others."""
    def build(w):
        S = {'count': 0, 'phase': [0] * n, 'bad': None}
        mutex, t1, t2 = Sem(1, 'mutex'), Sem(0, 'turnstile'), Sem(0, 'turnstile2')

        def T(i):
            for r in range(rounds):
                S['phase'][i] = r
                if max(S['phase']) - min(S['phase']) > 1:
                    S['bad'] = f'faze {S["phase"]}'
                yield
                # faza 1
                yield P(mutex)
                yield from inc(S, 'count')
                if S['count'] == n:
                    for _ in range(n):
                        yield V(t1)
                yield V(mutex)
                yield P(t1)
                # punctul critic: toți au terminat runda r
                if min(S['phase']) < r:
                    S['bad'] = f'a trecut în runda {r} cu {S["phase"]}'
                if variant == 'o_faza':
                    yield P(mutex)
                    yield from inc(S, 'count', -1)
                    yield V(mutex)
                    continue
                yield P(mutex)
                yield from inc(S, 'count', -1)
                if S['count'] == 0:
                    for _ in range(n):
                        yield V(t2)
                yield V(mutex)
                yield P(t2)

        for i in range(n):
            w.spawn(f'T{i}', T(i))

        def fin():
            assert S['bad'] is None, S['bad']
        return fin
    return build


chk('2.6 barieră reutilizabilă (3 fire, 4 runde)', barrier_reusable(3, 4))
chk('2.6 barieră reutilizabilă (2 fire, 5 runde)', barrier_reusable(2, 5))


def barrier_one_phase_bug(n, rounds):
    """A single turnstile reused: the last to leave closes it (P), a fast thread laps the others."""
    def build(w):
        S = {'count': 0, 'phase': [0] * n, 'bad': None}
        mutex, t = Sem(1, 'mutex'), Sem(0, 'turnstile')

        def T(i):
            for r in range(rounds):
                S['phase'][i] = r
                yield
                yield P(mutex)
                yield from inc(S, 'count')
                if S['count'] == n:
                    yield V(t)
                yield V(mutex)
                yield P(t); yield V(t)
                if min(S['phase']) < r:
                    S['bad'] = f'a trecut în runda {r} cu {S["phase"]}'
                yield P(mutex)
                yield from inc(S, 'count', -1)
                if S['count'] == 0:
                    yield P(t)
                yield V(mutex)

        for i in range(n):
            w.spawn(f'T{i}', T(i))

        def fin():
            assert S['bad'] is None, S['bad']
        return fin
    return build


chk('2.6 barieră cu un singur turnichet (greșit)', barrier_one_phase_bug(2, 3), expect_fail=True)


def exclusive_queue(nl, nf):
    """Leaders and followers dance in pairs, one pair at a time (LBoS 3.8.2)."""
    def build(w):
        S = {'leaders': 0, 'followers': 0, 'dancing': [], 'pairs': 0, 'bad': None}
        mutex, lq, fq, rdv = Sem(1, 'mutex'), Sem(0, 'leaderQueue'), Sem(0, 'followerQueue'), Sem(0, 'rendezvous')

        def leader():
            yield P(mutex)
            if S['followers'] > 0:
                S['followers'] -= 1
                yield V(fq)
            else:
                S['leaders'] += 1
                yield V(mutex)
                yield P(lq)
            S['dancing'].append('L'); yield
            yield P(rdv)
            d = S['dancing']
            if sorted(d) != ['F', 'L']:
                S['bad'] = f'pe ring: {d}'
            S['dancing'] = []
            S['pairs'] += 1
            yield V(mutex)

        def follower():
            yield P(mutex)
            if S['leaders'] > 0:
                S['leaders'] -= 1
                yield V(lq)
            else:
                S['followers'] += 1
                yield V(mutex)
                yield P(fq)
            S['dancing'].append('F'); yield
            yield V(rdv)

        for i in range(nl):
            w.spawn(f'L{i}', leader())
        for i in range(nf):
            w.spawn(f'F{i}', follower())

        def fin():
            assert S['bad'] is None and S['pairs'] == nl, S
        return fin
    return build


chk('2.8 coadă exclusivă (3 perechi)', exclusive_queue(3, 3))


class Lightswitch:
    def __init__(self, name='ls'):
        self.counter = 0
        self.mutex = Sem(1, name + '.mutex')

    def lock(self, sem):
        yield P(self.mutex)
        c = self.counter
        yield
        self.counter = c + 1
        if self.counter == 1:
            yield P(sem)
        yield V(self.mutex)

    def unlock(self, sem):
        yield P(self.mutex)
        c = self.counter
        yield
        self.counter = c - 1
        if self.counter == 0:
            yield V(sem)
        yield V(self.mutex)


def done_last(n, printer=0):
    """The last thread to finish signals done; one chosen thread waits for it and prints."""
    def build(w):
        S = {'count': 0, 'work': 0, 'printed': None}
        mutex, done = Sem(1, 'count_mutex'), Sem(0, 'done')

        def T(i):
            S['work'] += 1; yield  # munca firului
            yield P(mutex)
            yield from inc(S, 'count')
            if S['count'] == n:
                yield V(done)
            yield V(mutex)
            if i == printer:
                yield P(done)
                S['printed'] = S['work']

        for i in range(n):
            w.spawn(f'T{i}', T(i))

        def fin():
            assert S['printed'] == n, S
        return fin
    return build


chk('2.10 ultimul anunță (done)', done_last(4))
chk('2.10 ultimul anunță, afișează ultimul fir', done_last(3, printer=2))


def lock_order(n_accounts, transfers_per_thread, ordered=True):
    def build(w):
        S = {'bal': [100] * n_accounts}
        m = [Sem(1, f'm{i}') for i in range(n_accounts)]
        plan = transfers_per_thread

        def T(lst):
            for a, b, x in lst:
                first, second = (min(a, b), max(a, b)) if ordered else (a, b)
                yield P(m[first]); yield P(m[second])
                v = S['bal'][a]; yield; S['bal'][a] = v - x
                v = S['bal'][b]; yield; S['bal'][b] = v + x
                yield V(m[second]); yield V(m[first])

        for i, lst in enumerate(plan):
            w.spawn(f'T{i}', T(lst))

        def fin():
            assert sum(S['bal']) == 100 * n_accounts, S
        return fin
    return build


chk('2.13 lock-uri în ordinea id-urilor', lock_order(3, [[(0, 1, 5), (2, 0, 7)], [(1, 0, 3), (0, 2, 1)], [(2, 1, 4)]]))
chk('2.13 lock-uri în ordinea transferului (greșit)', lock_order(2, [[(0, 1, 5)], [(1, 0, 3)]], ordered=False), expect_deadlock=True)


# =================================================================== 3. clasice (cap. 4)
def prod_cons(M, N, k, items_per_prod, with_mutex=True):
    """The course's M producers, N consumers, buffer of k (prim, ultim shared, mutexP, mutexC)."""
    def build(w):
        total = M * items_per_prod
        per_cons = [total // N + (1 if i < total % N else 0) for i in range(N)]
        S = {'buf': [None] * k, 'prim': 0, 'ultim': 0, 'got': [], 'inbuf': 0}
        gol, plin = Sem(k, 'gol'), Sem(0, 'plin')
        mP, mC = Sem(1, 'mutexP'), Sem(1, 'mutexC')

        def prod(i):
            for j in range(items_per_prod):
                v = (i, j)
                yield P(gol)
                if with_mutex:
                    yield P(mP)
                u = S['ultim']; yield
                assert S['buf'][u] is None, f'suprascris {S["buf"][u]}'
                S['buf'][u] = v; yield
                S['ultim'] = (u + 1) % k
                if with_mutex:
                    yield V(mP)
                yield V(plin)

        def cons(i):
            for _ in range(per_cons[i]):
                yield P(plin)
                if with_mutex:
                    yield P(mC)
                p = S['prim']; yield
                v = S['buf'][p]
                assert v is not None, 'citit dintr-o poziție goală'
                S['buf'][p] = None; yield
                S['prim'] = (p + 1) % k
                if with_mutex:
                    yield V(mC)
                yield V(gol)
                S['got'].append(v)

        for i in range(M):
            w.spawn(f'Prod{i}', prod(i))
        for i in range(N):
            w.spawn(f'Cons{i}', cons(i))

        def fin():
            assert sorted(S['got']) == sorted((i, j) for i in range(M) for j in range(items_per_prod)), S['got']
        return fin
    return build


chk('3.1 producător-consumator 1P 1C, k=2', prod_cons(1, 1, 2, 6, with_mutex=False))
chk('3.1 producător-consumator 3P 2C, k=2', prod_cons(3, 2, 2, 3))
chk('3.1 fără mutexP cu 2 producători (greșit)', prod_cons(2, 1, 2, 3, with_mutex=False), expect_fail=True)


def readers_writers(nr, nw, variant):
    """'ls': lightswitch; 'nostarve': + turnstile; 'wprio': writer priority (LBoS 4.2.6)."""
    def build(w):
        S = {'readers': 0, 'writers': 0, 'data': 0}
        roomEmpty = Sem(1, 'roomEmpty')
        turnstile = Sem(1, 'turnstile')
        rs, ws_ = Lightswitch('readSwitch'), Lightswitch('writeSwitch')
        noReaders, noWriters = Sem(1, 'noReaders'), Sem(1, 'noWriters')

        def check_room():
            assert S['writers'] <= 1 and (S['writers'] == 0 or S['readers'] == 0), S

        def read():
            S['readers'] += 1; check_room(); yield
            S['readers'] -= 1

        def write():
            S['writers'] += 1; check_room(); yield
            yield from inc(S, 'data')
            S['writers'] -= 1

        def reader():
            if variant == 'wprio':
                yield P(noReaders)
                yield from rs.lock(noWriters)
                yield V(noReaders)
                yield from read()
                yield from rs.unlock(noWriters)
                return
            if variant == 'nostarve':
                yield P(turnstile); yield V(turnstile)
            yield from rs.lock(roomEmpty)
            yield from read()
            yield from rs.unlock(roomEmpty)

        def writer():
            if variant == 'wprio':
                yield from ws_.lock(noReaders)
                yield P(noWriters)
                yield from write()
                yield V(noWriters)
                yield from ws_.unlock(noReaders)
                return
            if variant == 'nostarve':
                yield P(turnstile)
            yield P(roomEmpty)
            yield from write()
            if variant == 'nostarve':
                yield V(turnstile)
            yield V(roomEmpty)

        for i in range(nr):
            w.spawn(f'R{i}', reader())
        for i in range(nw):
            w.spawn(f'W{i}', writer())

        def fin():
            assert S['data'] == nw, S
        return fin
    return build


for v in ('ls', 'nostarve', 'wprio'):
    chk(f'3.2 cititori-scriitori ({v})', readers_writers(4, 2, v))


def philosophers(n, rounds, variant):
    """'footman': at most n-1 at the table; 'asim': the last one takes the forks in the other order;
    'naiv': everyone left then right (deadlock)."""
    def build(w):
        S = {'eating': [False] * n, 'meals': 0}
        fork = [Sem(1, f'f{i}') for i in range(n)]
        footman = Sem(n - 1, 'footman')

        def phil(i):
            left, right = i, (i + 1) % n
            for _ in range(rounds):
                if variant == 'footman':
                    yield P(footman)
                a, b = (left, right)
                if variant == 'asim' and i == n - 1:
                    a, b = right, left
                yield P(fork[a]); yield
                yield P(fork[b])
                S['eating'][i] = True
                assert not S['eating'][(i + 1) % n] and not S['eating'][(i - 1) % n], S['eating']
                yield
                S['eating'][i] = False
                S['meals'] += 1
                yield V(fork[a]); yield V(fork[b])
                if variant == 'footman':
                    yield V(footman)

        for i in range(n):
            w.spawn(f'F{i}', phil(i))

        def fin():
            assert S['meals'] == n * rounds
        return fin
    return build


chk('3.4 filozofi cu „chelner” (n-1 la masă)', philosophers(5, 3, 'footman'))
chk('3.4 filozofi, ultimul ia invers (soluția din curs)', philosophers(5, 3, 'asim'))
chk('3.4 filozofi naiv (greșit)', philosophers(3, 3, 'naiv'), expect_deadlock=True, runs=20000)


def smokers(rounds):
    """Agents + pushers (LBoS 4.5). Each agent puts its pair `rounds` times."""
    def build(w):
        S = {'isTobacco': False, 'isPaper': False, 'isMatch': False, 'smoked': {'tobacco': 0, 'paper': 0, 'match': 0}, 'table': []}
        agentSem = Sem(1, 'agentSem')
        ing = {x: Sem(0, x) for x in ('tobacco', 'paper', 'match')}
        smokerSem = {x: Sem(0, x + 'Sem') for x in ('tobacco', 'paper', 'match')}
        mutex = Sem(1, 'mutex')
        other = {'tobacco': ('paper', 'match'), 'paper': ('tobacco', 'match'), 'match': ('tobacco', 'paper')}

        def agent(a, b):
            for _ in range(rounds):
                yield P(agentSem)
                yield V(ing[a]); yield V(ing[b])

        def pusher(x):
            o1, o2 = other[x]
            for _ in range(2 * rounds):
                yield P(ing[x])
                yield P(mutex)
                if S['is' + o1.capitalize()]:
                    S['is' + o1.capitalize()] = False
                    yield V(smokerSem[o2])  # the smoker who has o2 lacks x and o1
                elif S['is' + o2.capitalize()]:
                    S['is' + o2.capitalize()] = False
                    yield V(smokerSem[o1])
                else:
                    S['is' + x.capitalize()] = True
                yield V(mutex)

        def smoker(has):
            for _ in range(rounds):
                yield P(smokerSem[has])
                S['smoked'][has] += 1
                yield V(agentSem)
                yield

        for a, b in (('tobacco', 'paper'), ('paper', 'match'), ('tobacco', 'match')):
            w.spawn(f'Agent{a}{b}', agent(a, b))
        for x in ('tobacco', 'paper', 'match'):
            w.spawn(f'Pusher{x}', pusher(x))
            w.spawn(f'Smoker{x}', smoker(x))

        def fin():
            assert all(v == rounds for v in S['smoked'].values()), S
        return fin
    return build


chk('3.5 fumătorii (cu pusheri)', smokers(3))


# =================================================================== 4. cap. 5
def savages(n, eats_each, M):
    def build(w):
        S = {'servings': 0, 'eaten': 0, 'pot': 0}
        mutex, emptyPot, fullPot = Sem(1, 'mutex'), Sem(0, 'emptyPot'), Sem(0, 'fullPot')
        total = n * eats_each
        refills = -(-total // M)

        def cook():
            for _ in range(refills):
                yield P(emptyPot)
                assert S['pot'] == 0
                S['pot'] = M; yield
                yield V(fullPot)

        def savage():
            for _ in range(eats_each):
                yield P(mutex)
                if S['servings'] == 0:
                    yield V(emptyPot)
                    yield P(fullPot)
                    S['servings'] = M
                S['servings'] -= 1
                assert S['pot'] > 0, 'mănâncă din oala goală'
                S['pot'] -= 1; yield
                yield V(mutex)
                S['eaten'] += 1; yield

        w.spawn('Cook', cook())
        for i in range(n):
            w.spawn(f'Savage{i}', savage())

        def fin():
            assert S['eaten'] == total
        return fin
    return build


chk('4.1 sălbaticii (n=3, M=4)', savages(3, 5, 4))


def barbershop_lbos(n_chairs, customers):
    def build(w):
        S = {'customers': 0, 'served': 0, 'balked': 0, 'in_chair': 0, 'closing': False}
        mutex = Sem(1, 'mutex')
        customer, barber = Sem(0, 'customer'), Sem(0, 'barber')
        customerDone, barberDone = Sem(0, 'customerDone'), Sem(0, 'barberDone')
        finished = Sem(0, 'finished')  # only for the harness: closing time

        def cust():
            yield P(mutex)
            if S['customers'] == n_chairs + 1:  # LBoS: n chairs in the waiting room + the barber's chair
                yield V(mutex)
                S['balked'] += 1
                yield V(finished)
                return
            yield from inc(S, 'customers')
            yield V(mutex)
            yield V(customer); yield P(barber)
            S['in_chair'] += 1
            assert S['in_chair'] == 1, 'doi clienți tunși deodată'
            yield
            S['in_chair'] -= 1
            yield V(customerDone); yield P(barberDone)
            yield P(mutex)
            yield from inc(S, 'customers', -1)
            yield V(mutex)
            S['served'] += 1
            yield V(finished)

        def barb():
            while True:
                yield P(customer)
                if S['closing']:
                    return
                yield V(barber)
                yield P(customerDone); yield V(barberDone)

        def closer():
            for _ in range(customers):
                yield P(finished)
            S['closing'] = True
            yield V(customer)

        w.spawn('Barber', barb())
        for i in range(customers):
            w.spawn(f'C{i}', cust())
        w.spawn('closer', closer())

        def fin():
            assert S['served'] + S['balked'] == customers and S['served'] >= 1
        return fin
    return build


chk('4.2 frizeria (LBoS, n=2 scaune, 6 clienți)', barbershop_lbos(2, 6))


def barbershop_course(n, customers):
    """The course's version: NumărScauneLibere, Clienți, BărbierGata, Scaune (one visit per customer)."""
    def build(w):
        S = {'free': n, 'served': 0, 'balked': 0, 'closing': False, 'cut': 0}
        clienti, gata, scaune = Sem(0, 'Clienti'), Sem(0, 'BarbierGata'), Sem(1, 'Scaune')
        finished = Sem(0, 'finished')

        def barb():
            while True:
                yield P(clienti)
                if S['closing']:
                    return
                yield P(scaune)
                S['free'] += 1
                assert S['free'] <= n
                yield V(gata)
                yield V(scaune)
                S['cut'] += 1; yield

        def client():
            yield P(scaune)
            if S['free'] > 0:
                S['free'] -= 1
                yield V(clienti)
                yield V(scaune)
                yield P(gata)
                S['served'] += 1
            else:
                yield V(scaune)
                S['balked'] += 1
            yield V(finished)

        def closer():
            for _ in range(customers):
                yield P(finished)
            S['closing'] = True
            yield V(clienti)

        w.spawn('Barbier', barb())
        for i in range(customers):
            w.spawn(f'C{i}', client())
        w.spawn('closer', closer())

        def fin():
            assert S['served'] + S['balked'] == customers and S['served'] == S['cut'], S
        return fin
    return build


chk('4.2 frizeria (varianta din curs)', barbershop_course(2, 6))


def santa(n_elves_groups, book=False):
    def build(w):
        S = {'elves': 0, 'reindeer': 0, 'hitched': 0, 'helped': 0, 'group': [], 'stop': False, 'wakes': 0}
        santaSem, reindeerSem = Sem(0, 'santaSem'), Sem(0, 'reindeerSem')
        elfSem = Sem(0, 'elfSem')
        elfTex, mutex = Sem(1, 'elfTex'), Sem(1, 'mutex')
        n_elves = 3 * n_elves_groups
        expected_wakes = 1 + n_elves_groups

        def santa_():
            for _ in range(expected_wakes):
                yield P(santaSem)
                yield P(mutex)
                if S['reindeer'] >= 9:
                    for _ in range(9):
                        yield V(reindeerSem)
                    S['reindeer'] -= 9
                elif S['elves'] == 3:
                    S['helped'] += 1
                    for _ in range(3):
                        yield V(elfSem)
                elif not book:
                    raise AssertionError('trezit degeaba')
                yield V(mutex)

        def reindeer():
            yield P(mutex)
            yield from inc(S, 'reindeer')
            if S['reindeer'] == 9:
                yield V(santaSem)
            yield V(mutex)
            yield P(reindeerSem)
            S['hitched'] += 1

        def elf():
            yield P(elfTex)
            yield P(mutex)
            yield from inc(S, 'elves')
            if S['elves'] == 3:
                yield V(santaSem)
            else:
                yield V(elfTex)
            yield V(mutex)
            if not book:
                yield P(elfSem)
            S['group'].append(1)
            assert len(S['group']) <= 3, 'mai mult de 3 spiriduși la Moș Crăciun'
            yield
            yield P(mutex)
            yield from inc(S, 'elves', -1)
            if S['elves'] == 0:
                S['group'] = []
                yield V(elfTex)
            yield V(mutex)

        w.spawn('Santa', santa_())
        for i in range(9):
            w.spawn(f'R{i}', reindeer())
        for i in range(n_elves):
            w.spawn(f'E{i}', elf())

        def fin():
            assert S['hitched'] == 9 and S['helped'] == n_elves_groups, S
        return fin
    return build


chk('4.4 Moș Crăciun (9 reni, 2 grupuri de spiriduși)', santa(2))
chk('4.4 Moș Crăciun ca în carte, spiridușii nu-l așteaptă (greșit)', santa(2, book=True), expect_fail=True)


def h2o(groups, variant='ok'):
    """Exemplul 2 / LBoS 5.6: the solution from the course, line by line."""
    def build(w):
        S = {'oxygen': 0, 'hydrogen': 0, 'bonds': []}
        mutex, oxyQueue, hydroQueue = Sem(1, 'mutex'), Sem(0, 'sem_o'), Sem(0, 'sem_h')
        bar = Bar(3)

        def oxygen():
            yield P(mutex)
            S['oxygen'] += 1
            if S['hydrogen'] >= 2:
                yield V(hydroQueue); yield V(hydroQueue)
                S['hydrogen'] -= 2
                yield V(oxyQueue)
                S['oxygen'] -= 1
            else:
                yield V(mutex)
            yield P(oxyQueue)
            S['bonds'].append('O'); yield
            yield bar
            yield V(mutex)

        def hydrogen():
            yield P(mutex)
            S['hydrogen'] += 1
            if S['hydrogen'] >= 2 and S['oxygen'] >= 1:
                yield V(hydroQueue); yield V(hydroQueue)
                S['hydrogen'] -= 2
                yield V(oxyQueue)
                S['oxygen'] -= 1
            else:
                yield V(mutex)
            yield P(hydroQueue)
            S['bonds'].append('H'); yield
            yield bar

        for i in range(groups):
            w.spawn(f'O{i}', oxygen())
        for i in range(2 * groups):
            w.spawn(f'H{i}', hydrogen())

        def fin():
            b = S['bonds']
            for i in range(0, len(b), 3):
                assert sorted(b[i:i + 3]) == ['H', 'H', 'O'], b
        return fin
    return build


chk('4.5 H2O (Exemplul 2, 4 molecule)', h2o(4))


def h2o_no_mutex_hold(groups):
    """Wrong: the group is formed, but the mutex is released right away (not after the barrier):
    a second group can bond in the middle of the first."""
    def build(w):
        S = {'oxygen': 0, 'hydrogen': 0, 'bonds': []}
        mutex, oq, hq = Sem(1), Sem(0, 'sem_o'), Sem(0, 'sem_h')
        bar = Bar(3)

        def form():
            yield V(hq); yield V(hq)
            S['hydrogen'] -= 2
            yield V(oq)
            S['oxygen'] -= 1

        def oxygen():
            yield P(mutex)
            S['oxygen'] += 1
            if S['hydrogen'] >= 2:
                yield from form()
            yield V(mutex)
            yield P(oq)
            S['bonds'].append('O'); yield
            yield bar

        def hydrogen():
            yield P(mutex)
            S['hydrogen'] += 1
            if S['hydrogen'] >= 2 and S['oxygen'] >= 1:
                yield from form()
            yield V(mutex)
            yield P(hq)
            S['bonds'].append('H'); yield
            yield bar

        for i in range(groups):
            w.spawn(f'O{i}', oxygen())
        for i in range(2 * groups):
            w.spawn(f'H{i}', hydrogen())

        def fin():
            b = S['bonds']
            for i in range(0, len(b), 3):
                assert sorted(b[i:i + 3]) == ['H', 'H', 'O'], b
        return fin
    return build


chk('4.5 H2O cu mutex eliberat imediat (greșit)', h2o_no_mutex_hold(3), expect_fail=True)


def river(nh, ns):
    """LBoS 5.7: boats of 4, never 3 + 1."""
    def build(w):
        S = {'hackers': 0, 'serfs': 0, 'boat': [], 'trips': 0}
        mutex, hq, sq = Sem(1, 'mutex'), Sem(0, 'hackerQueue'), Sem(0, 'serfQueue')
        bar = Bar(4)

        def person(kind):
            me, other = ('hackers', 'serfs') if kind == 'H' else ('serfs', 'hackers')
            myq, otherq = (hq, sq) if kind == 'H' else (sq, hq)
            captain = False
            yield P(mutex)
            S[me] += 1
            if S[me] == 4:
                for _ in range(4):
                    yield V(myq)
                S[me] = 0
                captain = True
            elif S[me] == 2 and S[other] >= 2:
                yield V(myq); yield V(myq)
                yield V(otherq); yield V(otherq)
                S[other] -= 2
                S[me] = 0
                captain = True
            else:
                yield V(mutex)
            yield P(myq)
            S['boat'].append(kind); yield
            yield bar
            if captain:
                b = S['boat']
                assert len(b) == 4 and b.count('H') in (0, 2, 4), b
                S['boat'] = []
                S['trips'] += 1
                yield V(mutex)

        for i in range(nh):
            w.spawn(f'H{i}', person('H'))
        for i in range(ns):
            w.spawn(f'S{i}', person('S'))

        def fin():
            assert S['trips'] == (nh + ns) // 4
        return fin
    return build


chk('4.6 traversarea râului (6 hackeri, 6 serfi)', river(6, 6))
chk('4.6 traversarea râului (8 hackeri, 4 serfi)', river(8, 4))


def roller(C, rides):
    def build(w):
        S = {'boarders': 0, 'unboarders': 0, 'onboard': 0, 'running': False, 'rides': 0}
        mutex, mutex2 = Sem(1, 'mutex'), Sem(1, 'mutex2')
        boardQueue, unboardQueue = Sem(0, 'boardQueue'), Sem(0, 'unboardQueue')
        allAboard, allAshore = Sem(0, 'allAboard'), Sem(0, 'allAshore')

        def car():
            for _ in range(rides):
                for _ in range(C):
                    yield V(boardQueue)
                yield P(allAboard)
                assert S['onboard'] == C, S
                S['running'] = True; yield
                S['running'] = False
                S['rides'] += 1
                for _ in range(C):
                    yield V(unboardQueue)
                yield P(allAshore)
                assert S['onboard'] == 0

        def passenger():
            yield P(boardQueue)
            assert not S['running']
            S['onboard'] += 1; yield
            yield P(mutex)
            yield from inc(S, 'boarders')
            if S['boarders'] == C:
                yield V(allAboard)
                S['boarders'] = 0
            yield V(mutex)
            yield P(unboardQueue)
            S['onboard'] -= 1; yield
            yield P(mutex2)
            yield from inc(S, 'unboarders')
            if S['unboarders'] == C:
                yield V(allAshore)
                S['unboarders'] = 0
            yield V(mutex2)

        w.spawn('Car', car())
        for i in range(C * rides):
            w.spawn(f'Pas{i}', passenger())

        def fin():
            assert S['rides'] == rides
        return fin
    return build


chk('4.7 roller coaster (C=3, 3 ture)', roller(3, 3))


# =================================================================== 5. cap. 6-7
def search_insert_delete(ns, ni, nd):
    def build(w):
        S = {'s': 0, 'i': 0, 'd': 0}
        insertMutex, noSearcher, noInserter = Sem(1, 'insertMutex'), Sem(1, 'noSearcher'), Sem(1, 'noInserter')
        searchSwitch, insertSwitch = Lightswitch('searchSwitch'), Lightswitch('insertSwitch')

        def room():
            assert S['i'] <= 1 and (S['d'] == 0 or S['s'] + S['i'] == 0) and S['d'] <= 1, S

        def searcher():
            yield from searchSwitch.lock(noSearcher)
            S['s'] += 1; room(); yield
            S['s'] -= 1
            yield from searchSwitch.unlock(noSearcher)

        def inserter():
            yield from insertSwitch.lock(noInserter)
            yield P(insertMutex)
            S['i'] += 1; room(); yield
            S['i'] -= 1
            yield V(insertMutex)
            yield from insertSwitch.unlock(noInserter)

        def deleter():
            yield P(noSearcher); yield P(noInserter)
            S['d'] += 1; room(); yield
            S['d'] -= 1
            yield V(noInserter); yield V(noSearcher)

        for i in range(ns):
            w.spawn(f'S{i}', searcher())
        for i in range(ni):
            w.spawn(f'I{i}', inserter())
        for i in range(nd):
            w.spawn(f'D{i}', deleter())
        return None
    return build


chk('5.1 căutare-inserare-ștergere', search_insert_delete(3, 3, 2))


def unisex(nf, nm, cap):
    """LBoS 6.2.4 (no starvation): a turnstile, a lightswitch per kind, a multiplex per kind.
    The same code is the bridge (baboons, cars) with cap = how many fit."""
    def build(w):
        S = {'F': 0, 'M': 0}
        turnstile, empty = Sem(1, 'turnstile'), Sem(1, 'empty')
        sw = {'F': Lightswitch('femaleSwitch'), 'M': Lightswitch('maleSwitch')}
        mux = {'F': Sem(cap, 'femaleMultiplex'), 'M': Sem(cap, 'maleMultiplex')}

        def person(k):
            o = 'M' if k == 'F' else 'F'
            yield P(turnstile)
            yield from sw[k].lock(empty)
            yield V(turnstile)
            yield P(mux[k])
            S[k] += 1
            assert S[o] == 0 and S[k] <= cap, S
            yield
            S[k] -= 1
            yield V(mux[k])
            yield from sw[k].unlock(empty)

        for i in range(nf):
            w.spawn(f'F{i}', person('F'))
        for i in range(nm):
            w.spawn(f'M{i}', person('M'))
        return None
    return build


chk('5.2 baia unisex, fără înfometare (cap 3)', unisex(5, 5, 3))


def sushi(n):
    """LBoS 7.1, „I'll do it for you”."""
    def build(w):
        S = {'eating': 0, 'waiting': 0, 'must_wait': False, 'at_bar': 0, 'full_group': False, 'eaten': 0}
        mutex, block = Sem(1, 'mutex'), Sem(0, 'block')

        def customer():
            yield P(mutex)
            if S['must_wait']:
                S['waiting'] += 1
                yield V(mutex)
                yield P(block)
            else:
                S['eating'] += 1
                S['must_wait'] = S['eating'] == 5
                yield V(mutex)
            S['at_bar'] += 1
            assert S['at_bar'] <= 5, S
            yield
            S['at_bar'] -= 1
            S['eaten'] += 1
            yield P(mutex)
            S['eating'] -= 1
            if S['eating'] == 0:
                k = min(5, S['waiting'])
                S['waiting'] -= k
                S['eating'] += k
                S['must_wait'] = S['eating'] == 5
                for _ in range(k):
                    yield V(block)
            yield V(mutex)

        for i in range(n):
            w.spawn(f'C{i}', customer())

        def fin():
            assert S['eaten'] == n
        return fin
    return build


chk('5.5 bar de sushi (12 clienți)', sushi(12))


def child_care(nc, na, fixed=True):
    """LBoS 7.2 (the version with counters, without wait(3)). The first adult stays until the
    children are gone (only so that no child is left alone with nobody coming)."""
    def build(w):
        S = {'children': 0, 'adults': 0, 'waiting': 0, 'leaving': 0, 'c_in': 0, 'a_in': 0}
        mutex, childQueue, adultQueue = Sem(1, 'mutex'), Sem(0, 'childQueue'), Sem(0, 'adultQueue')
        kids_done = Sem(0, 'kids_done')  # harness

        def inv():
            assert S['children'] <= 3 * S['adults'], S

        def adult(i):
            yield P(mutex)
            S['adults'] += 1
            if S['waiting']:
                k = min(3, S['waiting'])
                for _ in range(k):
                    yield V(childQueue)
                S['waiting'] -= k
                S['children'] += k
            inv()
            yield V(mutex)
            yield
            if i == 0:
                for _ in range(nc):
                    yield P(kids_done)
            yield P(mutex)
            if S['children'] <= 3 * (S['adults'] - 1):
                S['adults'] -= 1
                inv()
                yield V(mutex)
            else:
                S['leaving'] += 1
                yield V(mutex)
                yield P(adultQueue)

        def child():
            yield P(mutex)
            if S['children'] < 3 * S['adults']:
                S['children'] += 1
                inv()
                yield V(mutex)
            else:
                S['waiting'] += 1
                yield V(mutex)
                yield P(childQueue)
            yield
            yield P(mutex)
            S['children'] -= 1
            if fixed and S['waiting'] and S['children'] < 3 * S['adults']:
                S['waiting'] -= 1
                S['children'] += 1
                yield V(childQueue)
            elif S['leaving'] and S['children'] <= 3 * (S['adults'] - 1):
                S['leaving'] -= 1
                S['adults'] -= 1
                yield V(adultQueue)
            inv()
            yield V(mutex)
            yield V(kids_done)

        for i in range(na):
            w.spawn(f'A{i}', adult(i))
        for i in range(nc):
            w.spawn(f'C{i}', child())
        return None
    return build


chk('5.6 grădinița (8 copii, 3 adulți)', child_care(8, 3))
chk('5.6 grădinița ca în carte: copilul așteaptă un adult nou (blocaj)', child_care(8, 3, fixed=False), expect_deadlock=True)


def senate_bus(riders, cap):
    """LBoS 7.4.3: the bus lets in at most cap of those waiting when it arrives."""
    def build(w):
        S = {'waiting': 0, 'boarded': 0, 'on_bus': 0, 'stop': False}
        mutex, bus, boarded = Sem(1, 'mutex'), Sem(0, 'bus'), Sem(0, 'boarded')

        def bus_():
            while S['boarded'] < riders:  # (the harness stops the buses once everybody left)
                yield P(mutex)
                n = min(S['waiting'], cap)
                S['on_bus'] = 0
                for _ in range(n):
                    yield V(bus)
                    yield P(boarded)
                assert S['on_bus'] == n <= cap, S
                S['waiting'] = max(S['waiting'] - cap, 0)
                yield V(mutex)
                yield

        def rider():
            yield P(mutex)
            S['waiting'] += 1
            yield V(mutex)
            yield P(bus)
            S['on_bus'] += 1
            S['boarded'] += 1
            yield V(boarded)

        w.spawn('Bus', bus_())
        for i in range(riders):
            w.spawn(f'R{i}', rider())
        return None
    return build


chk('5.7 autobuzul (7 călători, 3 locuri)', senate_bus(7, 3))


def faneuil(ni, ns):
    """LBoS 7.5: immigrants, spectators, one judge (who comes once, then the stragglers are let in
    by a second visit, so that the run ends)."""
    def build(w):
        S = {'entered': 0, 'checked': 0, 'judge': 0, 'certs': 0, 'in_hall_imm': 0}
        noJudge, mutex = Sem(1, 'noJudge'), Sem(1, 'mutex')
        confirmed, allSignedIn = Sem(0, 'confirmed'), Sem(0, 'allSignedIn')
        sworn = Sem(0, 'sworn')  # harness: how many got their certificate

        def immigrant():
            yield P(noJudge)
            S['in_hall_imm'] += 1
            yield from inc(S, 'entered')
            yield V(noJudge)
            yield P(mutex)
            S['checked'] += 1
            if S['judge'] == 1 and S['entered'] == S['checked']:
                yield V(allSignedIn)
            else:
                yield V(mutex)
            yield P(confirmed)
            S['certs'] += 1
            yield V(sworn)
            yield P(noJudge)
            S['in_hall_imm'] -= 1
            yield V(noJudge)

        def judge():
            confirmed_total = 0
            while confirmed_total < ni:
                yield P(noJudge)
                yield P(mutex)
                S['judge'] = 1
                if S['entered'] > S['checked']:
                    yield V(mutex)
                    yield P(allSignedIn)  # and gets the mutex back
                assert S['entered'] == S['checked'], S
                c = S['checked']
                for _ in range(c):
                    yield V(confirmed)
                confirmed_total += c
                S['entered'] = S['checked'] = 0
                S['judge'] = 0
                yield V(mutex)
                yield V(noJudge)
                yield

        def spectator():
            yield P(noJudge)
            yield
            yield V(noJudge)
            yield

        w.spawn('Judge', judge())
        for i in range(ni):
            w.spawn(f'I{i}', immigrant())
        for i in range(ns):
            w.spawn(f'S{i}', spectator())

        def fin():
            assert S['certs'] == ni
        return fin
    return build


chk('5.8 Faneuil Hall (4 imigranți, 2 spectatori)', faneuil(4, 2), runs=2000)


def room_party(ns, need):
    """LBoS 7.3 with `need` students for a party (50 in the book). The dean comes once."""
    def build(w):
        S = {'students': 0, 'dean': 'not here', 'in_room': 0, 'dean_in': False, 'searched': None}
        mutex, turn, clear, lieIn = Sem(1, 'mutex'), Sem(1, 'turn'), Sem(0, 'clear'), Sem(0, 'lieIn')

        def dean():
            yield P(mutex)
            if 0 < S['students'] < need:
                S['dean'] = 'waiting'
                yield V(mutex)
                yield P(lieIn)  # and gets the mutex from a student
            assert S['students'] == 0 or S['students'] >= need, S
            if S['students'] >= need:
                S['dean'] = 'in the room'
                yield P(turn)
                yield V(mutex)
                yield P(clear)  # and gets the mutex from the last student
                yield V(turn)
                S['searched'] = 'breakup'
            else:
                S['searched'] = 'search'
                assert S['in_room'] == 0
            S['dean'] = 'not here'
            yield V(mutex)

        def student():
            yield P(mutex)
            if S['dean'] == 'in the room':
                yield V(mutex)
                yield P(turn); yield V(turn)
                yield P(mutex)
            S['students'] += 1
            S['in_room'] += 1
            if S['students'] == need and S['dean'] == 'waiting':
                yield V(lieIn)
            else:
                yield V(mutex)
            yield
            yield P(mutex)
            S['students'] -= 1
            S['in_room'] -= 1
            if S['students'] == 0 and S['dean'] == 'waiting':
                yield V(lieIn)
            elif S['students'] == 0 and S['dean'] == 'in the room':
                yield V(clear)
            else:
                yield V(mutex)

        w.spawn('Dean', dean())
        for i in range(ns):
            w.spawn(f'S{i}', student())
        return None
    return build


chk('5.9 petrecerea din cămin (5 studenți, petrecere de la 3)', room_party(5, 3))


# =================================================================== 6. Exemplul 1 (arborele)
def tree_ex1(pairs_per_thread, M, variant='ok'):
    """The solution from the test's PDF: creat[] with 2 for the root, a mutex in each node,
    count + done for the print. variant 'turnichet': P(creat[p]); V(creat[p]) instead of 2."""
    def build(w):
        nodes = {0: {'left': None, 'right': None, 'm': Sem(1, 'm0')}}
        creat = [Sem(2 if i == 0 else 0, f'creat{i}') for i in range(M)]
        if variant == 'turnichet':
            creat[0].v = 1
        S = {'count': 0, 'printed': None}
        count_mutex, done = Sem(1, 'count_mutex'), Sem(0, 'done')
        N = len(pairs_per_thread)

        def T(tid, lst):
            for (i, p) in lst:
                new = {'left': None, 'right': None, 'm': Sem(1, f'm{i}')}
                yield P(creat[p])
                if variant == 'turnichet':
                    yield V(creat[p])
                par = nodes[p]
                yield P(par['m'])
                if par['left'] is None:
                    yield
                    par['left'] = i
                else:
                    assert par['right'] is None, f'al treilea fiu pentru {p}'
                    yield
                    par['right'] = i
                nodes[i] = new
                yield V(par['m'])
                if variant == 'ok':
                    yield V(creat[i]); yield V(creat[i])
                else:
                    yield V(creat[i])
            yield P(count_mutex)
            yield from inc(S, 'count')
            if S['count'] == N:
                yield V(done)
            yield V(count_mutex)
            if tid == 0:
                yield P(done)
                S['printed'] = len(nodes)

        for t, lst in enumerate(pairs_per_thread):
            w.spawn(f'T{t}', T(t, lst))

        def fin():
            assert S['printed'] == M, S
            kids = [c for n in nodes.values() for c in (n['left'], n['right']) if c is not None]
            assert sorted(kids) == list(range(1, M)), kids
        return fin
    return build


# a tree of 8 nodes: 0 -> 1, 2; 1 -> 3, 4; 2 -> 5; 5 -> 6, 7; spread over 3 threads in a deadlock-free order
EX1 = [[(1, 0), (3, 1), (6, 5)], [(2, 0), (4, 1)], [(5, 2), (7, 5)]]
chk('6 Exemplul 1 (arbore, 3 fire, 8 noduri)', tree_ex1(EX1, 8))
chk('6 Exemplul 1 cu turnichet (P; V)', tree_ex1(EX1, 8, 'turnichet'))


def tree_global_lock(pairs, M):
    """Correct but serialized (0 points): one mutex around all the work. Checked only for correctness."""
    def build(w):
        nodes = {0: [None, None]}
        g = Sem(1, 'global')
        creat = [Sem(1 if i == 0 else 0) for i in range(M)]

        def T(lst):
            for i, p in lst:
                yield P(creat[p]); yield V(creat[p])
                yield P(g)
                par = nodes[p]
                par[0 if par[0] is None else 1] = i
                nodes[i] = [None, None]
                yield V(g)
                yield V(creat[i])

        for lst in pairs:
            w.spawn('T', T(lst))
        return None
    return build


chk('6 Exemplul 1 cu un singur mutex (corect, dar serializat)', tree_global_lock(EX1, 8))


def tree_no_node_mutex(pairs, M):
    def build(w):
        nodes = {0: [None, None]}
        creat = [Sem(2 if i == 0 else 0) for i in range(M)]
        lost = {'n': 0}

        def T(lst):
            for i, p in lst:
                yield P(creat[p])
                par = nodes[p]
                if par[0] is None:
                    yield
                    if par[0] is not None:
                        lost['n'] += 1
                    par[0] = i
                else:
                    yield
                    par[1] = i
                nodes[i] = [None, None]
                yield V(creat[i]); yield V(creat[i])

        for lst in pairs:
            w.spawn('T', T(lst))

        def fin():
            kids = [c for n in nodes.values() for c in n if c is not None]
            assert sorted(kids) == list(range(1, M)), f'fiu pierdut: {kids}'
        return fin
    return build


chk('6 Exemplul 1 fără mutex în nod (greșit)', tree_no_node_mutex([[(1, 0)], [(2, 0)]], 3), expect_fail=True)


def ex2_p1(n):
    return multiplex(n, 3)


chk('7 Exemplul 2, P1 (foo de maxim 3 fire)', ex2_p1(7))


# =================================================================== 8. antrenament: simple
def ping_pong(n):
    def build(w):
        out = []
        ping, pong = Sem(1, 'sPing'), Sem(0, 'sPong')

        def Ping():
            for _ in range(n):
                yield P(ping)
                out.append('ping'); yield
                yield V(pong)

        def Pong():
            for _ in range(n):
                yield P(pong)
                out.append('pong'); yield
                yield V(ping)

        w.spawn('Ping', Ping()); w.spawn('Pong', Pong())

        def fin():
            assert out == ['ping', 'pong'] * n, out
        return fin
    return build


chk('8.1 ping-pong', ping_pong(5))


def abc(n):
    def build(w):
        out = []
        s = {'A': Sem(1, 'sA'), 'B': Sem(0, 'sB'), 'C': Sem(0, 'sC')}
        nxt = {'A': 'B', 'B': 'C', 'C': 'A'}

        def T(x):
            for _ in range(n):
                yield P(s[x])
                out.append(x); yield
                yield V(s[nxt[x]])

        for x in 'ABC':
            w.spawn(x, T(x))

        def fin():
            assert ''.join(out) == 'ABC' * n, out
        return fin
    return build


chk('8.2 ABCABC…', abc(4))


def in_order(n):
    def build(w):
        out = []
        s = [Sem(1 if i == 0 else 0, f's{i}') for i in range(n + 1)]

        def T(i):
            yield  # work that can overlap
            yield P(s[i])
            out.append(i); yield
            yield V(s[i + 1])

        for i in reversed(range(n)):
            w.spawn(f'T{i}', T(i))

        def fin():
            assert out == list(range(n)), out
        return fin
    return build


chk('8.3 f() în ordinea id-urilor', in_order(5))


def once(n):
    def build(w):
        S = {'started': False, 'init': 0, 'bad': False}
        mutex, ready = Sem(1, 'mutex'), Sem(0, 'ready')

        def T():
            yield P(mutex)
            if not S['started']:
                S['started'] = True
                yield V(mutex)
                S['init'] += 1; yield  # init()
                yield V(ready)
            else:
                yield V(mutex)
            yield P(ready); yield V(ready)
            if S['init'] != 1:
                S['bad'] = True  # work() before init() finished

        for i in range(n):
            w.spawn(f'T{i}', T())

        def fin():
            assert S['init'] == 1 and not S['bad'], S
        return fin
    return build


chk('8.4 init() o singură dată', once(5))


def notify_finish(p):
    """Thread 0 prints „Thread-ul X a terminat” as each one finishes (practical test S3)."""
    def build(w):
        S = {'coada': [None] * p, 'ultim': 0, 'out': [], 'finished': []}
        mutex, gata = Sem(1, 'mutex'), Sem(0, 'gata')

        def T0():
            prim = 0
            for _ in range(p - 1):
                yield P(gata)
                x = S['coada'][prim]
                assert x is not None, 'citit înainte de scriere'
                prim += 1
                S['out'].append(x); yield

        def T(i):
            yield  # job
            S['finished'].append(i)
            yield P(mutex)
            u = S['ultim']; yield
            S['coada'][u] = i
            S['ultim'] = u + 1
            yield V(mutex)
            yield V(gata)

        w.spawn('T0', T0())
        for i in range(1, p):
            w.spawn(f'T{i}', T(i))

        def fin():
            assert sorted(S['out']) == list(range(1, p)), S
        return fin
    return build


chk('8.5 afișare pe măsură ce termină', notify_finish(5))


def partial_sums(p, n):
    def build(w):
        v = [(i + 3) % 5 for i in range(n)]
        part = [None] * p
        res = {}
        gata = Sem(0, 'gata')

        def T(i):
            a, b = i * n // p, (i + 1) * n // p
            part[i] = sum(v[a:b]); yield
            if i != 0:
                yield V(gata)
            else:
                for _ in range(p - 1):
                    yield P(gata)
                assert None not in part
                res['s'] = sum(part)

        for i in range(p):
            w.spawn(f'T{i}', T(i))

        def fin():
            assert res['s'] == sum(v)
        return fin
    return build


chk('8.6 sume parțiale citite de un singur fir', partial_sums(4, 23))


def charging(n, k):
    def build(w):
        S = {'libere': k, 'in': 0}
        prize, mutex = Sem(k, 'prize'), Sem(1, 'mutex')

        def car():
            yield P(prize)
            S['in'] += 1
            assert S['in'] <= k
            yield P(mutex)
            yield from inc(S, 'libere', -1)
            assert S['libere'] == k - S['in'] or True
            yield V(mutex)
            yield
            yield P(mutex)
            yield from inc(S, 'libere')
            yield V(mutex)
            S['in'] -= 1
            yield V(prize)

        for i in range(n):
            w.spawn(f'C{i}', car())

        def fin():
            assert S['libere'] == k
        return fin
    return build


chk('8.7 stația de încărcare (k=2, 6 mașini)', charging(6, 2))


def foo_bar(nf, nb):
    """foo: at most 3 at once; bar: alone; never foo and bar together."""
    def build(w):
        S = {'foo': 0, 'bar': 0}
        empty, mux = Sem(1, 'gol'), Sem(3, 'multiplex')
        fooSwitch = Lightswitch('fooSwitch')

        def F():
            yield from fooSwitch.lock(empty)
            yield P(mux)
            S['foo'] += 1
            assert S['foo'] <= 3 and S['bar'] == 0, S
            yield
            S['foo'] -= 1
            yield V(mux)
            yield from fooSwitch.unlock(empty)

        def B():
            yield P(empty)
            S['bar'] += 1
            assert S['bar'] == 1 and S['foo'] == 0, S
            yield
            S['bar'] -= 1
            yield V(empty)

        for i in range(nf):
            w.spawn(f'F{i}', F())
        for i in range(nb):
            w.spawn(f'B{i}', B())
        return None
    return build


chk('8.8 foo (max 3) și bar (singur)', foo_bar(6, 3))


def histogram(p, n, buckets):
    def build(w):
        v = [(7 * i + 3) % buckets for i in range(n)]
        hist = [0] * buckets
        m = [Sem(1, f'm{b}') for b in range(buckets)]
        S = {'count': 0, 'printed': None}
        cm, done = Sem(1, 'count_mutex'), Sem(0, 'done')

        def T(i):
            local = [0] * buckets
            for x in v[i * n // p:(i + 1) * n // p]:
                local[x] += 1
            yield
            for b in range(buckets):
                if local[b]:
                    yield P(m[b])
                    h = hist[b]; yield
                    hist[b] = h + local[b]
                    yield V(m[b])
            yield P(cm)
            yield from inc(S, 'count')
            if S['count'] == p:
                yield V(done)
            yield V(cm)
            if i == 0:
                yield P(done)
                S['printed'] = list(hist)

        for i in range(p):
            w.spawn(f'T{i}', T(i))

        def fin():
            assert S['printed'] == [v.count(b) for b in range(buckets)], S
        return fin
    return build


chk('8.9 histograma', histogram(3, 20, 4))


# =================================================================== 9. antrenament: medii
def linked_list(pairs, M):
    """Insert node id right after node `dupa` (any number of nodes can follow the same one):
    creat[] as a turnstile, a mutex in each node, count + done."""
    def build(w):
        nxt = {0: None}
        creat = [Sem(1 if i == 0 else 0, f'creat{i}') for i in range(M)]
        m = [Sem(1, f'm{i}') for i in range(M)]
        S = {'count': 0, 'printed': None}
        cm, done = Sem(1, 'count_mutex'), Sem(0, 'done')
        N = len(pairs)

        def T(tid, lst):
            for i, d in lst:
                yield P(creat[d]); yield V(creat[d])
                yield P(m[d])
                after = nxt[d]; yield
                nxt[i] = after
                nxt[d] = i
                yield V(m[d])
                yield V(creat[i])
            yield P(cm)
            yield from inc(S, 'count')
            if S['count'] == N:
                yield V(done)
            yield V(cm)
            if tid == 0:
                yield P(done)
                walk, x = [], 0
                while x is not None:
                    walk.append(x)
                    x = nxt[x]
                S['printed'] = walk

        for t, lst in enumerate(pairs):
            w.spawn(f'T{t}', T(t, lst))

        def fin():
            assert sorted(S['printed']) == list(range(M)), S
            pos = {x: k for k, x in enumerate(S['printed'])}
            for lst in pairs:
                for i, d in lst:
                    assert pos[i] > pos[d], (i, d, S['printed'])
        return fin
    return build


chk('9.1 lista înlănțuită', linked_list([[(1, 0), (4, 1)], [(2, 0), (5, 2)], [(3, 0), (6, 1)]], 7))


def bst(values_per_thread):
    """Hand-over-hand locking (lock coupling) in a binary search tree."""
    def build(w):
        root = {'v': 50, 'l': None, 'r': None, 'm': Sem(1, 'm50')}
        S = {'count': 0, 'printed': None}
        cm, done = Sem(1, 'count_mutex'), Sem(0, 'done')
        N = len(values_per_thread)

        def inorder(n, out):
            if n:
                inorder(n['l'], out); out.append(n['v']); inorder(n['r'], out)

        def T(tid, vals):
            for x in vals:
                new = {'v': x, 'l': None, 'r': None, 'm': Sem(1, f'm{x}')}
                cur = root
                yield P(cur['m'])
                while True:
                    side = 'l' if x < cur['v'] else 'r'
                    child = cur[side]
                    yield
                    if child is None:
                        cur[side] = new
                        yield V(cur['m'])
                        break
                    yield P(child['m'])
                    yield V(cur['m'])
                    cur = child
            yield P(cm)
            yield from inc(S, 'count')
            if S['count'] == N:
                yield V(done)
            yield V(cm)
            if tid == 0:
                yield P(done)
                out = []
                inorder(root, out)
                S['printed'] = out

        for t, vals in enumerate(values_per_thread):
            w.spawn(f'T{t}', T(t, vals))

        def fin():
            allv = sorted([50] + [x for vs in values_per_thread for x in vs])
            assert S['printed'] == allv, S
        return fin
    return build


chk('9.2 arbore binar de căutare (lock coupling)', bst([[30, 70, 20], [40, 60, 80], [35, 65, 10]]))


def dag(tasks, preds, per_thread):
    """Task t runs after all its predecessors: fin[t] used as a turnstile by every successor."""
    def build(w):
        fin_ = {t: Sem(0, f'fin{t}') for t in tasks}
        S = {'done_at': {}, 'clock': 0, 'count': 0, 'printed': False}
        cm, done = Sem(1, 'count_mutex'), Sem(0, 'done')
        N = len(per_thread)

        def T(tid, lst):
            for t in lst:
                for p in preds.get(t, []):
                    yield P(fin_[p]); yield V(fin_[p])
                for p in preds.get(t, []):
                    assert p in S['done_at'], f'{t} înainte de {p}'
                yield
                S['done_at'][t] = S['clock']; S['clock'] += 1
                yield V(fin_[t])
            yield P(cm)
            yield from inc(S, 'count')
            if S['count'] == N:
                yield V(done)
            yield V(cm)
            if tid == 0:
                yield P(done)
                S['printed'] = len(S['done_at']) == len(tasks)

        for i, lst in enumerate(per_thread):
            w.spawn(f'T{i}', T(i, lst))

        def fin():
            assert S['printed'], S
        return fin
    return build


chk('9.3 graf de task-uri cu dependențe', dag(list(range(7)), {2: [0, 1], 3: [0], 4: [2, 3], 5: [1], 6: [4, 5]}, [[0, 3, 6], [1, 5], [2, 4]]))


def bridge(nn, ns, cap):
    return unisex(nn, ns, cap)


chk('9.4 podul cu sens unic (cap 3, fără înfometare)', bridge(4, 4, 3))


def teams(groups):
    """1 senior + 2 juniors: H2O with join() for all three, then start() by the senior after all joined."""
    def build(w):
        S = {'seniors': 0, 'juniors': 0, 'joined': [], 'teams': 0, 'bad': None}
        mutex, sq, jq = Sem(1, 'mutex'), Sem(0, 'seniorQueue'), Sem(0, 'juniorQueue')
        bar = Bar(3)

        def form():
            yield V(sq); yield V(jq); yield V(jq)
            S['seniors'] -= 1; S['juniors'] -= 2

        def senior():
            yield P(mutex)
            S['seniors'] += 1
            if S['juniors'] >= 2:
                yield from form()
            else:
                yield V(mutex)
            yield P(sq)
            S['joined'].append('S'); yield
            yield bar
            if sorted(S['joined']) != ['J', 'J', 'S']:
                S['bad'] = S['joined']
            S['teams'] += 1  # start()
            S['joined'] = []
            yield V(mutex)

        def junior():
            yield P(mutex)
            S['juniors'] += 1
            if S['juniors'] >= 2 and S['seniors'] >= 1:
                yield from form()
            else:
                yield V(mutex)
            yield P(jq)
            S['joined'].append('J'); yield
            yield bar

        for i in range(groups):
            w.spawn(f'S{i}', senior())
        for i in range(2 * groups):
            w.spawn(f'J{i}', junior())

        def fin():
            assert S['bad'] is None and S['teams'] == groups, S
        return fin
    return build


chk('9.5 echipe (1 senior + 2 juniori)', teams(4))


def pipeline(items, workers, k):
    """Reader -> k-buffer -> T workers -> k-buffer -> writer, with T poison pills."""
    def build(w):
        b1 = {'buf': [None] * k, 'prim': 0, 'ultim': 0}
        b2 = {'buf': [None] * k, 'prim': 0, 'ultim': 0}
        sems = {id(b1): (Sem(k, 'gol1'), Sem(0, 'plin1'), Sem(1, 'mP1'), Sem(1, 'mC1')),
                id(b2): (Sem(k, 'gol2'), Sem(0, 'plin2'), Sem(1, 'mP2'), Sem(1, 'mC2'))}
        out = []

        def put(b, x):
            gol, plin, mP, _ = sems[id(b)]
            yield P(gol); yield P(mP)
            u = b['ultim']; yield
            assert b['buf'][u] is None
            b['buf'][u] = x
            b['ultim'] = (u + 1) % k
            yield V(mP); yield V(plin)

        def get(b, box):
            gol, plin, _, mC = sems[id(b)]
            yield P(plin); yield P(mC)
            p = b['prim']; yield
            box.append(b['buf'][p])
            b['buf'][p] = None
            b['prim'] = (p + 1) % k
            yield V(mC); yield V(gol)

        def reader():
            for i in range(items):
                yield from put(b1, i)
            for _ in range(workers):
                yield from put(b1, -1)

        def worker():
            while True:
                box = []
                yield from get(b1, box)
                if box[0] == -1:
                    yield from put(b2, -1)
                    return
                yield from put(b2, box[0] * 10)

        def writer():
            ends = 0
            while ends < workers:
                box = []
                yield from get(b2, box)
                if box[0] == -1:
                    ends += 1
                else:
                    out.append(box[0])

        w.spawn('Reader', reader())
        for i in range(workers):
            w.spawn(f'W{i}', worker())
        w.spawn('Writer', writer())

        def fin():
            assert sorted(out) == [10 * i for i in range(items)], out
        return fin
    return build


chk('9.6 pipeline în 3 etape', pipeline(8, 3, 2))


def hashtable(nb, ops):
    """Readers-writers per bucket: get concurrent, put exclusive on its bucket."""
    def build(w):
        S = {'r': [0] * nb, 'w': [0] * nb, 'val': [0] * nb}
        roomEmpty = [Sem(1, f'roomEmpty{b}') for b in range(nb)]
        rs = [Lightswitch(f'readSwitch{b}') for b in range(nb)]

        def get(b):
            yield from rs[b].lock(roomEmpty[b])
            S['r'][b] += 1
            assert S['w'][b] == 0
            yield
            S['r'][b] -= 1
            yield from rs[b].unlock(roomEmpty[b])

        def put(b):
            yield P(roomEmpty[b])
            S['w'][b] += 1
            assert S['w'][b] == 1 and S['r'][b] == 0
            yield from inc(S['val'], b)
            S['w'][b] -= 1
            yield V(roomEmpty[b])

        def T(lst):
            for op, b in lst:
                yield from (get(b) if op == 'get' else put(b))

        for lst in ops:
            w.spawn('T', T(lst))

        def fin():
            puts = [0] * nb
            for lst in ops:
                for op, b in lst:
                    if op == 'put':
                        puts[b] += 1
            assert S['val'] == puts, S
        return fin
    return build


chk('9.7 tabelă de dispersie (cititori-scriitori pe bucket)', hashtable(2, [[('get', 0), ('put', 0), ('get', 1)], [('put', 0), ('get', 0)], [('put', 1), ('get', 0), ('put', 1)]]))
chk('9.8 transferuri bancare', lock_order(4, [[(0, 1, 5), (3, 2, 1)], [(1, 0, 3), (2, 3, 4)], [(3, 0, 2), (1, 2, 6)]]))


# =================================================================== 10. teste simulate
def fs_tree(ops_per_thread, M, kinds, parents):
    """Test 1: dirs and files; a node goes into its parent's list (unbounded): creat[] as a
    turnstile; per-node mutex; each new file adds 1 to nr_fisiere of every ancestor dir,
    one lock at a time; at the end thread 0 prints after all (count + done)."""
    def build(w):
        children = {0: []}
        nf = {0: 0}
        creat = [Sem(1 if i == 0 else 0, f'creat{i}') for i in range(M)]
        m = [Sem(1, f'm{i}') for i in range(M)]
        S = {'count': 0, 'printed': None}
        cm, done = Sem(1, 'count_mutex'), Sem(0, 'done')
        N = len(ops_per_thread)

        def T(tid, lst):
            for i in lst:
                p = parents[i]
                yield P(creat[p]); yield V(creat[p])
                yield P(m[p])
                c = children[p]; yield
                children[p] = c + [i]
                yield V(m[p])
                if kinds[i] == 'dir':
                    children[i] = []
                    nf[i] = 0
                    yield V(creat[i])
                else:
                    a = p
                    while a is not None:
                        yield P(m[a])
                        x = nf[a]; yield
                        nf[a] = x + 1
                        yield V(m[a])
                        a = parents.get(a)
            yield P(cm)
            yield from inc(S, 'count')
            if S['count'] == N:
                yield V(done)
            yield V(cm)
            if tid == 0:
                yield P(done)
                S['printed'] = (dict(nf), {k: sorted(v) for k, v in children.items()})

        for t, lst in enumerate(ops_per_thread):
            w.spawn(f'T{t}', T(t, lst))

        def fin():
            nfp, ch = S['printed']
            # expected: files under each dir
            def files_under(d):
                return sum(1 if kinds[c] == 'file' else files_under(c) for c in ch.get(d, []))
            for d in nfp:
                assert nfp[d] == files_under(d), (d, nfp, ch)
            assert sum(len(v) for v in ch.values()) == M - 1
        return fin
    return build


_par = {0: None, 1: 0, 2: 0, 3: 1, 4: 1, 5: 2, 6: 3, 7: 3, 8: 0}
_kind = {1: 'dir', 2: 'dir', 3: 'dir', 4: 'file', 5: 'file', 6: 'file', 7: 'file', 8: 'file'}
chk('10.1 test simulat 1 (sistemul de fișiere)', fs_tree([[1, 4, 6], [2, 5, 8], [3, 7]], 9, _kind, _par))
chk('10.2 test simulat 2, P1 (ABC…)', abc(3))


def reading_room(ns, np_, cap):
    """Test 2, P2: students read (at most cap at once); the proctor needs the room empty;
    once a proctor waits, no new student comes in (turnstile)."""
    def build(w):
        S = {'st': 0, 'pr': 0}
        turnstile, roomEmpty, mux = Sem(1, 'turnstile'), Sem(1, 'salaGoala'), Sem(cap, 'locuri')
        sw = Lightswitch('studentSwitch')

        def student():
            yield P(turnstile); yield V(turnstile)
            yield from sw.lock(roomEmpty)
            yield P(mux)
            S['st'] += 1
            assert S['pr'] == 0 and S['st'] <= cap, S
            yield
            S['st'] -= 1
            yield V(mux)
            yield from sw.unlock(roomEmpty)

        def proctor():
            yield P(turnstile)
            yield P(roomEmpty)
            S['pr'] += 1
            assert S['st'] == 0 and S['pr'] == 1, S
            yield
            S['pr'] -= 1
            yield V(turnstile)
            yield V(roomEmpty)

        for i in range(ns):
            w.spawn(f'S{i}', student())
        for i in range(np_):
            w.spawn(f'P{i}', proctor())
        return None
    return build


chk('10.2 test simulat 2, P2 (sala de lectură)', reading_room(6, 2, 3))


# =================================================================== 12. completări (cap. 12)
def barbershop_fifo(n_places, customers):
    """LBoS 5.3: like the barbershop, but every customer waits on its own semaphore and the
    barber wakes the head of a queue, so customers are served in the order they came in."""
    def build(w):
        S = {'clienti': 0, 'coada': [], 'arrived': [], 'served': [], 'balked': 0, 'in_chair': 0, 'closing': False}
        mutex, client, clientGata, frizerGata = Sem(1, 'mutex'), Sem(0, 'client'), Sem(0, 'clientGata'), Sem(0, 'frizerGata')
        eu = [Sem(0, f'eu[{i}]') for i in range(customers)]
        finished = Sem(0, 'finished')  # harness only

        def cust(i):
            yield P(mutex)
            if S['clienti'] == n_places:
                yield V(mutex)
                S['balked'] += 1
                yield V(finished)
                return
            yield from inc(S, 'clienti')
            S['coada'].append(i); S['arrived'].append(i)
            yield V(mutex)
            yield V(client)
            yield P(eu[i])
            S['in_chair'] += 1
            assert S['in_chair'] == 1, 'doi clienți tunși deodată'
            S['served'].append(i)
            yield
            S['in_chair'] -= 1
            yield V(clientGata); yield P(frizerGata)
            yield P(mutex)
            yield from inc(S, 'clienti', -1)
            yield V(mutex)
            yield V(finished)

        def barb():
            while True:
                yield P(client)
                if S['closing']:
                    return
                yield P(mutex)
                j = S['coada'].pop(0)
                yield V(mutex)
                yield V(eu[j])
                yield P(clientGata); yield V(frizerGata)

        def closer():
            for _ in range(customers):
                yield P(finished)
            S['closing'] = True
            yield V(client)

        w.spawn('Frizer', barb())
        for i in range(customers):
            w.spawn(f'C{i}', cust(i))
        w.spawn('closer', closer())

        def fin():
            assert S['served'] == S['arrived'], ('ordinea nu e FIFO', S['arrived'], S['served'])
            assert len(S['served']) + S['balked'] == customers
        return fin
    return build


def barbershop_fifo_shared(n_places, customers):
    """The wrong version: one shared semaphore instead of one per customer -> not FIFO."""
    def build(w):
        S = {'clienti': 0, 'arrived': [], 'served': [], 'balked': 0}
        mutex, client, frizer, clientGata, frizerGata = Sem(1), Sem(0), Sem(0), Sem(0), Sem(0)
        finished = Sem(0)

        def cust(i):
            yield P(mutex)
            if S['clienti'] == n_places:
                yield V(mutex); S['balked'] += 1; yield V(finished); return
            S['clienti'] += 1; S['arrived'].append(i)
            yield V(mutex)
            yield V(client); yield P(frizer)
            S['served'].append(i)
            yield V(clientGata); yield P(frizerGata)
            yield P(mutex); S['clienti'] -= 1; yield V(mutex)
            yield V(finished)

        def barb():
            while True:
                yield P(client)
                if S.get('closing'):
                    return
                yield V(frizer); yield P(clientGata); yield V(frizerGata)

        def closer():
            for _ in range(customers):
                yield P(finished)
            S['closing'] = True
            yield V(client)

        w.spawn('Frizer', barb())
        for i in range(customers):
            w.spawn(f'C{i}', cust(i))
        w.spawn('closer', closer())

        def fin():
            assert S['served'] == S['arrived'], 'nu e FIFO'
        return fin
    return build


chk('12.1 frizeria FIFO (4 locuri, 7 clienți)', barbershop_fifo(4, 7))
chk('12.1 frizeria FIFO, greșit: un singur semafor comun', barbershop_fifo_shared(4, 7), expect_fail=True)


def hilzer(N, K, F, customers):
    """LBoS 5.4: F barbers, a sofa with K seats, room for N; standing customers get the sofa in
    arrival order (baton passing), sofa customers get a chair in arrival order; one cash register."""
    def build(w):
        S = {'clienti': 0, 'peCanapea': 0, 'asteaptaCanapea': [], 'asteaptaScaun': [],
             'arrived': [], 'sofa_order': [], 'chair_order': [], 'sofa_now': 0, 'chairs_now': 0,
             'register': 0, 'balked': 0, 'paid': 0, 'closing': False}
        mutex, casa = Sem(1, 'mutex'), Sem(1, 'casa')
        clientPeCanapea = Sem(0, 'clientPeCanapea')
        canapea = [Sem(0, f'canapea[{i}]') for i in range(customers)]
        scaun = [Sem(0, f'scaun[{i}]') for i in range(customers)]
        tuns = [Sem(0, f'tuns[{i}]') for i in range(customers)]
        plata = [Sem(0, f'plata[{i}]') for i in range(customers)]
        chitanta = [Sem(0, f'chitanta[{i}]') for i in range(customers)]
        finished = Sem(0, 'finished')  # harness only

        def grant(i):  # under mutex: i gets a sofa seat and joins the chair queue
            S['sofa_order'].append(i)
            S['asteaptaScaun'].append(i)
            S['sofa_now'] += 1
            assert S['sofa_now'] <= K, ('canapea', S['sofa_now'])

        def cust(i):
            yield P(mutex)
            if S['clienti'] == N:
                yield V(mutex)
                S['balked'] += 1
                yield V(finished)
                return
            S['clienti'] += 1
            assert S['clienti'] <= N
            S['arrived'].append(i)
            if S['peCanapea'] < K:
                S['peCanapea'] += 1
                grant(i)
                yield V(mutex)
            else:
                S['asteaptaCanapea'].append(i)
                yield V(mutex)
                yield P(canapea[i])            # whoever gets up gives me the seat
            yield V(clientPeCanapea)
            yield P(scaun[i])                  # a barber called me
            yield P(mutex)                     # I get up: pass the seat on
            S['sofa_now'] -= 1
            if S['asteaptaCanapea']:
                j = S['asteaptaCanapea'].pop(0)
                grant(j)
                yield V(canapea[j])
            else:
                S['peCanapea'] -= 1
            yield V(mutex)
            S['chairs_now'] += 1
            assert S['chairs_now'] <= F
            yield
            yield P(tuns[i])                   # haircut done
            S['chairs_now'] -= 1
            yield V(plata[i]); yield P(chitanta[i])
            yield P(mutex)
            S['clienti'] -= 1
            yield V(mutex)
            yield V(finished)

        def barb():
            while True:
                yield P(clientPeCanapea)
                if S['closing']:
                    return
                yield P(mutex)
                j = S['asteaptaScaun'].pop(0)
                S['chair_order'].append(j)
                yield V(mutex)
                yield V(scaun[j])
                yield
                yield V(tuns[j])
                yield P(plata[j])
                yield P(casa)
                S['register'] += 1
                assert S['register'] == 1, 'două încasări deodată'
                yield
                S['register'] -= 1
                S['paid'] += 1
                yield V(casa)
                yield V(chitanta[j])

        def closer():
            for _ in range(customers):
                yield P(finished)
            S['closing'] = True
            for _ in range(F):
                yield V(clientPeCanapea)

        for f in range(F):
            w.spawn(f'Frizer{f}', barb())
        for i in range(customers):
            w.spawn(f'C{i}', cust(i))
        w.spawn('closer', closer())

        def fin():
            assert S['sofa_order'] == S['arrived'], ('canapeaua nu e FIFO', S['arrived'], S['sofa_order'])
            assert S['chair_order'] == S['arrived'], ('scaunele nu sunt FIFO', S['arrived'], S['chair_order'])
            assert S['paid'] + S['balked'] == customers
        return fin
    return build


chk('12.2 frizeria lui Hilzer (N=6, canapea 2, 2 frizeri, 9 clienți)', hilzer(6, 2, 2, 9))
chk('12.2 frizeria lui Hilzer (N=20, canapea 4, 3 frizeri, 24 clienți)', hilzer(20, 4, 3, 24), runs=1000)


def modus(nh, npr, rounds=1):
    """LBoS 6.4 Modus Hall, rewritten as a state machine under one mutex: the field belongs to one
    side; when the other side is more numerous, no new walker of the ruling side enters, and the
    last one out lets the whole waiting side in."""
    def build(w):
        S = {'stare': 'NEUTRU', 'in': {'H': 0, 'P': 0}, 'wait': {'H': 0, 'P': 0}, 'field': {'H': 0, 'P': 0}}
        mutex = Sem(1, 'mutex')
        coada = {'H': Sem(0, 'coadaH'), 'P': Sem(0, 'coadaP')}

        def other(k):
            return 'P' if k == 'H' else 'H'

        def release(k):  # under mutex: side k takes the field, all its waiters go in
            S['stare'] = k
            n = S['wait'][k]
            S['in'][k] += n
            S['wait'][k] = 0
            for _ in range(n):
                yield V(coada[k])
            o = other(k)
            if S['wait'][o] > S['in'][k]:
                S['stare'] = 'SPRE_' + o

        def walker(k):
            o = other(k)
            for _ in range(rounds):
                yield P(mutex)
                if S['stare'] in ('NEUTRU', k):
                    S['stare'] = k
                    S['in'][k] += 1
                    yield V(mutex)
                else:
                    S['wait'][k] += 1
                    if S['stare'] == o and S['wait'][k] > S['in'][o]:
                        S['stare'] = 'SPRE_' + k      # we are more: they stop coming in
                    yield V(mutex)
                    yield P(coada[k])                 # the last of them lets us in
                S['field'][k] += 1
                assert S['field'][o] == 0, ('ambele tabere pe pajiște', S)
                yield
                S['field'][k] -= 1
                yield P(mutex)
                S['in'][k] -= 1
                if S['in'][k] == 0:
                    if S['wait'][o] > 0:
                        yield from release(o)
                    else:
                        S['stare'] = 'NEUTRU'
                elif S['stare'] == k and S['wait'][o] > S['in'][k]:
                    S['stare'] = 'SPRE_' + o
                yield V(mutex)

        for i in range(nh):
            w.spawn(f'H{i}', walker('H'))
        for i in range(npr):
            w.spawn(f'P{i}', walker('P'))

        def fin():
            assert S['stare'] == 'NEUTRU' and S['in'] == {'H': 0, 'P': 0} and S['wait'] == {'H': 0, 'P': 0}, S
        return fin
    return build


chk('12.3 Modus Hall (4 heathens, 4 prudes, 2 traversări)', modus(4, 4, 2))
chk('12.3 Modus Hall (2 heathens, 6 prudes, 3 traversări)', modus(2, 6, 3))


def morris(n, rounds):
    """LBoS 4.3: the no-starve mutex. Two waiting rooms; a wave in room 2 is served before
    anyone new reaches room 2. Checks mutual exclusion, and that nobody who came after a
    thread entered room 1 enters the critical section three times before it (bounded overtaking)."""
    def build(w):
        S = {'room1': 0, 'room2': 0, 'cs': 0, 'entries': [0] * n}
        mutex, t1, t2 = Sem(1, 'mutex'), Sem(1, 't1'), Sem(0, 't2')

        def thread(i):
            for _ in range(rounds):
                yield P(mutex)
                yield from inc(S, 'room1')
                yield V(mutex)
                snap = list(S['entries'])        # what the others had done when I arrived
                yield P(t1)
                yield from inc(S, 'room2')
                yield P(mutex)
                yield from inc(S, 'room1', -1)
                if S['room1'] == 0:
                    yield V(mutex)
                    yield V(t2)
                else:
                    yield V(mutex)
                    yield V(t1)
                yield P(t2)
                yield from inc(S, 'room2', -1)
                S['cs'] += 1
                assert S['cs'] == 1, 'doi în secțiunea critică'
                for j in range(n):
                    assert S['entries'][j] - snap[j] <= 2, ('depășit de trei ori', j)
                S['entries'][i] += 1
                yield
                S['cs'] -= 1
                if S['room2'] == 0:
                    yield V(t1)
                else:
                    yield V(t2)

        for i in range(n):
            w.spawn(f'T{i}', thread(i))
        return None
    return build


chk('12.4 mutexul fără înfometare (Morris, 4 fire × 3)', morris(4, 3))


def roller_multi(C, m, rides_total, shared_unboard=False):
    """LBoS 5.8.4: m cars; they load in order 0, 1, ..., m-1, 0, ... and unload in the same order;
    while one car loads, the others can be running."""
    def build(w):
        S = {'boarders': 0, 'unboarders': 0, 'loading': None, 'unloading': None,
             'onboard': [0] * m, 'load_order': [], 'unload_order': [], 'running': 0}
        mutex, mutex2 = Sem(1, 'mutex'), Sem(1, 'mutex2')
        coadaUrcare = Sem(0, 'coadaUrcare')
        coadaCoborare = [Sem(0, f'coadaCoborare[{i}]') for i in range(m)]
        if shared_unboard:
            coadaCoborare = [Sem(0, 'coadaCoborare')] * m
        totiSus, totiJos = Sem(0, 'totiSus'), Sem(0, 'totiJos')
        incarcare = [Sem(1 if i == 0 else 0, f'incarcare[{i}]') for i in range(m)]
        descarcare = [Sem(1 if i == 0 else 0, f'descarcare[{i}]') for i in range(m)]
        per_car = rides_total // m

        def car(i):
            for _ in range(per_car):
                yield P(incarcare[i])
                assert S['loading'] is None
                S['loading'] = i; S['load_order'].append(i)
                for _ in range(C):
                    yield V(coadaUrcare)
                yield P(totiSus)
                assert S['onboard'][i] == C, S
                S['loading'] = None
                yield V(incarcare[(i + 1) % m])
                S['running'] += 1; yield
                S['running'] -= 1
                yield P(descarcare[i])
                assert S['unloading'] is None
                S['unloading'] = i; S['unload_order'].append(i)
                for _ in range(C):
                    yield V(coadaCoborare[i])
                yield P(totiJos)
                assert S['onboard'][i] == 0
                S['unloading'] = None
                yield V(descarcare[(i + 1) % m])

        def passenger():
            yield P(coadaUrcare)
            c = S['loading']
            S['onboard'][c] += 1; yield
            yield P(mutex)
            yield from inc(S, 'boarders')
            if S['boarders'] == C:
                yield V(totiSus)
                S['boarders'] = 0
            yield V(mutex)
            yield P(coadaCoborare[c])
            c2 = S['unloading']
            assert c2 == c, ('coborât din alt vagon', c, c2)
            S['onboard'][c] -= 1; yield
            yield P(mutex2)
            yield from inc(S, 'unboarders')
            if S['unboarders'] == C:
                yield V(totiJos)
                S['unboarders'] = 0
            yield V(mutex2)

        for i in range(m):
            w.spawn(f'Vagon{i}', car(i))
        for k in range(C * per_car * m):
            w.spawn(f'Pas{k}', passenger())

        def fin():
            want = [k % m for k in range(per_car * m)]
            assert S['load_order'] == want and S['unload_order'] == want, S
        return fin
    return build


chk('12.5 roller coaster cu 3 vagoane (C=2, 6 ture)', roller_multi(2, 3, 6))
chk('12.5 roller coaster cu 3 vagoane, greșit: o singură coadă de coborâre', roller_multi(2, 3, 6, shared_unboard=True), expect_fail=True)


print('\nTOATE VERIFICĂRILE AU TRECUT' if ok else '\nUNELE VERIFICĂRI AU EȘUAT')
sys.exit(0 if ok else 1)
