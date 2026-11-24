//# Soluția completă: căutare binară pe timp, cu o verificare lacomă (greedy) „se poate în cel mult $T$?”.
#include <fstream>
#include <iomanip>
#include <algorithm>
using namespace std;

ifstream fin("natatie.in");
ofstream fout("natatie.out");

int N, M;
long long d[3005];
struct Rata { long long v, r; } a[3005];

bool inainte(const Rata &x, const Rata &y) {  //> Ordinea rațelor: crescător după rezistență, la egalitate crescător după viteză.
    if (x.r != y.r) return x.r < y.r;
    return x.v < y.v;
}

//# Se poate termina cursa în cel mult $T$ secunde? Luăm rațele în ordinea de mai sus și o punem pe fiecare pe primul culoar liber, dacă se întoarce la timp de acolo. Dacă nu se întoarce la timp, o sărim (o rață mai rapidă, care vine după ea, ar putea lua culoarul).
bool poate(double T) {
    int j = 0;  //> Primul culoar liber.
    for (int i = 0; i < N && j < M; i++)
        if (2.0 * d[j] <= T * a[i].v)  //> Timpul $2 d_j / v_i <= T$, scris fără împărțire.
            j++;  //> Rața $i$ ocupă culoarul $j$.
    return j == M;  //> Am umplut toate culoarele?
}

int main() {
    fin >> N >> M;
    for (int i = 0; i < N; i++) fin >> a[i].v;
    for (int i = 0; i < N; i++) fin >> a[i].r;
    for (int j = 0; j < M; j++) fin >> d[j];
    sort(a, a + N, inainte);
//# Dacă se poate în $T$, se poate și în orice timp mai mare. Deci căutăm binar cel mai mic $T$ bun, pe numere reale. Timpul e între 0 și $2 dot 10^9$ (distanța maximă, viteza minimă 1). 100 de înjumătățiri micșorează intervalul de $2^100$ ori, mult sub $10^(-3)$.
    double st = 0, dr = 2e9;  //> Invariant: în `dr` se poate, în `st` nu (sau nu știm).
    for (int pas = 0; pas < 100; pas++) {
        double mij = (st + dr) / 2;
        if (poate(mij)) dr = mij;  //> Merge: căutăm un timp mai mic.
        else st = mij;  //> Nu merge: trebuie mai mult.
    }
    fout << fixed << setprecision(6) << dr;
    return 0;
}
