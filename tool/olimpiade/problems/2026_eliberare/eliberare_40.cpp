//# Toate mașinile au aceeași direcție. Le eliberăm în ordinea în care se golește drumul: dacă toate merg spre nord, întâi linia de sus (nu are nimic în față), apoi a doua (linia de sus a plecat) și tot așa.
#include <fstream>
#include <string>
using namespace std;

ifstream fin("eliberare.in");
ofstream fout("eliberare.out");
string a[1105];  //> Parcarea: `a[r][c]` e mașina de pe linia $r$ și coloana $c$, numerotate de la 0.

int N, M;
void scrie(int r, int c) { fout << r + 1 << ' ' << c + 1 << '\n'; }  //> În fișier, coordonatele încep de la 1.

int main() {
    fin >> N >> M;
    for (int r = 0; r < N; r++) fin >> a[r];  //> Liniile sunt cuvinte fără spații, deci le citim cu `>>`.
    char d = a[0][0];  //> Direcția comună tuturor.
    if (d == '^')  //> Spre nord: liniile de sus în jos.
        for (int r = 0; r < N; r++) for (int c = 0; c < M; c++) scrie(r, c);
    if (d == 'v')  //> Spre sud: liniile de jos în sus.
        for (int r = N - 1; r >= 0; r--) for (int c = 0; c < M; c++) scrie(r, c);
    if (d == '>')  //> Spre est: coloanele de la dreapta la stânga.
        for (int c = M - 1; c >= 0; c--) for (int r = 0; r < N; r++) scrie(r, c);
    if (d == '<')  //> Spre vest: coloanele de la stânga la dreapta.
        for (int c = 0; c < M; c++) for (int r = 0; r < N; r++) scrie(r, c);
    return 0;
}
