#include <fstream>
#include <iostream>
using namespace std;
const int L = 1000000;
int f[L + 1];
int main()
{
    ifstream fin("bac.txt");
    long long x;
    while (fin >> x)
        if (x >= L) f[L]++;
        else f[x]++;
    int s = 0, h = L;
    while (h > 0 && s + f[h] < h)
    {
        s = s + f[h];
        h--;
    }
    cout << h;
    return 0;
}
