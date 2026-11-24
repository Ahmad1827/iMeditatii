//# Aceeași programare dinamică pe diagonale, dar fiecare bucată de diagonală e adunată direct: $O(N^3)$.
#include <cstdio>
#include <vector>
#include <algorithm>
using namespace std;

const long long NEG = -(1LL << 60);  //> „Imposibil”.

int main() {
    FILE *in = fopen("birocratie.in", "r"), *out = fopen("birocratie.out", "w");
    int N;
    fscanf(in, "%d", &N);
    vector<vector<long long>> B(N + 2, vector<long long>(N + 2)), ies(N + 2, vector<long long>(N + 2, NEG));
    for (int i = 1; i <= N; i++)
        for (int j = 1; j <= N; j++) fscanf(in, "%lld", &B[i][j]);
//# `ies[i][j]` = cel mai mare câștig cu care Boris poate *pleca* din biroul $(i, j)$ spre diagonala următoare, după ce a terminat bucata lui de pe diagonala $i + j$ chiar în $(i, j)$.
    for (int d = 2; d <= 2 * N; d++) {
        int i1 = max(1, d - N), i2 = min(N, d - 1);  //> Liniile birourilor de pe diagonala $d$; coloana e $d - i$.
        vector<long long> intra(i2 + 1, NEG), sus(i2 + 2, NEG), jos(i2 + 2, NEG);
        for (int i = i1; i <= i2; i++) {  //> Cu cât câștig intră pe diagonală în $(i, j)$, venind de sus sau din stânga.
            int j = d - i;
            long long v = (d == 2) ? 0 : max(ies[i - 1][j], ies[i][j - 1]);  //> Din $(i - 1, j)$ în jos sau din $(i, j - 1)$ la dreapta; la start, 0.
            if (v > NEG) intra[i] = v + B[i][j];
        }
//# Pentru fiecare birou de intrare $e$, mergem pe diagonală în ambele sensuri, adunând birourile, și actualizăm câștigul cu care se poate ieși din fiecare birou atins. O diagonală de lungime $L$ costă $O(L^2)$, deci $O(N^3)$ în total.
        for (int i = i1; i <= i2; i++) sus[i] = NEG;
        for (int e = i1; e <= i2; e++) {
            if (intra[e] == NEG) continue;
            sus[e] = max(sus[e], intra[e]);  //> Ieșim chiar din biroul în care am intrat.
            long long s = intra[e];
            for (int k = e - 1; k >= i1; k--) { s += B[k][d - k]; sus[k] = max(sus[k], s); }  //> Urcăm pe diagonală.
            s = intra[e];
            for (int k = e + 1; k <= i2; k++) { s += B[k][d - k]; sus[k] = max(sus[k], s); }  //> Coborâm pe diagonală.
        }
        for (int i = i1; i <= i2; i++) jos[i] = sus[i];
        for (int i = i1; i <= i2; i++) ies[i][d - i] = max(sus[i], jos[i]);  //> Cel mai bun dintre cele două sensuri.
    }
    fprintf(out, "%lld", ies[N][N]);  //> Traseul se termină în $(N, N)$.
    return 0;
}
