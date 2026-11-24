//# Cerința 1: un fill din zona lui Poseidon, numărând comorile.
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

int main() {
    FILE *in = fopen("poseidon.in", "r"), *out = fopen("poseidon.out", "w");
    int c;
    fscanf(in, "%d %d %d", &c, &n, &m);
    A.resize(n * m);
    viz.assign(n * m, 0);
    for (int x = 0; x < n * m; x++) fscanf(in, "%d", &A[x]);
    if (c == 1) {
        int xp, yp;
        fscanf(in, "%d %d", &xp, &yp);
        fprintf(out, "%d", insula((xp - 1) * m + (yp - 1)));  //> Indicii din fișier încep de la 1.
    }
    return 0;
}
