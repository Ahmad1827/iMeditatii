#include <iostream>
#include <cstring>
using namespace std;
int main()
{
    char s[101], r[101];
    int k;
    cin >> s >> k;
    int n = strlen(s), m = n - k, p = 0;
    for (int i = 0; i < m; i++)
    {
        int b = p;                       // litera i se alege dintre s[p..k+i]
        for (int j = p + 1; j <= k + i; j++)
            if (s[j] < s[b]) b = j;
        r[i] = s[b];
        p = b + 1;
    }
    r[m] = 0;
    cout << r;
    return 0;
}
