//# Două direcții. Dacă sunt perpendiculare (una verticală, una orizontală), o singură ordine de parcurgere a matricei merge pentru amândouă. Dacă sunt opuse (nord și sud, sau est și vest), fiecare coloană, respectiv linie, se rezolvă separat, din ambele capete.
#include <fstream>
#include <string>
using namespace std;

ifstream fin("eliberare.in");
ofstream fout("eliberare.out");
string a[1105];
int N, M;
void scrie(int r, int c) { fout << r + 1 << ' ' << c + 1 << '\n'; }

int main() {
    fin >> N >> M;
    for (int r = 0; r < N; r++) fin >> a[r];
    bool are[128] = {};  //> Ce direcții apar: `are['^']`, `are['v']`, `are['>']`, `are['<']`.
    for (int r = 0; r < N; r++) for (int c = 0; c < M; c++) are[(int)a[r][c]] = true;
//# Nord și sud: într-o coloană, o mașină `^` are nevoie să plece tot ce e deasupra ei, iar una `v` tot ce e dedesubt. Pentru că există soluție, nicio `v` nu e deasupra unei `^` (s-ar bloca reciproc). Deci coloana are sus mașinile `^`, iar jos mașinile `v`: le scoatem pe cele de sus de sus în jos și pe cele de jos de jos în sus.
    if (!are['>'] && !are['<']) {
        for (int c = 0; c < M; c++) {
            for (int r = 0; r < N && a[r][c] == '^'; r++) scrie(r, c);  //> De sus, cât timp sunt `^`.
            for (int r = N - 1; r >= 0 && a[r][c] == 'v'; r--) scrie(r, c);  //> De jos, cât timp sunt `v`.
        }
        return 0;
    }
    if (!are['^'] && !are['v']) {  //> Est și vest: același lucru pe linii.
        for (int r = 0; r < N; r++) {
            for (int c = 0; c < M && a[r][c] == '<'; c++) scrie(r, c);
            for (int c = M - 1; c >= 0 && a[r][c] == '>'; c--) scrie(r, c);
        }
        return 0;
    }
//# Perpendiculare, de exemplu nord și est. Mergem pe linii de sus în jos și, pe fiecare linie, de la dreapta la stânga. O mașină `^` găsește deasupra liniile deja eliberate. O mașină `>` găsește la dreapta, pe linia ei, mașinile deja eliberate. Pentru sud inversăm ordinea liniilor, iar pentru vest ordinea coloanelor.
    bool jos = are['v'];  //> Direcția verticală e sud?
    bool vest = are['<'];  //> Direcția orizontală e vest?
    for (int i = 0; i < N; i++) {
        int r = jos ? N - 1 - i : i;  //> Liniile, de la capătul spre care merg mașinile verticale.
        for (int j = 0; j < M; j++) {
            int c = vest ? j : M - 1 - j;  //> Coloanele, de la capătul spre care merg mașinile orizontale.
            scrie(r, c);
        }
    }
    return 0;
}
