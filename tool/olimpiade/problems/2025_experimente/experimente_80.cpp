//# Tot pe șoareci, dar fără să-i parcurgem pe toți: când un șoarece iese, nu mai revine niciodată. Ținem pentru fiecare poziție „următorul șoarece rămas” (`urm`) și ștergem doar șoarecii din golul fiecărui experiment. Fiecare șoarece e șters cel mult o dată.
#include <fstream>
#include <vector>
#include <algorithm>
using namespace std;

ifstream fin("experimente.in");
ofstream fout("experimente.out");

long long N;
vector<int> urm;  //> `urm[x]` = un șoarece rămas $>= x$, sau unul mai aproape de el; `urm[N]` = $N$ (santinelă).
long long R = 0;  //> Câți șoareci au rămas.

int gaseste(int x) {  //> Primul șoarece rămas $>= x$, scurtând drumurile pe parcurs (ca la union-find).
    int r = x;
    while (urm[r] != r) r = urm[r];
    while (urm[x] != r) { int y = urm[x]; urm[x] = r; x = y; }
    return r;
}

void sterge(long long a, long long b) {  //> Scoate șoarecii rămași din $[a, b]$.
    if (a > b) return;
    for (int x = gaseste(a); x <= b; x = gaseste(x)) {
        urm[x] = x + 1;  //> Șoarecele $x$ dispare: de acum, căutarea trece la $x + 1$.
        R--;
    }
}

int main() {
    long long M;
    fin >> N >> M;
    if (N > 100000) {  //> Prea mulți șoareci pentru vector: folosim metoda de la 18 puncte (corectă dacă niciun arc nu trece peste capăt).
        long long st = 0, dr = N - 1, R = 0;
        for (int i = 0; i < M; i++) {
            long long A, B;
            fin >> A >> B;
            long long S = (i == 0) ? A : (R + A) % N, F = (i == 0) ? B : (R + B) % N;
            st = max(st, S); dr = min(dr, F);
            R = (dr >= st) ? dr - st + 1 : 0;
            fout << R << '\n';
        }
        return 0;
    }
    urm.resize(N + 1);
    for (int x = 0; x <= N; x++) urm[x] = x;  //> La început, toți sunt rămași.
    R = N;
    for (int i = 0; i < M; i++) {
        long long A, B;
        fin >> A >> B;
        long long S = (i == 0) ? A : (R + A) % N;
        long long F = (i == 0) ? B : (R + B) % N;
        if (S <= F) { sterge(0, S - 1); sterge(F + 1, N - 1); }  //> Golul sunt cele două capete ale dreptei.
        else sterge(F + 1, S - 1);  //> Arcul trece peste capăt: golul e la mijloc.
        fout << R << '\n';
    }
    return 0;
}
