//# Pentru $N <= 10$ încercăm toate ordinile nivelurilor: în fiecare ordine completăm, pe rând, nivelurile care se pot completa în acel moment. Păstrăm cel mai bun rezultat.
#include <fstream>
#include <vector>
#include <algorithm>
using namespace std;

ifstream fin("aventura.in");
ofstream fout("aventura.out");

int main() {
    int T;
    fin >> T;
    for (int t = 0; t < T; t++) {
        int N;
        fin >> N;
        vector<vector<int>> l(N + 1);  //> `l[i]` = lista nivelului $i$.
        for (int i = 1; i <= N; i++) {
            int k;
            fin >> k;
            l[i].resize(k);
            for (int &x : l[i]) fin >> x;
        }
        if (N > 10) { fout << 0 << '\n'; continue; }  //> Prea multe ordini ($N!$).
        vector<int> ord(N);
        for (int i = 0; i < N; i++) ord[i] = i + 1;  //> Prima ordine: $1, 2, dots, N$ (sortată crescător, ca `next_permutation` să le treacă pe toate).
        int best = 0;
        do {
            vector<bool> gata(N + 1, false);
            int cate = 0;
            for (int i : ord) {  //> Încercăm nivelurile în această ordine.
                bool poate = true;
                for (int x : l[i]) if (!gata[x]) poate = false;  //> Toate nivelurile din listă trebuie să fie completate deja.
                if (poate) { gata[i] = true; cate++; }  //> Altfel îl sărim în această ordine.
            }
            best = max(best, cate);
        } while (next_permutation(ord.begin(), ord.end()));
        fout << best << '\n';
    }
    return 0;
}
