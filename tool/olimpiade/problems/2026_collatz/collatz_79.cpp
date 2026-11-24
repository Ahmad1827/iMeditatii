//# Mulți vectori, dar numerele lor sunt cel mult $10^6$. Calculăm o singură dată numărul de operații pentru fiecare număr până la cel mai mare $D$, apoi răspundem la fiecare vector cu sume parțiale.
#include <fstream>
using namespace std;

ifstream fin("collatz.in");
ofstream fout("collatz.out");

const int LIM = 1000000;  //> Cel mai mare $D$ la subtaskul 2.
long long S[1005], D[1005];  //> Vectorii, citiți toți la început ca să aflăm cel mai mare $D$.
long long P[LIM + 1];  //> `P[x]` = $"ops"(1) + "ops"(2) + dots + "ops"(x)$.

long long ops(long long x) {  //> Aceeași simulare ca în sursa de 63 de puncte.
    long long pasi = 0;
    while (x != 1) {
        if (x % 2 == 0) x = x / 2;
        else x = 2 * x + 2;
        pasi++;
    }
    return pasi;
}

int main() {
    int T;
    fin >> T;
    long long maxD = 1;  //> Cel mai mare capăt drept.
    for (int t = 0; t < T; t++) {
        fin >> S[t] >> D[t];
        if (D[t] > maxD) maxD = D[t];
    }
    if (maxD > LIM) maxD = LIM;  //> Mai mult nu încape în vector (testele mai mari nu sunt pentru această sursă).
    for (long long x = 1; x <= maxD; x++)  //> Sume parțiale: suma până la $x$ = suma până la $x - 1$ plus $"ops"(x)$.
        P[x] = P[x - 1] + ops(x);
    for (int t = 0; t < T; t++)  //> Suma pe $[S, D]$ = suma până la $D$ minus suma până la $S - 1$.
        fout << P[D[t]] - P[S[t] - 1] << '\n';  //> `P[0]` = 0 (vector global), deci merge și pentru $S = 1$.
    return 0;
}
