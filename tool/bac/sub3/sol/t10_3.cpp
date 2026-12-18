#include <fstream>
#include <iostream>
using namespace std;
int main()
{
    ifstream fin("bac.txt");
    int c, i = 0, r = 0, best = 0;
    // prim[q]: cea mai mică poziție i, urmată de o cifră nenulă,
    // pentru care suma primelor i cifre are restul q
    int prim[3] = {-1, -1, -1};
    while (fin >> c)
    {
        if (c != 0 && prim[r] < 0) prim[r] = i;
        // numărul 0
        if (c == 0 && best == 0) best = 1;
        r = (r + c) % 3; i++;
        if (prim[r] >= 0 && i - prim[r] > best) best = i - prim[r];
    }
    if (best == 0) cout << "nu exista";
    else cout << best;
    return 0;
}
