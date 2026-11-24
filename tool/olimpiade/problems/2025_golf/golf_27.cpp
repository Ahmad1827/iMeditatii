//# Cerința 1: numărăm caracterele `1`. Nu trebuie să ținem matricea.
#include <fstream>
#include <string>
using namespace std;

ifstream fin("golf.in");
ofstream fout("golf.out");

int main() {
    int T, n, m;
    fin >> T >> n >> m;
    long long E = 0;  //> Câte celule cu pământ am văzut.
    for (int i = 0; i < n; i++) {
        string linie;
        fin >> linie;  //> O linie a matricei, fără spații: un singur cuvânt de $m$ caractere.
        for (char c : linie)
            if (c == '1') E++;
    }
    if (T == 1) fout << E;
    return 0;
}
