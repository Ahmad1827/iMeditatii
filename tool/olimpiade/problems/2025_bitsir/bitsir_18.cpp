//# Subtaskurile 1 și 2 au răspunsuri directe, fără să privim șirul $M$ (e plin de 0).
#include <fstream>
using namespace std;

ifstream fin("bitsir.in");
ofstream fout("bitsir.out");

const long long MOD = 1000000007;

int main() {
    long long N, X, Y;
    fin >> N >> X >> Y;
    if (X == 0) {  //> Subtaskul 1: OR-ul e 0, deci toate $A_i = 0$. XOR-ul lor e 0 = $Y$: exact un șir bun.
        fout << "DA\n1\n";
        return 0;
    }
//# Subtaskul 2 ($X = 1$, $Y = 0$): fiecare $A_i$ e 0 sau 1. OR-ul cere cel puțin un 1, XOR-ul cere un număr par de 1. Submulțimile de mărime pară ale unei mulțimi cu $N$ elemente sunt $2^(N-1)$; scădem mulțimea vidă.
    long long p = 1;
    for (int i = 1; i < N; i++) p = p * 2 % MOD;  //> $2^(N - 1) mod (10^9 + 7)$.
    long long r = (p - 1 + MOD) % MOD;  //> Minus 1; adunăm `MOD` ca să nu iasă negativ.
    if (N == 1) fout << "NU\n0\n";  //> Cu un singur element nu există un număr par și nenul de 1.
    else fout << "DA\n" << r << '\n';
    return 0;
}
