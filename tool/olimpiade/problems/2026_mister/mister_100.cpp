//# Soluția completă: construim $A$ simulând chiar coada algoritmului, dar pe poziții. Valorile le dăm abia când știm ce trebuie să se întâmple cu fiecare poziție.
#include <fstream>
using namespace std;

ifstream fin("mister.in");
ofstream fout("mister.out");

int N, K;
int B[200005], A[200005];
int D[200005];  //> Coada, cu poziții: $D_"fata", dots, D_"spate"$.

int main() {
    fin >> N >> K;
    for (int i = 1; i <= N; i++) fin >> B[i];
    int fata = 0, spate = -1;  //> Coada goală, ca $x = 0$, $y = -1$ din algoritm.
    int mic = 1, mare = N;  //> Următoarea valoare mică și următoarea valoare mare de dat.
    for (int i = 1; i <= N; i++) {
        if (fata <= spate && D[fata] == i - K) {  //> Poziția din față e $i - K$: a ieșit din fereastră.
            A[D[fata]] = mare--;  //> Îi dăm o valoare mare, ca să nu fi fost scoasă din spate de nimeni înainte.
            fata++;
        }
        while (spate - fata + 1 > B[i] - 1) {  //> Prea multe elemente: după adăugarea lui $i$ trebuie să fie exact $B_i$.
            A[D[spate]] = mic++;  //> Cel din spate e scos de $A_i$, deci trebuie să fie mai mic decât $A_i$: îi dăm o valoare mică.
            spate--;
        }
        D[++spate] = i;  //> Poziția $i$ intră în spate.
    }
    for (int j = fata; j <= spate; j++)  //> Cele rămase la sfârșit, din față spre spate…
        A[D[j]] = mare--;  //> …primesc valori mari, descrescătoare.
    for (int i = 1; i <= N; i++) fout << A[i] << ' ';
    return 0;
}
