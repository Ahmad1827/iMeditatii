//# Pentru $N <= 2000$, sursa de 68 de puncte. Pentru $N$ mare știm două cazuri speciale: toate valorile egale (subtaskul 4) și toate puteri ale lui 2 (subtaskul 5). Combinările le calculăm cu factoriale și inverse modulare, pentru orice $n$ până la $N$.
#include <fstream>
using namespace std;

ifstream fin("inghetata.in");
ofstream fout("inghetata.out");

const long long MOD = 1000000007;
int N;
long long A[200005];
int G[200005];
int L[200005], R[200005];  //> Capetele grupului fiecărui elev.
long long fact[200005], inv[200005];  //> $n!$ și $(n!)^(-1)$, modulo $10^9 + 7$.
int stiva[200005];

//# Ridicare la putere în timp logaritmic: $b^e = (b^2)^(e / 2)$, înmulțit cu $b$ dacă $e$ e impar.
long long putere(long long b, long long e) {
    long long r = 1;
    b %= MOD;
    while (e > 0) {
        if (e & 1) r = r * b % MOD;  //> Bitul curent al exponentului e 1.
        b = b * b % MOD;  //> Trecem la următorul bit: $b, b^2, b^4, dots$
        e >>= 1;
    }
    return r;
}

long long comb(int n, int k) {  //> $C_n^k = n! / (k! (n - k)!)$, cu împărțirile făcute prin înmulțire cu inverse.
    if (k < 0 || k > n) return 0;
    return fact[n] * inv[k] % MOD * inv[n - k] % MOD;
}

int exponent(long long x) {  //> Pentru $x = 2^p$, întoarce $p$.
    int p = 0;
    while (x > 1) { x /= 2; p++; }
    return p;
}

int main() {
    int C;
    fin >> C >> N;
    for (int i = 1; i <= N; i++) fin >> A[i];
    bool egale = true;
    for (int i = 2; i <= N; i++) if (A[i] != A[1]) egale = false;
    if (N <= 2000) {  //> Forța brută, ca în sursa de 68 de puncte.
        for (int i = 1; i <= N; i++) {
            int st = i, dr = i;
            while (st > 1 && A[i] % A[st - 1] == 0) st--;
            while (dr < N && A[i] % A[dr + 1] == 0) dr++;
            G[i] = dr - st + 1;
        }
    } else if (egale) {  //> Subtaskul 4: fiecare grup e toată clasa.
        for (int i = 1; i <= N; i++) G[i] = N;
    } else {
//# Subtaskul 5: $A_j = 2^(p_j)$ divide $A_i = 2^(p_i)$ exact când $p_j <= p_i$. Grupul lui $i$ se oprește la stânga la primul element cu exponent *mai mare*. Îl găsim pentru toți $i$ cu o stivă („cel mai apropiat element mai mare”).
        int top = 0;
        for (int i = 1; i <= N; i++) {
            while (top > 0 && exponent(A[stiva[top]]) <= exponent(A[i])) top--;  //> Elementele mai mici sau egale nu mai pot opri pe nimeni de după $i$: $i$ e mai aproape și cel puțin la fel de mare.
            L[i] = (top == 0) ? 1 : stiva[top] + 1;  //> Primul mai mare din stânga e în vârful stivei; grupul începe imediat după el.
            stiva[++top] = i;
        }
        top = 0;
        for (int i = N; i >= 1; i--) {  //> La fel, de la dreapta la stânga.
            while (top > 0 && exponent(A[stiva[top]]) <= exponent(A[i])) top--;
            R[i] = (top == 0) ? N : stiva[top] - 1;
            stiva[++top] = i;
        }
        for (int i = 1; i <= N; i++) G[i] = R[i] - L[i] + 1;
    }
    if (C == 1) {
        int best = 1;
        for (int i = 2; i <= N; i++) if (G[i] > G[best]) best = i;
        fout << best;
        return 0;
    }
//# Factorialele și inversele lor. Inversul modular: $10^9 + 7$ e prim, deci (mica teoremă a lui Fermat) $a^(-1) = a^(10^9 + 5) mod (10^9 + 7)$. Calculăm o singură putere, pentru $N!$, apoi $(n!)^(-1) = ((n+1)!)^(-1) dot (n + 1)$, mergând în jos.
    fact[0] = 1;
    for (int n = 1; n <= N; n++) fact[n] = fact[n - 1] * n % MOD;
    inv[N] = putere(fact[N], MOD - 2);
    for (int n = N; n >= 1; n--) inv[n - 1] = inv[n] * n % MOD;
    int Q;
    fin >> Q;
    for (int q = 0; q < Q; q++) {
        int i, st, dr;
        fin >> i >> st >> dr;
        long long s = 0;
        for (int k = st; k <= dr; k++)
            s = (s + comb(G[i] - 1, k - 1)) % MOD;
        fout << s << '\n';
    }
    return 0;
}
