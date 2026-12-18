#include <iostream>
using namespace std;
long long a[21][21];
bool b[21][21];
int main()
{
    int m, n, k, x, y;
    cin >> m >> n >> k;
    for (int i = 0; i < k; i++) { cin >> x >> y; b[x][y] = true; }
    for (int i = 1; i <= m; i++)
        for (int j = 1; j <= n; j++)
            if (b[i][j]) a[i][j] = 0;
            else if (i == 1 && j == 1) a[i][j] = 1;
            else a[i][j] = a[i - 1][j] + a[i][j - 1];
    for (int i = 1; i <= m; i++)
    {
        for (int j = 1; j <= n; j++) cout << a[i][j] << " ";
        cout << "\n";
    }
    return 0;
}
