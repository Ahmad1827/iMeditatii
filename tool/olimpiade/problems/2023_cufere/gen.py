"""Tests for Cufere: 15 (6 + 9). The objects always fit back in the n chests: they came out of them."""

EX = '2\n1488 1573 1437 4465 1099 1073 0 499 765\n537 1173 4288 1273 2299 1555 1241 655 841\n1141 237 5621 199 921 621 3465 1315 4155\n1099 341 4765 6155 355 1099 6088 3988 255\n4955 155 1329 1932 3099 114 3020 855 5555\n1173 1388 673 2533 1488 1473 4033 2099 2065\n'
PR = {p for p in range(10, 100) if all(p % d for d in range(2, int(p ** 0.5) + 1))}


def chests(r, n, labels, fill):
    rows = []
    for _ in range(3 * n):
        row = []
        for _ in range(9):
            if r.random() < fill:
                e = r.choice(labels)
                row.append(r.randint(1, 16 if e in PR else 64) * 100 + e)
            else:
                row.append(0)
        rows.append(' '.join(map(str, row)))
    return f'{n}\n' + '\n'.join(rows) + '\n'


def teste(r):
    L = list(range(10, 100))
    t = [(1, '1\n' + EX), (2, '2\n' + EX)]
    for c in (1, 2):
        for n, labels, fill in [(1, [11], 1.0), (10000, L, 0.9), (500, [13, 17, 19], 0.5), (10000, [97], 1.0), (37, L, 0.1)]:
            t.append((c, f'{c}\n' + chests(r, n, labels, fill)))
    t.append((2, '2\n' + chests(r, 1, L, 0.0)))
    t.append((2, '2\n' + chests(r, 3000, [10, 11], 1.0)))
    t.append((2, '2\n' + chests(r, 10000, L, 1.0)))
    return t
