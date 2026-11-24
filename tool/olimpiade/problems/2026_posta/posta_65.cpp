//# Citim casele într-un vector, pentru că fiecare valoare a lui $x$ încercată le verifică pe toate din nou.
#include <fstream>  //> `ifstream` și `ofstream`: la OJI se citește din fișier, nu de la tastatură.
using namespace std;  //> Ca să scriem `ifstream` în loc de `std::ifstream`.

ifstream fin("posta.in");  //> Fișierul de intrare, deschis o dată, global.
ofstream fout("posta.out");  //> Fișierul în care scriem răspunsul.

int n;  //> Câte case au colete.
long long a[100005];  //> Numerele caselor. `long long`: în enunț ajung la $10^18$, iar `int` ține doar până la $approx 2 dot 10^9$.

int main() {
    fin >> n;  //> Prima linie: $n$.
    for (int i = 1; i <= n; i++)  //> A doua linie: cele $n$ numere, în ordine crescătoare.
        fin >> a[i];  //> Le punem pe pozițiile $1..n$, ca în enunț.
//# Cel mai mare $x$ posibil. Casa $a$ e vizitată când $a - 1$ e un multiplu de $x$ ($0$, $x$, $2x$, …). Un multiplu *nenul* al lui $x$ e cel puțin $x$, deci $x <= a - 1$ pentru orice casă $a > 1$. Luăm cea mai mică diferență nenulă: $a_1 - 1$, sau $a_2 - 1$ dacă $a_1 = 1$ (casa $1$ e vizitată mereu, nu ne spune nimic).
    long long k;  //> Limita de sus pentru $x$.
    if (a[1] == 1)  //> Casa 1 nu impune nimic: $1 - 1 = 0$ e multiplu al oricărui $x$.
        k = a[2] - 1;  //> Șirul e strict crescător și $n >= 2$, deci $a_2 >= 2$ și $k >= 1$.
    else
        k = a[1] - 1;  //> Altfel, cea mai mică casă dă cea mai mică diferență.
//# Încercăm valorile de la $k$ în jos. Prima care merge e cea mai mare, așa că ne putem opri imediat. $x = 1$ merge mereu (Algorel trece pe la toate casele), deci bucla se termină sigur.
    for (long long x = k; x >= 1; x--) {  //> Candidatul curent, de la cel mai mare la cel mai mic.
        bool bun = true;  //> Presupunem că $x$ e bun, până găsim o casă ratată.
        for (int i = 1; i <= n && bun; i++)  //> Verificăm fiecare casă; `&& bun` oprește căutarea la prima casă ratată.
            if ((a[i] - 1) % x != 0)  //> Casa $a_i$ e vizitată doar dacă $a_i - 1$ se împarte exact la $x$.
                bun = false;  //> Casa $a_i$ e ratată, $x$ nu e bun.
        if (bun) {  //> Toate casele au fost vizitate.
            fout << x;  //> E cel mai mare, pentru că am mers de sus în jos.
            return 0;  //> Gata: nu mai încercăm valori mai mici.
        }
    }
    return 0;
}
