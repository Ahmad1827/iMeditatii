#include <fstream>
#include <iostream>
using namespace std;
int a[100001];
int main()
{
    ifstream fin("bac.txt");
    int n, m, S, y, p = 0;
    long long nr = 0;
    fin >> n >> m >> S;
    for (int i = 0; i < n; i++) fin >> a[i];
    for (int j = 0; j < m; j++)
    {
        // y descrește, deci S - y crește
        fin >> y;
        while (p < n && a[p] <= S - y) p++;
        nr = nr + p;
    }
    cout << nr;
    return 0;
}
