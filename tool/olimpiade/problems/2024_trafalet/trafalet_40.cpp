//# Încercăm toate submatricele și, pentru fiecare, adunăm valorile cu semn: plus pe celulele albe, minus pe cele negre. Punctajul cel mai bun pentru o submatrice e modulul acestei sume (vopsim în alb dacă suma e pozitivă, în negru dacă e negativă).
#include <fstream>
using namespace std;

ifstream fin("trafalet.in");
ofstream fout("trafalet.out");

int N, M;
long long a[505][505];  //> Valorile, cu semnul deja pus.

int main() {
    fin >> N >> M;
    for (int i = 1; i <= N; i++)
        for (int j = 1; j <= M; j++) {
            fin >> a[i][j];
            if ((i + j) % 2 == 1) a[i][j] = -a[i][j];  //> Tabla de șah: celulele cu $i + j$ impar au cealaltă culoare. Care culoare e „albă” nu contează, pentru că luăm modulul.
        }
    long long best = 0;
    for (int l1 = 1; l1 <= N; l1++)
        for (int c1 = 1; c1 <= M; c1++)
            for (int l2 = l1; l2 <= N; l2++)
                for (int c2 = c1; c2 <= M; c2++) {  //> Submatricea $(l_1, c_1) - (l_2, c_2)$.
                    long long s = 0;
                    for (int i = l1; i <= l2; i++)
                        for (int j = c1; j <= c2; j++) s += a[i][j];
                    if (s < 0) s = -s;  //> Modulul.
                    if (s > best) best = s;
                }
    fout << best;
    return 0;
}
