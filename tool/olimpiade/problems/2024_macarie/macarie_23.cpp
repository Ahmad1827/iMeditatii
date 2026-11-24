//# Valori mici: construim șirul $D$ direct. Pentru fiecare $x$ de la 1 la cea mai mare valoare, în ordine, îl adăugăm în $D$ de câte ori divide un element din $A$. Așa $D$ iese gata sortat.
#include <fstream>
#include <vector>
using namespace std;

ifstream fin("macarie.in");
ofstream fout("macarie.out");

int main() {
    int N, Q;
    fin >> N >> Q;
    vector<int> A(N);
    int mx = 0;
    for (auto &a : A) { fin >> a; if (a > mx) mx = a; }
    vector<int> D;
    for (int x = 1; x <= mx; x++)  //> Divizorii, în ordine crescătoare.
        for (int a : A)
            if (a % x == 0) D.push_back(x);  //> $x$ divide $a$: încă o apariție a lui $x$ în $D$.
    for (int q = 0; q < Q; q++) {
        long long p;
        fin >> p;
        fout << D[p - 1] << ' ';  //> Pozițiile din enunț încep de la 1.
    }
    return 0;
}
