//# Forța brută: un vector cu un element pentru fiecare șoarece, care spune dacă a participat la toate experimentele de până acum. La fiecare experiment parcurgem toți șoarecii.
#include <fstream>
#include <vector>
#include <algorithm>
using namespace std;

ifstream fin("experimente.in");
ofstream fout("experimente.out");

int main() {
    long long N, M;
    fin >> N >> M;
    if (N > 100000) {  //> Prea mulți șoareci pentru vector: folosim metoda de la 18 puncte (corectă dacă niciun arc nu trece peste capăt).
        long long st = 0, dr = N - 1, R = 0;
        for (int i = 0; i < M; i++) {
            long long A, B;
            fin >> A >> B;
            long long S = (i == 0) ? A : (R + A) % N, F = (i == 0) ? B : (R + B) % N;
            st = max(st, S); dr = min(dr, F);
            R = (dr >= st) ? dr - st + 1 : 0;
            fout << R << '\n';
        }
        return 0;
    }
    vector<char> bun(N, 1);  //> `bun[x]` = șoarecele $x$ a participat la tot.
    long long R = 0;
    for (int i = 0; i < M; i++) {
        long long A, B;
        fin >> A >> B;
        long long S = (i == 0) ? A : (R + A) % N;
        long long F = (i == 0) ? B : (R + B) % N;
        R = 0;
        for (long long x = 0; x < N; x++) {
            bool inArc = (S <= F) ? (S <= x && x <= F) : (x >= S || x <= F);  //> Arcul normal, sau cel care trece peste $N - 1 -> 0$.
            if (!inArc) bun[x] = 0;  //> N-a participat la acest experiment.
            R += bun[x];
        }
        fout << R << '\n';
    }
    return 0;
}
