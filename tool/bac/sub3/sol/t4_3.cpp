#include <fstream>
#include <iostream>
using namespace std;
int v[1000001];
int main()
{
    ifstream fin("bac.txt");
    int S, n = 0, best = 0, st = 0;
    long long s = 0;
    fin >> S;
    while (fin >> v[n])
    {
        s = s + v[n];
        n++;
        while (s - v[st] >= S) { s = s - v[st]; st++; }
        if (s >= S && (best == 0 || n - st < best)) best = n - st;
    }
    cout << best;
    return 0;
}
