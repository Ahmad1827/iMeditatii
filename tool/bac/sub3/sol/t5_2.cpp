#include <iostream>
using namespace std;
int a[51][51], n, k;
bool castiga(int j)
{
    int di[4] = {0, 1, 1, 1}, dj[4] = {1, 0, 1, -1};
    for (int x = 1; x <= n; x++)
        for (int y = 1; y <= n; y++)
            for (int d = 0; d < 4; d++)
            {
                int c = 0, i2 = x, j2 = y;
                while (c < k && i2 >= 1 && i2 <= n && j2 >= 1 && j2 <= n && a[i2][j2] == j)
                { c++; i2 = i2 + di[d]; j2 = j2 + dj[d]; }
                if (c == k) return true;
            }
    return false;
}
int main()
{
    cin >> n >> k;
    for (int i = 1; i <= n; i++)
        for (int j = 1; j <= n; j++) cin >> a[i][j];
    bool c1 = castiga(1), c2 = castiga(2);
    if (c1 && c2) cout << "ambii";
    else if (c1) cout << 1;
    else if (c2) cout << 2;
    else cout << "niciunul";
    return 0;
}
