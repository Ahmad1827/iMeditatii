//# Sursa de 60 de puncte, plus cerința 2 în cazurile mici: o singură literă (o singură anagramă), sau șir suport scurt ($y - x <= 5$), unde numărăm anagramele generându-le pe toate cu `next_permutation`.
#include <fstream>
#include <string>
#include <set>
#include <vector>
#include <algorithm>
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


set<int> poz[26];  //> Pozițiile fiecărei litere, sortate (un `set` le ține ordonate și permite ștergeri și inserări în $O(log N)$).

void ranges(int x, int y, long long *r) {  //> Cele 26 de valori $"range"$ pentru $[x, y]$.
    for (int l = 0; l < 26; l++) {
        r[l] = 0;
        auto it = poz[l].lower_bound(x);  //> Prima apariție $>= x$.
        if (it == poz[l].end() || *it > y) continue;  //> Litera nu apare în $[x, y]$.
        auto jt = poz[l].upper_bound(y);  //> Prima apariție $> y$…
        --jt;  //> …iar cea dinaintea ei e ultima $<= y$.
        r[l] = *jt - *it;
    }
}

int main() {
    fin >> C >> N >> M >> A;
    A = " " + A;
    for (int i = 1; i <= N; i++) poz[A[i] - 'a'].insert(i);
    for (int q = 0; q < M; q++) {
        string a, b;
        fin >> a >> b;
        if (a[0] >= 'a' && a[0] <= 'z') {  //> Actualizare: mutăm poziția dintr-o mulțime în alta.
            int p = stoi(b);
            poz[A[p] - 'a'].erase(p);
            A[p] = a[0];
            poz[A[p] - 'a'].insert(p);
            continue;
        }
        long long r[26];
        ranges(stoi(a), stoi(b), r);
        if (C == 1) {
            if (!amBest || maiMic(r, best)) {
                for (int l = 0; l < 26; l++) best[l] = r[l];
                amBest = true;
            }
            continue;
        }
        string s;
        int litere = 0;
        for (int l = 0; l < 26; l++) {
            if (r[l] > 0) litere++;
            if (s.size() < 20) s += string(min(r[l], 20LL), 'a' + l);
        }
        if (litere == 1) { fout << 1 << '\n'; continue; }  //> O singură literă: un singur fel de a o scrie.
        if (s.size() > 12) { fout << 0 << '\n'; continue; }  //> Prea lung pentru generare: această sursă nu știe.
        long long cate = 0;  //> `s` e deja sortat, adică cea mai mică permutare.
        do cate++; while (next_permutation(s.begin(), s.end()));  //> `next_permutation` sare peste permutările identice, deci numără exact anagramele distincte.
        fout << cate << '\n';
    }
    if (C == 1)
        for (int l = 0; l < 26; l++) fout << string(best[l], 'a' + l);
    return 0;
}
