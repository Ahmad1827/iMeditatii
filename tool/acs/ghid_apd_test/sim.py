"""A small scheduler for checking the guide's pseudocode: threads are Python generators.

A thread yields what it wants to do next:
  yield P(s) / yield V(s)      a semaphore operation (P waits while the value is 0)
  yield b                       a reusable barrier (Bar): arrive, then wait for the rest
  yield                         a preemption point (between reading and writing a variable)
The code between two yields runs atomically. The scheduler picks, at every step, a random
thread whose next operation can go; when none can and some are not finished, that is a
deadlock. Semaphores are weak: a P that can go may be picked before older waiters, so no
solution here relies on FIFO wake-up order.
"""
import random


class Sem:
    def __init__(self, v=0, name='s'):
        self.v = v
        self.name = name


class Bar:
    """A reusable barrier for n threads (as in the course: a call blocks until n have called)."""
    def __init__(self, n):
        self.n, self.count, self.gen = n, 0, 0


class P:
    def __init__(self, s):
        self.s = s


class V:
    def __init__(self, s):
        self.s = s


class Deadlock(Exception):
    pass


class World:
    def __init__(self, seed):
        self.rng = random.Random(seed)
        self.threads = []  # [name, gen, pending, state]

    def spawn(self, name, gen):
        self.threads.append([name, gen, None, {'started': False, 'done': False, 'bar_gen': None}])

    def _advance(self, t):
        try:
            t[2] = next(t[1])
        except StopIteration:
            t[3]['done'] = True
            t[2] = None

    def _ready(self, t):
        st, op = t[3], t[2]
        if st['done']:
            return False
        if not st['started']:
            return True
        if isinstance(op, P):
            return op.s.v > 0
        if isinstance(op, Bar):
            return st['bar_gen'] is None or st['bar_gen'] != op.gen
        return True

    def run(self, max_steps=200000):
        steps = 0
        while True:
            live = [t for t in self.threads if not t[3]['done']]
            if not live:
                return steps
            ready = [t for t in live if self._ready(t)]
            if not ready:
                raise Deadlock('blocați: ' + ', '.join(f'{t[0]}@{type(t[2]).__name__}({getattr(getattr(t[2], "s", None), "name", "")})' for t in live))
            t = self.rng.choice(ready)
            st, op = t[3], t[2]
            if not st['started']:
                st['started'] = True
                self._advance(t)
            elif isinstance(op, P):
                op.s.v -= 1
                self._advance(t)
            elif isinstance(op, V):
                op.s.v += 1
                self._advance(t)
            elif isinstance(op, Bar):
                if st['bar_gen'] is None:  # arrive
                    st['bar_gen'] = op.gen
                    op.count += 1
                    if op.count == op.n:
                        op.count = 0
                        op.gen += 1
                    continue  # pass later, when the generation has moved on
                st['bar_gen'] = None
                self._advance(t)
            else:
                self._advance(t)
            steps += 1
            if steps > max_steps:
                raise RuntimeError('prea mulți pași (buclă infinită?)')


def check(name, build, runs=3000, expect_deadlock=False, expect_fail=False):
    """build(world) spawns the threads and returns a function called at the end (asserts the result).
    Runs it under [runs] random schedules. With expect_* the check passes only if some schedule
    deadlocks / fails an assertion (to show that a wrong version is really wrong)."""
    bad = None
    for seed in range(runs):
        w = World(seed)
        final = build(w)
        try:
            w.run()
            if final:
                final()
        except Deadlock as e:
            bad = ('deadlock', seed, str(e))
        except AssertionError as e:
            bad = ('assert', seed, str(e))
        if bad:
            break
    if expect_deadlock or expect_fail:
        want = 'deadlock' if expect_deadlock else 'assert'
        ok = bad is not None and bad[0] == want
        print(f"{'ok ' if ok else 'BAD'} {name}: {'greșeala apare' if ok else 'nu am găsit greșeala'} {bad or ''}")
        return ok
    print(f"{'ok ' if bad is None else 'BAD'} {name}{'' if bad is None else ': ' + str(bad)}")
    return bad is None
