//# Cerința 1 ca în sursa de 16 puncte. Pentru $n <= 20$, cerințele 2 și 3 se rezolvă generând toate șirurile cromatice în ordine lexicografică (backtracking), numărându-le pe rând.
#include <fstream>
#include <vector>
#include <algorithm>
using namespace std;

ifstream fin("cromatic.in");
ofstream fout("cromatic.out");

const long long MOD = 1000000007;
int c, n;
long long q;
vector<long long> a, s, dat, gasit;  //> `s` = valorile sortate; `dat` = șirul citit (cerința 2); `gasit` = șirul găsit (cerința 3).
vector<long long> cur;
long long nr = 0;  //> Al câtelea șir cromatic generăm acum.
bool gata = false;

//# Construim șirul element cu element. După primul element, care are indicele $k$ în `s`, mai mici rămân `s[k-1], s[k-2], …`, iar mai mari `s[k+1], s[k+2], …`. Următorul element e fie următorul mai mic (`jos`), fie următorul mai mare (`sus`). Încercăm întâi pe cel mai mic, ca șirurile să iasă în ordine lexicografică.
void gen(int jos, int sus) {
    if (gata) return;
    if ((int)cur.size() == n) {  //> Un șir complet.
        nr++;
        if (c == 2 && cur == dat) { fout << nr; gata = true; }  //> L-am găsit pe cel citit: poziția lui e `nr`.
        if (c == 3 && nr == q) { gasit = cur; gata = true; }  //> Al $q$-lea șir.
        return;
    }
    if (jos >= 0) { cur.push_back(s[jos]); gen(jos - 1, sus); cur.pop_back(); }  //> Un element mai mic decât toate de până acum.
    if (sus < n) { cur.push_back(s[sus]); gen(jos, sus + 1); cur.pop_back(); }  //> Un element mai mare decât toate.
}

int main() {
    fin >> c;
    if (c == 3) fin >> n >> q; else fin >> n;
    a.resize(n);
    for (auto &x : a) fin >> x;
    s = a;
    sort(s.begin(), s.end());
    if (c == 1) {
        for (int i = 1; i < n; i++) if (s[i] == s[i - 1]) { fout << 0; return 0; }
        long long r = 1;
        for (int i = 1; i < n; i++) r = r * 2 % MOD;
        fout << r;
        return 0;
    }
    if (n > 20) return 0;  //> Prea multe șiruri de generat.
    dat = a;
    for (int k = 0; k < n && !gata; k++) {  //> Primul element: în ordine crescătoare.
        cur = {s[k]};
        gen(k - 1, k + 1);
    }
    if (c == 3)
        for (long long x : gasit) fout << x << ' ';
    return 0;
}
