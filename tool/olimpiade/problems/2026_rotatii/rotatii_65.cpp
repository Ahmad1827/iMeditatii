//# Sursa de 56 de puncte, plus cerința 2: un punct e accesibil în exact $N$ pași dacă și numai dacă distanța lui Manhattan până la origine e cel mult $N$ și are aceeași paritate cu $N$ (demonstrația e în ghid).
#include <fstream>
#include <string>
using namespace std;

ifstream fin("rotatii.in");
ofstream fout("rotatii.out");

int main() {
    int C;
    fin >> C;
    if (C == 2) {
        int T;
        fin >> T;  //> Pentru $C = 2$, pe prima linie e și $T$.
        for (int t = 0; t < T; t++) {  //> Fiecare scenariu, separat.
            int N;
            string tr;
            long long a, b;
            fin >> N >> tr >> a >> b;  //> Translațiile nu contează deloc pentru răspuns!
            long long d = (a < 0 ? -a : a) + (b < 0 ? -b : b);  //> Distanța Manhattan: $|a| + |b|$.
            if (d <= N && (N - d) % 2 == 0) fout << "DA\n";  //> Destul de aproape și cu paritatea bună.
            else fout << "NU\n";
        }
        return 0;
    }
    if (C != 1) return 0;
    int N;
    fin >> N;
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
