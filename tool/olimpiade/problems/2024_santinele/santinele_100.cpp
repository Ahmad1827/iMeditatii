//# Soluția completă, greedy. Primul vârf nevegheat, $j$, trebuie vegheat de o santinelă din $[j, j + K]$. Cea mai bună alegere e cel mai din dreapta maxim din această fereastră (ca la cerința 1). O punem acolo, vedem până unde veghează spre dreapta și reluăm de la primul vârf rămas nevegheat.
#include <fstream>
#include <vector>
using namespace std;

ifstream fin("santinele.in");
ofstream fout("santinele.out");

int main() {
    int C, N, K;
    fin >> C >> N >> K;
    vector<int> h(N + 2);
    for (int i = 1; i <= N; i++) fin >> h[i];
    int j = 1, santinele = 0;  //> $j$ = primul vârf încă nevegheat.
    while (j <= N) {
        int m = j;
        for (int i = j + 1; i <= j + K && i <= N; i++)
            if (h[i] >= h[m]) m = i;  //> Cel mai din dreapta maxim din fereastra $[j, j + K]$.
        int dr = m;
        while (dr + 1 <= N && dr + 1 - m <= K && h[dr + 1] <= h[m]) dr++;  //> Cât veghează spre dreapta.
        santinele++;
        if (C == 1) { fout << dr; return 0; }  //> Cerința 1 e chiar primul pas: vârfurile $1..d r$.
        j = dr + 1;  //> Reluăm de la primul vârf nevegheat.
    }
    fout << santinele;
    return 0;
}
