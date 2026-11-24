//# Sursa de 57 de puncte, plus subtaskul 5, cu programare dinamică.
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
//# Subtaskul 5: programare dinamică. Întâi aflăm, pentru fiecare vârf $i$, intervalul $[s t_i, d r_i]$ vegheat de o santinelă pusă pe el. Apoi `v[j]` = numărul minim de santinele care veghează vârfurile $1..j$: vârful $j$ e vegheat de o santinelă $i$ cu $s t_i <= j <= d r_i$, iar înainte de $s t_i$ totul trebuie vegheat cu `v[st_i - 1]` santinele.
    if (N <= 3000) {
        vector<int> st(N + 1), dr(N + 1);
        for (int i = 1; i <= N; i++) {
            st[i] = dr[i] = i;
            while (st[i] - 1 >= 1 && i - (st[i] - 1) <= K && h[st[i] - 1] <= h[i]) st[i]--;  //> Cât veghează spre stânga: cel mult $K$ vârfuri, niciunul mai înalt.
            while (dr[i] + 1 <= N && dr[i] + 1 - i <= K && h[dr[i] + 1] <= h[i]) dr[i]++;  //> La fel spre dreapta.
        }
        vector<int> v(N + 1, 1 << 30);
        v[0] = 0;
        for (int j = 1; j <= N; j++)  //> În ordinea lui $j$: `v[st_i - 1]` cu $s t_i - 1 < j$ e deja calculat.
            for (int i = (j - K > 1 ? j - K : 1); i <= j + K && i <= N; i++)  //> Doar santinelele la distanță cel mult $K$ îl pot vegea pe $j$.
                if (st[i] <= j && j <= dr[i] && v[st[i] - 1] + 1 < v[j])
                    v[j] = v[st[i] - 1] + 1;
        fout << v[N];
        return 0;
    }
    return 0;
}
