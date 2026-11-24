//# Aceleași submatrice, dar suma fiecăreia vine din sume parțiale pe matrice, în $O(1)$.
#include <fstream>
using namespace std;

ifstream fin("trafalet.in");
ofstream fout("trafalet.out");

int N, M;
long long S[505][505];  //> `S[i][j]` = suma cu semn a dreptunghiului $(1, 1) - (i, j)$.

int main() {
    fin >> N >> M;
    for (int i = 1; i <= N; i++)
        for (int j = 1; j <= M; j++) {
            long long x;
            fin >> x;
            if ((i + j) % 2 == 1) x = -x;
            S[i][j] = x + S[i - 1][j] + S[i][j - 1] - S[i - 1][j - 1];  //> Sume parțiale pe matrice.
        }
    long long best = 0;
    for (int l1 = 1; l1 <= N; l1++)
        for (int l2 = l1; l2 <= N; l2++)
            for (int c1 = 1; c1 <= M; c1++)
                for (int c2 = c1; c2 <= M; c2++) {
                    long long s = S[l2][c2] - S[l1 - 1][c2] - S[l2][c1 - 1] + S[l1 - 1][c1 - 1];
                    if (s < 0) s = -s;
                    if (s > best) best = s;
                }
    fout << best;
    return 0;
}
