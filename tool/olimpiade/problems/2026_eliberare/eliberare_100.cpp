//# Soluția completă, $O(N M)$. Fiecare mașină are o singură mașină care contează: *prima* din fața ei. Pornind de la o mașină, mergem „la cea care o blochează”, apoi la cea care o blochează pe aceea și tot așa, punându-le pe o stivă, până dăm de una liberă. Pe aceea o eliberăm și ne întoarcem pe stivă.
#include <fstream>
#include <string>
#include <vector>
using namespace std;

ifstream fin("eliberare.in");
ofstream fout("eliberare.out");
string a[1105];
int N, M;
//# Liste dublu înlănțuite ale mașinilor rămase: pe fiecare linie (`st`, `dr`) și pe fiecare coloană (`sus`, `jos`). Mașina $(r, c)$ are numărul $r dot M + c$, iar $-1$ înseamnă „nimeni, drum liber până la margine”.
vector<int> st, dr, sus, jos;
vector<char> plecat;

int blocaj(int x) {  //> Prima mașină din fața lui $x$, sau $-1$.
    char d = a[x / M][x % M];
    if (d == '^') return sus[x];
    if (d == 'v') return jos[x];
    if (d == '>') return dr[x];
    return st[x];
}

void scoate(int x) {  //> Mașina $x$ pleacă: vecinii ei din liste se leagă direct între ei.
    if (st[x] != -1) dr[st[x]] = dr[x];  //> Vecinul din stânga are acum ca vecin din dreapta pe cel din dreapta lui $x$.
    if (dr[x] != -1) st[dr[x]] = st[x];  //> Și invers.
    if (sus[x] != -1) jos[sus[x]] = jos[x];  //> La fel pe coloană.
    if (jos[x] != -1) sus[jos[x]] = sus[x];
    plecat[x] = 1;
    fout << x / M + 1 << ' ' << x % M + 1 << '\n';
}

int main() {
    fin >> N >> M;
    for (int r = 0; r < N; r++) fin >> a[r];
    int T = N * M;
    st.resize(T); dr.resize(T); sus.resize(T); jos.resize(T); plecat.assign(T, 0);
    for (int r = 0; r < N; r++)
        for (int c = 0; c < M; c++) {  //> La început, vecinii sunt chiar celulele alăturate.
            int x = r * M + c;
            st[x] = c > 0 ? x - 1 : -1;
            dr[x] = c < M - 1 ? x + 1 : -1;
            sus[x] = r > 0 ? x - M : -1;
            jos[x] = r < N - 1 ? x + M : -1;
        }
    vector<int> stiva;
    for (int s = 0; s < T; s++) {  //> Fiecare mașină încă parcată pornește un lanț.
        if (plecat[s]) continue;
        stiva.push_back(s);
        while (!stiva.empty()) {
            int x = stiva.back();
            int b = blocaj(x);  //> Cine o blochează acum pe $x$.
            if (b == -1) {  //> Nimeni: $x$ pleacă.
                scoate(x);
                stiva.pop_back();  //> Ne întoarcem la mașina pe care o bloca $x$; poate acum e liberă, sau o blochează următoarea mașină.
            } else {
                stiva.push_back(b);  //> Întâi trebuie eliberată $b$. Există soluție, deci lanțul nu se închide într-un cerc.
            }
        }
    }
    return 0;
}
