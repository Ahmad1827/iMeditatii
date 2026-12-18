#include <iostream>
using namespace std;
int a[21][21];
int main()
{
    int m, n, v = 1;
    cin >> m >> n;
    // diagonala d: elementele cu i + j = d
    for (int d = 0; d <= m + n - 2; d++)
        if (d % 2 == 0)
        {
            int i = d;
            if (i > m - 1) i = m - 1;
            for (; i >= 0 && d - i < n; i--) a[i][d - i] = v++;
        }
        else
        {
            int j = d;
            if (j > n - 1) j = n - 1;
            for (; j >= 0 && d - j < m; j--) a[d - j][j] = v++;
        }
    for (int i = 0; i < m; i++)
    {
        for (int j = 0; j < n; j++) cout << a[i][j] << " ";
        cout << "\n";
    }
    return 0;
}
