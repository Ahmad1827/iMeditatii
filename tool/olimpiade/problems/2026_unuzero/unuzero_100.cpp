//# Soluția completă. Numărăm grupurile unei copii, ca în sursa de 88 de puncte, apoi adăugăm copiile una câte una. Nu ținem minte celulele, doar cum sunt legate grupurile ultimei copii între ele.
#include <fstream>
#include <algorithm>
#include <vector>
using namespace std;

ifstream fin("unuzero.in");
ofstream fout("unuzero.out");

const int MAXP = 100005;
long long M, N, K;
int Q;
long long P[MAXP];
int grup[MAXP];
int coada[MAXP];

int gaseste(long long p) {  //> Căutarea binară din sursa de 88 de puncte.
    int i = lower_bound(P, P + Q, p) - P;
    if (i < Q && P[i] == p) return i;
    return -1;
}

int numara() {  //> Fill pe poziții, identic cu sursa de 88 de puncte.
    for (int i = 0; i < Q; i++) grup[i] = -1;
    int A = 0;
    for (int s = 0; s < Q; s++) {
        if (grup[s] != -1) continue;
        int prim = 0, ultim = 0;
        coada[ultim++] = s;
        grup[s] = A;
        while (prim < ultim) {
            int x = coada[prim++];
            long long p = P[x], col = (p - 1) % N + 1;
            long long vec[4];
            int nv = 0;
            if (col > 1) vec[nv++] = p - 1;
            if (col < N) vec[nv++] = p + 1;
            if (p > N) vec[nv++] = p - N;
            if (p + N <= M * N) vec[nv++] = p + N;
            for (int d = 0; d < nv; d++) {
                int y = gaseste(vec[d]);
                if (y != -1 && grup[y] == -1) { grup[y] = A; coada[ultim++] = y; }
            }
        }
        A++;
    }
    return A;
}

//# Păduri de mulțimi disjuncte (union-find): `tata[x]` = un nod din aceeași mulțime, mai aproape de „șef”.
vector<int> tata;
int sef(int x) {
    while (tata[x] != x) {
        tata[x] = tata[tata[x]];  //> Scurtăm drumul pe parcurs (fiecare nod sare la bunicul lui).
        x = tata[x];
    }
    return x;
}
bool uneste(int x, int y) {  //> Întoarce `true` dacă $x$ și $y$ erau în mulțimi diferite.
    x = sef(x); y = sef(y);
    if (x == y) return false;
    tata[x] = y;
    return true;
}

int main() {
    fin >> M >> N >> K >> Q;
    for (int i = 0; i < Q; i++) fin >> P[i];
    int A = numara();  //> Grupurile unei copii, numerotate $0, dots, A - 1$.
//# Lipitura dintre două copii: un $1$ de pe ultima linie a unei copii atinge $1$-ul din aceeași coloană de pe prima linie a copiei de dedesubt. Pentru fiecare astfel de pereche ținem o muchie (grupul de jos, grupul de sus).
    vector<pair<int, int>> muchii;
    for (int i = 0; i < Q; i++) {
        if (P[i] <= (M - 1) * N) continue;  //> Nu e pe ultima linie.
        long long col = (P[i] - 1) % N + 1;
        int j = gaseste(col);  //> Pe prima linie, poziția din coloana $"col"$ este chiar $"col"$.
        if (j != -1) muchii.push_back({grup[i], grup[j]});  //> Grupul lui $P_i$ (copia de sus) atinge grupul lui $P_j$ (copia de jos).
    }
//# `cls[x]` = „clasa” grupului $x$ din ultima copie: două grupuri au aceeași clasă dacă sunt legate prin copiile de deasupra. La o singură copie, fiecare grup e singur.
    vector<int> cls(A), nou(A), id(2 * A);
    for (int x = 0; x < A; x++) cls[x] = x;
    long long total = A;  //> Grupurile cu o copie.
    for (long long k = 1; k < K; k++) {  //> Adăugăm copia $k + 1$.
        tata.assign(2 * A, 0);
        for (int x = 0; x < 2 * A; x++) tata[x] = x;  //> Nodurile $0..A - 1$ = clasele copiei vechi, $A..2A - 1$ = grupurile copiei noi.
        long long unite = 0;  //> Câte grupuri dispar prin lipire.
        for (auto &m : muchii)
            if (uneste(cls[m.first], A + m.second)) unite++;  //> Fiecare unire reușită scade cu 1 numărul de grupuri.
        total += A - unite;  //> Copia nouă aduce $A$ grupuri, minus cele lipite.
        for (int x = 0; x < 2 * A; x++) id[x] = -1;
        int cate = 0;
        for (int x = 0; x < A; x++) {  //> Clasele copiei noi, numerotate în ordinea primei apariții.
            int r = sef(A + x);
            if (id[r] == -1) id[r] = cate++;
            nou[x] = id[r];
        }
        if (nou == cls) {  //> Legăturile ultimei copii nu s-au schimbat…
            total += (K - 1 - k) * (A - unite);  //> …deci fiecare copie rămasă aduce exact la fel de multe grupuri.
            break;
        }
        cls = nou;
    }
    fout << total;
    return 0;
}
