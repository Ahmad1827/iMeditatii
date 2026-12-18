long long completare(int n)
{
    int c[10], k = 0;
    while (n > 0) { c[k++] = n % 10; n = n / 10; }   // c[k-1] e prima cifră
    int i = k - 1;                                   // sufixul începe la cifra c[i]
    while (true)
    {
        bool pal = true;
        for (int a = i, b = 0; a > b; a--, b++)
            if (c[a] != c[b]) pal = false;
        if (pal) break;
        i--;
    }
    long long r = 0;
    for (int j = k - 1; j >= 0; j--) r = r * 10 + c[j];
    for (int j = i + 1; j <= k - 1; j++) r = r * 10 + c[j];
    return r;
}
// --- test
#include <iostream>
int main() { int n; while (std::cin >> n) std::cout << completare(n) << "\n"; }
