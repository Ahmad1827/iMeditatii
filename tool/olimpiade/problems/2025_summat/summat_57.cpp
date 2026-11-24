//# Sume parțiale pe matrice: $S_(i,j)$ = suma dreptunghiului cu colțurile $(1, 1)$ și $(i, j)$. Orice submatrice se obține din patru astfel de sume. Merge pentru orice matrice care încape în memorie ($M dot N <= 10^6$), deci și pentru subtaskurile 1 și 2.
#include <fstream>
#include <vector>
using namespace std;

ifstream fin("summat.in");
ofstream fout("summat.out");

int main() {
    long long M, N;
    int Q;
    fin >> M >> N >> Q;
    if (M * N > 1000000) return 0;  //> Prea mare pentru această sursă.
    vector<vector<long long>> S(M + 1, vector<long long>(N + 1, 0));  //> Linia 0 și coloana 0 rămân 0.
    int v = 1;
    long long ramase = 1, cate = 1;
    for (int i = 1; i <= M; i++)
        for (int j = 1; j <= N; j++) {
            S[i][j] = v + S[i - 1][j] + S[i][j - 1] - S[i - 1][j - 1];  //> Elementul, plus dreptunghiul de deasupra, plus cel din stânga, minus colțul numărat de două ori.
            if (--ramase == 0) { v++; cate *= 2; ramase = cate; }
        }
    for (int q = 0; q < Q; q++) {
        int l1, c1, l2, c2;
        fin >> l1 >> c1 >> l2 >> c2;
        fout << S[l2][c2] - S[l1 - 1][c2] - S[l2][c1 - 1] + S[l1 - 1][c1 - 1] << '\n';  //> Tot dreptunghiul până la $(l_2, c_2)$, minus partea de deasupra, minus partea din stânga, plus colțul scăzut de două ori.
    }
    return 0;
}
