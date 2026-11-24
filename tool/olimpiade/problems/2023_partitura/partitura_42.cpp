//# Toate notele de $1 / 2$: perechi. Sortăm descrescător și le împerechem pe rând (cea mai înaltă cu a doua etc.), ceea ce dă suma maximă de pătrate (demonstrația e în ghid).
#include <cstdio>
#include <vector>
#include <algorithm>
#include <functional>
using namespace std;

int main() {
    FILE *in = fopen("partitura.in", "r"), *out = fopen("partitura.out", "w");
    int n;
    fscanf(in, "%d", &n);
    vector<long long> y(n);
    for (int i = 0; i < n; i++) { int x; fscanf(in, "%d %lld", &x, &y[i]); }
    sort(y.begin(), y.end(), greater<long long>());
    unsigned long long scor = 0;
    for (int i = 0; i + 1 < n; i += 2)
        scor += (unsigned long long)(y[i] + y[i + 1]) * (y[i] + y[i + 1]);
    fprintf(out, "%llu", scor);
    return 0;
}
