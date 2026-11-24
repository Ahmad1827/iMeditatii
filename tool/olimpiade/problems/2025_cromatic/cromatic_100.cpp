//# Soluția completă. Un șir cromatic = primul element $s_k$ (al $k$-lea cel mai mic), urmat de un șir de $n - 1$ alegeri „mic” (M) sau „mare” (S), cu exact $k - 1$ alegeri M. Ordinea lexicografică a șirurilor e ordinea pe $k$, apoi ordinea pe șirurile de alegeri, cu M înaintea lui S. Pozițiile se numără cu combinări.
#include <fstream>
#include <vector>
#include <algorithm>
using namespace std;

ifstream fin("cromatic.in");
ofstream fout("cromatic.out");

const long long MOD = 1000000007;
const long long CAP = 4000000000LL;  //> Orice combinare peste această valoare o înlocuim cu ea: $p$ și $q$ sunt cel mult $10^9$, deci valorile mai mari nu contează.

//# $C_m^r$, oprit la `CAP`. Calculăm $C_(m-r+1)^1, C_(m-r+2)^2, dots, C_m^r$, care cresc. Imediat ce trecem de `CAP`, ne oprim. Pentru $m$ mare asta se întâmplă după puțini pași.
long long comb(long long m, long long r) {
    if (r < 0 || r > m) return 0;
    r = min(r, m - r);  //> $C_m^r = C_m^(m - r)$; luăm varianta cu mai puțini pași.
    long long v = 1;
    for (long long i = 1; i <= r; i++) {
        v = v * (m - r + i) / i;  //> $C_(m - r + i)^i = C_(m - r + i - 1)^(i - 1) dot (m - r + i) / i$, împărțire exactă. $v <= "CAP"$, deci produsul încape în `long long`.
        if (v >= CAP) return CAP;
    }
    return v;
}

int main() {
    int c, n;
    long long q = 0;
    fin >> c;
    if (c == 3) fin >> n >> q; else fin >> n;
    vector<long long> a(n);
    for (auto &x : a) fin >> x;
    vector<long long> s = a;
    sort(s.begin(), s.end());
    if (c == 1) {  //> Ca în sursa de 16 puncte.
        for (int i = 1; i < n; i++) if (s[i] == s[i - 1]) { fout << 0; return 0; }
        long long r = 1;
        for (int i = 1; i < n; i++) r = r * 2 % MOD;
        fout << r;
        return 0;
    }
    if (c == 2) {
//# Poziția șirului dat: toate șirurile cu primul element mai mic, plus șirurile cu același început care au M acolo unde al nostru are primul S diferit, plus 1.
        int k = lower_bound(s.begin(), s.end(), a[0]) - s.begin();  //> Primul element e $s_k$ (indice de la 0).
        long long p = 0;
        for (int j = 0; j < k; j++) p += comb(n - 1, j);  //> Grupa cu primul element $s_j$ are $C_(n-1)^j$ șiruri.
        long long mn = a[0], mx = a[0];
        int mici = k;  //> Câte M mai trebuie puse.
        for (int i = 1; i < n; i++) {
            int ramase = n - 1 - i;  //> Pozițiile de după poziția $i$.
            if (a[i] < mn) { mn = a[i]; mici--; }  //> Aici e un M: nu sare peste nimic.
            else {  //> Aici e un S. Toate șirurile cu același început și M pe poziția $i$ sunt înaintea lui.
                mx = a[i];
                if (mici > 0) p += comb(ramase, mici - 1);  //> Cu M aici, mai rămân $"mici" - 1$ M pe $"ramase"$ poziții.
            }
        }
        fout << p + 1;
        return 0;
    }
//# Cerința 3, invers: alegem grupa (primul element), apoi, poziție cu poziție, M dacă $q$ încape în șirurile care continuă cu M, altfel S și scădem câte am sărit.
    int k = 0;
    while (comb(n - 1, k) < q) { q -= comb(n - 1, k); k++; }  //> Sărim grupe întregi.
    vector<long long> r = {s[k]};
    int jos = k - 1, sus = k + 1, mici = k;
    for (int i = 1; i < n; i++) {
        int ramase = n - 1 - i;
        long long cuM = (mici > 0) ? comb(ramase, mici - 1) : 0;  //> Câte șiruri continuă cu M aici.
        if (q <= cuM) { r.push_back(s[jos--]); mici--; }
        else { q -= cuM; r.push_back(s[sus++]); }
    }
    for (long long x : r) fout << x << ' ';
    return 0;
}
