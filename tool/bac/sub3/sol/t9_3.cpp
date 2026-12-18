#include <fstream>
#include <iostream>
using namespace std;
int f[1001];
int main()
{
    ifstream fin("bac.txt");
    int x;
    while (fin >> x) f[x]++;
    // se pot plăti toate sumele 1, 2, ..., s
    long long s = 0;
    for (int v = 1; v <= 1000 && v <= s + 1; v++)
        s = s + (long long)v * f[v];
    cout << s + 1;
    return 0;
}
