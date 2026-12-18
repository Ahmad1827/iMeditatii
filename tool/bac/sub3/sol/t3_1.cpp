int distincti(int n)
{
    bool v[1000] = {false};
    int k = 1, x = n;
    if (n < 1000) v[n] = true;
    while (true)
    {
        int s = 0;
        while (x > 0) { s = s + (x % 10) * (x % 10); x = x / 10; }
        if (v[s]) return k;
        v[s] = true; k++; x = s;
    }
}
// --- test
#include <iostream>
int main() { int n; while (std::cin >> n) std::cout << distincti(n) << "\n"; }
