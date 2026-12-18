int palindroame(int a, int b)
{
    int nr = 0;
    for (int h = 1; h <= 99999; h++)
    {
        // h urmat de oglinditul lui h, respectiv al lui h / 10
        long long par = h, impar = h;
        int x = h;
        while (x != 0) { par = par * 10 + x % 10; x = x / 10; }
        x = h / 10;
        while (x != 0) { impar = impar * 10 + x % 10; x = x / 10; }
        if (a <= par && par <= b) nr++;
        if (a <= impar && impar <= b) nr++;
    }
    return nr;
}
// --- test
#include <iostream>
int main() { int a, b; while (std::cin >> a >> b) std::cout << palindroame(a, b) << "\n"; }
