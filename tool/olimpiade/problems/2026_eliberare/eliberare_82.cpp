//# Forța brută: trecem iar și iar prin parcare și eliberăm orice mașină care are drum liber, până nu mai rămâne niciuna.
#include <fstream>
#include <string>
using namespace std;

ifstream fin("eliberare.in");
ofstream fout("eliberare.out");
string a[1105];  //> Mașinile plecate le înlocuim cu `.`.
int N, M;

bool liber(int r, int c) {  //> Are mașina de pe $(r, c)$ drum liber până la margine?
    int dr = 0, dc = 0;
    if (a[r][c] == '^') dr = -1;  //> Pasul pe care îl face mașina: în sus…
    if (a[r][c] == 'v') dr = 1;  //> …în jos…
    if (a[r][c] == '>') dc = 1;  //> …la dreapta…
    if (a[r][c] == '<') dc = -1;  //> …sau la stânga.
    for (int x = r + dr, y = c + dc; x >= 0 && x < N && y >= 0 && y < M; x += dr, y += dc)  //> Mergem în direcția ei până ieșim din parcare.
        if (a[x][y] != '.') return false;  //> O mașină încă parcată în drum.
    return true;
}

int main() {
    fin >> N >> M;
    for (int r = 0; r < N; r++) fin >> a[r];
    int ramase = N * M;
    while (ramase > 0) {  //> O trecere completă prin parcare.
        for (int r = 0; r < N; r++)
            for (int c = 0; c < M; c++)
                if (a[r][c] != '.' && liber(r, c)) {  //> Încă parcată și cu drum liber.
                    fout << r + 1 << ' ' << c + 1 << '\n';
                    a[r][c] = '.';  //> A plecat. Poate elibera alte mașini chiar în aceeași trecere.
                    ramase--;
                }
    }
    return 0;
}
