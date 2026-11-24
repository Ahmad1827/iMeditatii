//# Soluția completă: mulțimile de poziții din sursa de 60 de puncte, iar pentru cerința 2 formula permutărilor cu repetiție, $N_r ! / (n_1 ! n_2 ! dots n_26 !)$, calculată modulo numărul prim $1 thin 999 thin 999 thin 973$.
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

const long long MOD = 1999999973;
vector<long long> fact;  //> Factorialele modulo `MOD`, până la $26 N$ (lungimea maximă a unui șir suport).

long long putere(long long b, long long e) {  //> $b^e mod "MOD"$. Produsele sunt sub $(2 dot 10^9)^2 = 4 dot 10^18$, deci încap în `long long`.
    long long r = 1;
    b %= MOD;
    while (e > 0) {
        if (e & 1) r = r * b % MOD;
        b = b * b % MOD;
        e >>= 1;
    }
    return r;
}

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
    fact.assign(26LL * N + 2, 1);
    for (size_t k = 1; k < fact.size(); k++) fact[k] = fact[k - 1] * (long long)k % MOD;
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
//# Anagramele distincte ale unui șir cu $N_r$ litere, în care litera $l$ apare de $n_l$ ori: $N_r ! / (n_1 ! dots n_26 !)$. Împărțim înmulțind cu inversul numitorului: $K^("MOD" - 2)$ (mica teoremă a lui Fermat; `MOD` e prim).
        long long Nr = 0, K = 1;
        for (int l = 0; l < 26; l++) {
            Nr += r[l];
            K = K * fact[r[l]] % MOD;  //> Numitorul, produsul factorialelor.
        }
        fout << fact[Nr] * putere(K, MOD - 2) % MOD << '\n';
    }
    if (C == 1)
        for (int l = 0; l < 26; l++) fout << string(best[l], 'a' + l);
    return 0;
}
