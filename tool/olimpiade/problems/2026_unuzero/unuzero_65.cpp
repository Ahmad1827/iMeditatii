//# Subtaskul 1: o singură linie și doar doi de $1$. Sunt un singur grup dacă stau unul lângă altul, altfel două.
#include <fstream>
using namespace std;

ifstream fin("unuzero.in");
ofstream fout("unuzero.out");

int main() {
    long long M, N, K, Q;
    fin >> M >> N >> K >> Q;  //> Prima linie. Aici $M = 1$, $K = 1$, $Q = 2$.
    long long p1, p2;
    fin >> p1 >> p2;  //> Pozițiile celor doi de $1$, în ordine crescătoare.
    if (p2 == p1 + 1)  //> Pe o singură linie, pozițiile consecutive sunt celule vecine.
        fout << 1;  //> Un singur grup.
    else
        fout << 2;  //> Între ei e cel puțin un $0$: două grupuri.
    return 0;
}
