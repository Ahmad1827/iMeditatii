int cifra(int k)
{
    // cate numere de L cifre, primul este start
    long long L = 1, cate = 9, start = 1;
    while (k > L * cate)
    {
        k = k - L * cate;
        L++; cate = cate * 10; start = start * 10;
    }
    // numărul în care se află cifra
    long long x = start + (k - 1) / L;
    for (int i = (k - 1) % L; i < L - 1; i++) x = x / 10;
    return x % 10;
}
// --- test
#include <iostream>
int main() { int k; while (std::cin >> k) std::cout << cifra(k) << "\n"; }
