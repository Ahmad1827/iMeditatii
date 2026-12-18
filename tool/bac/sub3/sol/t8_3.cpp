#include <fstream>
#include <iostream>
using namespace std;
int main()
{
    ifstream fin("bac.txt");
    // urc: termeni până la vârf, inclusiv; cob: termeni după vârf
    int ant, x, urc = 1, cob = 0, best = 0;
    fin >> ant;
    while (fin >> x)
    {
        if (x > ant)
        {
            if (cob > 0) { urc = 2; cob = 0; }
            else urc++;
        }
        else if (x < ant && urc >= 2)
        {
            cob++;
            if (urc + cob > best) best = urc + cob;
        }
        else { urc = 1; cob = 0; }
        ant = x;
    }
    cout << best;
    return 0;
}
