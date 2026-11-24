//# Soluția completă nu mai ține minte casele: fiecare casă se citește, se folosește o dată și se uită.
#include <fstream>
using namespace std;

ifstream fin("posta.in");
ofstream fout("posta.out");

//# Algoritmul lui Euclid: $"cmmdc"(a, b) = "cmmdc"(b, a mod b)$, până când al doilea număr devine $0$. Atunci primul e cmmdc-ul.
long long cmmdc(long long a, long long b) {  //> Numerele sunt până la $10^18$, deci `long long`.
    while (b != 0) {  //> Cât timp mai avem ce împărți.
        long long r = a % b;  //> Restul împărțirii.
        a = b;  //> Perechea $(a, b)$ devine $(b, r)$…
        b = r;  //> …și are același cmmdc.
    }
    return a;  //> $"cmmdc"(a, 0) = a$.
}

int main() {
    int n;
    fin >> n;
    long long g = 0;  //> cmmdc-ul diferențelor citite până acum. Pornim de la $0$, pentru că $"cmmdc"(0, v) = v$.
    for (int i = 1; i <= n; i++) {  //> Câte o casă pe rând.
        long long a;
        fin >> a;  //> Numărul casei.
        g = cmmdc(g, a - 1);  //> Adăugăm diferența ei față de casa $1$. Dacă $a = 1$, diferența e $0$ și $g$ nu se schimbă.
    }
    fout << g;  //> Cel mai mare $x$ care divide toate diferențele $a_i - 1$.
    return 0;
}
