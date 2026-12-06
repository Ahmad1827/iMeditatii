#import "tpl.typ": *

= Proprietăți algoritmice ale LIC (P4)

Întrebarea are forma: „Dat fiind un GIC $G$ (sau un APD $M$), se poate determina algoritmic dacă …?” Răspunsul e *da* (și descrii algoritmul) sau *nu* (problema e nedecidabilă). Un APD se transformă oricând într-o GIC și invers, deci e același lucru.

== Cei doi algoritmi de bază (seminarul 9)

#teorema(t: "1. Apartenența: $w in L(G)$?")[
  Decidabilă.
  - Dacă $w = e$: verificăm dacă $S$ e *anulabil* ($S =>^* e$), prin marcarea de la FNC (pasul 3): marcăm $A$ cu $A -> e$, apoi orice $A$ cu o regulă $A -> x$ cu tot $x$ marcat; repetăm. $e in L(G) <=> S$ marcat.
  - Dacă $w != e$, $|w| = n$: aducem $G$ în FNC, $G'$, cu $L(G') = L(G) without {e}$. Orice derivare a lui $w$ în $G'$ are *exact $2 n - 1$ pași*, iar $R$ e finită, deci sunt *finit* de multe derivări de $2 n - 1$ pași. Le încercăm pe toate. (Mai rapid: CYK, $O(n^3)$, cap. 4.)
]

#teorema(t: "2. Vidul: $L(G) = emptyset$?")[
  Decidabilă, prin *marcarea neterminalelor care pot genera un șir* (de terminale):
  + (a) pentru orice regulă $A -> x$ cu $x in Sigma^*$ (în FNC: $A -> a$), marcăm $A$;
  + (b) pentru orice regulă $A -> x$ în care *toate* neterminalele din $x$ sunt deja marcate (în FNC: $A -> B C$ cu $B, C$ marcate), marcăm $A$;
  + repetăm (b) până nu se mai marchează nimic (cel mult $|V without Sigma|$ runde).
  $L(G) != emptyset <=> S$ e marcat.
]

#problema[Marcarea][
  $G$: $S -> A B | C A$, $A -> a$, $B -> B C | A B$, $C -> a B | b$. E $L(G)$ vid? Dar pentru $S -> A B | B C$, $A -> a A | A B$, $B -> b | b B$, $C -> C A | A C$?
][
  (1) Runda 1: $A$ ($A -> a$), $C$ ($C -> b$). Runda 2: $S$ ($S -> C A$, ambele marcate). $B$ nu se marchează niciodată: ambele reguli conțin $B$. $S$ marcat, deci $L(G) != emptyset$ (de exemplu $S => C A => b a$). $B$ e inutil.

  (2) Runda 1: $B$ ($B -> b$). Runda 2: nimic: $A$ are nevoie de $A$, $C$ de $C$, $S -> A B$ de $A$, $S -> B C$ de $C$. $S$ nemarcat: $L(G) = emptyset$.
]

== Alte probleme decidabile (se reduc la cele două)

#tabel(
  columns: (1fr, 1.7fr),
  [*Întrebarea*], [*Algoritmul*],
  [$e in L(G)$?], [$S$ anulabil (marcare).],
  [$L(G)$ finit?], [FNC, elimini neterminalele inutile; $L$ infinit $<=>$ graful „$A -> B$ dacă $A -> B C$ sau $A -> C B$” are un ciclu.],
  [$L(G) inter R = emptyset$? ($R$ dat ca AF / ER)], [APD pentru $G$ (cap. 7) $times$ AFD pentru $R$ (cap. 8) $->$ APD $->$ GIC; testezi vidul.],
  [$L(G) subset.eq L(M)$, $M$ AFD?], [$<=> L(G) inter overline(L(M)) = emptyset$; $overline(L(M))$: inversezi stările finale ale AFD-ului. Apoi ca mai sus.],
  [$L(G)$ conține un cuvânt cu o proprietate *regulată* (lungime impară, începe cu $a$, conține $a b$…)?], [$L(G) inter R != emptyset$, cu $R$ = cuvintele cu proprietatea.],
  [$w = x y$ cu $x in L(G_1)$, $y in L(G_2)$?], [$|w| + 1$ tăieturi; pentru fiecare, două teste de apartenență. Sau: $w in L(G_1) L(G_2)$ (gramatica $S -> S_1 S_2$).],
  [Un prefix / sufix / subcuvânt al lui $w$ e în $L(G)$?], [Finit de mulți candidați ($O(|w|^2)$), câte un test de apartenență.],
  [$|L(G)| >= k$?], [Dacă e infinit, da. Dacă e finit, toate cuvintele au lungimea $< 2^(|V without Sigma|)$ (în FNC); le enumeri.],
)

