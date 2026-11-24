//# Two pointers. Pentru fiecare $i$, fie $j(i)$ cel mai mic capăt drept cu $(i, j(i))$ bună. Când trecem de la $i$ la $i + 1$, scoatem un element din stânga; fereastra $(i + 1, j)$ e inclusă în $(i, j)$, deci dacă $(i + 1, j)$ e bună, era bună și $(i, j)$. Rezultă $j(i + 1) >= j(i)$: capătul drept nu se întoarce niciodată. Ambii indici fac cel mult $N$ pași, deci totul e $O(N)$.
#include <fstream>
using namespace std;

ifstream fin("cibernetica.in");
ofstream fout("cibernetica.out");

const int VMAX = 1000000;
int a[1000005];
int f[VMAX + 1];  //> Frecvențele în fereastra curentă $[i, j]$.

int main() {
    int C;
    long long N, K;
    fin >> C >> N >> K;
    for (int i = 1; i <= N; i++) fin >> a[i];
    long long ans = 0;
    long long X = 0;  //> Ca în sursa de 71: $C = 1$, câte valori au frecvența $>= K$; $C = 2$, câte valori distincte.
    int j = 0;  //> Fereastra curentă e $[i, j]$; la început e goală ($j = i - 1 = 0$).
//# Pentru fiecare $i$, întâi lărgim fereastra la dreapta până devine bună (sau până la capătul șirului). Apoi numărăm ferestrele care încep la $i$ și scoatem $a_i$ înainte de pasul următor.
    for (int i = 1; i <= N; i++) {
        while (j < N && !(C == 1 ? X > 0 : X >= K)) {  //> Cât timp fereastra nu e bună și mai avem elemente.
            j++;  //> Mutăm capătul drept…
            f[a[j]]++;  //> …și adăugăm $a_j$.
            if (C == 1 && f[a[j]] == K) X++;  //> Exact ca la sursa de 71 de puncte.
            if (C == 2 && f[a[j]] == 1) X++;
        }
        if (C == 1 ? X > 0 : X >= K)  //> Am găsit $j(i)$…
            ans += N - j + 1;  //> …deci sunt bune ferestrele $(i, j), (i, j + 1), dots, (i, N)$.
        if (C == 1 && f[a[i]] == K) X--;  //> Scoatem $a_i$. Dacă frecvența lui era exact $K$, scade sub $K$ și valoarea nu mai e „suspectă”.
        if (C == 2 && f[a[i]] == 1) X--;  //> Dacă era singura apariție, valoarea dispare din fereastră.
        f[a[i]]--;  //> Actualizăm frecvența. $a_i$ e sigur în fereastră, pentru că $j >= i$ (vezi observația de mai sus).
    }
    fout << ans;
    return 0;
}
