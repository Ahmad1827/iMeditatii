//# Plus subtaskul 4 ($N <= 100$): încercăm fiecare timp posibil și verificăm dacă se poate, cu funcția `poate` (explicată la sursa de 100 de puncte).
#include <fstream>
#include <iomanip>
#include <algorithm>
using namespace std;

ifstream fin("natatie.in");
ofstream fout("natatie.out");

int N, M;
long long d[3005];
struct Rata { long long v, r; } a[3005];

bool dupaViteza(const Rata &x, const Rata &y) { return x.v < y.v; }  //> Crescător după viteză.
bool inainte(const Rata &x, const Rata &y) {  //> Crescător după rezistență, la egalitate după viteză.
    if (x.r != y.r) return x.r < y.r;
    return x.v < y.v;
}

double cursa(Rata *b) {  //> Timpul cursei cu rațele $b_0, dots, b_(M-1)$ pe culoarele $1..M$, în această ordine.
    double t = 0;
    for (int j = 0; j < M; j++) t = max(t, 2.0 * d[j] / b[j].v);  //> Cursa se termină când revine ultima rață.
    return t;
}

bool poate(double T) {  //> Se poate în cel mult $T$? Verificarea lacomă, explicată în sursa de 100 de puncte.
    int j = 0;
    for (int i = 0; i < N && j < M; i++)
        if (2.0 * d[j] <= T * a[i].v) j++;
    return j == M;
}

int main() {
    fin >> N >> M;
    for (int i = 0; i < N; i++) fin >> a[i].v;
    for (int i = 0; i < N; i++) fin >> a[i].r;
    for (int j = 0; j < M; j++) fin >> d[j];
    fout << fixed << setprecision(6);
    bool vEgale = true, rEgale = true;
    for (int i = 1; i < N; i++) {
        if (a[i].v != a[0].v) vEgale = false;
        if (a[i].r != a[0].r) rEgale = false;
    }
    if (vEgale) { fout << 2.0 * d[M - 1] / a[0].v; return 0; }  //> Subtaskul 1, ca în sursa de 17 puncte.
    if (rEgale) {  //> Subtaskul 2: rezistența nu mai contează. Luăm cele mai rapide $M$ rațe, iar pe cea mai rapidă o punem pe culoarul cel mai lung.
        sort(a, a + N, dupaViteza);
        fout << cursa(a + N - M);  //> Ultimele $M$ după sortare: cele mai rapide, crescător, pe culoarele $1..M$.
        return 0;
    }
    sort(a, a + N, inainte);
    if (N - M == 1) {  //> Subtaskul 3: o singură rață stă pe margine. O încercăm pe fiecare.
        double best = 1e18;
        Rata b[3005];
        for (int k = 0; k < N; k++) {  //> Rața $k$ nu participă.
            int m = 0;
            for (int i = 0; i < N; i++) if (i != k) b[m++] = a[i];  //> Celelalte, în ordinea rezistenței: singura ordine permisă (cu vitezele crescătoare la egalitate).
            best = min(best, cursa(b));
        }
        fout << best;
        return 0;
    }
    if (N <= 100) {  //> Subtaskul 4: răspunsul e unul din timpii $2 d_j / v_i$. Îi încercăm pe toți.
        double best = 1e18;
        for (int i = 0; i < N; i++)
            for (int j = 0; j < M; j++) {
                double T = 2.0 * d[j] / a[i].v;  //> Un timp candidat.
                if (T < best && poate(T)) best = T;  //> Îl verificăm doar dacă ar fi mai bun.
            }
        fout << best;
        return 0;
    }
    return 0;
}
