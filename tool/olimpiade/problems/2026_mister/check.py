"""Mister: any A with 1 <= A_i <= N for which the algorithm gives B is right."""


def ok(inp, exp, got):
    t = inp.split()
    N, K = int(t[0]), int(t[1])
    B = list(map(int, t[2:2 + N]))
    try:
        A = list(map(int, got.split()))
    except ValueError:
        return False
    if len(A) != N or any(a < 1 or a > N for a in A):
        return False
    T = [0] * (N + 1)
    x, y = 0, -1
    for i in range(N):
        while x <= y and A[i] > T[y]:
            y -= 1
        if x <= y and i - K >= 0 and T[x] == A[i - K]:
            x += 1
        y += 1
        T[y] = A[i]
        if y - x + 1 != B[i]:
            return False
    return True
