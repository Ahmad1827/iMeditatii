//# Soluția completă. Cerințele 1 și 2 ca în sursa de 65 de puncte. Pentru cerința 3 pornim de acasă, din $(a, b)$, și mergem înapoi pas cu pas, alegând de fiecare dată o rotație care ne lasă într-un punct încă accesibil cu pașii rămași.
#include <fstream>
#include <string>
using namespace std;

ifstream fin("rotatii.in");
ofstream fout("rotatii.out");

int rez[100005];  //> Rotațiile alese pentru cerința 3.

long long absl(long long v) { return v < 0 ? -v : v; }

bool accesibil(long long x, long long y, long long pasi) {  //> Se poate ajunge din origine în $(x, y)$ în exact `pasi` pași?
    long long d = absl(x) + absl(y);
    return d <= pasi && (pasi - d) % 2 == 0;
}

int main() {
    int C;
    fin >> C;
    if (C == 2) {  //> Ca în sursa de 65 de puncte.
        int T;
        fin >> T;
        for (int t = 0; t < T; t++) {
            int N;
            string tr;
            long long a, b;
            fin >> N >> tr >> a >> b;
            fout << (accesibil(a, b, N) ? "DA" : "NU") << '\n';
        }
        return 0;
    }
    int N;
    string tr;
    fin >> N >> tr;
    if (C == 1) {  //> Simularea din sursa de 56 de puncte.
        long long x = 0, y = 0;
        for (int i = 0; i < N; i++) {
            int rot;
            fin >> rot;
            if (tr[i] == 'N') y++;
            if (tr[i] == 'S') y--;
            if (tr[i] == 'E') x++;
            if (tr[i] == 'V') x--;
            long long nx = x, ny = y;
            if (rot == 90) { nx = y; ny = -x; }
            if (rot == 180) { nx = -x; ny = -y; }
            if (rot == 270) { nx = -y; ny = x; }
            x = nx; y = ny;
        }
        fout << x << ' ' << y;
        return 0;
    }
    long long x, y;
    fin >> x >> y;  //> Cerința 3: suntem acasă, în $(a, b)$, după $N$ pași.
//# Pasul $i$ (de la ultimul spre primul): punctul curent $(x, y)$ a fost obținut dintr-un punct $P$ prin translația $t r_i$ urmată de rotația $r o t_i$. Pentru fiecare rotație posibilă, desfacem pasul: întâi rotația inversă, apoi translația inversă. Păstrăm o rotație pentru care $P$ e accesibil în $i - 1$ pași.
    for (int i = N - 1; i >= 0; i--) {  //> Pașii sunt numerotați de la 0 în `tr`; înaintea pasului $i$ s-au făcut $i$ pași.
        int rots[4] = {0, 90, 180, 270};
        for (int r : rots) {
            long long qx = x, qy = y;  //> Punctul de dinaintea rotației: rotim invers.
            if (r == 90) { qx = -y; qy = x; }  //> Inversa lui $90°$ e $270°$: $(x, y) -> (-y, x)$.
            if (r == 180) { qx = -x; qy = -y; }  //> $180°$ e propria ei inversă.
            if (r == 270) { qx = y; qy = -x; }  //> Inversa lui $270°$ e $90°$: $(x, y) -> (y, -x)$.
            if (tr[i] == 'N') qy--;  //> Desfacem translația: nordul se desface mergând spre sud…
            if (tr[i] == 'S') qy++;
            if (tr[i] == 'E') qx--;
            if (tr[i] == 'V') qx++;
            if (accesibil(qx, qy, i)) {  //> Din origine se poate ajunge în $P$ cu cei $i$ pași dinainte.
                rez[i] = r;
                x = qx; y = qy;  //> Continuăm înapoi din $P$.
                break;
            }
        }
    }
    for (int i = 0; i < N; i++) fout << rez[i] << ' ';
    return 0;
}
