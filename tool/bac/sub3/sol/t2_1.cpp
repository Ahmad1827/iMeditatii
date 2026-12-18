int rearanjari(int n)
{
    int f[10] = {0}, k = 0;
    do { f[n % 10]++; k++; n = n / 10; } while (n > 0);
    int fact[11];
    fact[0] = 1;
    for (int i = 1; i <= 10; i++) fact[i] = fact[i - 1] * i;
    int t = fact[k];
    for (int c = 0; c <= 9; c++) t = t / fact[f[c]];
    if (f[0] > 0)
    {
        int z = fact[k - 1];
        f[0]--;
        for (int c = 0; c <= 9; c++) z = z / fact[f[c]];
        t = t - z;
    }
    return t;
}
// --- test
#include <iostream>
int main() { int n; while (std::cin >> n) std::cout << rearanjari(n) << "\n"; }
