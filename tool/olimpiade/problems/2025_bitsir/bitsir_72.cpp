//# Plus cazul $N = 2$, rezolvat în $O(X)$ cu proprietatea XOR-ului.
#include <fstream>
using namespace std;

ifstream fin("bitsir.in");
ofstream fout("bitsir.out");

const long long MOD = 1000000007;
long long N, X, Y, M[100005];
long long cate = 0;  //> Câte șiruri bune a găsit căutarea.

void cauta(int i, long long sau, long long xr) {  //> Am ales $A_0, dots, A_(i-1)$; `sau` și `xr` sunt OR-ul și XOR-ul lor.
    if (i == N) {  //> Un șir complet.
        if (sau == X && xr == Y) cate++;
        return;
    }
    for (long long v = 0; v <= X; v++)  //> $A_i <= X$, altfel OR-ul ar depăși $X$.
        if ((v & M[i]) == M[i] && (v | X) == X)  //> $A_i$ conține toți biții lui $M_i$ și doar biți din $X$.
            cauta(i + 1, sau | v, xr ^ v);
}

int main() {
    fin >> N >> X >> Y;
    for (int i = 0; i < N; i++) fin >> M[i];
    if (X == 0) {  //> Subtaskurile 1 și 4: toate $A_i = 0$, deci XOR-ul e 0. Un șir bun dacă $Y = 0$, altfel niciunul.
        if (Y == 0) fout << "DA\n1\n"; else fout << "NU\n0\n";
        return 0;
    }
    bool doarZero = (Y == 0);
    for (int i = 0; i < N; i++) if (M[i]) doarZero = false;
    if (X == 1 && doarZero) {  //> Subtaskul 2, ca în sursa de 18 puncte.
        long long p = 1;
        for (int i = 1; i < N; i++) p = p * 2 % MOD;
        if (N == 1) fout << "NU\n0\n"; else fout << "DA\n" << (p - 1 + MOD) % MOD << '\n';
        return 0;
    }
    double total = 1;
    for (int i = 0; i < N; i++) total *= (X + 1);  //> Câte șiruri ar încerca forța brută, cel mult.
    if (total <= 20000000) {  //> Destul de puține: le încercăm pe toate.
        cauta(0, 0, 0);
        if (cate > 0) fout << "DA\n" << cate % MOD << '\n'; else fout << "NU\n0\n";
        return 0;
    }
//# $N = 2$: dacă știm $A_1$, $A_2$ e determinat de XOR: $A_1 "XOR" A_2 = Y => A_2 = Y "XOR" A_1$. Încercăm toate cele $X + 1$ valori ale lui $A_1$ și verificăm restul condițiilor.
    if (N == 2) {
        long long c = 0;
        for (long long a = 0; a <= X; a++) {
            long long b = Y ^ a;
            if ((a | b) == X && (a & M[0]) == M[0] && (b & M[1]) == M[1]) c++;
        }
        if (c > 0) fout << "DA\n" << c % MOD << '\n'; else fout << "NU\n0\n";
        return 0;
    }
    return 0;
}
