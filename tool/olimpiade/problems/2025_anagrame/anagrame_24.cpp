//# Cerința 1, direct: la fiecare generare calculăm cele 26 de valori $"range"$ parcurgând secvența, și păstrăm cel mai mic șir suport. Plus subtaskul 1, unde răspunsul e imediat.
#include <fstream>
#include <string>
using namespace std;

ifstream fin("anagrame.in");
ofstream fout("anagrame.out");

int C, N, M;
string A;
long long best[26];  //> Șirul suport cel mai mic găsit, ca număr de apariții ale fiecărei litere.
bool amBest = false;

//# Un șir suport e de forma `aa…abb…b…` (literele sortate), deci se descrie complet prin 26 de numere. Comparăm două astfel de șiruri literă cu literă: la prima literă $l$ unde diferă numerele, șirul cu mai multe litere $l$ e mai mic, *dacă* celălalt mai continuă cu o literă mai mare. Altfel celălalt e un prefix al lui, deci e mai mic.
bool maiMic(long long *s, long long *t) {  //> E șirul descris de `s` mai mic decât cel descris de `t`?
    for (int l = 0; l < 26; l++) {
        if (s[l] == t[l]) continue;
        long long *mult = s[l] > t[l] ? s : t, *putin = s[l] > t[l] ? t : s;  //> Cel cu mai multe $l$ și celălalt.
        bool continua = false;  //> Are cel cu mai puține $l$ litere după $l$?
        for (int k = l + 1; k < 26; k++) if (putin[k] > 0) continua = true;
        bool multMaiMic = continua;  //> Dacă `putin` continuă cu o literă $> l$, pe acea poziție `mult` are încă un $l$: `mult` e mai mic. Altfel `putin` e prefix: `putin` e mai mic.
        return (mult == s) == multMaiMic;
    }
    return false;  //> Egale.
}

int main() {
    fin >> C >> N >> M >> A;
    A = " " + A;  //> Pozițiile de la 1, ca în enunț.
    bool identice = true;
    for (int i = 2; i <= N; i++) if (A[i] != A[1]) identice = false;
    for (int q = 0; q < M; q++) {
        string a, b;
        fin >> a >> b;  //> O literă și un număr (actualizare), sau două numere (generare).
        if (a[0] >= 'a' && a[0] <= 'z') { A[stoi(b)] = a[0]; continue; }  //> Actualizare.
        int x = stoi(a), y = stoi(b);
        long long r[26] = {0};
        if (identice && N > 500) {  //> Subtaskul 1: o singură literă, pe toate pozițiile: prima e $x$, ultima $y$.
            r[A[1] - 'a'] = y - x;
        } else {
            int prima[26], ultima[26];
            for (int l = 0; l < 26; l++) prima[l] = ultima[l] = -1;
            for (int i = x; i <= y; i++) {  //> Prima și ultima apariție a fiecărei litere în $[x, y]$.
                int l = A[i] - 'a';
                if (prima[l] == -1) prima[l] = i;
                ultima[l] = i;
            }
            for (int l = 0; l < 26; l++) if (prima[l] != -1) r[l] = ultima[l] - prima[l];
        }
        if (!amBest || maiMic(r, best)) {
            for (int l = 0; l < 26; l++) best[l] = r[l];
            amBest = true;
        }
    }
    if (C == 1)
        for (int l = 0; l < 26; l++) fout << string(best[l], 'a' + l);  //> Scriem șirul: fiecare literă de câte ori apare.
    return 0;
}
