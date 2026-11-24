//# Forța brută: luăm fiecare fereastră $(i, j)$ și numărăm din nou, de la zero, ce conține. Pentru $N <= 100$ sunt cel mult $5050$ de ferestre, fiecare de cel mult $100$ de elemente.
#include <fstream>
using namespace std;

ifstream fin("cibernetica.in");
ofstream fout("cibernetica.out");

const int VMAX = 1000000;  //> Cea mai mare valoare posibilă a unei adrese.
int a[1000005];  //> Șirul de adrese, de la poziția 1.
int f[VMAX + 1];  //> `f[v]` = de câte ori apare adresa $v$ în fereastra curentă. Global, deci pornește plin de zerouri.

int main() {
    int C;
    long long N, K;
    fin >> C >> N >> K;
    for (int i = 1; i <= N; i++) fin >> a[i];  //> Citim tot șirul.
    if (K == 1) {  //> Cazul $K = 1$, ca în sursa de 18 puncte: orice fereastră e și suspectă, și legitimă.
        fout << N * (N + 1) / 2;
        return 0;
    }
    long long ans = 0;  //> Câte ferestre bune am găsit (până la $approx 5 dot 10^11$, deci `long long`).
    for (int i = 1; i <= N; i++)  //> Capătul din stânga.
        for (int j = i; j <= N; j++) {  //> Capătul din dreapta: fereastra $(i, j)$.
            int maxFrecv = 0, distincte = 0;  //> Ce ne trebuie: cea mai mare frecvență ($C = 1$) și numărul de valori diferite ($C = 2$).
            for (int p = i; p <= j; p++) {  //> Trecem prin fereastră, element cu element.
                f[a[p]]++;  //> Încă o apariție a lui $a_p$.
                if (f[a[p]] == 1) distincte++;  //> Prima apariție în fereastră: o valoare nouă.
                if (f[a[p]] > maxFrecv) maxFrecv = f[a[p]];  //> Ținem minte frecvența cea mai mare.
            }
            for (int p = i; p <= j; p++) f[a[p]] = 0;  //> Golim frecvențele, dar doar pentru valorile din fereastră. Dacă am goli tot vectorul (un milion de poziții) la fiecare fereastră, ar fi mult prea lent.
            if (C == 1 && maxFrecv >= K) ans++;  //> Suspectă: o adresă apare de cel puțin $K$ ori.
            if (C == 2 && distincte >= K) ans++;  //> Legitimă: cel puțin $K$ adrese diferite.
        }
    fout << ans;
    return 0;
}
