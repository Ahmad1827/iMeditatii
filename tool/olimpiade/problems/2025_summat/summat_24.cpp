//# Construim matricea efectiv (e cel mult $20 times 20$) și adunăm fiecare submatrice element cu element.
#include <fstream>
using namespace std;

ifstream fin("summat.in");
ofstream fout("summat.out");

int A[25][25];  //> Matricea, cu linii și coloane de la 1.

int main() {
    int M, N, Q;
    fin >> M >> N >> Q;
//# Generăm șirul $1, 2, 2, 3, 3, 3, 3, dots$: ținem valoarea curentă $v$ și câte apariții îi mai rămân. Când se termină, trecem la $v + 1$, care apare de două ori mai des.
    int v = 1, ramase = 1, cate = 1;  //> $v = 1$ apare o dată; `cate` = de câte ori apare valoarea curentă.
    for (int i = 1; i <= M; i++)
        for (int j = 1; j <= N; j++) {  //> Pe linii, de la stânga la dreapta, exact ca în enunț.
            A[i][j] = v;
            ramase--;
            if (ramase == 0) {  //> S-a terminat secvența lui $v$.
                v++;
                cate *= 2;  //> Valoarea $v$ apare de $2^(v - 1)$ ori, dublu față de cea dinainte.
                ramase = cate;
            }
        }
    for (int q = 0; q < Q; q++) {
        int l1, c1, l2, c2;
        fin >> l1 >> c1 >> l2 >> c2;
        long long s = 0;
        for (int i = l1; i <= l2; i++)
            for (int j = c1; j <= c2; j++) s += A[i][j];  //> Adunăm toată submatricea.
        fout << s << '\n';
    }
    return 0;
}
