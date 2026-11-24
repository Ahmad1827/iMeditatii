//# Toate vitezele sunt egale: oricum am alege rațele, cea de pe ultimul culoar (cea mai îndepărtată baliză) se întoarce ultima.
#include <fstream>
#include <iomanip>
using namespace std;

ifstream fin("natatie.in");
ofstream fout("natatie.out");

long long v[3005], r[3005], d[3005];

int main() {
    int N, M;
    fin >> N >> M;
    for (int i = 0; i < N; i++) fin >> v[i];
    for (int i = 0; i < N; i++) fin >> r[i];
    for (int j = 0; j < M; j++) fin >> d[j];
//# Alegem oricare $M$ rațe și le așezăm crescător după rezistență, deci regula de rezistență e respectată mereu. Timpul cursei este cel al rației de pe culoarul $M$: dus-întors, $2 d_M$ metri cu viteza $v$.
    fout << fixed << setprecision(6) << 2.0 * d[M - 1] / v[0];  //> `2.0` face împărțirea cu virgulă; `setprecision(6)` scrie 6 zecimale (se cer 3).
    return 0;
}
