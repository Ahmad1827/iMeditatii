//# Diferența față de forța brută: nu mai numărăm fiecare fereastră de la zero. Pentru un $i$ fixat, fereastra $(i, j + 1)$ e fereastra $(i, j)$ plus elementul $a_(j + 1)$. Deci doar adăugăm un element și actualizăm ce știm.
#include <fstream>
using namespace std;

ifstream fin("cibernetica.in");
ofstream fout("cibernetica.out");

const int VMAX = 1000000;
int a[1000005];
int f[VMAX + 1];  //> Frecvențele din fereastra curentă $(i, j)$.

int main() {
    int C;
    long long N, K;
    fin >> C >> N >> K;
    for (int i = 1; i <= N; i++) fin >> a[i];
    if (K == 1) {  //> Ca înainte.
        fout << N * (N + 1) / 2;
        return 0;
    }
    long long ans = 0;
    for (int i = 1; i <= N; i++) {  //> Capătul stâng fixat.
        int X = 0;  //> $C = 1$: câte valori au frecvența $>= K$. $C = 2$: câte valori diferite sunt. Fereastra e bună când $X > 0$, respectiv $X >= K$.
        for (int j = i; j <= N; j++) {  //> Lărgim fereastra spre dreapta, câte un element.
            f[a[j]]++;  //> Singurul element nou e $a_j$.
            if (C == 1 && f[a[j]] == K) X++;  //> Frecvența lui $a_j$ tocmai a ajuns la $K$, deci încă o valoare „suspectă”. Folosim `==`, nu `>=`, ca să o numărăm o singură dată.
            if (C == 2 && f[a[j]] == 1) X++;  //> $a_j$ apare prima oară, deci încă o valoare distinctă.
            if (C == 1 && X > 0) ans++;  //> Fereastra $(i, j)$ e suspectă.
            if (C == 2 && X >= K) ans++;  //> Fereastra $(i, j)$ e legitimă.
        }
        for (int j = i; j <= N; j++) f[a[j]] = 0;  //> Golim frecvențele înainte de următorul $i$ (doar pozițiile folosite).
    }
    fout << ans;
    return 0;
}
