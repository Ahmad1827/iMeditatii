//# Soluția completă. Pornim de la durata cea mai mică, $1 / 2^18$, și urcăm. Pe fiecare nivel, notele se împerechează în ordinea descrescătoare a înălțimii: cea mai înaltă cu a doua, a treia cu a patra și așa mai departe. Fiecare pereche devine o notă de pe nivelul de deasupra (durată dublă), cu înălțimea sumă. La nivelul $1 / 2$, perechile sunt grupurile finale.
#include <cstdio>
#include <vector>
#include <algorithm>
#include <functional>
using namespace std;

int main() {
    FILE *in = fopen("partitura.in", "r"), *out = fopen("partitura.out", "w");
    int n;
    fscanf(in, "%d", &n);
    vector<vector<long long>> nivel(19);  //> `nivel[x]` = înălțimile notelor de durată $1 / 2^x$.
    for (int i = 0; i < n; i++) {
        int x, y;
        fscanf(in, "%d %d", &x, &y);
        nivel[x].push_back(y);
    }
    unsigned long long scor = 0;  //> Până la $(3 dot 10^9)^2 = 9 dot 10^18$: încape doar în `unsigned long long`.
    for (int x = 18; x >= 1; x--) {
        vector<long long> &v = nivel[x];
        sort(v.begin(), v.end(), greater<long long>());  //> Descrescător după înălțime.
        for (size_t i = 0; i + 1 < v.size(); i += 2) {  //> Numărul e par: altfel n-ar exista o împărțire (enunțul o garantează).
            long long s = v[i] + v[i + 1];  //> Perechea: două note de $1 / 2^x$ fac una de $1 / 2^(x-1)$.
            if (x == 1) scor += (unsigned long long)s * s;  //> Pe nivelul $1 / 2$, perechea e un grup de durată 1.
            else nivel[x - 1].push_back(s);  //> Altfel, o notă nouă pe nivelul de deasupra.
        }
    }
    fprintf(out, "%llu", scor);
    return 0;
}
