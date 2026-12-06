#import "tpl.typ": *

= Testul pe scurt

Testul durează *50 de minute* și are 6 itemi. Nota maximă e 12; cu 10 puncte iei tot punctajul de seminar pentru LIC (1 punct), iar ce trece de 10 se adună la final ca bonus. Testul e _closed book_.

#tabel(
  columns: (auto, 1fr, auto, auto, auto),
  [*Item*], [*Ce se cere*], [*Puncte*], [*Timp*], [*Capitol*],
  [P1], [Gramatici, elemente teoretice: derivări, derivări stânga/dreapta, arbori de derivare, ambiguitate, gramatici regulate], [3], [10 min], [1, 2, 3, 4],
  [P2], [Automate pushdown: reprezentare (construiești un APD pentru un limbaj, îl desenezi / scrii $Delta$, urmărești un calcul, spui ce acceptă un APD dat)], [3], [10 min], [5],
  [P3], [Scrierea unei gramatici pentru un limbaj formal și conversia GIC → APD], [2], [8 min], [6, 7],
  [P4], [Proprietăți algoritmice ale LIC: „se poate determina algoritmic…?”, cu justificare], [2], [7 min], [4, 8, 9],
  [P5], [Bonus 1, nuanță mai practică], [2], [7 min], [10, 12],
  [P6], [Bonus 2, nuanță mai teoretică], [2], [8 min], [12],
)

#petest[*Ce a spus asistentul.* Fișa „Recapitulare LFA: Test 2” (`prac2-v1.pdf`) acoperă toată materia testului, în afară de ce s-a făcut deja la *FNC* (forma normală Chomsky). La recuperarea de sâmbătă (seminarul 9, online) s-a mai făcut o noțiune care *intră la test*: *conversia GIC → APD*. Deci materia = fișa (cap. 11) + FNC și algoritmii de decizie (cap. 4, 9) + GIC → APD (cap. 7) + operațiile LIC cu LR (cap. 8), toate din seminarul 9.]

== Ce trebuie să știi pentru fiecare item

#grid(columns: (1fr, 1fr), gutter: 12pt,
  petest[*P1 · gramatici (3p).* Să scrii o derivare pas cu pas (și una *stângă* sau *dreaptă*), să desenezi arborele, să arăți că o gramatică e ambiguă (un cuvânt, *doi arbori*), să recunoști o gramatică regulată.],
  petest[*P2 · APD (3p).* Stiva ca un contor sau ca o memorie a prefixului; nedeterminismul („ghicește mijlocul”, „ghicește ramura”); acceptare = *stare finală și stivă goală*. Să desenezi automatul și să urmărești configurațiile.],
  petest[*P3 · GIC + conversie (2p).* Catalogul de gramatici (cap. 6) și descompunerea cu $union$, concatenare, $*$. Conversia GIC → APD e mecanică: 2 stări, 3 tipuri de tranziții.],
  petest[*P4 · algoritmic (2p).* Decidabile: $w in L(G)$, $L(G) = emptyset$, $L(G)$ finit, $L(G) inter R = emptyset$, $L(G) subset.eq R$. *Nedecidabile*: $L(G) = Sigma^*$, $L(G_1) = L(G_2)$, $L(G_1) inter L(G_2) = emptyset$, ambiguitatea. Justificarea: reduci la ce e decidabil, cu construcțiile de închidere.],
  petest[*P5 · bonus practic.* De obicei: un APD sau o gramatică cu o greșeală de găsit, un limbaj „din viața reală” (paranteze, expresii, `if`/`else`), un APD cu puține stări.],
  petest[*P6 · bonus teoretic.* O demonstrație scurtă: prin inducție pe lungimea derivării, o proprietate de închidere nouă, un fapt despre FNC sau despre APD (cap. 12).],
)

== Plan de studiu (4 zile)

#tabel(
  columns: (auto, 1fr),
  [*Ziua*], [*Ce faci*],
  [1], [Cap. 1–4: gramatici, derivări, arbori, ambiguitate, gramatici regulate, FNC. Toate problemele din cap. 1–2 fără să te uiți la rezolvare.],
  [2], [Cap. 5–7: APD-uri și conversia GIC → APD. Desenează fiecare APD din catalog și urmărește-l pe un cuvânt.],
  [3], [Cap. 8–10: închidere, operații cu LR, algoritmi, „nu generează exact $L$”. Învață tabelul cu decidabil / nedecidabil.],
  [4], [Cap. 11 și 13: fișa și testul simulat, cronometrat. Apoi recitește capcanele (chenarele roșii) și foaia de memorat.],
)

== Notații folosite

- $e$ = șirul vid; $|w|$ = lungimea lui $w$; $|w|_a$ = numărul de $a$-uri din $w$; $w^R$ = oglinditul lui $w$.
- GIC: $G = (V, Sigma, R, S)$, cu $V$ alfabetul *total* (terminale și neterminale), $Sigma subset.eq V$ terminalele, $V without Sigma$ neterminalele (litere mari), $S in V without Sigma$ simbolul de start, $R subset.eq (V without Sigma) times V^*$ regulile, o mulțime *finită*. Regula $(A, x)$ se scrie $A -> x$; mai multe reguli cu aceeași stângă se scriu $A -> x_1 | x_2$.
- APD: $M = (K, Sigma, Gamma, Delta, s, F)$, cu $Gamma$ alfabetul stivei și $Delta$ o relație *finită*, $Delta subset.eq (K times Sigma^* times Gamma^*) times (K times Gamma^*)$. Tranziția $((p, u, beta), (q, gamma))$ se desenează ca o săgeată $p -> q$ cu eticheta $u, beta \/ gamma$: citește $u$, scoate $beta$ din vârful stivei, pune $gamma$.
- LR = limbaje regulate, LIC = limbaje independente de context, AFD/AFN = automate finite, FNC = forma normală Chomsky (CNF în engleză).
