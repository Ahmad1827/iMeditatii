"""Decimal commas inside Typst math ($1,7$ would be set as "1, 7"): $1","7$. Idempotent."""
import re
import sys


def fix(s):
    def one(m):
        return re.sub(r'(\d),(\d)', r'\1","\2', m.group(0))
    return re.sub(r'(?<!\\)\$[^$]*\$', one, s)


if __name__ == '__main__':
    for p in sys.argv[1:]:
        s = open(p, encoding='utf-8').read()
        t = fix(s)
        if t != s:
            open(p, 'w', encoding='utf-8').write(t)
            print('fixed', p)
