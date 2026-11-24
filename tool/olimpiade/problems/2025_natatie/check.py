"""Natație: the time, right within 1e-3."""


def ok(inp, exp, got):
    try:
        return abs(float(got.split()[0]) - float(exp.split()[0])) <= 1e-3 + 1e-9
    except (ValueError, IndexError):
        return False
