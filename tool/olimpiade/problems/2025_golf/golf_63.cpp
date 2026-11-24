//# Cerința 3 direct: pentru fiecare întrebare trecem prin toate insulele și verificăm pentru fiecare dacă e la stânga, respectiv la dreapta.
#include <fstream>
#include <string>
#include <vector>
using namespace std;

ifstream fin("golf.in");
ofstream fout("golf.out");

int n, m;
vector<string> A;  //> Golful; celulele vizitate le schimbăm în `2`.
struct Insula { long long marime; int cmin, cmax, lmin, lmax; };
vector<Insula> ins;
vector<int> coada;

//# Fill pornind din celula $(i, j)$: vizităm toată insula și îi aflăm mărimea și marginile.
void fill(int i, int j) {
    Insula I = {0, j, j, i, i};
    coada.clear();
    coada.push_back(i * m + j);  //> O celulă e ținută ca un singur număr, linie $dot m$ + coloană.
    A[i][j] = '2';  //> Marcată ca vizitată imediat ce intră în coadă, ca să nu intre de două ori.
    for (size_t k = 0; k < coada.size(); k++) {  //> Coada crește cât timp o parcurgem.
        int x = coada[k] / m, y = coada[k] % m;
        I.marime++;
        I.cmin = min(I.cmin, y); I.cmax = max(I.cmax, y);  //> Marginile insulei.
        I.lmin = min(I.lmin, x); I.lmax = max(I.lmax, x);
        int dx[4] = {-1, 1, 0, 0}, dy[4] = {0, 0, -1, 1};
        for (int d = 0; d < 4; d++) {
            int a = x + dx[d], b = y + dy[d];
            if (a >= 0 && a < n && b >= 0 && b < m && A[a][b] == '1') {  //> Pământ nevizitat.
                A[a][b] = '2';
                coada.push_back(a * m + b);
            }
        }
    }
    ins.push_back(I);
}

int main() {
    int T;
    fin >> T >> n >> m;
    A.resize(n);
    long long E = 0;
    for (int i = 0; i < n; i++) {
        fin >> A[i];
        for (char c : A[i]) if (c == '1') E++;
    }
    if (T == 1) { fout << E; return 0; }  //> Cerința 1, ca înainte.
    for (int i = 0; i < n; i++)
        for (int j = 0; j < m; j++)
            if (A[i][j] == '1') fill(i, j);  //> Pământ nevizitat: o insulă nouă.
    if (T == 2) {
        long long mx = 0, cate = 0;
        for (auto &I : ins) {
            if (I.marime > mx) { mx = I.marime; cate = 1; }  //> Un maxim nou.
            else if (I.marime == mx) cate++;  //> Încă o insulă la fel de mare.
        }
        fout << cate;  //> 0 dacă nu există nicio insulă.
        return 0;
    }
    int Q;
    fin >> Q;
    for (int q = 0; q < Q; q++) {
        char t;
        int p;
        fin >> t >> p;
        p--;  //> În program coloanele și liniile încep de la 0.
        long long a = 0, b = 0;
        for (auto &I : ins) {  //> Toate insulele, la fiecare întrebare.
            int mn = (t == 'C') ? I.cmin : I.lmin, mx = (t == 'C') ? I.cmax : I.lmax;
            if (mx < p) a += I.marime;  //> Toată insula e înainte de $p$.
            else if (mn > p) b += I.marime;  //> Toată insula e după $p$.
        }
        fout << a * b << '\n';
    }
    return 0;
}
