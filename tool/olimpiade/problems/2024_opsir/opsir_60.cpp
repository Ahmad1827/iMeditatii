//# Plus cazul în care sunt de ajuns ștergerile: $S$ subșir al lui $T$. Dacă nu e nici sortat, nici subșir, această sursă răspunde NU, ceea ce e corect doar în subtaskul 3.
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
        if (c == 1) {  //> Cerința 1: frecvențele literelor în fiecare șir.
            int fs[26] = {0}, ft[26] = {0};
            for (char ch : S) fs[ch - 'a']++;
            for (char ch : T) ft[ch - 'a']++;
            int nr = 0;
            for (int l = 0; l < 26; l++) if (fs[l] + ft[l] > 0) nr++;  //> Apare în cel puțin unul.
            fout << nr << '\n';
            for (int l = 0; l < 26; l++)
                if (fs[l] + ft[l] > 0)
                    fout << char('a' + l) << ' ' << (fs[l] > ft[l] ? 'S' : 'T') << '\n';  //> La egalitate, T.
            continue;
        }
        bool sortat = true;
        for (int i = 1; i < n; i++) if (S[i] < S[i - 1]) sortat = false;
        if (sortat) {  //> Subtaskul 2: sortăm tot $T$ și ștergem literele în plus. Merge exact când $T$ are din fiecare literă cel puțin cât $S$.
            int fs[26] = {0}, ft[26] = {0};
            for (char ch : S) fs[ch - 'a']++;
            for (char ch : T) ft[ch - 'a']++;
            bool ok = true;
            for (int l = 0; l < 26; l++) if (ft[l] < fs[l]) ok = false;
            fout << (ok ? "DA" : "NU") << '\n';
            continue;
        }
        {  //> Subtaskul 3: doar ștergeri, deci $S$ trebuie să fie subșir al lui $T$. Greedy: potrivim fiecare literă a lui $S$ cu prima apariție potrivită din $T$.
            int j = 0;
            for (int i = 0; i < m && j < n; i++)
                if (T[i] == S[j]) j++;
            fout << (j == n ? "DA" : "NU") << '\n';
        }
    }
    return 0;
}
