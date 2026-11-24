//# Toate valorile pozitive: vrem să trecem prin toate birourile. Se poate: pe fiecare diagonală secundară mergem oblic de la un capăt la celălalt, apoi trecem pe următoarea (șerpuind). Răspunsul e suma tuturor elementelor.
#include <fstream>
using namespace std;

ifstream fin("birocratie.in");
ofstream fout("birocratie.out");

int main() {
    int N;
    fin >> N;
    long long s = 0;
    for (int i = 0; i < N * N; i++) {
        long long x;
        fin >> x;
        s += x;
    }
    fout << s;
    return 0;
}
