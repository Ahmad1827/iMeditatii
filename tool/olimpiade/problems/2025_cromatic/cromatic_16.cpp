//# Cerința 1: $"NSC" = 0$ dacă două valori sunt egale, altfel $2^(n-1)$ (demonstrația e în ghid).
#include <fstream>
#include <vector>
#include <algorithm>
using namespace std;

ifstream fin("cromatic.in");
ofstream fout("cromatic.out");

const long long MOD = 1000000007;

int main() {
    int c, n;
    fin >> c >> n;
    if (c != 1) return 0;  //> Doar cerința 1.
    vector<long long> a(n);
    for (auto &x : a) fin >> x;
    sort(a.begin(), a.end());  //> După sortare, valorile egale ajung alăturate.
    for (int i = 1; i < n; i++)
        if (a[i] == a[i - 1]) { fout << 0; return 0; }  //> O valoare repetată: niciun șir cromatic.
    long long r = 1;
    for (int i = 1; i < n; i++) r = r * 2 % MOD;  //> $2^(n - 1) mod (10^9 + 7)$.
    fout << r;
    return 0;
}
