//# Formulele din subtaskurile 1–3. Toate se sprijină pe faptul că diagonalele secundare (cele cu $i + j$ constant) se vizitează în ordine, iar pe fiecare putem lua oricât dintr-o bucată continuă, dar cel puțin un birou.
#include <fstream>
#include <vector>
using namespace std;

ifstream fin("birocratie.in");
ofstream fout("birocratie.out");

int main() {
    int N;
    fin >> N;
    vector<vector<long long>> B(N + 1, vector<long long>(N + 1));
    bool pozitive = true, egale = true, peDiag = true;
    for (int i = 1; i <= N; i++)
        for (int j = 1; j <= N; j++) {
            fin >> B[i][j];
            if (B[i][j] <= 0) pozitive = false;
            if (B[i][j] != B[1][1]) egale = false;
        }
    for (int i = 1; i <= N; i++)
        for (int j = 2; j <= N; j++)
            if (i + 1 <= N && B[i + 1][j - 1] != B[i][j]) peDiag = false;  //> Vecinul de pe aceeași diagonală secundară.
    if (pozitive) {  //> Subtaskul 1: tot.
        long long s = 0;
        for (int i = 1; i <= N; i++) for (int j = 1; j <= N; j++) s += B[i][j];
        fout << s;
        return 0;
    }
    if (egale) {  //> Subtaskul 2: totul negativ și egal. Cât mai puține birouri: un birou pe fiecare din cele $2N - 1$ diagonale.
        fout << (2LL * N - 1) * B[1][1];
        return 0;
    }
    if (peDiag) {  //> Subtaskul 3: o diagonală pozitivă se ia toată, una negativă (sau 0) cu un singur birou.
        long long s = 0;
        for (int d = 2; d <= 2 * N; d++) {
            int i = d - 1 < N ? d - 1 : N, j = d - i;  //> Un birou de pe diagonala $i + j = d$.
            long long v = B[i][j];
            int lung = (d <= N + 1) ? d - 1 : 2 * N + 1 - d;  //> Câte birouri are diagonala.
            s += (v > 0) ? v * lung : v;
        }
        fout << s;
        return 0;
    }
    return 0;
}
