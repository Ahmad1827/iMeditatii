// =============================================================================
// PROBLEMS WITH MORE THAN ONE RIGHT ANSWER
//   Most problems have one output, compared line by line. A problem that
//   accepts any of several answers names its checker in 'verificare'; the
//   checker reads the test's input and the program's output and says whether
//   the output is one of the right answers.
// =============================================================================

/// Whether [got] answers the test with [input]; [expected] is one right answer.
typedef OutputChecker = bool Function(String input, String expected, String got);

const Map<String, OutputChecker> outputCheckers = {
  'mister': _mister,
  'rotatii': _rotatii,
  'eliberare': _eliberare,
  'real3': _real3,
  'veri': _veri,
};

/// The output against the test: through the problem's checker when it has one,
/// else the same text as [expected] (both already normalised).
bool outputMatches(String? checker, String input, String expected, String got) {
  final check = checker == null ? null : outputCheckers[checker];
  if (check == null) return got == expected;
  try {
    return check(input, expected, got);
  } catch (_) {
    return false;
  }
}

List<int>? _ints(String s) {
  final out = <int>[];
  for (final t in s.trim().split(RegExp(r'\s+'))) {
    if (t.isEmpty) continue;
    final v = int.tryParse(t);
    if (v == null) return null;
    out.add(v);
  }
  return out;
}

/// OJI 2026, Mister: any A (1 ≤ Aᵢ ≤ N) on which the algorithm of the
/// statement gives the B of the input.
bool _mister(String input, String expected, String got) {
  final t = _ints(input);
  final a = _ints(got);
  if (t == null || a == null || t.length < 2) return false;
  final n = t[0], k = t[1];
  if (t.length < 2 + n || a.length != n) return false;
  final b = t.sublist(2, 2 + n);
  if (a.any((v) => v < 1 || v > n)) return false;
  final q = List<int>.filled(n + 1, 0);
  var x = 0, y = -1;
  for (var i = 0; i < n; i++) {
    while (x <= y && a[i] > q[y]) {
      y--;
    }
    if (x <= y && i - k >= 0 && q[x] == a[i - k]) x++;
    q[++y] = a[i];
    if (y - x + 1 != b[i]) return false;
  }
  return true;
}

/// OJI 2026, Rotații: for the third task any rotations that take Gigel home;
/// the first two have one answer.
bool _rotatii(String input, String expected, String got) {
  final t = input.trim().split(RegExp(r'\s+'));
  if (t.isEmpty || t[0] != '3') return got == expected;
  if (t.length < 5) return false;
  final n = int.parse(t[1]);
  final tr = t[2];
  final a = int.parse(t[3]), b = int.parse(t[4]);
  final rots = got.trim().isEmpty ? <String>[] : got.trim().split(RegExp(r'\s+'));
  if (rots.length != n || tr.length != n) return false;
  var x = 0, y = 0;
  for (var i = 0; i < n; i++) {
    switch (tr[i]) {
      case 'N':
        y++;
      case 'S':
        y--;
      case 'E':
        x++;
      case 'V':
        x--;
    }
    final px = x, py = y;
    switch (rots[i]) {
      case '0':
        break;
      case '90':
        x = py;
        y = -px;
      case '180':
        x = -px;
        y = -py;
      case '270':
        x = -py;
        y = px;
      default:
        return false;
    }
  }
  return x == a && y == b;
}

/// OJI 2026, Eliberare: any order in which every car, when it leaves, has an
/// empty road to the edge. The cars left on each line and column are kept in
/// linked lists, so the first car ahead of one is found at once.
bool _eliberare(String input, String expected, String got) {
  final t = input.trim().split(RegExp(r'\s+'));
  final n = int.parse(t[0]), m = int.parse(t[1]);
  final g = t.sublist(2, 2 + n).join();
  final total = n * m;
  if (g.length != total) return false;
  final v = _ints(got);
  if (v == null || v.length != 2 * total) return false;
  final st = List<int>.generate(total, (i) => i % m > 0 ? i - 1 : -1);
  final dr = List<int>.generate(total, (i) => i % m < m - 1 ? i + 1 : -1);
  final sus = List<int>.generate(total, (i) => i >= m ? i - m : -1);
  final jos = List<int>.generate(total, (i) => i + m < total ? i + m : -1);
  final gone = List<bool>.filled(total, false);
  for (var k = 0; k < total; k++) {
    final r = v[2 * k] - 1, c = v[2 * k + 1] - 1;
    if (r < 0 || r >= n || c < 0 || c >= m) return false;
    final x = r * m + c;
    if (gone[x]) return false;
    final ahead = switch (g[x]) { '^' => sus[x], 'v' => jos[x], '>' => dr[x], _ => st[x] };
    if (ahead != -1) return false;
    if (st[x] != -1) dr[st[x]] = dr[x];
    if (dr[x] != -1) st[dr[x]] = st[x];
    if (sus[x] != -1) jos[sus[x]] = jos[x];
    if (jos[x] != -1) sus[jos[x]] = sus[x];
    gone[x] = true;
  }
  return true;
}

/// A real number, right within 10⁻³ (OJI 2025, Natație).
bool _real3(String input, String expected, String got) {
  final e = double.tryParse(expected.trim().split(RegExp(r'\s+')).first);
  final g = double.tryParse(got.trim().split(RegExp(r'\s+')).first);
  return e != null && g != null && (e - g).abs() <= 1e-3 + 1e-9;
}

/// OJI 2023, Veri: for c = 2 any three walks (S to Z with Z the first node met
/// twice, Z to A, Z to B) whose value is the smallest; c = 1 has one answer.
bool _veri(String input, String expected, String got) {
  final t = _ints(input);
  if (t == null || t.length < 6) return false;
  if (t[0] != 2) return got == expected;
  final n = t[1], m = t[2], s = t[3], a = t[4], b = t[5];
  final edges = <int>{};
  for (var i = 0; i < m; i++) {
    edges.add(t[6 + 2 * i] * (n + 1) + t[7 + 2 * i]);
  }
  List<List<int>>? walks(String text) {
    final v = _ints(text);
    if (v == null) return null;
    final out = <List<int>>[];
    var k = 0;
    for (var w = 0; w < 3; w++) {
      if (k >= v.length) return null;
      final len = v[k++];
      if (len < 0 || k + len + 1 > v.length) return null;
      out.add(v.sublist(k, k + len + 1));
      k += len + 1;
    }
    return k == v.length ? out : null;
  }

  final g = walks(got), e = walks(expected);
  if (g == null || e == null) return false;
  for (final p in g) {
    for (var i = 0; i + 1 < p.length; i++) {
      if (!edges.contains(p[i] * (n + 1) + p[i + 1])) return false;
    }
  }
  final p1 = g[0], z = p1.last;
  if (p1.first != s || p1.length < 2) return false;
  final head = p1.sublist(0, p1.length - 1);
  if (head.toSet().length != head.length || !head.contains(z)) return false;
  if (g[1].first != z || g[1].last != a || g[2].first != z || g[2].last != b) return false;
  int value(List<List<int>> w) => w[0].length - 1 + (w[1].length > w[2].length ? w[1].length : w[2].length) - 1;
  return value(g) == value(e);
}
