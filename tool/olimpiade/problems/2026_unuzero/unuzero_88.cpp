//# Fill fără matrice: lucrăm direct pe șirul $P$ al pozițiilor de $1$. Pentru $K = 1$ matricea poate avea $10^18$ celule, dar $1$-urile sunt cel mult $10^5$.
#include <fstream>
#include <algorithm>  //> Pentru `lower_bound` (căutare binară).
using namespace std;

ifstream fin("unuzero.in");
ofstream fout("unuzero.out");

const int MAXP = 1000005;
long long M, N, K;
int Q;
long long P[MAXP];  //> Pozițiile de $1$, crescătoare. După copiere pot fi până la $10^6$.
int grup[MAXP];  //> `grup[i]` = numărul grupului din care face parte $P_i$; $-1$ = nevizitat.
int coada[MAXP];  //> Coada pentru fill, cu indici în $P$.

//# Unde e poziția $p$ în $P$? Căutare binară: $O(log Q)$. Întoarce $-1$ dacă $p$ nu e un $1$.
int gaseste(long long p) {
    int i = lower_bound(P, P + Q, p) - P;  //> Primul indice cu $P_i >= p$.
    if (i < Q && P[i] == p) return i;  //> Chiar $p$.
    return -1;
}

//# Fill pe poziții. Vecinii lui $p$ în matricea cu $M$ linii și $N$ coloane: $p - 1$ și $p + 1$ (doar dacă sunt pe aceeași linie), $p - N$ (linia de sus) și $p + N$ (linia de jos).
int numara() {
    for (int i = 0; i < Q; i++) grup[i] = -1;
    int A = 0;  //> Câte grupuri am găsit.
    for (int s = 0; s < Q; s++) {
        if (grup[s] != -1) continue;  //> Deja într-un grup.
        int prim = 0, ultim = 0;
        coada[ultim++] = s;
        grup[s] = A;  //> Un grup nou, cu numărul $A$.
        while (prim < ultim) {
            int x = coada[prim++];
            long long p = P[x];
            long long col = (p - 1) % N + 1;  //> Coloana lui $p$.
            long long vec[4];
            int nv = 0;
            if (col > 1) vec[nv++] = p - 1;  //> Stânga, dacă nu suntem pe prima coloană (altfel $p - 1$ ar fi capătul liniei de sus).
            if (col < N) vec[nv++] = p + 1;  //> Dreapta, dacă nu suntem pe ultima coloană.
            if (p > N) vec[nv++] = p - N;  //> Sus, dacă nu suntem pe prima linie.
            if (p + N <= M * N) vec[nv++] = p + N;  //> Jos, dacă nu suntem pe ultima linie. $M dot N <= 10^18$ încape în `long long`.
            for (int d = 0; d < nv; d++) {
                int y = gaseste(vec[d]);  //> E $1$ acolo?
                if (y != -1 && grup[y] == -1) {  //> Un $1$ nevizitat: intră în grup.
                    grup[y] = A;
                    coada[ultim++] = y;
                }
            }
        }
        A++;
    }
    return A;
}

int main() {
    fin >> M >> N >> K >> Q;
    for (int i = 0; i < Q; i++) fin >> P[i];
    if (M == 1) {  //> Ca în sursa de 72 de puncte.
        long long g = 0;
        for (int i = 0; i < Q; i++)
            if (i == 0 || P[i] != P[i - 1] + 1) g++;
        fout << g;
        return 0;
    }
    if ((long long)Q * K > 1000000) {  //> Prea multe $1$-uri în matricea finală pentru această sursă.
        fout << 0;
        return 0;
    }
//# Copiile, ca poziții: în matricea finală, copia $j$ (de la 0) începe după $j dot M dot N$ celule, deci $1$-ul de pe poziția $p$ apare și pe $p + j dot M dot N$. Șirul rămâne crescător dacă scriem copiile în ordine.
    long long MN = M * N;
    for (long long j = 1; j < K; j++)
        for (int i = 0; i < Q; i++)
            P[j * Q + i] = P[i] + j * MN;  //> A $j$-a copie, după primele $j dot Q$ poziții.
    Q = Q * K;  //> Acum avem $Q dot K$ poziții…
    M = M * K;  //> …într-o matrice cu $M dot K$ linii.
    fout << numara();
    return 0;
}
