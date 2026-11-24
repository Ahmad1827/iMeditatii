//# $|S| = 5$: șirul e o anagramă a lui „bingo”.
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
        int p[5] = {0, 1, 2, 3, 4};  //> Pentru $|S| = 5$ literele sunt deja alăturate: costul e doar numărul de inversiuni.
        fout << cost(s, p) << '\n';
    }
    return 0;
}
