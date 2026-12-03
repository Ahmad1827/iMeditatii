#import "tpl.typ": *

= Expresii regulate

#defn(t: "Definiție (ER)")[
  Expresiile regulate peste $Sigma$ se construiesc *doar* din:
  - $emptyset$ și fiecare simbol $a in Sigma$ (expresiile de bază);
  - dacă $alpha, beta$ sunt ER: $(alpha union beta)$, $(alpha beta)$, $alpha^*$.

  Limbajul: $cal(L)(emptyset) = emptyset$, $cal(L)(a) = {a}$, $cal(L)(alpha union beta) = cal(L)(alpha) union cal(L)(beta)$, $cal(L)(alpha beta) = cal(L)(alpha) cal(L)(beta)$, $cal(L)(alpha^*) = cal(L)(alpha)^*$.
]

#capcana[
  - $inter$, complementul, diferența și „$+$” *nu* sunt operații ale ER. O expresie care conține $inter$ *nu e o expresie regulată validă*, chiar dacă limbajul ei e regulat (grila 26).
  - $e$ nu e expresie de bază: se scrie $emptyset^*$ (în practică se folosește $e$ ca prescurtare).
]

== Identitățile care apar la grilă

#tabel(columns: (auto, 1fr),
  [*Identitate*], [*De ce*],
  [$emptyset^* = e$], [steaua conține mereu $e$; din $emptyset$ nu mai ai ce lipi],
  [$alpha emptyset = emptyset alpha = emptyset$], [concatenarea cu „niciun cuvânt” nu produce niciun cuvânt],
  [$alpha union emptyset = alpha$], [reuniunea cu mulțimea vidă],
  [$alpha emptyset^* = alpha e = alpha$], [atenție: $emptyset^*$ *nu* anulează, $emptyset$ anulează],
  [$(alpha^*)^* = alpha^*$, #h(4pt) $alpha^* alpha^* = alpha^*$], [],
  [$(alpha union beta)^* = (alpha^* beta^*)^* = (alpha^* union beta^*)^*$], [orice amestec de $alpha$ și $beta$],
  [$(a union b)^* b^* = (a union b)^*$], [$b^*$ adaugă cuvinte deja prezente],
)

#petest[Pentru „care ER generează $emptyset$?” caută un $emptyset$ *concatenat* (nu stelat, nu reunit): $1^* emptyset = emptyset$, dar $emptyset^* = {e} != emptyset$ și $emptyset^*(emptyset union 0^*) = 0^*$.]

#petest[Pentru „care ER e echivalentă cu $E$?” elimini întâi $emptyset$ și $emptyset^*$ cu tabelul de mai sus, apoi testezi cuvintele scurte ($e$, $a$, $b$, $a b$, $b a$). Un singur cuvânt diferit ajunge ca să elimini o variantă.]

Orice limbaj regulat are *infinit de multe* ER echivalente: $alpha union emptyset$, $alpha emptyset^*$, $(alpha union emptyset)$, … Deci „nu se poate scrie altă ER echivalentă cu $alpha$” e *mereu* fals (grila 11).

= Automate finite

#defn(t: "AFD")[
  $M = (K, Sigma, delta, s, F)$: $K$ finită, *o singură* stare inițială $s in K$, $F subset.eq K$, $delta : K times Sigma -> K$ *funcție totală*.
  - Exact o tranziție pentru fiecare pereche (stare, simbol) $=>$ *numărul de tranziții* este $|K| dot |Sigma|$ (grila 4).
  - Pe un cuvânt $w$ există *un singur* calcul, deci $(s, w) scripts(tack.r)^* (q, e)$ pentru *exact o* stare $q$ (grila 6).
  - Toate stările finale ($F = K$) $=>$ orice cuvânt se termină într-o finală $=> cal(L)(M) = Sigma^*$ (grila 15).
]

#defn(t: "AFN")[
  $M = (K, Sigma, Delta, s, F)$, cu $Delta subset.eq K times Sigma^* times K$ o *relație finită* (poate avea tranziții pe $e$ sau pe cuvinte, poate lipsi o tranziție, pot fi mai multe). $M$ acceptă $w$ dacă *există* un calcul care citește tot $w$ și se oprește într-o stare finală.
  - $Delta$ e finită prin definiție $=>$ un AFN *nu* poate avea o infinitate de tranziții (grila 1).
  - Un AFN se poate *bloca* (nicio tranziție posibilă). Cu toate stările finale, el acceptă exact cuvintele pe care le poate citi *până la capăt* fără să se blocheze; un AFN fără nicio tranziție acceptă doar ${e}$. Două AFN-uri cu $F = K$ pot avea limbaje diferite (grila 15).
]

#teorema(t: "Echivalență (Kleene)")[ AFD $equiv$ AFN $equiv$ ER $equiv$ gramatici regulate: toate descriu exact limbajele regulate. Orice limbaj *finit* e regulat. ]

#capcana[
  - Numărul de *funcții* $delta$ posibile e $|K|^(|K| dot |Sigma|)$; numărul de *tranziții* ale unui AFD dat e $|K| dot |Sigma|$. Grila le amestecă.
  - $|F|$ nu e legat de limbaj: un AFD pentru ${w}$ poate avea și stări finale inaccesibile, deci $|F| >= 1$ oarecare.
  - $|w| > 0$ nu e garantat: limbajul poate fi ${e}$.
]
