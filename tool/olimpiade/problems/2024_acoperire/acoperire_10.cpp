//# Subtaskul 1 ($N = 1$): intervalul $[S, (S + D) / 2]$, de lungime jumătate. Toate coordonatele sunt dublate, ca mijloacele $(S + D) / 2$ să fie numere întregi: lucrăm cu $S + D$ în loc de $(S + D) / 2$. La afișare împărțim la 2.
#include <cstdio>
#include <vector>
#include <algorithm>
using namespace std;

int N;
vector<long long> mij;  //> Mijloacele, dublate și sortate.
long long L0 = 0;  //> Cea mai mare jumătate de interval, dublată: $max(D - S)$.

void scrie(FILE *out, long long x2) {  //> Afișează $x_2 / 2$: întreg dacă se poate, altfel cu o zecimală (`.5`).
    if (x2 % 2 == 0) fprintf(out, "%lld", x2 / 2);
    else fprintf(out, "%s%lld.5", (x2 < 0 && x2 / 2 == 0) ? "-" : "", x2 / 2);  //> Pentru $x_2 = -1$, $x_2 / 2 = 0$ și semnul s-ar pierde.
}

int main() {
    FILE *in = fopen("acoperire.in", "r"), *out = fopen("acoperire.out", "w");
    fscanf(in, "%d", &N);
    for (int i = 0; i < N; i++) {
        long long S, D;
        fscanf(in, "%lld %lld", &S, &D);
        mij.push_back(S + D);  //> $2 dot$ mijlocul.
        L0 = max(L0, D - S);  //> $2 dot$ jumătatea: niciun interval de acoperire nu poate fi mai scurt.
    }
    sort(mij.begin(), mij.end());
    int Q;
    fscanf(in, "%d", &Q);
    for (int q = 0; q < Q; q++) {
        int K;
        fscanf(in, "%d", &K);
//# $K = 1$ (subtaskul 3): un singur interval trebuie să conțină toate mijloacele, deci are lungimea cel puțin (ultimul mijloc − primul) și cel puțin `L0`.
        if (N != 1) { fprintf(out, "0\n0\n"); continue; }  //> Doar un interval inițial.
        long long L = max(L0, mij.back() - mij.front());
//# Soluția minimă lexicografic: intervalele puse de la dreapta. Ultimul se termină în ultimul mijloc, următorul în cel mai mare mijloc rămas neacoperit și așa mai departe. Așa fiecare interval stă cât mai la stânga.
        vector<long long> drepte;
        int i = (int)mij.size() - 1;
        while (i >= 0) {
            long long capat = mij[i];  //> Capătul drept al intervalului.
            drepte.push_back(capat);
            while (i >= 0 && mij[i] >= capat - L) i--;  //> Tot ce acoperă $[c - L, c]$.
        }
        reverse(drepte.begin(), drepte.end());  //> Le afișăm ordonate după capătul stâng.
        scrie(out, L);
        fprintf(out, "\n%d\n", (int)drepte.size());
        for (long long c : drepte) {
            scrie(out, c - L);
            fprintf(out, " ");
            scrie(out, c);
            fprintf(out, "\n");
        }
    }
    return 0;
}
