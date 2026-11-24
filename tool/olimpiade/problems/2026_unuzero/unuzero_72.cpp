//# O singură linie ($M = 1$), oricât de lungă, oricâte copii. Un grup-1 e o secvență de poziții consecutive. Copiile puse una sub alta nu schimbă nimic: fiecare $1$ are dedesubt un $1$ (aceeași coloană a copiei următoare), deci fiecare secvență se lipește de copia ei într-o singură „coloană” de grupuri.
#include <fstream>
using namespace std;

ifstream fin("unuzero.in");
ofstream fout("unuzero.out");

int main() {
    long long M, N, K, Q;
    fin >> M >> N >> K >> Q;
    long long grupuri = 0, prev = -5;  //> `prev` = poziția precedentă; $-5$ ca primul $1$ să nu pară lipit de ceva.
    for (long long i = 0; i < Q; i++) {
        long long p;
        fin >> p;
        if (p != prev + 1)  //> Nu continuă secvența precedentă…
            grupuri++;  //> …deci începe un grup nou.
        prev = p;
    }
    fout << grupuri;  //> $Q$ minus numărul de perechi de poziții consecutive.
    return 0;
}
