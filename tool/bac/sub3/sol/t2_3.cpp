#include <fstream>
#include <iostream>
using namespace std;
int f[1000];
int main()
{
    ifstream fin("bac.txt");
    int k, x;
    long long p = 0;
    fin >> k;
    while (fin >> x)
    {
        int r = x % k;
        p = p + f[(k - r) % k];
        f[r]++;
    }
    cout << p;
    return 0;
}
