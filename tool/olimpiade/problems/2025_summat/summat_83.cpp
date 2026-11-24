//# Cu `Sum(k)` din sursa de 68 de puncte, orice linie a matricei e o bucată din șir. Linia $i$ conține termenii $(i - 1) N + 1, dots, i N$, deci elementele ei din coloanele $c_1..c_2$ au suma $"Sum"((i-1)N + c_2) - "Sum"((i-1)N + c_1 - 1)$. Adunăm linie cu linie.
#include <fstream>
#include <vector>
using namespace std;

ifstream fin("summat.in");
ofstream fout("summat.out");

long long Sum(long long k) {  //> Identică cu cea din sursa de 68 de puncte.
    long long s = 0, folositi = 0;
    long long lung = 1;
    for (long long v = 1; folositi < k; v++, lung *= 2) {
        long long iau = (k - folositi < lung) ? k - folositi : lung;
        s += iau * v;
        folositi += iau;
    }
    return s;
}

int main() {
    long long M, N;
    int Q;
    fin >> M >> N >> Q;
    if (M * N > 1000000) {  //> Matricea nu încape: lucrăm linie cu linie.
        for (int q = 0; q < Q; q++) {
            long long l1, c1, l2, c2;
            fin >> l1 >> c1 >> l2 >> c2;
            long long s = 0;
            for (long long i = l1; i <= l2; i++)  //> Fiecare linie a submatricei: $l_2 - l_1 + 1$ pași, fiecare cu două apeluri `Sum` de câte $approx 55$ de pași.
                s += Sum((i - 1) * N + c2) - Sum((i - 1) * N + c1 - 1);
            fout << s << '\n';
        }
        return 0;
    }
    vector<vector<long long>> S(M + 1, vector<long long>(N + 1, 0));  //> Matricea încape: sumele parțiale pe matrice din sursa de 57 de puncte.
    int v = 1;
    long long ramase = 1, cate = 1;
    for (int i = 1; i <= M; i++)
        for (int j = 1; j <= N; j++) {
            S[i][j] = v + S[i - 1][j] + S[i][j - 1] - S[i - 1][j - 1];
            if (--ramase == 0) { v++; cate *= 2; ramase = cate; }
        }
    for (int q = 0; q < Q; q++) {
        int l1, c1, l2, c2;
        fin >> l1 >> c1 >> l2 >> c2;
        fout << S[l2][c2] - S[l1 - 1][c2] - S[l2][c1 - 1] + S[l1 - 1][c1 - 1] << '\n';
    }
    return 0;
}
