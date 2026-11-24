//# Sursa de 65 de puncte, plus cerința 3 pentru $N <= 100$: calculăm, pas cu pas, mulțimea tuturor punctelor în care poate fi Gigel, ca un tabel. Apoi mergem înapoi de acasă, rămânând mereu în punctele din tabel.
#include <fstream>
#include <string>
using namespace std;

ifstream fin("rotatii.in");
ofstream fout("rotatii.out");

int rez[100005];  //> Rotațiile alese pentru cerința 3.
const int R = 101;  //> Pentru $N <= 100$, coordonatele rămân între $-100$ și $100$.
bool poate[101][2 * R + 1][2 * R + 1];  //> `poate[k][x + R][y + R]` = Gigel poate fi în $(x, y)$ după $k$ pași. Adunăm `R` ca indicii să nu fie negativi.

long long absl(long long v) { return v < 0 ? -v : v; }

bool accesibil(long long x, long long y, long long pasi) {  //> Acum din tabel, nu din formulă.
    if (absl(x) > 100 || absl(y) > 100) return false;
    return poate[pasi][x + R][y + R];
}

bool accesibilFormula(long long x, long long y, long long pasi) {  //> Formula din sursa de 65 de puncte, pentru cerința 2.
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
            fout << (accesibilFormula(a, b, N) ? "DA" : "NU") << '\n';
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
    if (N > 100) return 0;  //> Tabelul ar fi prea mare.
//# Tabelul: după 0 pași suntem doar în origine. Din fiecare punct posibil după $k$ pași, aplicăm translația $k$ și toate cele 4 rotații și marcăm punctele obținute după $k + 1$ pași.
    poate[0][R][R] = true;
    for (int k = 0; k < N; k++)
        for (int px = -100; px <= 100; px++)
            for (int py = -100; py <= 100; py++) {
                if (!poate[k][px + R][py + R]) continue;
                long long tx = px, ty = py;  //> Translația pasului $k$.
                if (tr[k] == 'N') ty++;
                if (tr[k] == 'S') ty--;
                if (tr[k] == 'E') tx++;
                if (tr[k] == 'V') tx--;
                long long vx[4] = {tx, ty, -tx, -ty}, vy[4] = {ty, -tx, -ty, tx};  //> Rotațiile 0, 90, 180, 270 ale punctului.
                for (int r = 0; r < 4; r++)
                    if (absl(vx[r]) <= 100 && absl(vy[r]) <= 100)
                        poate[k + 1][vx[r] + R][vy[r] + R] = true;
            }
//# Mersul înapoi, ca în sursa de 100 de puncte, dar cu tabelul în loc de formulă.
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
