//# Pentru $M = 1$ cu $N$ până la $10^8$ nu mai putem ține șirul. Dar suma primilor $k$ termeni are o formulă: valoarea $v$ ocupă pozițiile $2^(v-1), dots, 2^v - 1$, deci adunăm blocurile întregi și o bucată din ultimul.
#include <fstream>
#include <vector>
using namespace std;

ifstream fin("summat.in");
ofstream fout("summat.out");

//# `Sum(k)` = $1 + 2 + 2 + 3 + dots$ (primii $k$ termeni). Blocul valorii $v$ are $2^(v-1)$ termeni, deci contribuie cu $v dot 2^(v-1)$.
long long Sum(long long k) {
    long long s = 0, folositi = 0;  //> Suma și câți termeni am adunat deja.
    long long lung = 1;  //> Lungimea blocului curent, $2^(v - 1)$.
    for (long long v = 1; folositi < k; v++, lung *= 2) {
        long long iau = (k - folositi < lung) ? k - folositi : lung;  //> Tot blocul, sau doar cât mai trebuie până la $k$.
        s += iau * v;
        folositi += iau;
    }
    return s;  //> Cel mult $approx 55$ de pași: $2^55 > 10^16 >= M N$.
}

int main() {
    long long M, N;
    int Q;
    fin >> M >> N >> Q;
    if (M == 1) {  //> Subtaskurile 2 și 4: o linie.
        for (int q = 0; q < Q; q++) {
            long long l1, c1, l2, c2;
            fin >> l1 >> c1 >> l2 >> c2;
            fout << Sum(c2) - Sum(c1 - 1) << '\n';
        }
        return 0;
    }
    if (M * N > 1000000) return 0;
    vector<vector<long long>> S(M + 1, vector<long long>(N + 1, 0));  //> Altfel, sumele parțiale pe matrice din sursa de 57 de puncte.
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