== Probleme nedecidabile (de știut pe de rost)

#tabel(
  columns: (1fr, 1.6fr),
  [*Întrebarea*], [*De ce nu merge trucul*],
  [$L(G) = Sigma^*$?], [ar cere complementul unui LIC, care nu e LIC],
  [$L(G_1) = L(G_2)$?], [cu $G_2$ care generează $Sigma^*$ ar decide problema de mai sus],
  [$L(G_1) subset.eq L(G_2)$?], [$L(G_1) inter overline(L(G_2))$: complementul nu e LIC],
  [$L(G_1) inter L(G_2) = emptyset$?], [intersecția a două LIC nu e LIC (două stive)],
  [$R subset.eq L(G)$, $R$ regulat?], [cu $R = Sigma^*$ e $L(G) = Sigma^*$],
  [$L(G) = R$, $R$ regulat?], [la fel],
  [$G$ e ambiguă?], [nedecidabilă],
  [$L(G)$ e regulat? $overline(L(G))$ e LIC?], [nedecidabile],
)

#capcana[Asimetria: $L(G) subset.eq R$ e *decidabilă* (complementul lui $R$ e regulat), dar $R subset.eq L(G)$ e *nedecidabilă* (ar trebui complementul lui $L(G)$). La fel: $L(G) inter R = emptyset$ decidabilă, $L(G_1) inter L(G_2) = emptyset$ nedecidabilă. Uită-te mereu *de partea cui* e complementul sau intersecția.]

== Șablonul de răspuns pentru P4

#petest[
  „*Da*, se poate. (1) Construim [GIC/APD] pentru [limbajul auxiliar], folosind faptul că LIC sunt închise la [operația] (construcția: …). (2) Problema devine [$w in L(G')$ / $L(G') = emptyset$], decidabilă prin [algoritmul FNC cu $2 n - 1$ pași / marcarea neterminalelor]. Toți pașii sunt construcții efective, deci avem un algoritm.”

  „*Nu*, problema e nedecidabilă: [un caz particular cunoscut, de exemplu $L(G) = Sigma^*$]. Trucul obișnuit nu merge pentru că LIC nu sunt închise la [complement / intersecție].”
]

#problema[Fișa 5a: $L(G) subset.eq L(M)$, $M$ AFD][
  Se poate decide?
][
  Da. $L(G) subset.eq L(M) <=> L(G) inter overline(L(M)) = emptyset$. (1) $overline(L(M))$: AFD-ul $M$ cu $F$ înlocuit de $K without F$ (merge pentru că $delta$ e totală). (2) APD pentru $L(G)$ prin conversia GIC → APD. (3) Produsul APD × AFD dă un APD pentru $L(G) inter overline(L(M))$, deci o GIC $G'$. (4) Testăm $L(G') = emptyset$ prin marcare.
]

#problema[$L(M_1) inter L(M_2) != emptyset$, $M_1$ APD, $M_2$ AFN][
  Se poate decide?
][
  Da: AFN → AFD (submulțimi), produs APD × AFD, APD → GIC, marcare. Dacă $M_2$ ar fi tot un APD: nu (nedecidabilă).
]

#problema[Infinit de multe cuvinte care încep cu $a$?][
  Dat $G$, conține $L(G)$ o infinitate de cuvinte care încep cu $a$?
][
  Da: $L(G) inter a Sigma^*$ e LIC (produs cu AFD-ul lui $a Sigma^*$); apoi testul de finitudine (FNC, eliminarea neterminalelor inutile, ciclu în graf).
]
