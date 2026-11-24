//# Plus subtaskul 4 (un singur vârf, urcare apoi coborâre), tot cu o formulă.
#include <fstream>
#include <vector>
using namespace std;

ifstream fin("santinele.in");
ofstream fout("santinele.out");

int C, N, K;
vector<int> h;  //> Înălțimile, de la 1.

int main() {
    fin >> C >> N >> K;
    h.assign(N + 2, 0);
    for (int i = 1; i <= N; i++) fin >> h[i];
//# Cerința 1. Santinela care veghează primul vârf stă la distanță cel mult $K$, deci printre primele $K + 1$ vârfuri. Ca să-l vegheze pe primul, ea trebuie să fie cel puțin la fel de înaltă ca toate vârfurile până la ea. Cel mai bine e *cel mai din dreapta maxim* dintre primele $K + 1$: veghează tot până la el și ajunge cel mai departe spre dreapta.
    if (C == 1) {
        int m = 1;
        for (int i = 2; i <= K + 1 && i <= N; i++)
            if (h[i] >= h[m]) m = i;  //> `>=`: la egalitate, îl păstrăm pe cel mai din dreapta.
        int dr = m;
        while (dr + 1 <= N && dr + 1 - m <= K && h[dr + 1] <= h[m]) dr++;  //> Spre dreapta: cât timp e la distanță cel mult $K$ și nu e mai înalt.
        fout << dr;  //> Sunt vegheate vârfurile $1..d r$.
        return 0;
    }
    if (N % 2 == 0 && K == N / 2) {  //> Subtaskul 2: o santinelă din mijloc veghează tot, dacă e pe cel mai înalt vârf.
        int H = 0;
        for (int i = 1; i <= N; i++) if (h[i] > H) H = h[i];
        if (h[N / 2] == H || h[N / 2 + 1] == H) fout << 1;  //> De pe poziția $N / 2$ sau $N / 2 + 1$ ajunge la ambele capete.
        else fout << 2;  //> Altfel două: una pentru prima jumătate, una pentru a doua.
        return 0;
    }
    bool cresc = true;
    for (int i = 2; i <= N; i++) if (h[i] <= h[i - 1]) cresc = false;
    if (cresc) {  //> Subtaskul 3: o santinelă nu vede nimic la dreapta (toate sunt mai înalte), dar vede $K$ vârfuri la stânga. Fiecare acoperă $K + 1$ vârfuri.
        fout << (N + K) / (K + 1);  //> $ceil(N / (K + 1))$, scris cu împărțire întreagă.
        return 0;
    }
    int p = 1;
    for (int i = 2; i <= N; i++) if (h[i] > h[p]) p = i;  //> Vârful cel mai înalt.
    bool munte = true;
    for (int i = 2; i <= p; i++) if (h[i] <= h[i - 1]) munte = false;
    for (int i = p + 1; i <= N; i++) if (h[i] >= h[i - 1]) munte = false;
    if (munte) {  //> Subtaskul 4: urcă strict până la $p$, apoi coboară strict. Partea crescătoare $1..p$ cere $ceil(p / (K + 1))$ santinele, ultima pe vârful $p$. Aceasta veghează și $K$ vârfuri din coborâre; restul de $N - p - K$ cer încă $ceil((N - p - K) / (K + 1))$.
        int rest = N - p - K;
        fout << (p + K) / (K + 1) + (rest > 0 ? (rest + K) / (K + 1) : 0);
        return 0;
    }
    return 0;
}
