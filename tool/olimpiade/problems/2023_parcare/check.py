"""Parcare: any free spot is right; -1 only when none is free; the last line must match the
student's own assignment."""
import heapq


def ok(inp, exp, got):
    t = list(map(int, inp.split()))
    N, M, T = t[0], t[1], t[2]
    try:
        g = list(map(int, got.split()))
    except ValueError:
        return False
    if len(g) != M + N:
        return False
    busy = [0] * (N + 1)  # departure time of the car on each spot (0: free)
    since = [-1] * (N + 1)
    leaving, parked = [], 0  # departures of the parked cars
    for i in range(M):
        s, p, k = t[3 + 2 * i], t[4 + 2 * i], g[i]
        while leaving and leaving[0] < s:
            heapq.heappop(leaving); parked -= 1
        if k == -1:
            if parked < N:
                return False
            continue
        if not (1 <= k <= N) or busy[k] > s:
            return False
        busy[k] = p; since[k] = s
        heapq.heappush(leaving, p); parked += 1
    return [since[k] if busy[k] > T else -1 for k in range(1, N + 1)] == g[M:]
