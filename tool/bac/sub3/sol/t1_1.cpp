long long urmator(int n)
{
    int p[10], k = 0, x = n, r = 1;
    for (int d = 2; d * d <= x; d++)
        if (x % d == 0)
        {
            p[k++] = d; r = r * d;
            while (x % d == 0) x = x / d;
        }
    if (x > 1) { p[k++] = x; r = r * x; }
    for (long long c = n / r + 1; ; c++)
    {
        long long y = c;
        for (int i = 0; i < k; i++)
            while (y % p[i] == 0) y = y / p[i];
        if (y == 1) return c * r;
    }
}
// --- test
#include <iostream>
int main() { int n; while (std::cin >> n) std::cout << urmator(n) << "\n"; }
