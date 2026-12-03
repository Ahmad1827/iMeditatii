#import "tpl.typ": *

= Foaia de memorat

#set text(size: 9.6pt)
#set par(spacing: 0.6em)

#grid(columns: (1fr, 1fr), gutter: 14pt,
[
  #v(4pt) #text(weight: "bold", fill: albastru)[Definiții, cuvânt cu cuvânt] #v(-2pt)
  - AFD: $delta : K times Sigma -> K$ *totală*, *o* stare inițială. Tranziții: $|K| dot |Sigma|$. Pe orice $w$: *un* calcul, *o* stare la final.
  - AFD cu $F = K$ acceptă $Sigma^*$. AFN cu $F = K$: nu neapărat (se blochează).
  - AFN: $Delta subset.eq K times Sigma^* times K$ *finită*.
  - ER: doar $emptyset$, $a$, $union$, concatenare, $*$. *Fără* $inter$, complement.
  - GIC: $A -> u$. $=>$ = un pas, $scripts(=>)^*$ = oricâți.
  - Gramatică regulată: $A -> w B$ sau $A -> w$, $w in Sigma^*$ (neterminal doar la *dreapta*).
  - APD: acceptă cu stare finală *și* stivă goală. Orice AF e un APD. $|Gamma| = 1$ = contor ($a^n b^n$ merge).

  #v(4pt) #text(weight: "bold", fill: albastru)[$emptyset$ și $e$] #v(-2pt)
  $emptyset^* = {e}$ #h(6pt) $alpha emptyset = emptyset$ #h(6pt) $alpha union emptyset = alpha$ #h(6pt) $alpha emptyset^* = alpha$ #h(6pt) $L L != L$ (în general)

  #v(4pt) #text(weight: "bold", fill: albastru)[Cardinalități] #v(-2pt)
  $Sigma^*$, ER, LR, LIC: infinit *numărabile*. $2^(Sigma^*)$: *nenumărabilă*.

  #v(4pt) #text(weight: "bold", fill: albastru)[Închidere] #v(-2pt)
  #table(columns: (1fr, auto, auto, auto), inset: (x: 4pt, y: 2.5pt), stroke: 0.4pt + gri.lighten(40%),
    [], [*Fin*], [*LR*], [*LIC*],
    [$union$, concat.], [da], [da], [da],
    [$*$], [nu], [da], [da],
    [$inter$], [da], [da], [*nu*],
    [$inter R$], [da], [da], [*da*],
    [complement], [nu], [da], [*nu*],
    [$without$], [da], [da], [*nu*],
    [$without R$], [da], [da], [*da*],
  )
  - $overline(L)$ neregulat $=>$ $L$ neregulat.
  - $L_1 union L_2$ / $L L$ / $L^*$ regulat: *nu* spune nimic despre bucăți.
  - ${L inter R} = "LIC"$ (cu $R = Sigma^*$).
],
[
  #v(4pt) #text(weight: "bold", fill: albastru)[Cel mai strict sens] #v(-2pt)
  finit $subset$ LR $subset$ LIC $subset$ nu-LIC. Răspunsul = *cea mai mică* clasă.
  + Simplifică: parametri care se anulează ($c^(n+p)$, $p >= -n$ → $c^*$), $A inter overline(A) = emptyset$, $emptyset X = emptyset$, $emptyset^* = {e}$.
  + Lungimi mărginite → finit.
  + Memorie mărginită (mod $k$, primele/ultimele $k$ litere, $|v| = 2$) → LR.
  + Un contor / imbricat ($a^n b^n$, $w w^R$, mijlocul, $|w|_b = |w|_c$) → LIC.
  + Trei blocuri legate / încrucișat ($a^n b^n c^n$, $w w$, $i < j < k$) → nu LIC.

  #v(4pt) #text(weight: "bold", fill: albastru)[Să demonstrezi neregularitatea] #v(-2pt)
  Intersectezi cu un regulat și obții un clasic ($b^n c^n$, $a b^n a b^n a$, $a^n d^(2n)$).

  #v(4pt) #text(weight: "bold", fill: albastru)[Pompare] #v(-2pt)
  - LR: $w = x y z$, $y != e$, $|x y| <= n$, $x y^i z in L$.
  - LIC: $w = u v x y z$, $|v y| >= 1$, $|v x y| <= n$, $u v^i x y^i z in L$. Fereastra nu atinge 3 blocuri de lungime $n$.

  #v(4pt) #text(weight: "bold", fill: albastru)[Capcanele din curs] #v(-2pt)
  - „…, deoarece …”: motivul adevărat nu face concluzia adevărată.
  - $forall$: un contraexemplu ajunge. Încearcă $emptyset$, ${e}$, $Sigma^*$, ${a}$.
  - $T => a b a$ (un pas) $!=$ $T scripts(=>)^* a b a$.
  - Gramatică neregulată $!=$ limbaj neregulat.
  - O ER cu $inter$ nu e validă.
  - Cuvintele au lungime finită, mereu.
  - Produsul cartezian nu e o operație pe limbaje.

  #v(4pt) #text(weight: "bold", fill: albastru)[Răspunsurile din curs] #v(-2pt)
  #table(columns: (1fr,) * 10, inset: (x: 2pt, y: 2.5pt), align: center, stroke: 0.4pt + gri.lighten(40%),
    ..("c", "d", "c", "a", "b", "d", "c", "b", "a", "d",
       "d", "c", "b", "b", "d", "c", "b", "d", "a", "d",
       "b", "d", "b", "b", "d", "b", "b", "a", "d", "a").enumerate().map(((i, x)) => [#text(size: 7pt, fill: gri)[#(i + 1)] #x])
  )
],
)
