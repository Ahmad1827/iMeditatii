#include <iostream>
using namespace std;
int a[52][52], z[700][5], m, n, nz;
int main()
{
    cin >> m >> n;
    for (int i = 1; i <= m; i++)
        for (int j = 1; j <= n; j++) cin >> a[i][j];
    for (int i = 1; i <= m; i++)
        for (int j = 1; j <= n; j++)
            if (a[i][j] == 1 && a[i - 1][j] == 0 && a[i][j - 1] == 0)
            {
                int i2 = i, j2 = j;
                while (a[i2 + 1][j] == 1) i2++;
                while (a[i][j2 + 1] == 1) j2++;
                z[nz][0] = i; z[nz][1] = j; z[nz][2] = i2; z[nz][3] = j2;
                z[nz][4] = (i2 - i + 1) * (j2 - j + 1);
                nz++;
            }
    if (nz == 0) { cout << "nu exista"; return 0; }
    for (int i = 1; i < nz; i++)          // sortare prin inserție: stabilă
    {
        int t[5], k = i - 1;
        for (int c = 0; c < 5; c++) t[c] = z[i][c];
        while (k >= 0 && z[k][4] < t[4])
        {
            for (int c = 0; c < 5; c++) z[k + 1][c] = z[k][c];
            k--;
        }
        for (int c = 0; c < 5; c++) z[k + 1][c] = t[c];
    }
    for (int i = 0; i < nz; i++)
        cout << z[i][0] << " " << z[i][1] << " " << z[i][2] << " " << z[i][3] << "\n";
    return 0;
}
