void fractie(int a, int b, int &x, int &y)
{
    int r = a, c = b;
    while (r != 0) { int t = c % r; c = r; r = t; }
    // numitorul fracției ireductibile
    b = b / c;
    int e2 = 0, e5 = 0;
    while (b % 2 == 0) { b = b / 2; e2++; }
    while (b % 5 == 0) { b = b / 5; e5++; }
    if (e2 > e5) x = e2;
    else x = e5;
    y = 0;
    if (b > 1)
    {
        int p = 10 % b;
        y = 1;
        while (p != 1) { p = p * 10 % b; y++; }
    }
}
// --- test
#include <iostream>
int main() { int a, b, x, y; while (std::cin >> a >> b) { fractie(a, b, x, y); std::cout << x << " " << y << "\n"; } }
