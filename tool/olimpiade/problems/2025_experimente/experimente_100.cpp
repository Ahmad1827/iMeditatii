//# Soluția completă: șoarecii rămași sunt o mulțime de intervale disjuncte pe $0..N-1$, ținute într-un `set`. Golul unui experiment taie din această mulțime. Intervalele dinăuntrul golului dispar de tot, iar cel mult două (cele de la marginile golului) rămân cu o bucată.
#include <fstream>
#include <set>
using namespace std;

ifstream fin("experimente.in");
ofstream fout("experimente.out");

set<pair<long long, long long>> iv;  //> Intervale $[l, r]$, sortate după $l$.
long long R;  //> Suma lungimilor: câți șoareci au rămas.

void taie(long long a, long long b) {  //> Scoate $[a, b]$ din mulțime.
    if (a > b) return;
    auto it = iv.lower_bound({a, -1});  //> Primul interval care începe la $a$ sau după.
    if (it != iv.begin() && prev(it)->second >= a) --it;  //> Și cel dinaintea lui, dacă ajunge până în gol.
    while (it != iv.end() && it->first <= b) {  //> Toate intervalele care se suprapun cu golul.
        long long l = it->first, r = it->second;
        it = iv.erase(it);  //> Îl scoatem întreg…
        R -= r - l + 1;
        if (l < a) { iv.insert({l, a - 1}); R += a - l; }  //> …și punem înapoi partea din stânga golului…
        if (r > b) { iv.insert({b + 1, r}); R += r - b; }  //> …și pe cea din dreapta.
    }
}

int main() {
    long long N, M;
    fin >> N >> M;
    iv.insert({0, N - 1});  //> La început: toți șoarecii.
    R = N;
    for (int i = 0; i < M; i++) {
        long long A, B;
        fin >> A >> B;
        long long S = (i == 0) ? A : (R + A) % N;
        long long F = (i == 0) ? B : (R + B) % N;
        if (S <= F) { taie(0, S - 1); taie(F + 1, N - 1); }
        else taie(F + 1, S - 1);
        fout << R << '\n';
    }
    return 0;
}
