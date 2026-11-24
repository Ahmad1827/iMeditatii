//# Cerința 1 completă: simulăm alternativ o translație și o rotație, cu tabelele din enunț.
#include <fstream>
#include <string>
using namespace std;

ifstream fin("rotatii.in");
ofstream fout("rotatii.out");

int main() {
    int C, N;
    fin >> C >> N;
    if (C != 1) return 0;
    string tr;
    fin >> tr;
    long long x = 0, y = 0;
    for (int i = 0; i < N; i++) {
        int rot;
        fin >> rot;  //> Rotația pasului $i$.
        if (tr[i] == 'N') y++;  //> Întâi translația…
        if (tr[i] == 'S') y--;
        if (tr[i] == 'E') x++;
        if (tr[i] == 'V') x--;
        long long nx = x, ny = y;  //> …apoi rotația. Calculăm noul punct în variabile separate, ca să nu stricăm $x$ înainte să-l folosim la $y$.
        if (rot == 90) { nx = y; ny = -x; }  //> Rotație de $90°$ în sensul acelor: $(x, y) -> (y, -x)$.
        if (rot == 180) { nx = -x; ny = -y; }  //> $(x, y) -> (-x, -y)$.
        if (rot == 270) { nx = -y; ny = x; }  //> $(x, y) -> (-y, x)$.
        x = nx; y = ny;
    }
    fout << x << ' ' << y;
    return 0;
}
