"""Tests for Bingo: 21."""

EX = '8\nnbbigo\nibhpnogg\nbihhhhhhhhngo\nnbxgyoi\nuobsioboisinosaogvnibn\nhgibaisianiaosanbviaobi\nybingo\nbtgpntoipipqiamytoghoi\n'


def word(r, L, maxeach=None, extra='acdefhjklmpqrstuvwxyz'):
    s = list('bingo')
    while len(s) < L:
        c = r.choice('bingo' if r.random() < 0.5 else extra)
        if maxeach and c in 'bingo' and s.count(c) >= maxeach:
            c = r.choice(extra)
        s.append(c)
    r.shuffle(s)
    return ''.join(s)


def text(ws):
    return f'{len(ws)}\n' + '\n'.join(ws) + '\n'


def teste(r):
    t = [(4, EX)]
    for T in [10000, 120, 1, 5000]:
        t.append((1, text([word(r, 5) for _ in range(T)])))
    for T, L in [(10000, 10), (1, 100000), (100, 1000), (20, 5000), (2000, 50)]:
        t.append((2, text([word(r, L, 1) for _ in range(T)])))
    for T, L in [(10, 10000), (10, 60), (3, 30000), (10, 51)]:
        t.append((3, text([word(r, L, 10) for _ in range(T)])))
    for T, L, ex in [(1, 100000, 'acdefhjklmpqrstuvwxyz'), (10000, 10, 'xy'), (100, 1000, 'z'), (1, 100000, 'bingo'), (50, 2000, 'ab'), (1000, 100, 'qwerty'), (2, 50000, 'bbbbiiinnngggooozzz')]:
        t.append((4, text([word(r, L, None, ex) for _ in range(T)])))
    return t
