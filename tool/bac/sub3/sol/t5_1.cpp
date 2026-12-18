int exact(int a, int b, int x, int y)
{
    int r, u = x, v = y;
    while (v != 0) { r = u % v; u = v; v = r; }
    long long c = 1LL * (x / u) * y;            // cmmmc(x,y), poate depăși int
    int nx = b / x - (a - 1) / x;
    int ny = b / y - (a - 1) / y;
    int nc = b / c - (a - 1) / c;
    return nx + ny - 2 * nc;
}
// --- test
#include <iostream>
int main() { int a, b, x, y; while (std::cin >> a >> b >> x >> y) std::cout << exact(a, b, x, y) << "\n"; }
