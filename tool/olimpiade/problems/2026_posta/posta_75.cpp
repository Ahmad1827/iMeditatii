//# Aceeași citire. Ideea nouă: $x$ trebuie să dividă $k$ (diferența aleasă mai jos), deci e de ajuns să încercăm divizorii lui $k$, care sunt puțini.
#include <fstream>
using namespace std;

ifstream fin("posta.in");
ofstream fout("posta.out");

int n;
long long a[100005];  //> Ca înainte: numerele pot trece de limita lui `int`.

//# O funcție care spune dacă un $x$ dat vizitează toate casele. O apelăm de mai multe ori, așa că o scriem separat.
bool bun(long long x) {  //> Primește candidatul, întoarce `true` sau `false`.
    for (int i = 1; i <= n; i++)  //> Toate casele, pe rând.
        if ((a[i] - 1) % x != 0)  //> Casa $a_i$ e ratată…
            return false;  //> …deci $x$ nu e bun; ieșim imediat.
    return true;  //> Nicio casă ratată.
}

int main() {
    fin >> n;
    for (int i = 1; i <= n; i++)
        fin >> a[i];
    long long k = (a[1] == 1) ? a[2] - 1 : a[1] - 1;  //> Aceeași diferență ca în soluția de 65 de puncte, scrisă cu operatorul `? :`.
//# Divizorii vin în perechi: dacă $d$ îl divide pe $k$, îl divide și $k / d$, iar unul din cei doi e cel mult $sqrt(k)$. Deci mergem cu $d$ doar până la $sqrt(k)$ și luăm fiecare pereche dintr-odată.
    long long best = 1;  //> Răspunsul găsit până acum. $1$ e mereu bun, deci pornim de la el.
    for (long long d = 1; d * d <= k; d++) {  //> `d * d <= k` înseamnă $d <= sqrt(k)$, fără numere reale (`sqrt` cu `double` poate greși la numere mari).
        if (k % d != 0) continue;  //> $d$ nu e divizor, trecem mai departe.
        if (d > best && bun(d)) best = d;  //> Divizorul mic. Îl verificăm doar dacă ar îmbunătăți răspunsul.
        long long e = k / d;  //> Perechea lui $d$, divizorul mare.
        if (e > best && bun(e)) best = e;  //> La fel pentru divizorul mare.
    }
    fout << best;  //> Cel mai mare divizor al lui $k$ care vizitează toate casele.
    return 0;
}
