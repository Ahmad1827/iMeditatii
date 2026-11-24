//# Sursa de 15 puncte, plus cazul $B_i = 1$ (50 de puncte dintr-o linie).
#include <fstream>
using namespace std;

ifstream fin("mister.in");
ofstream fout("mister.out");

int N, K;
int A[200005], B[200005], T[200005], R[200005];  //> Acum $N$ poate fi mare.

void ruleaza() {  //> Algoritmul din enunț, ca în sursa de 15 puncte.
    int x = 0, y = -1;
    for (int i = 1; i <= N; i++) {
        while (x <= y && A[i] > T[y]) y--;
        if (x <= y && i - K >= 1 && T[x] == A[i - K]) x++;
        y++;
        T[y] = A[i];
        R[i] = y - x + 1;
    }
}

int main() {
    fin >> N >> K;
    for (int i = 1; i <= N; i++) fin >> B[i];
    bool toti1 = true;  //> Subtaskul 2: toate valorile din $B$ sunt 1?
    for (int i = 1; i <= N; i++) if (B[i] != 1) toti1 = false;
    if (toti1) {
//# Un șir strict crescător: fiecare $A_i$ e mai mare decât tot ce e în coadă, deci rândurile 4–6 o golesc complet, iar după adăugare rămâne un singur element. $B_i = 1$ la fiecare pas.
        for (int i = 1; i <= N; i++) fout << i << ' ';  //> $A = (1, 2, dots, N)$, toate între 1 și $N$.
        return 0;
    }
    for (int cod = 0; cod < 256; cod++) {  //> Altfel, căutarea din sursa de 15 puncte (doar pentru $N = 4$).
        int c = cod;
        for (int i = 1; i <= 4; i++) { A[i] = c % 4 + 1; c /= 4; }
        ruleaza();
        bool bun = true;
        for (int i = 1; i <= N; i++) if (R[i] != B[i]) bun = false;
        if (bun) {
            for (int i = 1; i <= N; i++) fout << A[i] << ' ';
            return 0;
        }
    }
    return 0;
}
