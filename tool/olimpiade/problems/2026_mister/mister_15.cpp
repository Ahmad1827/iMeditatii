//# $N = 4$: încercăm toate cele $4^4 = 256$ de șiruri cu valori între 1 și 4, rulăm algoritmul pe fiecare și îl afișăm pe primul care produce exact șirul $B$ dat.
#include <fstream>
using namespace std;

ifstream fin("mister.in");
ofstream fout("mister.out");

int N, K;
int A[10], B[10], T[10], R[10];  //> `R` = ce produce algoritmul pe șirul `A` încercat.

//# Algoritmul din enunț, copiat linie cu linie. Indicii șirurilor încep de la 1, ca în enunț; `T` începe de la 0.
void ruleaza() {
    int x = 0, y = -1;  //> Rândurile 1–2: $T_x, dots, T_y$ e conținutul curent; la început e gol.
    for (int i = 1; i <= N; i++) {  //> Rândul 3.
        while (x <= y && A[i] > T[y]) y--;  //> Rândurile 4–6: scoatem din spate valorile mai mici decât $A_i$.
        if (x <= y && i - K >= 1 && T[x] == A[i - K]) x++;  //> Rândurile 7–9: scoatem din față valoarea care tocmai a ieșit din fereastră.
        y++;  //> Rândurile 10–11: adăugăm $A_i$ în spate.
        T[y] = A[i];
        R[i] = y - x + 1;  //> Rândul 12: câte valori sunt acum.
    }
}

int main() {
    fin >> N >> K;
    for (int i = 1; i <= N; i++) fin >> B[i];
    for (int cod = 0; cod < 256; cod++) {  //> Fiecare număr de la 0 la 255 scris în baza 4 e un șir de 4 cifre…
        int c = cod;
        for (int i = 1; i <= 4; i++) { A[i] = c % 4 + 1; c /= 4; }  //> …iar cifrele plus 1 sunt valorile $A_1, dots, A_4$.
        ruleaza();
        bool bun = true;
        for (int i = 1; i <= N; i++) if (R[i] != B[i]) bun = false;  //> Produce exact $B$?
        if (bun) {
            for (int i = 1; i <= N; i++) fout << A[i] << ' ';
            return 0;
        }
    }
    return 0;
}
