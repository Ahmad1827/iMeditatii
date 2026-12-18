int interschimbare(int n)
{
    int c[10], k = 0;
    // c[0] este ultima cifră, c[k-1] prima
    while (n != 0) { c[k++] = n % 10; n = n / 10; }
    for (int i = k - 1; i > 0; i--)
    {
        // cea mai mare cifră de după c[i], ultima ei apariție
        int p = i - 1;
        for (int j = i - 2; j >= 0; j--)
            if (c[j] >= c[p]) p = j;
        if (c[p] > c[i]) { int t = c[p]; c[p] = c[i]; c[i] = t; break; }
    }
    for (int i = k - 1; i >= 0; i--) n = n * 10 + c[i];
    return n;
}
// --- test
#include <iostream>
int main() { int n; while (std::cin >> n) std::cout << interschimbare(n) << "\n"; }
