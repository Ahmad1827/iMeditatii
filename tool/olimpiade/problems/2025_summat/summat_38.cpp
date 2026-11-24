//# Pe lângă forța brută: când matricea are o singură linie ($M = 1$), e un șir, iar suma pe un interval se ia din sume parțiale.
#include <fstream>
using namespace std;

ifstream fin("summat.in");
ofstream fout("summat.out");

int A[25][25];
long long S[100005];  //> `S[k]` = suma primilor $k$ termeni ai șirului.

int main() {
    int M, N, Q;
    fin >> M >> N >> Q;
    if (M == 1) {
        int v = 1, ramase = 1, cate = 1;  //> Același generator ca în sursa de 24 de puncte.
        for (int j = 1; j <= N; j++) {
            S[j] = S[j - 1] + v;  //> Suma parțială: cea dinainte plus termenul $j$.
            if (--ramase == 0) { v++; cate *= 2; ramase = cate; }
        }
        for (int q = 0; q < Q; q++) {
            int l1, c1, l2, c2;
            fin >> l1 >> c1 >> l2 >> c2;
            fout << S[c2] - S[c1 - 1] << '\n';  //> Termenii $c_1..c_2$: suma până la $c_2$ minus suma până la $c_1 - 1$.
        }
        return 0;
    }
    int v = 1, ramase = 1, cate = 1;  //> Altfel, forța brută din sursa de 24 de puncte.
    for (int i = 1; i <= M; i++)
        for (int j = 1; j <= N; j++) {
            A[i][j] = v;
            if (--ramase == 0) { v++; cate *= 2; ramase = cate; }
        }
    for (int q = 0; q < Q; q++) {
        int l1, c1, l2, c2;
        fin >> l1 >> c1 >> l2 >> c2;
        long long s = 0;
        for (int i = l1; i <= l2; i++)
            for (int j = c1; j <= c2; j++) s += A[i][j];
        fout << s << '\n';
    }
    return 0;
}
