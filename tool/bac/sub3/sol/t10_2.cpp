#include <iostream>
#include <cstring>
using namespace std;
char s[256], w[130][256];
int main()
{
    int k, n = 0;
    cin.getline(s, 256);
    cin >> k;
    for (char *p = strtok(s, " "); p; p = strtok(NULL, " ")) strcpy(w[n++], p);
    int i = 0;
    while (i < n)
    {
        // cuvintele i, ..., j-1 formează rândul
        int j = i + 1, L = strlen(w[i]);
        while (j < n && L + 1 + (int)strlen(w[j]) <= k)
        {
            L = L + 1 + strlen(w[j]);
            j++;
        }
        // numărul de intervale dintre cuvinte
        int g = j - i - 1;
        if (j == n || g == 0)
            for (int t = i; t < j; t++)
            {
                if (t > i) cout << " ";
                cout << w[t];
            }
        else
        {
            int extra = k - L;
            for (int t = i; t < j; t++)
            {
                cout << w[t];
                if (t < j - 1)
                {
                    int sp = 1 + extra / g + (t - i < extra % g);
                    for (int q = 0; q < sp; q++) cout << " ";
                }
            }
        }
        cout << "\n";
        i = j;
    }
    return 0;
}
