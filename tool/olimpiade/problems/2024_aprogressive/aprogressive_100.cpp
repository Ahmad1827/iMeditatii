//# Soluția completă: cerințele 1 și 2 direct, iar cerința 3 cu o funcție recursivă (divide et impera), exact după definiția din enunț.
#include <fstream>
#include <vector>
#include <string>
#include <algorithm>
using namespace std;

ifstream fin("aprogressive.in");
ofstream fout("aprogressive.out");

int n, m;
vector<vector<long long>> P;  //> `P[i][j]` = suma primelor $j$ elemente de pe linia $i$ (sume parțiale pe linie).
string rez;  //> Forma comprimată, construită pe bucăți.

//# Se pot rearanja valorile în progresie aritmetică de rație nenulă? Sortăm: atunci rația e diferența primelor două, și toate diferențele dintre vecini trebuie să fie egale cu ea.
bool progresie(vector<long long> v, long long &r) {
    sort(v.begin(), v.end());
    r = v[1] - v[0];
    if (r == 0) return false;  //> Rația trebuie să fie nenulă.
    for (size_t i = 2; i < v.size(); i++)
        if (v[i] - v[i - 1] != r) return false;
    return true;
}

void cinci(int x1, int y1, int x2, int y2, long long r) {  //> Scrie $(x_1, y_1, x_2, y_2, r)$, fără spații.
    rez += "(" + to_string(x1) + "," + to_string(y1) + "," + to_string(x2) + "," + to_string(y2) + "," + to_string(r) + ")";
}

void comprima(int x1, int y1, int x2, int y2) {
    if (x1 == x2 || y1 == y2) { cinci(x1, y1, x2, y2, 0); return; }  //> Submatrice linie sau coloană.
    vector<long long> S;
    for (int i = x1; i <= x2; i++) S.push_back(P[i][y2] - P[i][y1 - 1]);  //> Suma liniei $i$ între coloanele $y_1$ și $y_2$, în $O(1)$.
    long long r;
    if (progresie(S, r)) { cinci(x1, y1, x2, y2, r); return; }  //> Aprogressive: o singură paranteză.
    int xm = (x1 + x2) / 2, ym = (y1 + y2) / 2;  //> Altfel o tăiem în patru, ca în figură.
    rez += "(";
    comprima(x1, y1, xm, ym);  //> A, stânga-sus.
    comprima(x1, ym + 1, xm, y2);  //> B, dreapta-sus.
    comprima(xm + 1, y1, x2, ym);  //> C, stânga-jos.
    comprima(xm + 1, ym + 1, x2, y2);  //> D, dreapta-jos.
    rez += ")";
}

int main() {
    int c;
    fin >> c >> n >> m;
    P.assign(n + 1, vector<long long>(m + 1, 0));
    vector<vector<long long>> T(n + 1, vector<long long>(m + 1));
    for (int i = 1; i <= n; i++)
        for (int j = 1; j <= m; j++) {
            fin >> T[i][j];
            P[i][j] = P[i][j - 1] + T[i][j];
        }
    if (c == 1) {  //> Cerința 1: suma fiecărei linii e `P[i][m]`.
        long long mx = P[1][m];
        for (int i = 2; i <= n; i++) mx = max(mx, P[i][m]);
        for (int i = 1; i <= n; i++) if (P[i][m] == mx) fout << i << '\n';
        return 0;
    }
    if (c == 2) {  //> Cerința 2: fiecare linie, privită ca șir.
        bool vreuna = false;
        for (int i = 1; i <= n; i++) {
            long long r;
            vector<long long> v(T[i].begin() + 1, T[i].end());
            if (m >= 2 && progresie(v, r)) { fout << i << '\n'; vreuna = true; }
        }
        if (!vreuna) fout << 0;
        return 0;
    }
    comprima(1, 1, n, m);
    fout << rez;
    return 0;
}
