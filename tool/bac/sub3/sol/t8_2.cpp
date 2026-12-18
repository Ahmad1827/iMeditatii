#include <iostream>
#include <cstring>
using namespace std;
char s[101];
int main()
{
    cin >> s;
    int n = strlen(s), st = 0, L = 1;
    for (int i = 0; i < n; i++)
        for (int j = n - 1; j - i + 1 > L; j--)
        {
            int p = i, q = j;
            while (p < q && s[p] == s[q]) { p++; q--; }
            if (p >= q) { st = i; L = j - i + 1; }
        }
    s[st + L] = 0;
    cout << s + st;
    return 0;
}
