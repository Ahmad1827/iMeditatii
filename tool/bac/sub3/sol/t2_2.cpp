#include <iostream>
#include <cstring>
using namespace std;
char s[256], w[130][256];
int main()
{
    cin.getline(s, 256);
    int n = 0;
    for (char *p = strtok(s, " "); p; p = strtok(NULL, " ")) strcpy(w[n++], p);
    bool gasit = false;
    for (int i = 0; i < n; i++)
    {
        bool dejaAfisat = false;
        for (int j = 0; j < i; j++)
            if (strcmp(w[i], w[j]) == 0) dejaAfisat = true;
        if (dejaAfisat) continue;
        int L = strlen(w[i]);
        bool compus = false;
        for (int a = 0; a < n && !compus; a++)
        {
            int la = strlen(w[a]);
            if (la < L && strncmp(w[i], w[a], la) == 0)
                for (int b = 0; b < n && !compus; b++)
                    if (strcmp(w[i] + la, w[b]) == 0) compus = true;
        }
        if (compus) { cout << w[i] << " "; gasit = true; }
    }
    if (!gasit) cout << "nu exista";
    return 0;
}
