"""Checks the solutions this guide adds to the old one (../ghid_apd_test/check.py checks the rest).

Same simulator (sim.py): threads are generators, weak semaphores, thousands of random schedules.
Run: python3 check_extra.py
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / 'ghid_apd_test'))
from sim import Bar, P, Sem, V, check  # noqa: E402

ok = True


def chk(*a, **k):
    global ok
    ok = check(*a, **k) and ok


# ------------------------------------------------------------------ 3.2 varianta 4 (curs)
def rw_baton(nr_, nw_, rounds=2):
    """Andrews: split binary semaphore e, queues r and w, counters nr nw dr dw (passing the baton)."""
    def build(w):
        S = {'nr': 0, 'nw': 0, 'dr': 0, 'dw': 0, 'in_r': 0, 'in_w': 0, 'writes': 0}
        e, r, wq = Sem(1, 'e'), Sem(0, 'r'), Sem(0, 'w')

        def look():
            assert S['in_w'] <= 1 and not (S['in_w'] and S['in_r']), S

        def reader():
            for _ in range(rounds):
                yield P(e)
                if S['nw'] > 0:
                    S['dr'] += 1
                    yield V(e)
                    yield P(r)
                S['nr'] += 1
                if S['dr'] > 0:
                    S['dr'] -= 1
                    yield V(r)
                else:
                    yield V(e)
                S['in_r'] += 1; look(); yield
                S['in_r'] -= 1
                yield P(e)
                S['nr'] -= 1
                if S['nr'] == 0 and S['dw'] > 0:
                    S['dw'] -= 1
                    yield V(wq)
                else:
                    yield V(e)

        def writer():
            for _ in range(rounds):
                yield P(e)
                if S['nr'] > 0 or S['nw'] > 0:
                    S['dw'] += 1
                    yield V(e)
                    yield P(wq)
                S['nw'] += 1
                yield V(e)
                S['in_w'] += 1; look(); yield
                S['writes'] += 1
                S['in_w'] -= 1
                yield P(e)
                S['nw'] -= 1
                if S['dr'] > 0:
                    S['dr'] -= 1
                    yield V(r)
                elif S['dw'] > 0:
                    S['dw'] -= 1
                    yield V(wq)
                else:
                    yield V(e)

        for i in range(nr_):
            w.spawn(f'R{i}', reader())
        for i in range(nw_):
            w.spawn(f'W{i}', writer())

        def fin():
            assert S['writes'] == nw_ * rounds
        return fin
    return build


chk('3.2 cititori-scriitori, varianta 4 (curs, pasarea ștafetei)', rw_baton(4, 2))


# ------------------------------------------------------------------ 5.8 cantina (LBoS 7.6)
def dining_hall(n):
    """The rule is checked when a student is allowed to leave (that is decided under the mutex):
    at that moment the students who stay must not be exactly one student who is still eating."""
    def build(w):
        S = {'eating': 0, 'ready': 0, 'left': 0}
        stay = {}  # students not yet allowed to leave -> are they still eating?
        mutex, okToLeave = Sem(1, 'mutex'), Sem(0, 'okSaPlece')
        waiting = []

        def allow(i):
            del stay[i]
            assert not (len(stay) == 1 and list(stay.values())[0]), ('lăsat singur', i, stay)

        def student(i):
            yield  # iaMancare
            yield P(mutex)
            S['eating'] += 1
            stay[i] = True
            if S['eating'] == 2 and S['ready'] == 1:
                allow(waiting.pop())
                yield V(okToLeave)
                S['ready'] -= 1
            yield V(mutex)
            yield  # mananca
            yield P(mutex)
            stay[i] = False
            S['eating'] -= 1
            S['ready'] += 1
            if S['eating'] == 1 and S['ready'] == 1:
                waiting.append(i)
                yield V(mutex)
                yield P(okToLeave)
            elif S['eating'] == 0 and S['ready'] == 2:
                allow(waiting.pop())
                allow(i)
                yield V(okToLeave)
                S['ready'] -= 2
                yield V(mutex)
            else:
                allow(i)
                S['ready'] -= 1
                yield V(mutex)
            S['left'] += 1
            yield

        for i in range(n):
            w.spawn(f'St{i}', student(i))

        def fin():
            assert S['left'] == n and not stay and not waiting
        return fin
    return build


chk('5.8 cantina (6 studenți)', dining_hall(6))
chk('5.8 cantina (3 studenți)', dining_hall(3))


# ------------------------------------------------------------------ 7.2 H2O, cu barieră și înainte de bound
def h2o_two_barriers(groups):
    def build(w):
        S = {'oxygen': 0, 'hydrogen': 0, 'bonds': [], 'arrived': 0}
        mutex, oq, hq = Sem(1, 'mutex'), Sem(0, 'semO'), Sem(0, 'semH')
        b1, b2 = Bar(3), Bar(3)

        def atom(kind):
            yield P(mutex)
            if kind == 'O':
                S['oxygen'] += 1
                go = S['hydrogen'] >= 2
            else:
                S['hydrogen'] += 1
                go = S['hydrogen'] >= 2 and S['oxygen'] >= 1
            if go:
                yield V(hq); yield V(hq)
                S['hydrogen'] -= 2
                yield V(oq)
                S['oxygen'] -= 1
            else:
                yield V(mutex)
            yield P(oq if kind == 'O' else hq)
            S['arrived'] += 1
            yield b1
            assert S['arrived'] % 3 == 0, ('bound înainte să ajungă toți 3', S)
            S['bonds'].append(kind); yield
            yield b2
            if kind == 'O':
                yield V(mutex)

        for i in range(groups):
            w.spawn(f'O{i}', atom('O'))
        for i in range(2 * groups):
            w.spawn(f'H{i}', atom('H'))

        def fin():
            b = S['bonds']
            for i in range(0, len(b), 3):
                assert sorted(b[i:i + 3]) == ['H', 'H', 'O'], b
        return fin
    return build


chk('7.2 H2O cu barieră înainte și după bound()', h2o_two_barriers(4))


print('\nTOATE VERIFICĂRILE AU TRECUT' if ok else '\nUNELE VERIFICĂRI AU EȘUAT')
sys.exit(0 if ok else 1)
