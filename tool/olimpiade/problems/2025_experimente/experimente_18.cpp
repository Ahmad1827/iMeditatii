//# Fără arcuri care trec peste capăt ($S_i <= F_i$), cercul se comportă ca o dreaptă, iar intersecția unor intervale e tot un interval: de la cel mai mare început la cel mai mic sfârșit.
#include <fstream>
using namespace std;

ifstream fin("experimente.in");
ofstream fout("experimente.out");

int main() {
    long long N, M;
    fin >> N >> M;
    long long st = 0, dr = N - 1;  //> Intersecția de până acum: la început, toți șoarecii.
    long long R = 0;  //> Răspunsul anterior, folosit la decodificare.
    for (int i = 0; i < M; i++) {
        long long A, B;
        fin >> A >> B;
        long long S = (i == 0) ? A : (R + A) % N;  //> Decodificarea din enunț.
        long long F = (i == 0) ? B : (R + B) % N;
        if (S > st) st = S;  //> Intervalul se strânge din stânga…
        if (F < dr) dr = F;  //> …și din dreapta.
        R = (dr >= st) ? dr - st + 1 : 0;  //> Gol dacă s-a strâns peste măsură.
        fout << R << '\n';
    }
    return 0;
}
