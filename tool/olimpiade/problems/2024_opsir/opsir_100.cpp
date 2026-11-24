//# Soluția completă. Ștergerile se pot face toate la început, iar sortările sunt pe bucăți disjuncte ale lui $T$. Împărțim $S$ în secvențe crescătoare maximale. Fiecare trebuie să iasă dintr-o bucată consecutivă a lui $T$ (sortată, apoi cu literele în plus șterse). Luăm bucățile lacom: pentru fiecare secvență a lui $S$, cel mai scurt prefix rămas din $T$ care are destule litere de fiecare fel.
#include <fstream>
#include <string>
using namespace std;

ifstream fin("opsir.in");
ofstream fout("opsir.out");

int main() {
    int c, k;
    fin >> c >> k;
    for (int t = 0; t < k; t++) {
        int n, m;
        string S, T;
        fin >> n >> m >> S >> T;
        if (c == 1) {  //> Cerința 1, ca în sursa de 20 de puncte.
            int fs[26] = {0}, ft[26] = {0};
            for (char ch : S) fs[ch - 'a']++;
            for (char ch : T) ft[ch - 'a']++;
            int nr = 0;
            for (int l = 0; l < 26; l++) if (fs[l] + ft[l] > 0) nr++;
            fout << nr << '\n';
            for (int l = 0; l < 26; l++)
                if (fs[l] + ft[l] > 0) fout << char('a' + l) << ' ' << (fs[l] > ft[l] ? 'S' : 'T') << '\n';
            continue;
        }
        int j = 0;  //> Câte litere din $T$ am folosit deja.
        bool ok = true;
        int i = 0;
        while (i < n && ok) {
            int e = i;
            while (e + 1 < n && S[e + 1] >= S[e]) e++;  //> Secvența crescătoare maximală $S[i..e]$.
            int nevoie[26] = {0}, lipsa = 0;  //> Câte litere din fiecare fel mai trebuie găsite, și câte în total.
            for (int p = i; p <= e; p++) { nevoie[S[p] - 'a']++; lipsa++; }
            while (lipsa > 0 && j < m) {  //> Înaintăm în $T$ până avem tot ce trebuie.
                int l = T[j++] - 'a';
                if (nevoie[l] > 0) { nevoie[l]--; lipsa--; }  //> O literă utilă; celelalte vor fi șterse.
            }
            if (lipsa > 0) ok = false;  //> $T$ s-a terminat înainte.
            i = e + 1;
        }
        fout << (ok ? "DA" : "NU") << '\n';  //> Ce rămâne din $T$ după ultima bucată se șterge.
    }
    return 0;
}
