//# Pentru $K = 1$ nu trebuie să citim nici măcar șirul: răspunsul depinde doar de $N$.
#include <fstream>
using namespace std;

ifstream fin("cibernetica.in");
ofstream fout("cibernetica.out");

int main() {
    int C;
    long long N, K;  //> `long long` pentru $N$: altfel $N dot (N + 1)$ (până la $10^12$) ar depăși `int`.
    fin >> C >> N >> K;  //> Primele două linii. Valorile $a_i$ nu ne mai trebuie.
    if (K == 1) {  //> Doar acest caz îl rezolvăm aici.
        fout << N * (N + 1) / 2;  //> Toate ferestrele: $N$ cu lungimea 1, $N - 1$ cu lungimea 2, …, una cu lungimea $N$.
    } else {
        fout << 0;  //> Pentru restul nu știm; scriem ceva ca să existe fișierul (punctele vin doar din $K = 1$).
    }
    return 0;
}
