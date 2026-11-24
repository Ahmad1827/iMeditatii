//# Cerința 1 cu toate rotațiile 0: Gigel doar merge. Adunăm translațiile.
#include <fstream>
#include <string>
using namespace std;

ifstream fin("rotatii.in");
ofstream fout("rotatii.out");

int main() {
    int C, N;
    fin >> C >> N;
    if (C != 1) return 0;  //> Doar cerința 1.
    string tr;
    fin >> tr;  //> Translațiile sunt lipite: un singur cuvânt de $N$ litere.
    long long x = 0, y = 0;  //> Pornim din crâșmă, $(0, 0)$.
    for (char c : tr) {  //> Fiecare literă, pe rând.
        if (c == 'N') y++;  //> Nord: în sus.
        if (c == 'S') y--;  //> Sud: în jos.
        if (c == 'E') x++;  //> Est: la dreapta.
        if (c == 'V') x--;  //> Vest: la stânga.
    }
    fout << x << ' ' << y;  //> Rotațiile (toate 0) nu schimbă nimic, deci nici nu le citim.
    return 0;
}
