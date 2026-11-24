//# Fără actualizări (subtaskurile 1 și 3), precalculăm pentru fiecare poziție și literă cea mai apropiată apariție la dreapta și la stânga. O generare costă apoi 26 de pași.
#include <fstream>
#include <string>
#include <set>
#include <vector>
using namespace std;

ifstream fin("anagrame.in");
ofstream fout("anagrame.out");

int C, N, M;
string A;
long long best[26];
bool amBest = false;

bool maiMic(long long *s, long long *t) {  //> Comparația din sursa de 24 de puncte.
    for (int l = 0; l < 26; l++) {
        if (s[l] == t[l]) continue;
        long long *mult = s[l] > t[l] ? s : t, *putin = s[l] > t[l] ? t : s;
        bool continua = false;
        for (int k = l + 1; k < 26; k++) if (putin[k] > 0) continua = true;
        bool multMaiMic = continua;
        return (mult == s) == multMaiMic;
    }
    return false;
}


int main() {
    fin >> C >> N >> M >> A;
    A = " " + A;
    if (N <= 500) {  //> Subtaskul 2 (cu actualizări): forța brută din sursa de 24 de puncte.
        for (int q = 0; q < M; q++) {
            string a, b;
            fin >> a >> b;
            if (a[0] >= 'a' && a[0] <= 'z') { A[stoi(b)] = a[0]; continue; }
            int x = stoi(a), y = stoi(b), prima[26], ultima[26];
            long long r[26] = {0};
            for (int l = 0; l < 26; l++) prima[l] = ultima[l] = -1;
            for (int i = x; i <= y; i++) {
                int l = A[i] - 'a';
                if (prima[l] == -1) prima[l] = i;
                ultima[l] = i;
            }
            for (int l = 0; l < 26; l++) if (prima[l] != -1) r[l] = ultima[l] - prima[l];
            if (!amBest || maiMic(r, best)) { for (int l = 0; l < 26; l++) best[l] = r[l]; amBest = true; }
        }
        for (int l = 0; l < 26; l++) fout << string(best[l], 'a' + l);
        return 0;
    }
//# `st[p][l]` = cea mai apropiată poziție $>= p$ unde apare litera $l$; `dr[p][l]` = cea mai apropiată poziție $<= p$. Atunci prima apariție a lui $l$ în $[x, y]$ e `st[x][l]` (dacă e $<= y$), iar ultima e `dr[y][l]`.
    vector<vector<int>> st(N + 2, vector<int>(26, N + 1)), dr(N + 2, vector<int>(26, 0));  //> $N + 1$ și 0 înseamnă „nu există”.
    for (int p = N; p >= 1; p--) {  //> De la dreapta: `st[p]` e `st[p + 1]`, plus litera de pe poziția $p$.
        st[p] = st[p + 1];
        st[p][A[p] - 'a'] = p;
    }
    for (int p = 1; p <= N; p++) {  //> De la stânga, la fel pentru `dr`.
        dr[p] = dr[p - 1];
        dr[p][A[p] - 'a'] = p;
    }
    for (int q = 0; q < M; q++) {
        string a, b;
        fin >> a >> b;
        if (a[0] >= 'a' && a[0] <= 'z') continue;  //> Fără actualizări la subtaskurile 1 și 3 (aici le ignorăm).
        int x = stoi(a), y = stoi(b);
        long long r[26] = {0};
        for (int l = 0; l < 26; l++)
            if (st[x][l] <= y) r[l] = dr[y][l] - st[x][l];  //> Ultima minus prima apariție.
        if (!amBest || maiMic(r, best)) {
            for (int l = 0; l < 26; l++) best[l] = r[l];
            amBest = true;
        }
    }
    for (int l = 0; l < 26; l++) fout << string(best[l], 'a' + l);
    return 0;
}
