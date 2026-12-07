#import "tpl.typ": *

= Ce poate apărea la fiecare item

Testul durează *50 de minute*, nota maximă e 12, iar cu 10 iei tot punctul de seminar pentru LIC. P5 și P6 sunt bonusuri: „o nuanță mai practică” și „o nuanță mai teoretică”, cu un tip de cerință pe care nu l-ai mai văzut.

*Testul A* e testul de antrenament dat de asistent (fișa „Recapitulare LFA: Test 2”), rezolvat. *Testele B și C* sunt subiecte complete pe structura anunțată, cu barem, făcute să acopere tot ce lipsește din fișă: gramatici regulate, conversia GIC → APD, FNC și CYK, produsul APD × AFD, scrierea APD-ului ca tuplu, bonusurile. Tabelul de mai jos strânge *toate* cerințele care se pot da la fiecare item și arată unde apare fiecare (de exemplu „B2c” = testul B, problema 2, punctul c).

#tabel(
  columns: (auto, 1fr, auto),
  [*Item*], [*Cerința*], [*Unde*],
  table.cell(rowspan: 9)[*P1* \ 3p \ gramatici],
  [o derivare oarecare, $S =>^* x$ pas cu pas], [A1a, C1a],
  [derivare *stângă* și derivare *dreaptă* pentru același cuvânt], [A1b, B1a, C1a],
  [arborele de derivare], [A1b, B1b, C1b],
  [„verificați dacă $G$ e ambiguă”: un cuvânt, doi arbori (două derivări stângi)], [A1c, B1b, C1c],
  [o gramatică *neambiguă* echivalentă], [A2c, B1c],
  [ce limbaj generează $G$, cu un invariant care o demonstrează], [A1, C1b],
  [gramatică regulată dată: automatul ei, limbajul, varianta la stânga], [B1d],
  [„e regulată gramatica?” vs. „e regulat limbajul?”, la dreapta și la stânga], [C1d],
  [„nu generează exact $L$”: contraexemplu și limbajul real], [A4a],
  table.cell(rowspan: 7)[*P2* \ 3p \ APD],
  [construiești un APD și îl desenezi (stiva = contor)], [A2a, A2c, C2d],
  [construiești un APD *nedeterminist* („ghicește mijlocul”, „ghicește ramura”)], [A2b, A3, B2a],
  [scrii APD-ul ca tuplu, cu $Delta$ ca mulțime de tranziții], [B2b, C2a],
  [urmărești calculul pe un cuvânt acceptat (configurații $tack.r$)], [A4b, B2c, C2b],
  [arăți că un cuvânt *nu* e acceptat (toate drumurile se blochează)], [B2c, C2b],
  [ți se dă un APD: ce limbaj acceptă (și de ce nu e cel cerut)?], [A4b, C2c],
  [APD determinist sau nu?], [B2b, C2a],
  table.cell(rowspan: 3)[*P3* \ 2p],
  [gramatică pentru un limbaj formal (și prin descompunere cu $union$, $dot$, $*$)], [A2, A3, B3a, C3a],
  [conversia GIC → APD (2 stări, cele 3 tipuri de tranziții)], [A6, B3b, C3b],
  [calculul APD-ului obținut, pas cu pas după derivarea stângă], [A6, B3b, C3b],
  table.cell(rowspan: 3)[*P4* \ 2p],
  [decidabile: $w in L(G)$, $w = x y$, $e in L(G)$, finit, $|L(G)| >= k$, $L(G) inter R != emptyset$, $L(G) subset.eq R$], [A5, B4, C4],
  [nedecidabile: $= Sigma^*$, $L(G_1) = L(G_2)$, $L(G_1) inter L(G_2) = emptyset$, $R subset.eq L(G)$], [B4, C4],
  [justificarea: reducere la apartenență / vid, cu construcțiile de închidere], [A5, B4, C4],
  table.cell(rowspan: 3)[*P5* \ bonus practic],
  [găsești greșeala dintr-o gramatică / un APD], [A4],
  [aducerea în FNC și algoritmul CYK], [B5],
  [produsul APD × AFD, desenat], [C5],
  table.cell(rowspan: 2)[*P6* \ bonus teoretic],
  [LIC nu sunt închise la intersecție, complement, diferență; de ce $L inter R$ e LIC], [B6],
  [un limbaj care nu e LIC, dar al cărui complement e LIC], [C6],
)

#petest[*Cum împarți cele 50 de minute.* P1: 10 min. P2: 10 min. P3: 8 min. P4: 6 min. Rămân aproximativ 15 minute pentru bonusuri. Începe cu ce știi sigur (de obicei P3 și P4, care sunt mecanice), apoi P1 și P2, și abia apoi bonusurile. Un bonus început și lăsat la jumătate tot poate lua puncte parțiale: scrie ideea chiar dacă nu termini.]

#capcana[*Ce costă puncte la fiecare test, an de an.*
- O derivare „stângă” în care, la un pas, nu ai înlocuit *cel mai din stânga* neterminal.
- Ambiguitatea arătată cu două derivări care *nu sunt amândouă stângi* (două derivări diferite ale aceluiași arbore nu dovedesc nimic).
- Un APD fără stare finală marcată, sau care se termină cu stiva negoală și tu zici că acceptă.
- La conversia GIC → APD: lipsesc tranzițiile $a, a \/ e$ pentru vreun terminal, sau $Gamma$ conține doar neterminalele.
- La P4: „da” fără algoritm, sau „nu” pentru $L(G) subset.eq R$ (care e decidabilă).]

== Notații

$e$ = cuvântul vid; $|w|_a$ = numărul de $a$-uri din $w$; $w^R$ = oglinditul. Gramatica: $G = (V, Sigma, R, S)$. APD-ul: $M = (K, Sigma, Gamma, Delta, s, F)$, $Delta subset.eq (K times Sigma^* times Gamma^*) times (K times Gamma^*)$. Tranziția $((p, u, beta), (q, gamma))$ se desenează ca o săgeată $p -> q$ cu eticheta $u, beta \/ gamma$: citește $u$, scoate $beta$ din vârful stivei, pune $gamma$ (primul simbol al lui $gamma$ ajunge în vârf). *Acceptare: stare finală și stivă goală, după ce s-a citit tot cuvântul.* În configurația $(q, x, alpha)$, $x$ e ce mai e de citit și $alpha$ stiva, cu vârful la stânga.
