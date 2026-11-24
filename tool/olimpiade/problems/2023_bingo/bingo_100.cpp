//# Soluția completă: 120 de ordini, iar pentru fiecare, toate aparițiile literei din mijloc, cu vecinii cei mai apropiați.
#include <fstream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

ifstream fin("bingo.in");
ofstream fout("bingo.out");

const string W = "bingo";

int rang(char c) { return (int)W.find(c); }  //> Locul literei în „bingo”: b = 0, i = 1, …, o = 4.

//# Costul pentru cinci poziții alese $p_0 < p_1 < dots < p_4$ (câte una din fiecare literă). Întâi le aducem una lângă alta, fără să le schimbăm ordinea: litera din mijloc stă pe loc, iar celelalte vin pe pozițiile $p_2 - 2, p_2 - 1, p_2 + 1, p_2 + 2$. Fiecare pas al unei litere spre țintă e o interschimbare cu un caracter străin. Apoi le rearanjăm între ele: atâtea interschimbări câte inversiuni are ordinea lor față de „bingo”.
long long cost(const string &s, int *p) {
    long long c = 0;
    for (int k = 0; k < 5; k++) c += abs(p[k] - (p[2] + k - 2));  //> Distanța până la poziția țintă.
    for (int a = 0; a < 5; a++)
        for (int b = a + 1; b < 5; b++)
            if (rang(s[p[a]]) > rang(s[p[b]])) c++;  //> O inversiune: două litere în ordinea greșită.
    return c;
}

int main() {
    int T;
    fin >> T;
    for (int t = 0; t < T; t++) {
        string s;
        fin >> s;
//# Pentru o ordine fixată a literelor (una din cele $5! = 120$ permutări ale lui „bingo”) și o apariție fixată a literei din mijloc, cele mai bune alegeri pentru celelalte sunt cele mai apropiate: a doua literă, prima ei apariție la stânga literei din mijloc; prima literă, prima apariție la stânga celei de-a doua; la fel spre dreapta. Încercăm toate ordinile și toate aparițiile literei din mijloc.
        int L = s.size();
        vector<vector<int>> st(5, vector<int>(L, -1)), dr(5, vector<int>(L + 1, -1));  //> `st[r][k]` = ultima apariție a literei $r$ la stânga lui $k$ (strict); `dr[r][k]` = prima la dreapta (strict).
        for (int r = 0; r < 5; r++) {
            int last = -1;
            for (int k = 0; k < L; k++) { st[r][k] = last; if (s[k] == W[r]) last = k; }
            last = -1;
            for (int k = L - 1; k >= 0; k--) { dr[r][k] = last; if (s[k] == W[r]) last = k; }
        }
        int ord[5] = {0, 1, 2, 3, 4};  //> Ordinea literelor (ranguri în „bingo”), de la stânga la dreapta.
        long long best = -1;
        do {
            for (int m = 0; m < L; m++) {
                if (s[m] != W[ord[2]]) continue;  //> O apariție a literei din mijloc.
                int p[5];
                p[2] = m;
                p[1] = st[ord[1]][p[2]]; if (p[1] < 0) continue;  //> Cea mai apropiată spre stânga.
                p[0] = st[ord[0]][p[1]]; if (p[0] < 0) continue;
                p[3] = dr[ord[3]][p[2]]; if (p[3] < 0) continue;  //> Cea mai apropiată spre dreapta.
                p[4] = dr[ord[4]][p[3]]; if (p[4] < 0) continue;
                long long v = cost(s, p);
                if (best < 0 || v < best) best = v;
            }
        } while (next_permutation(ord, ord + 5));
        fout << best << '\n';
    }
    return 0;
}
