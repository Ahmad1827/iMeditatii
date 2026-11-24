//# Sursa de 76 de puncte, plus cazul $p_b = 1$ (subtaskul 6), rezolvat în $O(1)$ cu un produs pe drumul spre rădăcină, fără împărțiri.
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
long long sus[200005];  //> Produsul valorilor $"fii" - 1$ pe lanțul de la $x$ în sus, fără rădăcină.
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
    for (int i = 2; i <= N; i++) {  //> $p_i < i$, deci părintele e calculat înaintea fiului.
        adanc[i] = adanc[p[i]] + 1;
        nr1[i] = nr1[p[i]] + (fii[i] == 1);
        sus[i] = (p[i] == 1 ? 1 : sus[p[i]]) * (fii[i] - 1) % MOD;  //> Produsul părintelui (1 dacă părintele e rădăcina), înmulțit cu factorul lui $i$. Poate deveni 0, dar asta se întâmplă doar pe lanțurile pe care oricum nu se poate ajunge.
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
        if (p[b] == 1) {  //> Subtaskul 6: lanțul merge de la bunicul lui $a$ până la fiul rădăcinii…
            fout << (p[p[a]] == 1 ? 1 : sus[p[p[a]]]) << '\n';  //> …deci e chiar `sus` al bunicului. Dacă bunicul e rădăcina, lanțul e gol și produsul e 1.
            continue;
        }
        long long r = 1;
        for (int x = p[p[a]]; x != p[b]; x = p[x])  //> De la bunicul lui $a$ în sus, până sub $p_b$.
            r = r * (fii[x] - 1) % MOD;  //> La fiecare mutare intermediară alegem unul din ceilalți $"fii" - 1$ fii.
        fout << r << '\n';
    }
    return 0;
}
