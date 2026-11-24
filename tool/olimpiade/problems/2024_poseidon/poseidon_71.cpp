//# Cerința 2 pentru cel mult 8 comori pe insulă: numărăm permutările fără puncte fixe prin backtracking.
#include <cstdio>
#include <vector>
using namespace std;

const long long MOD = 1000000007;
int n, m;
vector<int> A;  //> Harta, ca un singur vector: zona $(i, j)$ are indicele $i dot m + j$ (de la 0).
vector<char> viz;
vector<int> coada;

//# Fill dintr-o zonă de pământ: vizitează toată insula și întoarce câte comori are (zone cu număr nenul).
int insula(int s) {
    int comori = 0;
    coada.clear();
    coada.push_back(s);
    viz[s] = 1;
    for (size_t k = 0; k < coada.size(); k++) {
        int x = coada[k], i = x / m, j = x % m;
        if (A[x] > 0) comori++;
        int vi[4] = {i - 1, i + 1, i, i}, vj[4] = {j, j, j - 1, j + 1};
        for (int d = 0; d < 4; d++) {
            if (vi[d] < 0 || vi[d] >= n || vj[d] < 0 || vj[d] >= m) continue;
            int y = vi[d] * m + vj[d];
            if (A[y] != -1 && !viz[y]) { viz[y] = 1; coada.push_back(y); }  //> Pământ nevizitat: aceeași insulă.
        }
    }
    return comori;
}

int perm[10], k_;
bool folosit[10];
long long cate;

void bt(int p) {  //> Backtracking: alegem ce comoară ajunge pe poziția $p$, alta decât comoara $p$.
    if (p == k_) { cate++; return; }
    for (int v = 0; v < k_; v++)
        if (!folosit[v] && v != p) {  //> Nefolosită și nu pe locul ei.
            folosit[v] = true;
            bt(p + 1);
            folosit[v] = false;
        }
}

long long D(int k) {  //> Numărăm efectiv permutările fără puncte fixe, pentru $k <= 8$ ($8! approx 4 dot 10^4$).
    if (k > 8) return 0;
    k_ = k; cate = 0;
    bt(0);
    return cate;
}

int main() {
    FILE *in = fopen("poseidon.in", "r"), *out = fopen("poseidon.out", "w");
    int c;
    fscanf(in, "%d %d %d", &c, &n, &m);
    A.resize(n * m);
    viz.assign(n * m, 0);
    for (int x = 0; x < n * m; x++) fscanf(in, "%d", &A[x]);
    if (c == 1) {  //> Cerința 1: un singur fill, din zona lui Poseidon.
        int xp, yp;
        fscanf(in, "%d %d", &xp, &yp);
        fprintf(out, "%d", insula((xp - 1) * m + (yp - 1)));
        return 0;
    }
//# Cerința 2: pe fiecare insulă, comorile se permută între ele fără ca vreuna să rămână pe loc. Numărul de moduri pentru $k$ comori e $D(k)$, iar insulele sunt independente: înmulțim.
    long long rez = 1;
    for (int x = 0; x < n * m; x++)
        if (A[x] != -1 && !viz[x])
            rez = rez * D(insula(x)) % MOD;
    fprintf(out, "%lld", rez);
    return 0;
}
