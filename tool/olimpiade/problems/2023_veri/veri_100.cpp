//# Soluția completă. Drumul comun e un drum $S -> Z$ urmat de un ciclu care se întoarce în $Z$. Pentru fiecare nod $i$ luat drept $Z$: cel mai scurt drum $S -> i$, cel mai scurt ciclu prin $i$ și cele mai scurte drumuri $i -> A$, $i -> B$. Răspunsul e minimul, după $i$, al lui $d(S, i) + "ciclu"(i) + max(d(i, A), d(i, B))$.
#include <cstdio>
#include <vector>
#include <algorithm>
using namespace std;

int n, m;
vector<vector<int>> ad, inv;  //> Muchiile, înainte și pe graful transpus (muchiile întoarse).

//# O parcurgere în lățime (BFS) din `s`, pe graful `g`. Întoarce distanțele și părinții (pentru refacerea drumurilor).
void bfs(const vector<vector<int>> &g, int s, vector<int> &d, vector<int> &par) {
    d.assign(n + 1, -1); par.assign(n + 1, 0);
    vector<int> q = {s};
    d[s] = 0;
    for (size_t h = 0; h < q.size(); h++)
        for (int y : g[q[h]])
            if (d[y] == -1) { d[y] = d[q[h]] + 1; par[y] = q[h]; q.push_back(y); }
}

vector<int> drum(const vector<int> &par, int s, int t) {  //> Drumul $s -> t$ din părinți (urcăm de la $t$, apoi întoarcem).
    vector<int> p = {t};
    while (t != s) { t = par[t]; p.push_back(t); }
    reverse(p.begin(), p.end());
    return p;
}

void scrie(FILE *out, const vector<int> &p) {
    fprintf(out, "%d\n", (int)p.size() - 1);
    for (size_t k = 0; k < p.size(); k++) fprintf(out, "%d%c", p[k], k + 1 == p.size() ? '\n' : ' ');
}

int main() {
    FILE *in = fopen("veri.in", "r"), *out = fopen("veri.out", "w");
    int c, S, A, B;
    fscanf(in, "%d %d %d %d %d %d", &c, &n, &m, &S, &A, &B);
    ad.assign(n + 1, {}); inv.assign(n + 1, {});
    for (int k = 0; k < m; k++) {
        int x, y;
        fscanf(in, "%d %d", &x, &y);
        ad[x].push_back(y); inv[y].push_back(x);
    }
    vector<int> dS, pS, dA, pA, dB, pB;
    bfs(ad, S, dS, pS);  //> Distanțele de la $S$.
    bfs(inv, A, dA, pA);  //> Pe graful transpus: distanța de la fiecare nod *până la* $A$.
    bfs(inv, B, dB, pB);
//# Cel mai scurt ciclu prin $i$: un BFS din $i$ și o muchie $u -> i$ care închide ciclul: lungimea $d_i (u) + 1$. Facem câte un BFS din fiecare nod: $O(n dot (n + m))$.
    long long best = -1;
    int bi = -1, bu = -1;
    vector<int> d, par;
    for (int i = 1; i <= n; i++) {
        if (dS[i] < 0 || dA[i] < 0 || dB[i] < 0) continue;  //> $i$ nu se poate atinge din $S$ sau nu duce la $A$ și $B$.
        bfs(ad, i, d, par);
        int cyc = -1, u = -1;
        for (int x : inv[i])  //> Muchiile care intră în $i$.
            if (d[x] >= 0 && (cyc < 0 || d[x] + 1 < cyc)) { cyc = d[x] + 1; u = x; }
        if (cyc < 0) continue;  //> Niciun ciclu prin $i$.
        long long v = dS[i] + cyc + max(dA[i], dB[i]);
        if (best < 0 || v < best) { best = v; bi = i; bu = u; }
    }
    if (c == 1) { fprintf(out, "%lld\n", best); return 0; }
//# Cerința 2: refacem drumurile. Atenție: drumul cel mai scurt $S -> i$ și ciclul cel mai scurt prin $i$ se pot atinge într-un nod $x$ dinaintea lui $i$. Atunci verii ciclează mai devreme, în $x$. Încercăm, pe rând, nodurile $i$ care dau valoarea optimă, tăiem plimbarea la primul nod repetat și o păstrăm pe prima care are tot valoarea optimă.
    vector<int> p1;
    int Z = -1;
    for (int i = 1; i <= n && Z < 0; i++) {
        if (dS[i] < 0 || dA[i] < 0 || dB[i] < 0) continue;
        bfs(ad, i, d, par);
        int cyc = -1, u = -1;
        for (int x : inv[i]) if (d[x] >= 0 && (cyc < 0 || d[x] + 1 < cyc)) { cyc = d[x] + 1; u = x; }
        if (cyc < 0 || dS[i] + cyc + max(dA[i], dB[i]) != best) continue;
        vector<int> w = drum(pS, S, i), c2 = drum(par, i, u);
        w.insert(w.end(), c2.begin() + 1, c2.end());
        w.push_back(i);  //> Plimbarea: $S -> i$, apoi ciclul înapoi în $i$.
        vector<char> vazut(n + 1, 0);
        size_t k = 0;
        while (!vazut[w[k]]) { vazut[w[k]] = 1; k++; }  //> Primul nod întâlnit a doua oară.
        int x = w[k];
        if ((long long)k + max(dA[x], dB[x]) == best) { Z = x; p1.assign(w.begin(), w.begin() + k + 1); }
    }
    vector<int> pa = {Z}, pb = {Z};
    for (int x = Z; x != A; x = pA[x]) pa.push_back(pA[x]);  //> `pA[x]` e următorul nod spre $A$.
    for (int x = Z; x != B; x = pB[x]) pb.push_back(pB[x]);
    scrie(out, p1); scrie(out, pa); scrie(out, pb);
    return 0;
}
