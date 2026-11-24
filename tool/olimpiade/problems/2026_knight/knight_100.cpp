//# Soluția completă: testele de strămoș ca în sursa de 76 de puncte, iar produsul pe lanț ca raport a două produse spre rădăcină, cu inversul modular.
#include <fstream>
#include <vector>
using namespace std;

ifstream fin("knight.in");
ofstream fout("knight.out");

const long long MOD = 1000000007;
int N;
int p[200005], fii[200005], adanc[200005];  //> Părintele, numărul de fii și adâncimea (rădăcina are adâncimea 0).
int nr1[200005];  //> Câte noduri cu exact un fiu sunt pe lanțul de la $x$ la rădăcină (inclusiv $x$).
int tin[200005], tout[200005];  //> Momentele de intrare și de ieșire din $x$ într-o parcurgere în adâncime.
long long prod[200005];  //> Produsul valorilor $"fii" - 1$ pe lanțul de la $x$ la rădăcină, sărind nodurile cu un singur fiu.
vector<int> copii[200005];

//# Parcurgerea în adâncime (DFS), cu o stivă proprie: un lanț de $200 thin 000$ de noduri ar umple stiva programului dacă am scrie-o recursiv.
void dfs() {
    vector<pair<int, int>> st;  //> (nod, câți fii ai lui am vizitat deja).
    int timp = 0;
    st.push_back({1, 0});
    tin[1] = timp++;
    while (!st.empty()) {
        int x = st.back().first;
        int &k = st.back().second;
        if (k < (int)copii[x].size()) {  //> Mai are fii nevizitați: intrăm în următorul.
            int y = copii[x][k++];
            tin[y] = timp++;
            st.push_back({y, 0});
        } else {  //> Toți fiii au fost vizitați: ieșim din $x$.
            tout[x] = timp++;
            st.pop_back();
        }
    }
}

long long putere(long long b, long long e) {  //> $b^e mod (10^9 + 7)$, prin ridicare la putere rapidă.
    long long r = 1;
    b %= MOD;
    while (e > 0) {
        if (e & 1) r = r * b % MOD;
        b = b * b % MOD;
        e >>= 1;
    }
    return r;
}

bool stramos(int x, int y) {  //> Este $x$ strămoș al lui $y$ (sau chiar $y$)?
    return tin[x] <= tin[y] && tout[y] <= tout[x];  //> Am intrat în $y$ după $x$ și am ieșit din $y$ înainte de $x$.
}

//# Condițiile din ghid: $b$ nu e rădăcina, e mai sus decât $a$, părintele lui $b$ e strămoș al lui $a$, $b$ nu e strămoș al lui $a$, iar pe lanțul de la bunicul lui $a$ până sub părintele lui $b$ niciun nod nu are un singur fiu.
bool accesibil(int a, int b) {
    if (b == 1) return false;  //> Rădăcina nu are părinte, deci nu se poate ajunge în ea.
    if (adanc[b] >= adanc[a]) return false;  //> Fiecare mutare urcă un nivel: $b$ trebuie să fie mai sus.
    if (!stramos(p[b], a)) return false;  //> Toate mutările coboară în fii ai strămoșilor lui $a$.
    if (stramos(b, a)) return false;  //> Mutarea nu poate coborî înapoi în nodul din care a urcat.
    int pp = p[p[a]];  //> Bunicul lui $a$: există, pentru că $"adânc"(a) >= "adânc"(b) + 1 >= 2$.
    return nr1[pp] - nr1[p[b]] == 0;  //> Câte noduri cu un singur fiu sunt pe lanțul de la bunicul lui $a$ până sub $p_b$.
}

int main() {
    int C;
    fin >> C >> N;
    for (int i = 2; i <= N; i++) {
        fin >> p[i];
        fii[p[i]]++;
        copii[p[i]].push_back(i);
    }
    if (C == 1) {  //> Ca în sursa de 56 de puncte.
        int cate = 0;
        for (int x = 1; x <= N; x++) if (fii[x] == 1) cate++;
        fout << cate;
        return 0;
    }
    nr1[1] = (fii[1] == 1);
    prod[1] = (fii[1] >= 2) ? fii[1] - 1 : 1;  //> Un nod cu 0 sau 1 fii nu intră în produs (ar fi un factor 0 sau negativ).
    for (int i = 2; i <= N; i++) {  //> $p_i < i$, deci părintele e calculat înaintea fiului.
        adanc[i] = adanc[p[i]] + 1;
        nr1[i] = nr1[p[i]] + (fii[i] == 1);
        prod[i] = prod[p[i]] * ((fii[i] >= 2) ? fii[i] - 1 : 1) % MOD;  //> Produsul părintelui, înmulțit cu factorul lui $i$ (dacă are cel puțin 2 fii).
    }
    dfs();
    int Q;
    fin >> Q;
    for (int q = 0; q < Q; q++) {
        int a, b;
        fin >> a >> b;
        bool ok = accesibil(a, b);
        if (C == 2) { fout << (ok ? 1 : 0) << '\n'; continue; }
        if (!ok) { fout << 0 << '\n'; continue; }
        long long r = prod[p[p[a]]] * putere(prod[p[b]], MOD - 2) % MOD;  //> Produsul de la bunicul lui $a$ la rădăcină, împărțit la cel de la $p_b$ la rădăcină: rămâne exact lanțul de la bunic până sub $p_b$.
        fout << r << '\n';
    }
    return 0;
}
