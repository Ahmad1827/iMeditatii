//# Soluția completă: un min-heap cu locurile libere și un heap cu mașinile parcate, ordonate după ora plecării.
#include <cstdio>
#include <vector>
#include <queue>
#include <functional>
using namespace std;

int main() {
    FILE *in = fopen("parcare.in", "r"), *out = fopen("parcare.out", "w");
    int N, M, T;
    fscanf(in, "%d %d %d", &N, &M, &T);
    priority_queue<int, vector<int>, greater<int>> libere;  //> Locurile libere, cel mai mic în vârf (orice loc ar fi bun).
    for (int k = 1; k <= N; k++) libere.push(k);
    priority_queue<pair<int, int>, vector<pair<int, int>>, greater<pair<int, int>>> parcate;  //> (ora plecării, locul), cea mai devreme în vârf.
    vector<int> sosire(N + 1, -1);  //> Ora de sosire a mașinii de pe fiecare loc.
    for (int i = 0; i < M; i++) {
        int s, p;
        fscanf(in, "%d %d", &s, &p);
        while (!parcate.empty() && parcate.top().first < s) {  //> Mașinile plecate până acum își eliberează locul.
            libere.push(parcate.top().second);
            sosire[parcate.top().second] = -1;
            parcate.pop();
        }
        if (libere.empty()) { fprintf(out, "-1\n"); continue; }  //> Parcarea e plină; mașina nu mai revine.
        int loc = libere.top();
        libere.pop();
        parcate.push({p, loc});
        sosire[loc] = s;
        fprintf(out, "%d\n", loc);
    }
    while (!parcate.empty() && parcate.top().first <= T) {  //> La închidere: plecă și mașinile cu ora plecării cel mult $T$.
        sosire[parcate.top().second] = -1;
        parcate.pop();
    }
    for (int k = 1; k <= N; k++) fprintf(out, "%d%c", sosire[k], k == N ? '\n' : ' ');
    return 0;
}
