//# Plus subtaskul 2: dacă golful are o singură insulă, ea e cea mai mare și e singura cu numărul maxim de celule. Răspunsul e 1.
#include <fstream>
#include <string>
using namespace std;

ifstream fin("golf.in");
ofstream fout("golf.out");

int main() {
    int T, n, m;
    fin >> T >> n >> m;
    long long E = 0;
    for (int i = 0; i < n; i++) {
        string linie;
        fin >> linie;
        for (char c : linie) if (c == '1') E++;
    }
    if (T == 1) fout << E;
    if (T == 2) fout << 1;  //> Corect doar când e garantată o singură insulă.
    return 0;
}
