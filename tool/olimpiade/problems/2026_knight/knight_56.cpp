//# Cerința 1: numărăm fiii fiecărui nod din vectorul de părinți, apoi nodurile cu exact un fiu.
#include <fstream>
using namespace std;

ifstream fin("knight.in");
ofstream fout("knight.out");

int fii[200005];  //> `fii[x]` = câți fii are nodul $x$.

int main() {
    int C, N;
    fin >> C >> N;
    for (int i = 2; i <= N; i++) {  //> Nodul 1 e rădăcina și nu are părinte; părinții încep de la nodul 2.
        int p;
        fin >> p;
        fii[p]++;  //> $i$ e un fiu al lui $p$.
    }
    if (C != 1) return 0;  //> Doar cerința 1.
    int cate = 0;
    for (int x = 1; x <= N; x++)
        if (fii[x] == 1) cate++;
    fout << cate;
    return 0;
}
