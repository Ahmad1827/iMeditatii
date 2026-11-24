//# Toate notele au aceeași durată $1 / 2^x$: un grup are exact $2^x$ note. Împerecherea repetată în ordine descrescătoare pune în același grup blocuri consecutive de $2^x$ note, din șirul sortat descrescător.
#include <cstdio>
#include <vector>
#include <algorithm>
#include <functional>
using namespace std;

int main() {
    FILE *in = fopen("partitura.in", "r"), *out = fopen("partitura.out", "w");
    int n, x = 1;
    fscanf(in, "%d", &n);
    vector<long long> y(n);
    for (int i = 0; i < n; i++) fscanf(in, "%d %lld", &x, &y[i]);  //> Toate au același $x$; îl păstrăm pe ultimul.
    sort(y.begin(), y.end(), greater<long long>());
    int g = 1 << x;  //> Note într-un grup.
    unsigned long long scor = 0;
    for (int i = 0; i < n; i += g) {
        long long s = 0;
        for (int k = i; k < i + g && k < n; k++) s += y[k];  //> Suma blocului.
        scor += (unsigned long long)s * s;
    }
    fprintf(out, "%llu", scor);
    return 0;
}
