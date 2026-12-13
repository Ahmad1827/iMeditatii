#import "tpl.typ": *

#text(16pt, weight: "bold", fill: magenta)[Ce s-a schimbat față de ghidul vechi]
#v(2pt)
#line(length: 100%, stroke: 1pt + magenta)

Ghidul vechi e „Semafoare: tot ce intră la testul de curs” (tot în tab-ul ACS). Am păstrat toate problemele, toate variantele și numerotarea secțiunilor. Fiecare schimbare de mai jos are în text o cutie mov.

#tabel(columns: (auto, auto, 1fr),
  [*Unde*], [*Tip*], [*Ce*],
  [3.2], [adăugat], [Varianta de la curs a cititorilor–scriitorilor (semafor binar divizat, pasarea ștafetei), scrisă complet. Ghidul vechi doar o pomenea.],
  [3.5], [corectat], [Fumătorii: toți cei 3 agenți, 3 pusheri și 3 fumători, nu doar câte unul cu „la fel pentru ceilalți”.],
  [4.2], [corectat], [Frizeria lui Hilzer e secțiunea *5.4* din carte, nu 5.3.],
  [4.2], [adăugat], [Varianta din carte a frizeriei (rendezvous la sfârșit), scrisă complet.],
  [4.5, 5.2, 9.4, 12.3], [corectat], [`Serf`, `Barbat`, `MasinaSud`, `Prude` scriși întregi (în ghidul vechi: „e simetric”).],
  [4.6], [corectat], [Schița cu mai multe vagoane era greșită (o singură coadă de coborâre). Varianta corectă e în 12.5.],
  [5.4], [precizat], [Trei `P` separate *nu* înseamnă `wait(3)` și sunt permise; problema soluției din carte e alta (jetoane ținute pe jumătate).],
  [5.7], [precizat], [Faneuil Hall: de ce citirea lui `intrati` nu e o cursă.],
  [5.8], [adăugat], [Cantina: cod complet (ghidul vechi avea doar ideea). Regula „nu te așezi lângă cineva care pleacă” nu e cerută și nu e garantată.],
  [6.4], [adăugat], [Varianta cu turnichet a Exemplului 1, scrisă complet.],
  [6.4], [precizat], [Ce se întâmplă de fapt dacă testul `count == N` e mutat în afara mutex-ului.],
  [7.2], [adăugat], [H#sub[2]O cu o barieră și *înainte* de `bound()` (respectă textul enunțului cuvânt cu cuvânt), scris complet și verificat.],
  [8.3], [corectat], [Ordinea strictă: `{1, 0, ..., 0}` punea jetonul pe `s[0]`, nu pe `s[1]` (blocaj luat literal), iar `V(s[N + 1])` ieșea din vector.],
  [9.2], [precizat], [Coborârea în arbore fără `Nod **`, cu două ramuri.],
  [9.3], [adăugat], [Varianta cu numărare exactă, scrisă complet.],
  [9.6], [corectat], [Pipeline-ul: bufferele ca vectori, cu inițializarea întreagă.],
  [10.1], [precizat], [`root->parinte = NULL` (altfel urcarea spre rădăcină nu se oprește).],
  [11.2], [corectat], [Foaia de memorat: am adăugat tiparul *coadă FIFO*.],
  [peste tot], [corectat], [Fără prescurtări: lightswitch-ul scris întreg (nu `lock` / `unlock`), vectorii inițializați cu `for` (nu `{0, ..., 0}`), buclele cu condiție reală (nu `while (...)`).],
)

#v(4pt)
#verificat[Fiecare soluție a fost rulată de un simulator care încearcă mii de ordini aleatoare ale firelor: soluțiile ghidului vechi cu `tool/acs/ghid_apd_test/check.py`, iar ce am adăugat aici (3.2 varianta 4, 5.8, 7.2 cu două bariere) cu `tool/acs/ghid_apd_zero/check_extra.py`. Toate trec.]
