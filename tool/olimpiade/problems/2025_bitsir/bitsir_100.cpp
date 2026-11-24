//# Soluția completă. Fiecare condiție privește fiecare bit separat: bitul $b$ al lui $A_1 "OR" dots "OR" A_N$ depinde doar de biții $b$ ai numerelor $A_i$. Rezolvăm deci 30 de probleme cu 0 și 1 și înmulțim răspunsurile.
#include <fstream>
using namespace std;

ifstream fin("bitsir.in");
ofstream fout("bitsir.out");

const long long MOD = 1000000007;
long long M[100005];
long long pw[100005];  //> $2^k mod (10^9 + 7)$.

int main() {
    long long N, X, Y;
    fin >> N >> X >> Y;
    for (int i = 0; i < N; i++) fin >> M[i];
    pw[0] = 1;
    for (int k = 1; k <= N; k++) pw[k] = pw[k - 1] * 2 % MOD;
    long long rez = 1;
    bool exista = true;  //> Ținem separat dacă există șiruri bune, ca să nu depindem de rest (un rest 0 nu înseamnă neapărat 0 șiruri).
    for (int b = 0; b < 30; b++) {
        int x = (X >> b) & 1, y = (Y >> b) & 1;  //> Bitul $b$ al lui $X$ și al lui $Y$.
        long long F = 0;  //> Câte $M_i$ au bitul $b$: acolo $A_i$ e obligat să aibă bitul 1.
        for (int i = 0; i < N; i++) F += (M[i] >> b) & 1;
        long long liberi = N - F;  //> Pozițiile unde bitul lui $A_i$ e la alegere.
        long long c;  //> În câte feluri alegem bitul $b$ pentru toate numerele.
        if (x == 0) {  //> OR-ul are bitul 0: toți biții trebuie să fie 0.
            c = (F == 0 && y == 0) ? 1 : 0;  //> Posibil doar dacă nu e niciunul obligat și XOR-ul cerut e 0.
        } else {
            if (liberi == 0) c = (F % 2 == y) ? 1 : 0;  //> Totul e fixat: numărul de 1 e $F$, trebuie să aibă paritatea lui $y$.
            else {
                c = pw[liberi - 1];  //> Dintre $"liberi"$ poziții, jumătate din submulțimi au paritatea dorită: $2^("liberi" - 1)$.
                if (F == 0 && y == 0) c = (c - 1 + MOD) % MOD;  //> Submulțimea vidă ar da zero biți de 1, dar OR-ul cere cel puțin unul.
            }
        }
        if (c == 0) exista = false;
        rez = rez * c % MOD;  //> Alegerile pentru biți diferiți sunt independente: se înmulțesc.
    }
    if (exista) fout << "DA\n" << rez << '\n';
    else fout << "NU\n0\n";
    return 0;
}
