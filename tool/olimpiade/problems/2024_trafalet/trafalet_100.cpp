//# Soluția completă. Fixăm linia de sus $l_1$ și pe cea de jos $l_2$. Atunci fiecare coloană contribuie cu suma ei între aceste linii, iar problema devine: într-un șir de $M$ numere, cea mai mare sumă în modul a unei secvențe.
#include <fstream>
using namespace std;

ifstream fin("trafalet.in");
ofstream fout("trafalet.out");

int N, M;
long long col[505];  //> `col[j]` = suma cu semn a coloanei $j$, între liniile $l_1$ și $l_2$.
long long a[505][505];

int main() {
    fin >> N >> M;
    for (int i = 1; i <= N; i++)
        for (int j = 1; j <= M; j++) {
            fin >> a[i][j];
            if ((i + j) % 2 == 1) a[i][j] = -a[i][j];
        }
    long long best = 0;
    for (int l1 = 1; l1 <= N; l1++) {
        for (int j = 1; j <= M; j++) col[j] = 0;  //> Începem cu nicio linie.
        for (int l2 = l1; l2 <= N; l2++) {
            for (int j = 1; j <= M; j++) col[j] += a[l2][j];  //> Adăugăm linia $l_2$: așa nu recalculăm coloanele de la zero.
//# Suma secvenței $c_1..c_2$ e $P_(c_2) - P_(c_1 - 1)$, unde $P$ sunt sumele parțiale ale lui `col` (cu $P_0 = 0$). Cea mai mare diferență în modul dintre două sume parțiale e (cea mai mare) $-$ (cea mai mică), oricare ar fi ordinea lor.
            long long P = 0, mx = 0, mn = 0;  //> $P_0 = 0$ intră și el la maxim și minim.
            for (int j = 1; j <= M; j++) {
                P += col[j];
                if (P > mx) mx = P;
                if (P < mn) mn = P;
            }
            if (mx - mn > best) best = mx - mn;
        }
    }
    fout << best;
    return 0;
}
