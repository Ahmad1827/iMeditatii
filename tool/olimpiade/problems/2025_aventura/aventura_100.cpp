//# Soluția completă: aceeași idee, dar nivelurile cu gradul 0 le ținem într-o coadă, ca să nu le mai căutăm (algoritmul lui Kahn, sortarea topologică).
#include <cstdio>
#include <vector>
using namespace std;

//# Intrarea poate avea 5 milioane de numere, așa că o citim cu `fread` într-un buffer și extragem numerele de mână: e de câteva ori mai rapid decât `fin >>`.
static char buf[1 << 25];
int lung, poz;
FILE *in;
int citeste() {
    while (true) {
        if (poz == lung) { lung = fread(buf, 1, sizeof(buf), in); poz = 0; if (lung <= 0) return 0; }  //> Am terminat bucata citită: mai citim una.
        if (buf[poz] >= '0' && buf[poz] <= '9') break;
        poz++;  //> Sărim spațiile și sfârșiturile de rând.
    }
    int x = 0;
    while (true) {
        if (poz == lung) { lung = fread(buf, 1, sizeof(buf), in); poz = 0; if (lung <= 0) break; }
        if (buf[poz] < '0' || buf[poz] > '9') break;
        x = x * 10 + (buf[poz++] - '0');  //> Încă o cifră.
    }
    return x;
}

int main() {
    in = fopen("aventura.in", "r");
    FILE *out = fopen("aventura.out", "w");
    int T = citeste();
    for (int t = 0; t < T; t++) {
        int N = citeste();
        vector<int> grad(N + 1), start(N + 2, 0), muchii;  //> Listele `deblocheaza` ținute compact (vezi mai jos).
        vector<pair<int, int>> perechi;  //> (nivel din listă, nivelul care îl așteaptă)
        for (int i = 1; i <= N; i++) {
            int k = citeste();
            grad[i] = k;
            for (int j = 0; j < k; j++) {
                int x = citeste();
                perechi.push_back({x, i});
                start[x + 1]++;  //> Numărăm câți îl așteaptă pe $x$.
            }
        }
//# În loc de un `vector` pentru fiecare nivel (milioane de alocări mici), punem toate listele una după alta într-un singur vector: lista lui $x$ ocupă pozițiile `start[x]` … `start[x + 1] - 1`.
        for (int x = 1; x <= N + 1; x++) start[x] += start[x - 1];
        muchii.resize(perechi.size());
        vector<int> pus(start.begin(), start.end());
        for (auto &p : perechi) muchii[pus[p.first]++] = p.second;
        vector<int> coada;
        coada.reserve(N);
        for (int i = 1; i <= N; i++)
            if (grad[i] == 0) coada.push_back(i);  //> La început: nivelurile fără condiții (inclusiv nivelul 1).
        for (size_t h = 0; h < coada.size(); h++) {  //> Fiecare nivel din coadă e completat.
            int x = coada[h];
            for (int e = start[x]; e < start[x + 1]; e++) {
                int i = muchii[e];
                if (--grad[i] == 0) coada.push_back(i);  //> Ultimul blocaj al lui $i$ a dispărut: îl putem completa.
            }
        }
        fprintf(out, "%d\n", (int)coada.size());  //> Câte niveluri au trecut prin coadă.
    }
    return 0;
}
