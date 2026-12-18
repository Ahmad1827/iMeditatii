#include <fstream>
#include <iostream>
using namespace std;
const int D = 900000;
int f[2 * D + 1];
int main()
{
    ifstream fin("bac.txt");
    int M, x, s = 0;
    long long t = 0;
    fin >> M;
    f[D] = 1;                       // suma vidă
    while (fin >> x)
    {
        s = s + x - M;
        t = t + f[s + D];
        f[s + D]++;
    }
    cout << t;
    return 0;
}
