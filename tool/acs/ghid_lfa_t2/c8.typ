#import "tpl.typ": *

= Închidere și operații cu LR

#tabel(
  columns: (1fr, auto, 1.6fr),
  [*Operația*], [*LIC închise?*], [*Construcția / contraexemplul*],
  [reuniune $L_1 union L_2$], [da], [$S -> S_1 | S_2$ (neterminale disjuncte); APD: stare nouă cu $e, e \/ e$ spre ambele starturi],
  [concatenare $L_1 L_2$], [da], [$S -> S_1 S_2$],
  [stelare $L^*$], [da], [$S -> S S_1 | e$ (sau $S -> S_1 S | e$)],
  [oglindire $L^R$], [da], [răstorni partea dreaptă a fiecărei reguli],
  [intersecție $L_1 inter L_2$], [*nu*], [${a^n b^n c^m} inter {a^m b^n c^n} = {a^n b^n c^n}$],
  [complement $overline(L)$], [*nu*], [altfel, din De Morgan, $L_1 inter L_2 = overline(overline(L_1) union overline(L_2))$ ar fi LIC],
  [diferență $L_1 without L_2$], [*nu*], [$Sigma^* without L$ e complementul],
  [$L inter R$, $R$ regulat], [da], [automatul produs APD $times$ AFD (mai jos)],
  [$L without R$, $R$ regulat], [da], [$L inter overline(R)$, iar $overline(R)$ e regulat],
  [$R without L$], [*nu neapărat*], [$R = Sigma^*$ dă complementul lui $L$],
)

#capcana[Pe tablă, la seminarul 9, apar „$"LIC" inter "LR"$, $"LIC" without "LR"$, $"LR" without "LIC"$”. Primele două sunt LIC. *$"LR" without "LIC"$ nu e neapărat LIC*: ${a, b, c}^* without L$ cu $L = overline({a^n b^n c^n})$ (care e LIC: cuvintele care nu sunt de forma $a^* b^* c^*$, plus cele $a^i b^j c^k$ cu $i != j$ sau $j != k$) dă ${a^n b^n c^n}$, care nu e LIC. Dacă primești la test „e LIC?”, răspunsul corect e „nu neapărat”, cu acest contraexemplu.]

#capcana[„Nu e închisă la intersecție” înseamnă că intersecția *poate* să nu fie LIC, nu că nu e niciodată. $L inter L = L$ e LIC.]

== Construcția APD × AFD

Fie APD-ul $M_1 = (K_1, Sigma, Gamma, Delta_1, s_1, F_1)$ și AFD-ul $M_2 = (K_2, Sigma, delta, s_2, F_2)$. APD-ul pentru $L(M_1) inter L(M_2)$:
$ M' = (K_1 times K_2, Sigma, Gamma, Delta', (s_1, s_2), F_1 times F_2) $
Pentru fiecare tranziție $((q, u, beta), (p, gamma)) in Delta_1$ și fiecare stare $r in K_2$:
$ (((q, r), u, beta), ((p, delta^*(r, u)), gamma)) in Delta' $
Componenta AFD avansează cu ce citește APD-ul ($delta^*(r, e) = r$: la o tranziție $e$ AFD-ul stă pe loc). Stiva e doar a APD-ului. Se acceptă când *ambele* componente sunt finale (și stiva e goală).

#idee[Stiva e una singură, de aceea merge doar cu un automat *finit*: două APD-uri ar avea nevoie de două stive, și așa ceva nu mai e un APD. De aici și faptul că două LIC nu au mereu intersecția LIC.]

