#include <fstream>
#include <iostream>
using namespace std;
int main()
{
    ifstream fin("bac.txt");
    int x, mn, cmn = 1, best = 0;
    long long nr = 0;
    fin >> mn;
    while (fin >> x)
    {
        int d = x - mn;
        if (d > best) { best = d; nr = cmn; }
        else if (d > 0 && d == best) nr = nr + cmn;
        if (x < mn) { mn = x; cmn = 1; }
        else if (x == mn) cmn++;
    }
    if (best == 0) cout << "fara profit";
    else cout << best << " " << nr;
    return 0;
}
