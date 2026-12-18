void putere(int n, int &r, int &e)
{
    int p[10], a[10], k = 0;
    for (int d = 2; d * d <= n; d++)
        if (n % d == 0)
        {
            p[k] = d; a[k] = 0;
            while (n % d == 0) { n = n / d; a[k]++; }
            k++;
        }
    if (n > 1) { p[k] = n; a[k] = 1; k++; }
    e = 0;
    for (int i = 0; i < k; i++)
    {
        int x = e, y = a[i];
        while (y != 0) { int t = x % y; x = y; y = t; }
        e = x;
    }
    r = 1;
    for (int i = 0; i < k; i++)
        for (int j = 0; j < a[i] / e; j++) r = r * p[i];
}
// --- test
#include <iostream>
int main() { int n, r, e; while (std::cin >> n) { putere(n, r, e); std::cout << r << " " << e << "\n"; } }
