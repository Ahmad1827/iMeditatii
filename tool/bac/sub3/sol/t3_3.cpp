#include <fstream>
#include <iostream>
using namespace std;
int f[10];
// scoate cele mai mici "cate" cifre cu restul r
bool scoate(int r, int cate)
{
    int c = r, s = 0;
    while (c <= 9 && s < cate)
        if (f[c] > 0) { f[c]--; s++; }
        else c = c + 3;
    return s == cate;
}
int main()
{
    ifstream fin("bac.txt");
    int c, s = 0;
    while (fin >> c) { f[c]++; s = s + c; }
    if (s % 3 != 0)
    {
        int g[10];
        for (int i = 0; i <= 9; i++) g[i] = f[i];
        if (!scoate(s % 3, 1))
        {
            for (int i = 0; i <= 9; i++) f[i] = g[i];
            scoate(3 - s % 3, 2);
        }
    }
    int t = 0;
    for (int i = 1; i <= 9; i++) t = t + f[i];
    if (t == 0)
    {
        if (f[0] > 0) cout << 0;
        else cout << "nu exista";
        return 0;
    }
    for (int i = 9; i >= 0; i--)
        for (int j = 0; j < f[i]; j++) cout << i;
    return 0;
}
