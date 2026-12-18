#include <iostream>
using namespace std;
int a[52][52], s[52][52];
int main()
{
    int m, n;
    cin >> m >> n;
    for (int i = 1; i <= m; i++)
        for (int j = 1; j <= n; j++) cin >> a[i][j];
    // s[i][j] = latura celui mai mare pătrat cu elemente egale
    // care are colțul stânga-sus în (i, j)
    for (int i = m; i >= 1; i--)
        for (int j = n; j >= 1; j--)
        {
            s[i][j] = 1;
            if (i < m && j < n && a[i][j] == a[i + 1][j] &&
                a[i][j] == a[i][j + 1] && a[i][j] == a[i + 1][j + 1])
            {
                int x = s[i + 1][j];
                if (s[i][j + 1] < x) x = s[i][j + 1];
                if (s[i + 1][j + 1] < x) x = s[i + 1][j + 1];
                s[i][j] = x + 1;
            }
        }
    int L = 0, li = 0, co = 0;
    for (int i = 1; i <= m; i++)
        for (int j = 1; j <= n; j++)
            if (s[i][j] > L) { L = s[i][j]; li = i; co = j; }
    cout << L << " " << li << " " << co;
    return 0;
}
