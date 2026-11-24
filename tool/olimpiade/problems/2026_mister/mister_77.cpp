//# Sursa de 65 de puncte, plus cazul $K = N$. Atunci rândul 7 al algoritmului nu se execută niciodată ($i - K >= 1$ ar cere $i > N$), deci coada e doar o stivă: nimic nu iese prin față.
#include <fstream>
using namespace std;

ifstream fin("mister.in");
ofstream fout("mister.out");

int N, K;
int A[200005], B[200005], T[200005], R[200005];
int D[200005];  //> Stiva, cu poziții: $D_0, dots, D_"spate"$.

void ruleaza() {  //> Algoritmul din enunț, ca în sursa de 15 puncte.
    int x = 0, y = -1;
    for (int i = 1; i <= N; i++) {
        while (x <= y && A[i] > T[y]) y--;
        if (x <= y && i - K >= 1 && T[x] == A[i - K]) x++;
        y++;
        T[y] = A[i];
        R[i] = y - x + 1;
    }
}

int main() {
    fin >> N >> K;
    for (int i = 1; i <= N; i++) fin >> B[i];
    bool toti1 = true;  //> Subtaskul 2: toate valorile din $B$ sunt 1?
    for (int i = 1; i <= N; i++) if (B[i] != 1) toti1 = false;
    if (toti1) {
//# Un șir strict crescător: fiecare $A_i$ e mai mare decât tot ce e în coadă, deci rândurile 4–6 o golesc complet, iar după adăugare rămâne un singur element. $B_i = 1$ la fiecare pas.
        for (int i = 1; i <= N; i++) fout << i << ' ';  //> $A = (1, 2, dots, N)$, toate între 1 și $N$.
        return 0;
    }
    if (N == 4) {  //> Căutarea din sursa de 15 puncte.
        for (int cod = 0; cod < 256; cod++) {
            int c = cod;
            for (int i = 1; i <= 4; i++) { A[i] = c % 4 + 1; c /= 4; }
            ruleaza();
            bool bun = true;
            for (int i = 1; i <= N; i++) if (R[i] != B[i]) bun = false;
            if (bun) {
                for (int i = 1; i <= N; i++) fout << A[i] << ' ';
                return 0;
            }
        }
    }
//# Cazul $K = N$. Simulăm stiva pe poziții și o facem să aibă exact $B_i$ elemente după fiecare pas. Valorile le dăm când elementele ies: cele scoase de un element nou primesc valori mici, în ordinea scoaterii; cele rămase la sfârșit primesc valori mari.
    int spate = -1;  //> Stiva e goală.
    int mic = 1, mare = N;  //> Următoarea valoare mică și următoarea valoare mare de dat.
    for (int i = 1; i <= N; i++) {
        while (spate + 1 > B[i] - 1) {  //> Prea multe: după ce îl adăugăm pe $i$ trebuie să fie exact $B_i$.
            A[D[spate]] = mic++;  //> E scos de $A_i$, deci trebuie să fie mai mic decât $A_i$: primește o valoare mică.
            spate--;
        }
        D[++spate] = i;  //> $i$ intră în stivă.
    }
    for (int j = 0; j <= spate; j++)  //> Cele rămase, de la bază spre vârf…
        A[D[j]] = mare--;  //> …primesc valori mari, descrescătoare: niciunul nu îl scoate pe cel de sub el.
    for (int i = 1; i <= N; i++) fout << A[i] << ' ';
    return 0;
}
