#include <iostream>
#include <cstring>
using namespace std;
char s[256], w[130][256], d[512];
int main()
{
    cin.getline(s, 256);
    int n = 0;
    for (char *p = strtok(s, " "); p; p = strtok(NULL, " ")) strcpy(w[n++], p);
    int maxim = 0;
    for (int i = 0; i < n; i++)
    {
        // w[j] este o rotație a lui w[i] dacă apare în w[i]w[i]
        strcpy(d, w[i]); strcat(d, w[i]);
        int nr = 0;
        for (int j = 0; j < n; j++)
            if (strlen(w[j]) == strlen(w[i]) && strstr(d, w[j])) nr++;
        if (nr > maxim) maxim = nr;
    }
    cout << maxim;
    return 0;
}