#problema[Exemplul din seminarul 9][
  $L_1$: $S -> [ S ] | S S | e$ (paranteze echilibrate, LIC) și $L_2 = {w in {[, ]}^* | |w|_[ "par"}$ (LR). Construiți un APD pentru $L_1 inter L_2$.
][
  $M_1$, o stare $q_0$ (inițială și finală), pune la „[”, scoate la „]”:
  #apd(("q0-q0": ("[, e/[", "], [/e")), (q0: (0, 0)), final: ("q0",), st: ("q0-q0": (anchor: top)))
  $M_2$, AFD-ul parității lui „[”: $p_0$ (inițială, finală) $<->^([) p_1$, iar „]” nu schimbă starea.
  #aut((p0: (p0: "]", p1: "["), p1: (p1: "]", p0: "[")), (p0: (0, 0), p1: (3, 0)), final: ("p0",),
    st: ("p0-p1": (curve: .5), "p1-p0": (curve: .5), "p0-p0": (anchor: top), "p1-p1": (anchor: top)))
  Produsul: $K' = {(q_0, p_0), (q_0, p_1)} = {Q_0, Q_1}$, $F' = F_1 times F_2 = {Q_0}$.
  - tranziția $[, e \/ [$ a lui $M_1$: din $(q_0, p_0)$ în $(q_0, p_1)$, adică $Q_0 -> Q_1$; din $(q_0, p_1)$ în $(q_0, p_0)$, adică $Q_1 -> Q_0$;
  - tranziția $], [ \/ e$: „]” nu schimbă starea lui $M_2$: $Q_0 -> Q_0$ și $Q_1 -> Q_1$.
  #apd(("Q0-Q1": "[, e/[", "Q1-Q0": "[, e/[", "Q0-Q0": "], [/e", "Q1-Q1": "], [/e"), (Q0: (0, 0), Q1: (3.5, 0)), final: ("Q0",),
    st: ("Q0-Q1": (curve: .5), "Q1-Q0": (curve: .5), "Q0-Q0": (anchor: bottom), "Q1-Q1": (anchor: bottom)))
  $M'$ acceptă $[ ] [ ]$ (două „[”) dar nu $[ ]$ (una). Verificat până la lungimea 8.
]

== Folosirea închiderii ca să arăți că un limbaj *nu* e LIC

Dacă $L$ ar fi LIC, atunci și $L inter R$ ar fi LIC pentru orice $R$ regulat. Alegi $R$ astfel încât $L inter R$ să fie un limbaj despre care știi că nu e LIC.

#problema[Trei litere egale][
  Arătați că $L = {w in {a, b, c}^* | |w|_a = |w|_b = |w|_c}$ nu e LIC.
][
  $L inter a^* b^* c^* = {a^n b^n c^n | n >= 0}$, care nu e LIC. Dacă $L$ ar fi LIC, intersecția cu limbajul regulat $a^* b^* c^*$ ar fi LIC. Contradicție.
]

#problema[Copia][
  Arătați că ${w w | w in {a, b}^*}$ nu e LIC, știind că ${a^n b^m a^n b^m}$ nu e LIC.
][
  Intersectăm cu $a^* b^* a^* b^*$: rămân cuvintele $w w$ cu $w = a^n b^m$, adică ${a^n b^m a^n b^m}$. Dacă $w w$ ar fi LIC, și acesta ar fi. Contradicție.
]

#problema[Adevărat sau fals][
  (a) Dacă $L_1, L_2$ sunt LIC, $L_1 inter L_2$ nu e LIC. (b) Dacă $L$ e LIC, $L^R$ e LIC. (c) Dacă $L$ e LIC și $R$ e regulat, $R without L$ e LIC. (d) Dacă $L$ e LIC, $L inter {w | |w| "par"}$ e LIC. (e) Dacă $L_1 union L_2$ e LIC, atunci $L_1$ și $L_2$ sunt LIC.
][
  (a) Fals: *poate* să nu fie, dar de exemplu $L inter L = L$. (b) Adevărat: răstorni regulile. (c) Fals (contraexemplul de mai sus). (d) Adevărat: intersecție cu un LR. (e) Fals: $L_1 = {a^n b^n c^n}$, $L_2 = overline(L_1)$, reuniunea e $Sigma^*$.
]
