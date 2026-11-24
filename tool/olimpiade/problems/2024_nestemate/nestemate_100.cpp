//# Soluția completă: parcurgere în lățime fără să construim muchiile. O valoare comună cu multe nestemate ar da milioane de muchii. Dar toate nestematele care conțin valoarea $v$ se ating din prima nestemată care o conține, deci lista lui $v$ trebuie parcursă o singură dată.
#include <cstdio>
#include <vector>
using namespace std;

const int V = 500000;
vector<int> cu[V + 1];  //> `cu[v]` = nestematele care conțin valoarea $v$.
bool folosita[V + 1];  //> Lista valorii a fost deja parcursă?

int main() {
    FILE *in = fopen("nestemate.in", "r"), *out = fopen("nestemate.out", "w");
    int T;
    fscanf(in, "%d", &T);
    for (int t = 0; t < T; t++) {
        int N, A, B;
        fscanf(in, "%d %d %d", &N, &A, &B);
        vector<int> val(3 * (N + 1));  //> Cele trei valori ale nestematei $i$: `val[3i]`, `val[3i+1]`, `val[3i+2]`.
        for (int i = 1; i <= N; i++)
            for (int p = 0; p < 3; p++) {
                fscanf(in, "%d", &val[3 * i + p]);
                cu[val[3 * i + p]].push_back(i);
            }
        vector<int> dist(N + 1, -1), coada = {A};
        dist[A] = 0;
        for (size_t k = 0; k < coada.size() && dist[B] == -1; k++) {
            int x = coada[k];
            for (int p = 0; p < 3; p++) {
                int v = val[3 * x + p];
                if (folosita[v]) continue;  //> Lista lui $v$ a fost deja parcursă: toate nestematele ei au distanța aflată.
                folosita[v] = true;
                for (int y : cu[v])
                    if (dist[y] == -1) { dist[y] = dist[x] + 1; coada.push_back(y); }  //> Un vecin nou, la o transformare de $x$.
            }
        }
        fprintf(out, "%d\n", dist[B]);
        for (int i = 1; i <= N; i++)  //> Curățăm listele și marcajele pentru testul următor (doar valorile folosite, ca să nu trecem prin toate cele 500 000).
            for (int p = 0; p < 3; p++) { cu[val[3 * i + p]].clear(); folosita[val[3 * i + p]] = false; }
    }
    return 0;
}
