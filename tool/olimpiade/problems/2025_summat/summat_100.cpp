//# Soluția completă. Valorile se schimbă rar: valoarea $v$ începe pe poziția $2^(v-1)$ a șirului, deci pe linia $x_v = (2^(v-1) - 1) / N + 1$. Sunt cel mult $approx 55$ de astfel de linii. Pe celelalte linii toate elementele sunt egale, deci o întreagă bandă de linii fără schimbări are suma (linii) $times$ (coloane) $times$ valoare.
#include <fstream>
#include <vector>
#include <algorithm>
using namespace std;

ifstream fin("summat.in");
ofstream fout("summat.out");

long long N;

long long Sum(long long k) {  //> Suma primilor $k$ termeni, ca în sursa de 68 de puncte.
    long long s = 0, folositi = 0, lung = 1;
    for (long long v = 1; folositi < k; v++, lung *= 2) {
        long long iau = (k - folositi < lung) ? k - folositi : lung;
        s += iau * v;
        folositi += iau;
    }
    return s;
}

long long valoare(long long p) {  //> Termenul de pe poziția $p$: $v$ cu $2^(v-1) <= p < 2^v$, adică numărul de cifre binare ale lui $p$.
    long long v = 0;
    while (p > 0) { p /= 2; v++; }
    return v;
}

long long linie(long long i, long long c1, long long c2) {  //> Suma elementelor de pe linia $i$, coloanele $c_1..c_2$.
    return Sum((i - 1) * N + c2) - Sum((i - 1) * N + c1 - 1);
}

int main() {
    long long M;
    int Q;
    fin >> M >> N >> Q;
    vector<long long> x;  //> Liniile pe care începe o valoare nouă.
    for (long long start = 1; start <= M * N; start *= 2)  //> Valoarea $v$ începe pe poziția $2^(v - 1)$: $1, 2, 4, 8, dots$
        x.push_back((start - 1) / N + 1);  //> Linia poziției `start`.
    for (int q = 0; q < Q; q++) {
        long long l1, c1, l2, c2;
        fin >> l1 >> c1 >> l2 >> c2;
//# Liniile „speciale” ale submatricei: $l_1$, $l_2$ și toate liniile $x_v$ dintre ele. Le calculăm cu `linie()`. Între două speciale consecutive $a < b$, liniile $a + 1, dots, b - 1$ nu conțin nicio schimbare, deci sunt pline cu aceeași valoare: cea cu care începe linia $a + 1$.
        vector<long long> sp = {l1, l2};
        for (long long r : x)
            if (r >= l1 && r <= l2) sp.push_back(r);
        sort(sp.begin(), sp.end());
        sp.erase(unique(sp.begin(), sp.end()), sp.end());  //> Fără dubluri (mai multe valori pot începe pe aceeași linie).
        long long s = 0;
        for (size_t k = 0; k < sp.size(); k++) {
            s += linie(sp[k], c1, c2);  //> Linia specială.
            if (k + 1 < sp.size() && sp[k + 1] > sp[k] + 1) {  //> O bandă de linii între ea și următoarea specială.
                long long cate = sp[k + 1] - sp[k] - 1;  //> Câte linii are banda.
                long long v = valoare(sp[k] * N + 1);  //> Primul element al liniei $"sp"_k + 1$; toată banda are această valoare.
                s += cate * (c2 - c1 + 1) * v;
            }
        }
        fout << s << '\n';
    }
    return 0;
}
