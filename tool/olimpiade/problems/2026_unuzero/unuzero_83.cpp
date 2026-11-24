//# Când matricea finală e mică ($M dot K <= 1000$, $N <= 1000$), o construim de-a binelea și numărăm grupurile cu algoritmul de umplere (fill), cu o coadă. Cazul $M = 1$ rămâne cel din sursa de 72 de puncte.
#include <fstream>
using namespace std;

ifstream fin("unuzero.in");
ofstream fout("unuzero.out");

long long M, N, K, Q;
long long P[100005];
bool a[1002][1002];  //> Matricea finală, cu linii și coloane de la 1. Bordura (linia 0, coloana 0 etc.) rămâne 0.
int coadaL[1000005], coadaC[1000005];  //> Coada pentru fill: linia și coloana fiecărei celule.

int main() {
    fin >> M >> N >> K >> Q;
    for (int i = 0; i < Q; i++) fin >> P[i];
    if (M == 1) {  //> Ca în sursa de 72 de puncte.
        long long grupuri = 0;
        for (int i = 0; i < Q; i++)
            if (i == 0 || P[i] != P[i - 1] + 1) grupuri++;
        fout << grupuri;
        return 0;
    }
    if (M * K > 1000 || N > 1000) {  //> Matricea nu încape: această sursă nu știe.
        fout << 0;
        return 0;
    }
//# Poziția $p$ (numerotată de la 1, pe linii) e în linia $(p - 1) / N + 1$ și coloana $(p - 1) mod N + 1$. Copia numărul $j$ (de la 0) e deplasată în jos cu $j dot M$ linii.
    for (int i = 0; i < Q; i++) {
        int l = (P[i] - 1) / N + 1;  //> Linia în matricea inițială.
        int c = (P[i] - 1) % N + 1;  //> Coloana.
        for (int j = 0; j < K; j++)  //> Aceeași celulă în fiecare copie.
            a[l + j * M][c] = true;
    }
    int R = M * K;  //> Numărul de linii al matricei finale.
    int dl[4] = {-1, 1, 0, 0}, dc[4] = {0, 0, -1, 1};  //> Cei patru vecini: sus, jos, stânga, dreapta.
    long long grupuri = 0;
    for (int i = 1; i <= R; i++)
        for (int j = 1; j <= N; j++) {
            if (!a[i][j]) continue;  //> Un $0$ sau un $1$ deja vizitat (îl ștergem când îl vizităm).
            grupuri++;  //> Un $1$ nevizitat începe un grup nou.
            int prim = 0, ultim = 0;  //> Coada: elementele de la `prim` la `ultim - 1`.
            coadaL[ultim] = i; coadaC[ultim] = j; ultim++;
            a[i][j] = false;  //> Îl marcăm vizitat punând $0$, ca să nu-l mai numărăm.
            while (prim < ultim) {  //> Cât timp mai sunt celule de extins.
                int l = coadaL[prim], c = coadaC[prim]; prim++;
                for (int d = 0; d < 4; d++) {
                    int nl = l + dl[d], nc = c + dc[d];  //> Vecinul în direcția $d$.
                    if (a[nl][nc]) {  //> Bordura de zerouri ne scutește de verificarea marginilor.
                        a[nl][nc] = false;
                        coadaL[ultim] = nl; coadaC[ultim] = nc; ultim++;
                    }
                }
            }
        }
    fout << grupuri;
    return 0;
}
