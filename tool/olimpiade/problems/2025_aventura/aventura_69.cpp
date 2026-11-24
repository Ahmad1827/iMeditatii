//# Nu contează în ce ordine completăm: un nivel completat nu strică nimic, doar deblochează. Deci completăm lacom orice nivel posibil, cât timp există unul. Ținem pentru fiecare nivel câte niveluri necompletate are în listă (gradul) și căutăm, la fiecare pas, un nivel necompletat cu gradul 0.
#include <fstream>
#include <vector>
using namespace std;

ifstream fin("aventura.in");
ofstream fout("aventura.out");

int main() {
    int T;
    fin >> T;
    for (int t = 0; t < T; t++) {
        int N;
        fin >> N;
        vector<int> grad(N + 1);  //> `grad[i]` = câte niveluri din lista lui $i$ nu sunt încă completate.
        vector<vector<int>> deblocheaza(N + 1);  //> `deblocheaza[x]` = nivelurile care îl au pe $x$ în listă.
        for (int i = 1; i <= N; i++) {
            int k;
            fin >> k;
            grad[i] = k;
            for (int j = 0; j < k; j++) {
                int x;
                fin >> x;
                deblocheaza[x].push_back(i);  //> Când $x$ e completat, gradul lui $i$ scade.
            }
        }
        vector<bool> gata(N + 1, false);
        int cate = 0;
        while (true) {
            int ales = -1;
            for (int i = 1; i <= N; i++)  //> Căutăm, în toată lista, un nivel care se poate completa acum.
                if (!gata[i] && grad[i] == 0) { ales = i; break; }
            if (ales == -1) break;  //> Niciunul: am terminat.
            gata[ales] = true;
            cate++;
            for (int i : deblocheaza[ales]) grad[i]--;  //> Nivelurile care îl așteptau au acum un blocaj mai puțin.
        }
        fout << cate << '\n';
    }
    return 0;
}
