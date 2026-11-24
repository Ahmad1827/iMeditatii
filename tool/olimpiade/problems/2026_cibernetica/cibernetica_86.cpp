//# Sursa de 71 de puncte, plus un caz separat pentru șirurile cu valori doar $1$ și $2$ (subtaskurile 4 și 8), unde $N$ poate fi $10^6$. Acolo căutăm binar, pentru fiecare $i$, primul $j$ bun.
#include <fstream>
using namespace std;

ifstream fin("cibernetica.in");
ofstream fout("cibernetica.out");

const int VMAX = 1000000;
int a[1000005];
int f[VMAX + 1];
int s[1000005];  //> `s[p]` = câți de $2$ sunt printre $a_1, dots, a_p$ (sume parțiale).
long long C, N, K;

//# Pentru șirurile de $1$ și $2$: o funcție care spune dacă fereastra $(i, j)$ e bună, în $O(1)$, cu sumele parțiale.
bool buna(int i, int j) {
    long long doi = s[j] - s[i - 1];  //> Câți de $2$ sunt în fereastră.
    long long unu = (j - i + 1) - doi;  //> Restul elementelor sunt $1$.
    if (C == 1) return doi >= K || unu >= K;  //> Suspectă: una din cele două valori apare de cel puțin $K$ ori.
    return (doi > 0) + (unu > 0) >= K;  //> Legitimă: numărul de valori distincte (0, 1 sau 2) e cel puțin $K$. `(doi > 0)` valorează 1 dacă e adevărat, 0 altfel.
}

int main() {
    fin >> C >> N >> K;
    bool doarUnuDoi = true;  //> Aflăm dacă suntem în subtaskul 4 sau 8.
    for (int i = 1; i <= N; i++) {
        fin >> a[i];
        if (a[i] > 2) doarUnuDoi = false;  //> O valoare mai mare decât 2, deci nu e cazul special.
        s[i] = s[i - 1] + (a[i] == 2);  //> Suma parțială: cea dinainte, plus 1 dacă $a_i = 2$.
    }
    if (K == 1) {
        fout << N * (N + 1) / 2;
        return 0;
    }
    long long ans = 0;
//# Observația care permite căutarea binară: dacă $(i, j)$ e bună, atunci și $(i, j + 1)$ e bună, pentru că o fereastră mai lungă are frecvențele cel puțin la fel de mari și cel puțin la fel de multe valori. Deci, pentru $i$ fixat, ferestrele bune sunt exact $(i, j_0), (i, j_0 + 1), dots, (i, N)$: $N - j_0 + 1$ ferestre.
    if (doarUnuDoi) {
        for (int i = 1; i <= N; i++) {  //> Pentru fiecare capăt stâng…
            int st = i, dr = N, j0 = N + 1;  //> …căutăm $j_0$ în $[i, N]$. $j_0 = N + 1$ înseamnă „nicio fereastră bună”.
            while (st <= dr) {  //> Căutarea binară clasică.
                int mij = (st + dr) / 2;
                if (buna(i, mij)) {  //> $(i, "mij")$ e bună: răspunsul e $"mij"$ sau mai la stânga.
                    j0 = mij;
                    dr = mij - 1;
                } else {
                    st = mij + 1;  //> Nu e bună: trebuie mai la dreapta.
                }
            }
            ans += N - j0 + 1;  //> Ferestrele $(i, j_0), dots, (i, N)$. Dacă $j_0 = N + 1$, adunăm 0.
        }
        fout << ans;
        return 0;
    }
//# Altfel, exact sursa de 71 de puncte.
    for (int i = 1; i <= N; i++) {
        int X = 0;
        for (int j = i; j <= N; j++) {
            f[a[j]]++;
            if (C == 1 && f[a[j]] == K) X++;
            if (C == 2 && f[a[j]] == 1) X++;
            if (C == 1 && X > 0) ans++;
            if (C == 2 && X >= K) ans++;
        }
        for (int j = i; j <= N; j++) f[a[j]] = 0;
    }
    fout << ans;
    return 0;
}
