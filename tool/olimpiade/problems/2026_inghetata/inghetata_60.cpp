//# Cerința 1 cu forța brută: pentru fiecare elev întindem grupul la stânga și la dreapta cât timp vecinii îi divid coeficientul.
#include <fstream>
using namespace std;

ifstream fin("inghetata.in");
ofstream fout("inghetata.out");

int N;
long long A[200005];

int main() {
    int C;
    fin >> C >> N;
    for (int i = 1; i <= N; i++) fin >> A[i];
    if (C != 1) return 0;  //> Această sursă rezolvă doar cerința 1.
    int best = 0, bestLung = 0;  //> Elevul cu grupul cel mai mare și mărimea grupului.
    for (int i = 1; i <= N; i++) {
        int st = i, dr = i;  //> Grupul $[s t, d r]$ începe cu elevul însuși.
        while (st > 1 && A[i] % A[st - 1] == 0) st--;  //> Vecinul din stânga are coeficientul divizor al lui $A_i$: intră în grup.
        while (dr < N && A[i] % A[dr + 1] == 0) dr++;  //> La fel spre dreapta.
        if (dr - st + 1 > bestLung) {  //> Un grup strict mai mare (enunțul garantează că maximul e unic).
            bestLung = dr - st + 1;
            best = i;
        }
    }
    fout << best;
    return 0;
}
