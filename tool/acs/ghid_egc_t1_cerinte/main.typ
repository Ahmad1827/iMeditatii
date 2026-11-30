#import "tpl.typ": *
#show: ghid

// ------------------------------------------------------------------ copertă
#v(1.6cm)
#text(12pt, fill: gri)[Elemente de Grafică pe Calculator · Tema 1 · Card Games]
#v(2pt)
#block(text(26pt, weight: "bold", fill: albastru)[Hearthstone: codul tău, cerință cu cerință])
#v(2pt)
#text(13pt)[Fiecare cerință din barem: ce se cere, cum ai rezolvat-o, apoi codul care o face, cu fiecare linie explicată.]
#v(0.6cm)
#line(length: 100%, stroke: 1pt + albastru)

Ghidul mare (`egc-tema-1.pdf`) explică tema pe larg, cu desene și exerciții. Ăsta e varianta scurtă, făcută pentru prezentare: urmează *baremul*, cerință cu cerință, și trece prin *toate liniile* din `Tema1.cpp`, `time.cpp`, `shapes.cpp`, `object2D.cpp`, `Tema1.h`, `Card.h`, `Player.h`, `transform2D.h`, `object2D.h` și `shapes.h`. Fiecare linie apare cel puțin o dată, în cerința pe care o rezolvă.

*Cum citești o cerință.* Caseta portocalie spune ce cere enunțul și cât valorează. Caseta albastră spune ideea, în câteva fraze. Apoi vin bucățile de cod, numerotate ca în fișier, fiecare urmată de explicația liniilor ei (`L54` = linia 54).

*Numerele.* Toate exemplele sunt pentru fereastra de *1280 × 720*: `handH = heroZoneH = 115,2`, `halfH = 129,6`, `cardH = 92,16`, `cardW = 64,512`, `cardGap = 12,9024`. Ecranul are originea *jos-stânga* (camera ortografică din `Init`).

#v(0.3cm)
#table(
  columns: (auto, 1fr, auto), stroke: 0.4pt + gri.lighten(50%), inset: (x: 6pt, y: 3.5pt),
  fill: (x, y) => if y == 0 { albastru.lighten(88%) },
  [*Cap.*], [*Cerința*], [*Punctaj*],
  [1], [Scheletul: framework, clase, transformări, mesh-ul pătrat], [—],
  [2], [Tabla de joc: zone, cărți colorate, simboluri, proprietăți, pachete], [20p],
  [3], [Drag & Drop], [35p],
  [4], [Extragerea cărților din pachet], [15p],
  [5], [Organizarea automată în mână și pe tablă], [20p],
  [6], [Sistemul de mana și rundele], [10p],
  [7], [Contur pentru cărțile care pot ataca], [5p],
  [8], [Butonul de terminare a rundei], [5p],
  [9], [Inamicul], [5p],
  [10], [UI: viața eroului și cristalele de mana], [10p],
  [11], [Atac, cărți distruse, sfârșitul jocului], [20p],
  [12], [Săgeata de atac (avansat)], [10p],
  [13], [Timer (avansat)], [10p],
  [14], [Simboluri complexe: inimi, săbii, cercuri (avansat)], [10p],
  [15], [Cărți cu efecte: Lifesteal, Charge, Tank, Silence (avansat)], [25p],
  [16], [Scalare la hover și selectare (avansat)], [—],
  [17], [Shake după atac (avansat)], [—],
)

// ================================================================== 1
= Scheletul: framework, clase, transformări

#cerinta("fără punctaj propriu")[Tot restul stă pe el: o scenă 2D din `gfx-framework`, cu o cameră ortografică cât fereastra, un pătrat unitate din care se desenează orice dreptunghi și matricele de translație, scalare, rotație din laborator.]

#idee[`Tema1` moștenește `SimpleScene`. Framework-ul apelează `Init` o dată, apoi la fiecare cadru `FrameStart`, `Update(dt)`, `FrameEnd`, iar la evenimente `OnMouse…`. Toată starea jocului e în câmpurile clasei. Tot ce se vede e un mesh desenat cu `RenderMesh2D(mesh, matrice, culoare)`; matricea 3 × 3 îl duce din coordonatele lui în pixeli.]

== Clasa `Tema1`

#pas("Tema1.h", 1, 32)[
- *L1–7:* include-ul o singură dată; `vector`, scena de bază a framework-ului și structurile temei (`Card`, `Player`).
- *L10–12:* clasa e în namespace-ul `m1` al laboratoarelor și moștenește `gfxc::SimpleScene` (fereastra, camera, lista de mesh-uri, `RenderMesh2D`).
- *L15–18:* constructor, destructor, `Init` (apelat o dată, la pornire).
- *L21–32:* funcțiile pe care framework-ul le apelează singur (`override`): la fiecare cadru (`FrameStart`, `Update`, `FrameEnd`, `OnInputUpdate`) și la evenimente (taste, mouse, scroll, redimensionare).
]
#pas("Tema1.h", 33, 56)[
- *L33:* `DrawRect` desenează un dreptunghi oarecare; `parent` (implicit identitatea) permite rotirea lui cu cartea (cap. 17).
- *L35–55:* funcțiile temei, fiecare explicată la cerința ei: tabla (`DrawBoard`), pachetul (`FillDeck`, `TakeFromDeck`), jocul (`PlayCard`, `ArrangeZone`, `StartTurn`, `EndTurn`, `EnemyTurn`), desenul (`DrawCard`, `DrawHero`, `DrawMana`, `DrawArrow`), atacul (`CanAttack`, `Attack`, `AttackHero`, `RemoveDead`) și timer-ul.
]
#pas("Tema1.h", 57, 96)[
- *L58–59:* dimensiunea ecranului și înălțimile benzilor (mână, zona eroului, jumătate de tablă).
- *L60:* poziția cursorului în coordonatele scenei.
- *L61–66:* limite (10 cărți în mână, 7 pe tablă), întârzierea inamicului, sfârșitul jocului, modul „alege ținta pentru Silence”.
- *L67–70:* timer-ul (durata turei, cât a rămas, unde se desenează).
- *L72–85:* dimensiunea cărților și pozițiile fixe: pachete, rânduri de mână și tablă, buton, eroi.
- *L87–94:* starea jocului: două pachete, cărțile fiecăruia (din mână, de pe tablă și cele moarte, deosebite prin `zone`) și cei doi jucători.
]

== Cartea și jucătorul

#pas("Card.h", 35, 66)[
- *L37:* unde e cartea: `DECK`, `HAND`, `BOARD` sau `DEAD` (enum-ul de la L10). Toate cărțile unui jucător stau într-un singur vector, iar zona spune unde sunt; de aceea mutarea pe tablă e doar `zone = BOARD`.
- *L38–42:* a inamicului?, trasă cu mouse-ul?, selectată pentru atac?, a atacat tura asta?, e cursorul pe ea?
- *L44–47:* atac, viață, cost de mana și runda în care a fost pusă pe tablă (−1 = încă nu), pentru regula „nu atacă în runda în care a fost pusă”.
- *L49–50:* tipul și efectul (cap. 2 și 15).
- *L52–61:* poziția și dimensiunea *curente* (`x, y, w, h`) și *țintă* (`targetX…targetH`). Logica schimbă doar ținta; `Update` apropie valorile curente de ea în fiecare cadru, deci orice mutare devine animație.
- *L63–64:* unghiul și timer-ul pentru shake (cap. 17).
]

== Transformările 2D

#pas("transform2D.h", 1, 35)[
- *L9–15:* translația cu `(tx, ty)`. Matricea se scrie pe rânduri, ca la curs, dar `glm::mat3` se construiește *pe coloane*, de aceea e transpusă (`glm::transpose`).
- *L17–23:* scalarea cu `sx`, `sy` față de origine.
- *L25–33:* rotația cu `radians` în sens trigonometric, față de origine: `x' = x·cos − y·sin`, `y' = x·sin + y·cos`.
- O compunere `A · B · C` se aplică de la *dreapta la stânga*: întâi `C`, apoi `B`, apoi `A`.
]

== Pătratul unitate

#pas("object2D.h", 1, 16)[
- *L12–14:* declarațiile funcțiilor din laboratorul 3; `fill` alege între contur și plin.
]
#pas("object2D.cpp", 1, 50)[
- *L9–17:* un pătrat e un dreptunghi cu laturile egale.
- *L28–36:* cele patru colțuri, în sens trigonometric, de la colțul stânga-jos.
- *L38–39:* mesh-ul și indicii `0 1 2 3`.
- *L41–46:* fără `fill`, se desenează ca linie închisă (`GL_LINE_LOOP`); cu `fill`, se adaugă `0 2` și indicii devin `0 1 2 | 3 0 2`: două triunghiuri.
- *L48–49:* datele se trimit la GPU; mesh-ul e returnat.
]

== Pornirea scenei

#pas("Tema1.cpp", 1, 53)[
- *L1–14:* include-urile (`ctime` pentru `time`, `cmath` pentru `sin/cos/sqrt/atan2`) și namespace-urile.
- *L17–24:* constructorul și destructorul nu fac nimic: totul se inițializează în `Init`.
- *L29:* inițializează generatorul de numere aleatoare cu ora curentă, ca pachetele să difere de la un joc la altul.
- *L31–33:* rezoluția ferestrei, ca `float`.
- *L35–40:* camera ortografică `[0, screenW] × [0, screenH]`: o unitate în scenă = un pixel, originea jos-stânga. Camera se uită de la `z = 50` spre origine, fără rotație; controlul ei cu tastele/mouse-ul e oprit (`SetActive(false)`), altfel s-ar mișca scena.
- *L43–44:* pătratul unitate `[0, 1]²`, plin, alb: din el iese orice dreptunghi (`DrawRect`).
- *L45–52:* celelalte forme (cap. 2, 12, 14), adăugate în `meshes` după nume.
]
#pas("Tema1.cpp", 548, 568)[
- *L551–552:* la începutul fiecărui cadru, ecranul se golește cu un gri-albăstrui închis.
- *L554–555:* viewport-ul acoperă toată fereastra.
- *L558:* fără test de adâncime: toate formele sunt la `z = 0`, deci ce se desenează *mai târziu* apare *deasupra*. Pe asta se bazează ordinea de desenare din `Update`.
- *L562–568:* `DrawRect(x, y, w, h)`: `M = parent · T(x, y) · S(w, h)`. Pătratul unitate e întâi scalat la `w × h` (colțul rămâne în origine), apoi mutat cu colțul în `(x, y)`, apoi, dacă e cazul, rotit cu cartea (`parent`).
]
#pas("Tema1.cpp", 719, 737)[
- `FrameEnd`, `OnInputUpdate`, `OnKeyPress`, `OnKeyRelease` sunt goale: jocul se controlează doar din mouse.
]
#pas("Tema1.cpp", 906, 914)[
- Scroll-ul și redimensionarea nu sunt folosite (scena rămâne 1280 × 720; mouse-ul e convertit la rezoluția ferestrei, cap. 3).
]

// ================================================================== 2
= Tabla de joc

#cerinta("20p")[Tabla împărțită în două jumătăți (4p), zonele pentru mâini (3p), cărțile ca dreptunghiuri colorate după tip (2p), un simbol geometric pe fiecare carte (2p), proprietățile cărților prin forme (5p), pachetele desenate (4p).]

#idee[Ecranul e împărțit pe orizontală în șase benzi, toate proporționale cu înălțimea: mâna ta, zona eroului tău, jumătatea ta de tablă, jumătatea adversarului, zona eroului lui, mâna lui. Fiecare tip de carte are culoarea, simbolul, costul și efectul lui, într-o singură funcție (`GetTypeStyle`). Proprietățile (mana, atac, viață) sunt coloane de forme mici pe carte, câte una pe unitate.]

== Dimensiunile și pozițiile

#pas("Tema1.cpp", 54, 90)[
- *L54–56:* benzile: `handH = heroZoneH = 0,16 · 720 = 115,2`, `halfH = 0,18 · 720 = 129,6`. Verificare: `4 · 115,2 + 2 · 129,6 = 720`.
- *L57–64:* cursorul pornește din `(0, 0)`; cel mult 10 cărți în mână și 7 pe tablă; inamicul face o acțiune pe secundă (`enemyDelay`); jocul nu s-a terminat; nu se alege încă o țintă pentru Silence.
- *L66–68:* cartea ocupă 80% din înălțimea mâinii (`92,16`), cu raportul 0,7 (`64,512`); spațiul dintre cărți e 20% din lățime (`12,9024`).
- *L70–73:* y-ul rândurilor, fiecare centrat în banda lui: mâna ta `11,52`, tabla ta `230,4 + 18,72 = 249,12`, tabla adversarului `360 + 18,72 = 378,72`, mâna lui `616,32`.
- *L75–79:* eroii au mărimea unei cărți, centrați pe orizontală (`heroX = (1280 − 64,512) / 2 = 607,744`) și în banda lor (`126,72` jos, `501,12` sus).
- *L81–84:* pachetele, în dreapta, la `2 · cardGap` de margine (`x = 1189,68`), pe rândurile mâinilor.
- *L86–89:* butonul de terminare a rundei, lat cât o carte, sub pachet, în mijlocul jumătății tale de tablă (cap. 8).
]

== Benzile tablei

#pas("Tema1.cpp", 570, 583)[
- *L573–574:* mâinile, jos și sus, maro închis.
- *L576–577:* zonele eroilor, maro mai deschis.
- *L579–580:* cele două jumătăți ale tablei, în două nuanțe de verde (cerința de 4p): a ta de la `230,4` la `360`, a lui de la `360` la `489,6`.
- *L582:* linia galbenă de 4 px pe mijloc (`360 ± 2`), care desparte jumătățile.
]

== Tipurile de cărți

#pas("Card.h", 1, 33)[
- *L10:* zonele în care poate fi o carte.
- *L12:* cinci tipuri; `TYPE_COUNT` (= 5) e pus ultimul ca să poată fi alese la întâmplare cu `rand() % TYPE_COUNT`.
- *L14:* efectele speciale (cap. 15).
- *L16–22:* stilul unui tip: culoarea cărții, numele mesh-ului simbolului, costul de mana, efectul.
- *L24–33:* tabelul tipurilor: Tank albastru cu romb (4 mana), Charge portocaliu cu triunghi (3), Lifesteal roșu cu plus (3), Silence mov cu stea (2), Normal gri cu cerc (1). Cartea se distinge astfel prin culoare *și* simbol.
]

== Simbolurile (mesh-urile)

#pas("shapes.h", 1, 28)[
- Declarațiile tuturor formelor; cercul, inima și sabia au un număr implicit de segmente (48, 64, 64).
]
#pas("shapes.cpp", 1, 42)[
- *L1–9:* include-uri; `cmath` pentru `sin` și `cos`.
- *L12–42 (plus):* toate formele sunt în pătratul `[−0,5; 0,5]²`, centrate în origine, ca să poată fi scalate și mutate după centru. Plusul e un dreptunghi orizontal (vârfurile 0–3, grosime `2t = 0,3`) și unul vertical (4–7), fiecare din două triunghiuri (L32–36). Culoarea albă din vârfuri e înlocuită la desen de culoarea dată lui `RenderMesh2D`.
]
#pas("shapes.cpp", 45, 88)[
- *L45–64 (triunghi):* trei vârfuri: jos-stânga, jos-dreapta, sus la mijloc; un singur triunghi.
- *L67–88 (romb):* vârfurile sus, dreapta, jos, stânga; două triunghiuri, `0 3 2` (jumătatea stângă) și `0 2 1` (dreapta).
]
#pas("shapes.cpp", 91, 147)[
- *L91–120 (stea):* un centru (vârful 0) și 10 puncte pe un cerc, alternând raza mare `0,5` (vârfurile, `i` par) cu raza mică `0,2` (scobiturile). Primul punct e la 90° (sus), apoi din 36° în 36°. Indicii fac un *evantai*: triunghiul `0, i+1, i+2`, iar `(i + 1) % points + 1` închide steaua legând ultimul punct de primul.
- *L123–147 (cerc):* același evantai, cu `segments` puncte pe raza `0,5`: un poligon cu 48 de laturi arată ca un cerc.
]

== Cartea desenată

#pas("Tema1.cpp", 408, 446)[
- *L411–413:* cărțile moarte nu se desenează.
- *L415–418:* dimensiunea curentă (mărită la hover, cap. 16); colțul se mută cu jumătate din creștere, ca mărirea să fie *față de centru*.
- *L420–422:* matricea de rotație *în jurul centrului cărții*: `T(c) · R(angle) · T(−c)` (shake, cap. 17). Toate bucățile cărții o primesc ca `parent`, deci se rotesc împreună.
- *L424–433:* conturul: un dreptunghi negru puțin mai mare, desenat *sub* carte (gros de 4% din lățime); mov și gros când cartea e selectată, verde când poate ataca (cap. 7).
- *L435–439:* cărțile din mâna adversarului apar cu spatele: maro, cu un dreptunghi interior mai deschis, toate la fel; nu se desenează nimic altceva.
- *L440–441:* cartea cu culoarea tipului (2p).
- *L442–446:* simbolul tipului (2p), alb, lat de 35% din carte, centrat pe orizontală, la un sfert din înălțime: `M = rotation · T(x + w/2, y + 0,25h) · S(size, size)` — mesh-ul centrat în origine e scalat, apoi mutat cu centrul acolo.
]
#pas("Tema1.cpp", 447, 469)[
- *L448–450:* fiecare unitate e o formă de 12% din lățimea cărții, cu spații de 30% din ea; prima stă sus, sub marginea cărții.
- *L452–458:* trei coloane: costul (cercuri albastre), atacul (săbii galbene), viața (inimi roșii) (5p; formele complexe sunt cap. 14).
- *L460–468:* pentru coloana `s`, x-ul ei; pentru fiecare unitate `v`, câte o formă, de sus în jos (`topY − v · (size + space)`). O carte cu 3 HP are 3 inimi. Și ele primesc `rotation`, ca să se scuture cu cartea.
]

== Pachetele

#pas("Tema1.cpp", 670, 678)[
- *L670:* întâi benzile tablei (sunt fundalul; tot ce urmează apare peste ele).
- *L672–678:* fiecare pachet e desenat ca până la 3 cărți cu spatele, decalate cu 4% din lățime: al tău urcă spre dreapta-sus, al adversarului coboară. Când pachetul are sub 3 cărți, se văd mai puține; gol, dispare (4p).
]

// ================================================================== 3
= Drag & Drop

#cerinta("35p")[Click stânga pe o carte din mână o selectează (test de încadrare în dreptunghi); cât timp butonul e apăsat, cartea urmărește cursorul și e desenată deasupra tuturor; la eliberare, dacă cursorul e pe jumătatea ta de tablă, cartea e plasată și aranjată, altfel se întoarce în mână printr-o animație de translație.]

#idee[Coordonatele mouse-ului vin cu originea *sus-stânga*, scena are originea *jos-stânga*: le convertesc la fiecare eveniment. La apăsare, cartea lovită primește `isDragged = true`. În `Update`, ținta unei cărți trase e cursorul, iar animația o duce acolo. La eliberare verific dreptunghiul jumătății mele (plus mana și locul de pe tablă); dacă plasarea e validă, cartea trece în `BOARD`, altfel își primește înapoi ținta din mână și animația o readuce.]

== Cursorul

#pas("Tema1.cpp", 739, 752)[
- *L742–744:* conversia: `x = mouseX · screenW / res.x`, `y = screenH − mouseY · screenH / res.y`. De exemplu, la `(100, 700)` în fereastră, cursorul e în scenă la `(100, 20)`, în banda mâinii. Împărțirea la rezoluție ține conversia corectă și dacă fereastra are altă mărime decât scena.
- *L746–751:* hover-ul (cap. 16): o carte din mână sau de pe tablă e „sub cursor” dacă `x ≤ cx ≤ x + cardW` și `y ≤ cy ≤ y + cardH`.
]

== Apăsarea

#pas("Tema1.cpp", 754, 775)[
- *L755–758:* în framework, butonul stâng are codul 1.
- *L763–765:* orice alt buton e ignorat.
- *L767–769:* în tura adversarului sau după final, click-ul nu face nimic.
- *L771–775:* poziția click-ului în scenă (`mx`, `my`), salvată și drept cursor.
]
#pas("Tema1.cpp", 848, 857)[
- Dacă click-ul nu a fost pe buton, pe un inamic sau pe o carte de pe tablă (cap. 8, 11), se caută o carte *din mână* sub cursor, cu testul din enunț (`x_min ≤ x ≤ x_max`, `y_min ≤ y ≤ y_max`). Căutarea merge *de la ultima carte spre prima*: dacă două cărți s-ar suprapune, e luată cea desenată deasupra. Cartea găsită devine `isDragged`; `break` oprește căutarea la una.
]

== Urmărirea cursorului și desenarea deasupra

#pas("Tema1.cpp", 597, 601)[
- *L598–601:* ținta cărții trase e cursorul (minus jumătate din carte, ca mouse-ul să fie în centrul ei). Cartea nu sare în cursor: animația din cap. 4 o duce acolo în câteva cadre, deci mișcarea e lină.
]
#pas("Tema1.cpp", 693, 705)[
- *L693–697:* întâi cărțile tale care *nu* sunt trase.
- *L698–700:* apoi cărțile adversarului.
- *L701–705:* la final cartea trasă: fără test de adâncime, ultima desenată e deasupra tuturor.
]

== Eliberarea

#pas("Tema1.cpp", 859, 904)[
- *L862–868:* doar butonul stâng; poziția eliberării, convertită ca la apăsare.
- *L870–875:* câte cărți ai deja pe tablă.
- *L877–882:* cartea trasă (cel mult una) nu mai e trasă.
- *L884–887:* plasare validă: cursorul e pe jumătatea ta de tablă (`0 ≤ x ≤ 1280`, `230,4 ≤ y ≤ 360`, adică între zona eroului tău și linia de mijloc), mai e loc (sub 7 cărți) și ai destulă mana.
- *L888–889:* se plătește costul și cartea e jucată (`PlayCard`, mai jos).
- *L891–898:* Silence (cap. 15): dacă adversarul are pe tablă o carte cu Tank sau Lifesteal, următorul click alege ținta.
- *L899–901:* plasare invalidă: `ArrangeZone(HAND)` îi recalculează ținta în mână, iar animația o întoarce acolo (translația cerută de enunț).
]
#pas("Tema1.cpp", 168, 180)[
- *L171:* jucarea unei cărți = mutarea ei în zona `BOARD`.
- *L172–176:* se reține runda jucătorului care a pus-o (pentru „nu atacă în runda în care a fost pusă”).
- *L178–179:* se reașază ambele zone: mâna (a rămas un gol) și tabla (a venit o carte). Animația face restul.
]

// ================================================================== 4
= Extragerea cărților din pachet

#cerinta("15p")[O carte trasă din pachet apare în zona pachetului și se deplasează, printr-o animație de translație, la locul ei din mână.]

#idee[Pachetul e un vector de cărți generate la început. Când trag o carte, o pun în mână cu poziția *curentă* în pachet și poziția *țintă* calculată de `ArrangeZone`. Animația e una singură pentru tot jocul: în fiecare cadru, fiecare carte parcurge o fracțiune din distanța rămasă până la țintă.]

#pas("Tema1.cpp", 115, 133)[
- *L119–131:* pentru fiecare carte: a cui e; atac și viață aleatoare între 1 și 5; tip aleator dintre cele 5; costul și efectul vin din tip; dimensiunea curentă și țintă = mărimea normală a unei cărți. Cartea e adăugată la sfârșitul pachetului.
]
#pas("Tema1.cpp", 99, 105)[
- *L99–100:* câte 30 de cărți în fiecare pachet.
- *L102–105:* fiecare jucător trage 5 cărți (rămân 25 în pachet, ca în enunț). Prima tură mai trage una (cap. 6).
]
#pas("Tema1.cpp", 135, 166)[
- *L138–140:* pachetul gol nu mai dă cărți.
- *L142–150:* cu 10 cărți în mână nu se mai trage.
- *L152–153:* se ia ultima carte din pachet (vârful lui) și se scoate.
- *L155–162:* cartea intră în mână, dar *poziția ei curentă e pachetul* (al ei sau al adversarului): de acolo pornește animația.
- *L164–165:* se adaugă la cărțile jucătorului și se reașază mâna: ea și cele deja în mână primesc ținte noi.
]

== Animația

#pas("Tema1.cpp", 594, 595)[
- `step = min(1, 8 · dt)`: la 60 de cadre pe secundă, `8 / 60 ≈ 0,133`. Fiecare cadru acoperă 13% din distanța rămasă. Mișcarea încetinește spre final (ease-out) și, fiind înmulțită cu `dt`, are aceeași durată la orice frame rate. `min` o împiedică să depășească ținta la un cadru foarte lent.
]
#pas("Tema1.cpp", 612, 613)[
- Poziția cărților tale se apropie de țintă: `x += (targetX − x) · step`, la fel pentru `y`.
]
#pas("Tema1.cpp", 629, 631)[
- La fel pentru cărțile adversarului (ele nu se măresc și nu se trag, deci doar `x` și `y`).
]

// ================================================================== 5
= Organizarea automată în mână și pe tablă

#cerinta("20p")[Cărțile din mână (și de pe tablă) stau pe un rând, la distanță constantă, cu grupul centrat orizontal; la fiecare schimbare pozițiile se recalculează și cărțile se mută animat, păstrându-și ordinea; pentru ambii jucători.]

#idee[O singură funcție, `ArrangeZone(cărți, zonă)`, calculează ținta fiecărei cărți din zonă. Ea nu mută nimic: doar schimbă ținte, iar animația (cap. 4) face deplasarea. Ordinea se păstrează pentru că se parcurg cărțile în ordinea din vector.]

#pas("Tema1.cpp", 367, 406)[
- *L370–378:* câte cărți sunt în zonă; dacă niciuna, nu e nimic de așezat.
- *L380:* lățimea grupului: `n` cărți și `n − 1` spații. Pentru 3 cărți: `3 · 64,512 + 2 · 12,9024 = 219,34`.
- *L381:* grupul începe la `(1280 − 219,34) / 2 = 530,33`, ca să fie centrat.
- *L383–389:* a `k`-a carte din zonă, în ordinea din vector, primește `targetX = startX + k · (cardW + cardGap)`: pentru 3 cărți `530,33`, `607,74`, `685,16` (cea din mijloc e exact sub erou).
- *L391–403:* y-ul țintă depinde de zonă și de jucător: mâna sau tabla ta, mâna sau tabla adversarului.
- *L404:* `k` crește doar pentru cărțile din zonă, deci golurile (cărți jucate sau moarte) dispar.
- Funcția e apelată la fiecare schimbare: tragere (L165), jucare (L178–179), plasare invalidă (L900), cărți distruse (L241), sfârșitul turei (L272). Cu cel mult 10 cărți în mână și 7 pe tablă, rândul încape mereu pe ecran.
]

// ================================================================== 6
= Sistemul de mana și rundele

#cerinta("10p")[Fiecare jucător începe cu 1 mana; la începutul fiecărei runde capacitatea crește cu 1 (maxim 10) și mana se reumple; o carte se poate plasa doar dacă mana e cel puțin costul ei. La finalul rundei, adversarul primește mana și o carte din pachet.]

#idee[Jucătorul are `mana` (cât are acum) și `maxMana` (capacitatea). `StartTurn` e începutul de rundă pentru oricine: crește capacitatea, reumple mana, reface atacurile și trage o carte. Plasarea scade costul (L887–888).]

#pas("Player.h", 1, 16)[
- *L8:* eroul are 30 de puncte de viață.
- *L9–10:* mana curentă și capacitatea.
- *L11:* runda jucătorului (crește la fiecare tură a lui).
- *L12:* e tura lui?
- *L13–14:* shake-ul eroului când e atacat (cap. 17).
]
#pas("Tema1.cpp", 106, 114)[
- *L107:* începi tu.
- *L108–111:* mana pornește de la 0 la amândoi, pentru că `StartTurn` o crește imediat la 1.
- *L112:* prima ta tură: capacitate 1, mana 1, încă o carte trasă (6 în mână).
]
#pas("Tema1.cpp", 244, 261)[
- *L247–248:* e tura lui; începe o rundă nouă pentru el.
- *L250–253:* capacitatea crește cu 1 până la 10, iar mana se reumple complet.
- *L254:* timer-ul turei pornește de la 30 s (cap. 13).
- *L256–258:* toate cărțile lui pot ataca din nou.
- *L260:* trage o carte din pachet (animată, cap. 4).
- Parametrul se numește tot `player`, deci în funcție ascunde câmpul `player`: se modifică jucătorul primit, tu sau adversarul.
]

// ================================================================== 7
= Contur pentru cărțile care pot ataca

#cerinta("5p")[În timpul rundei tale, cărțile de pe masă care mai pot ataca au un contur de culoare distinctă, care dispare după atac.]

#idee[O singură funcție, `CanAttack`, spune dacă o carte poate ataca acum; desenul o întreabă la fiecare cadru, deci conturul apare și dispare singur.]

#pas("Tema1.cpp", 182, 192)[
- *L185–190:* tura și runda proprietarului cărții (tu sau adversarul).
- *L191:* poate ataca dacă e pe tablă, e tura proprietarului, a fost pusă într-o rundă *anterioară* (sau are Charge, cap. 15) și nu a atacat deja.
]
#pas("Tema1.cpp", 424, 433)[
- Conturul normal e negru și subțire; o carte care poate ataca primește un contur *verde, gros* (8% din lățime). O carte selectată pentru atac are prioritate, cu contur mov. După atac, `hasAttacked = true`, deci `CanAttack` dă `false` și conturul redevine negru.
]

// ================================================================== 8
= Butonul de terminare a rundei

#cerinta("5p")[Un buton la marginea ecranului încheie runda jucătorului; începe tura adversarului.]

#pas("Tema1.cpp", 680, 684)[
- Butonul e verde în tura ta și gri în tura adversarului (poziția lui e calculată în `Init`, L86–89, sub pachetul tău).
]
#pas("Tema1.cpp", 792, 796)[
- Click în dreptunghiul butonului încheie tura.
]
#pas("Tema1.cpp", 263, 280)[
- *L266–275:* dacă era tura ta: se anulează Silence-ul în așteptare, nicio carte nu mai e selectată sau trasă, mâna se reașază (o carte trasă se întoarce), tura ta se termină, începe cea a adversarului (mana, carte nouă), iar el face prima acțiune după o secundă.
- *L276–279:* dacă era tura adversarului: se termină și începe tura ta.
]

// ================================================================== 9
= Inamicul

#cerinta("5p")[În rundele lui, inamicul face mișcări aleatoare: plasează cărți și atacă.]

#idee[Inamicul face *o acțiune pe secundă*, ca să se vadă ce face. La fiecare acțiune, în ordinea priorităților: dacă are o carte selectată, atacă cu ea; altfel, dacă poate, pune o carte aleatoare; altfel selectează un atacator aleator (atacul vine la acțiunea următoare, ca să se vadă selecția); altfel își încheie tura.]

#pas("Tema1.cpp", 585, 592)[
- *L588:* timer-ul turei curge mereu (cap. 13).
- *L590–592:* în tura adversarului, cât jocul nu s-a terminat, `EnemyTurn` primește timpul cadrului.
]
#pas("Tema1.cpp", 282, 307)[
- *L285–289:* numărătoarea inversă: cât `enemyTimer > 0` nu face nimic; la 0 acționează și o ia de la capăt (1 s).
- *L291–307:* o trecere prin cărțile lui: care e selectată, câte sunt pe tablă, care pot ataca și care din mână își permite (cost ≤ mana).
]
#pas("Tema1.cpp", 309, 336)[
- *L310–315:* ai tu pe tablă o carte cu Tank?
- *L317–322:* țintele posibile: toate cărțile tale de pe tablă, sau doar cele cu Tank, dacă există.
- *L324–327:* cu Tank, atacă obligatoriu unul dintre ele (cap. 15).
- *L329–335:* altfel alege la întâmplare una din `n + 1` variante: una dintre cele `n` cărți sau, cu ultima valoare, eroul tău. Pe tabla goală (`n = 0`) atacă sigur eroul.
]
#pas("Tema1.cpp", 338, 365)[
- *L338–341:* dacă mai are loc pe tablă și o carte pe care și-o permite, o alege la întâmplare, plătește și o joacă.
- *L343–354:* dacă e Silence, anulează efectul uneia dintre cărțile tale cu Tank sau Lifesteal, aleasă la întâmplare (cap. 15).
- *L358–362:* altfel selectează un atacator aleator; atacă la acțiunea următoare (L309).
- *L364:* nu mai are ce face: își încheie tura.
]

// ================================================================== 10
= UI: viața eroului și cristalele de mana

#cerinta("10p")[Viața eroului desenată prin forme; în stânga eroului, cristalele de mana pe un rând: albastre cât ai, albe pentru cele consumate, negre pentru cele încă neblocate (capacitatea maximă e 10).]

#pas("Tema1.cpp", 471, 501)[
- *L474–476:* rotația în jurul centrului eroului (shake când e atacat).
- *L478–480:* conturul negru și cartea eroului, aurie.
- *L482–486:* un cerc alb ca simbol.
- *L488–500:* câte o inimă pentru fiecare punct de viață, în coloane de câte 10, de sus în jos (`col = i / 10`, `row = i % 10`): 30 HP = 3 coloane pline. Când eroul pierde viață, dispar inimi.
]
#pas("Tema1.cpp", 503, 525)[
- *L506–509:* romburi de 30% din înălțimea eroului, cu spații de 25% din ele; rândul de 10 se termină la 15% din lățimea eroului în stânga lui.
- *L511–519:* culoarea cristalului `i`: albastru dacă `i < mana` (îl ai), alb dacă `i < maxMana` (deblocat, dar consumat), negru altfel (încă nedeblocat). De exemplu cu 2 din 4: 2 albastre, 2 albe, 6 negre.
- *L521–523:* rombul centrat la `cx`, la jumătatea înălțimii eroului.
]
#pas("Tema1.cpp", 686, 691)[
- *L686:* timer-ul (cap. 13).
- *L688–691:* eroii și mana, ale tale jos, ale adversarului sus.
]

// ================================================================== 11
= Atac, cărți distruse, sfârșitul jocului

#cerinta("20p")[Selectarea unei cărți proprii (5p) și a unei cărți inamice (5p); după atac ambele primesc damage egal cu atacul celeilalte (5p); cărțile cu HP ≤ 0 sunt eliminate (5p); jocul se termină când viața unui erou ajunge la 0 (5p). Eroul e o carte cu 30 HP și 0 ATK.]

#idee[Atacul are doi pași de click. Primul click pe o carte proprie care poate ataca o selectează (contur mov, săgeata spre cursor). Al doilea click pe o carte inamică sau pe eroul inamic face atacul; pe aceeași carte, deselectează.]

#pas("Tema1.cpp", 797, 829)[
- *L798–803:* ai deja o carte selectată?
- *L806–811:* are adversarul pe tablă o carte cu Tank (cap. 15)?
- *L813–821:* click pe o carte inamică de pe tablă (doar cu Tank, dacă există) = atac asupra ei.
- *L823–828:* click pe eroul inamic, dacă nu există Tank = atac asupra eroului.
]
#pas("Tema1.cpp", 830, 846)[
- *L831–835:* click pe una din cărțile tale de pe tablă:
- *L836–837:* dacă era selectată, se deselectează;
- *L838–843:* altfel, dacă poate ataca, devine singura selectată.
- *L844:* click-ul a fost consumat (nu mai ajunge la drag & drop).
]
#pas("Tema1.cpp", 194, 242)[
- *L197–198:* damage simultan: ținta pierde atacul atacatorului, atacatorul pierde atacul țintei. A `3 HP / 2 ATK` contra B `2 HP / 4 ATK`: A rămâne cu `3 − 4 = −1`, B cu `2 − 2 = 0`; mor amândouă.
- *L199–200:* atacatorul a atacat (pierde conturul) și nu mai e selectat.
- *L202–203:* ambele se scutură 0,6 s (cap. 17).
- *L205–207:* Lifesteal (cap. 15).
- *L209–210:* cărțile moarte sunt scoase de pe ambele table.
- *L214–230:* atacul asupra eroului: eroul are 0 ATK, deci doar el pierde viață; dacă ajunge la 0 sau mai jos, jocul se termină.
- *L233–242:* fiecare carte de pe tablă cu HP ≤ 0 trece în `DEAD` (nu mai e desenată, L411) și pierde selecția; tabla se reașază, deci celelalte se strâng animat.
]
#pas("Tema1.cpp", 709, 717)[
- La final, un dreptunghi peste mijlocul ecranului, cu chenar: verde dacă ai câștigat (eroul adversarului are HP ≤ 0), roșu dacă ai pierdut. Click-urile nu mai fac nimic (L767), iar inamicul și timer-ul se opresc (L590, `UpdateTimer`).
]

// ================================================================== 12
= Săgeata de atac

#cerinta("10p, avansat")[În timpul selecției atacului, o săgeată de la cartea selectată la cursor, care urmărește cursorul.]

#idee[Mesh-ul săgeții are lungimea 1, de-a lungul axei x, cu coada în origine. O întind cât distanța până la cursor, o rotesc spre cursor cu `atan2` și o mut cu coada în centrul cărții.]

#pas("shapes.cpp", 149, 176)[
- *L155–158:* corpul: dreptunghiul `[0; 0,75] × [−0,15; 0,15]`.
- *L160–162:* vârful: triunghiul `(0,75; −0,5)`, `(1; 0)`, `(0,75; 0,5)`.
- *L165–171:* două triunghiuri pentru corp, unul pentru vârf. Săgeata merge de la `(0, 0)` la `(1, 0)`.
]
#pas("Tema1.cpp", 526, 546)[
- *L529–533:* doar pentru cartea ta selectată.
- *L534–535:* coada, în centrul cărții.
- *L536–539:* vectorul spre cursor, lungimea lui și unghiul. `atan2(dy, dx)` dă unghiul corect în toate cadranele (cu `atan(dy / dx)` o săgeată spre stânga ar arăta spre dreapta).
- *L541–544:* `M = T(sx, sy) · R(angle) · S(length, 0,6 · cardW)`: săgeata e întinsă la lungimea dorită (și îngroșată), rotită spre cursor, mutată cu coada în carte. Roșie.
]
#pas("Tema1.cpp", 707, 707)[
- Săgeata se desenează după cărți, deci peste ele.
]

// ================================================================== 13
= Timer

#cerinta("10p, avansat")[Fiecare rundă a jucătorului durează cel mult 30 s; timer-ul e desenat ca două dreptunghiuri suprapuse (fundalul de dimensiune maximă și unul care se scalează cu timpul rămas); la expirare, butonul de terminare se „apasă” singur.]

#pas("Tema1.cpp", 91, 98)[
- *L91–92:* 30 s pe tură.
- *L93–97:* bara e lată cât butonul și înaltă de un sfert din spațiul liber al benzii de tablă (`9,36`), lângă linia de mijloc: sub ea în tura ta, deasupra ei în tura adversarului.
]
#pas("time.cpp", 1, 35)[
- *L10–12:* după final, timpul se oprește.
- *L14–18:* timpul scade cu durata cadrului; la 0, tura se încheie singură (ca butonul). Timer-ul merge și în tura adversarului, deci nici ea nu poate dura peste 30 s; `StartTurn` îl repornește (L254).
- *L24–27:* bara e lângă jumătatea jucătorului care e la rând.
- *L29–30:* chenarul și lățimea proporțională cu timpul rămas: la 15 s din 30, jumătate din bară.
- *L32–34:* trei dreptunghiuri: chenarul negru, fundalul gri (dimensiunea maximă) și bara galbenă care se micșorează.
]

// ================================================================== 14
= Simboluri complexe: inimi, săbii, cercuri

#cerinta("10p, avansat")[HP ca inimi, ATK ca săbii, MP ca cercuri, generate procedural din formulele polare date: inima `r(θ) = a(1 − cos θ)`, sabia `r(θ) = a + b·sin(nθ) / (c + cos(mθ))`, cercul `r(θ) = r`.]

#idee[O formă polară se desenează ca evantai: un vârf în interior și `segments` puncte pe contur, la unghiuri egale, fiecare la distanța `r(θ)`. Le-am rotit, scalat și deplasat ca fiecare să încapă în pătratul `[−0,5; 0,5]²`, ca restul formelor. Cercul e cel din cap. 2.]

#pas("shapes.cpp", 178, 205)[
- *L182–183:* `a = 0,38` dă mărimea; `offsetY = 0,875 · a` centrează inima vertical.
- *L188:* vârful din centru al evantaiului (în interiorul inimii).
- *L190–194:* cardioida `r = a(1 − cos θ)`: în forma ei obișnuită e culcată, cu vârful spre dreapta. Punctul e pus la `(−r·sin θ, r·cos θ)`, adică rotit cu 90°, ca inima să stea cu vârful în jos; apoi urcat cu `offsetY`.
- *L196–200:* evantaiul închis, ca la cerc.
]
#pas("shapes.cpp", 208, 241)[
- *L212–216:* parametrii formulei: `a = 0,3`, `b = 0,1`, `c = 1,05`, `n = 3`, `m = 2`. `c` puțin peste 1 face numitorul `c + cos 2θ` aproape 0 la `θ = 90°` și `270°`: acolo raza crește brusc și dă lama.
- *L217–219:* scalarea pe verticală și orizontală și deplasarea, ca sabia să încapă în pătrat.
- *L226–230:* `r(θ)` din formulă, apoi punctul `(0,9·r·cos θ, −0,38·r·sin θ + offsetY)`; minusul întoarce forma, cu vârful lamei în sus.
- *L232–236:* evantaiul.
]
Folosite pe carte în L452–466 (cerc albastru = mana, sabie galbenă = atac, inimă roșie = viață) și pe erou în L488–500.

// ================================================================== 15
= Cărți cu efecte speciale

#cerinta("25p, avansat")[Lifesteal (5p): după atac, ATK-ul atacatorului se adaugă la viața eroului. Charge (5p): poate ataca din runda în care a fost pusă. Tank (10p): adversarul trebuie să distrugă întâi cărțile cu Tank. Silence: când e pusă, anulează Lifesteal sau Tank la o carte aleasă.]

#idee[Efectul vine din tip (`GetTypeStyle`, cap. 2) și e salvat în carte, ca Silence să-l poată șterge (`effect = EFFECT_NONE`) fără să schimbe tipul.]

== Lifesteal și Charge

Lifesteal e în `Attack` și `AttackHero` (L205–207 și L223–225): `owner.hp += attacker.atk`, unde `owner` e jucătorul atacatorului. Charge e în `CanAttack` (L191): `card.round < round || card.effect == EFFECT_CHARGE`, deci o carte cu Charge poate ataca și în runda în care a fost pusă.

== Tank

Pentru tine: L806–811 află dacă adversarul are Tank pe tablă; atunci L815 acceptă ca țintă doar cărțile cu Tank și L823 interzice atacul asupra eroului. Pentru inamic: L310–327 face la fel, iar ținta e aleasă dintre cărțile tale cu Tank.

== Silence

#pas("Tema1.cpp", 776, 790)[
- Când ai pus o carte Silence și adversarul avea ce să piardă (L891–898), `isSilencing` e `true`: următorul click trebuie să fie pe o carte inamică de pe tablă *cu Tank sau Lifesteal*; efectul ei devine `EFFECT_NONE` și modul se încheie. Un click în altă parte nu face nimic (L789).
- Inamicul își alege singur ținta la întâmplare (L343–354).
]
#atentie[Cât timp `isSilencing` e activ, nici butonul de terminare nu merge: verificarea lui (L792) vine după `return`-ul de la L789. Din modul ăsta ieși doar alegând o țintă sau când expiră timer-ul (`EndTurn` îl anulează, L267). Bine de știut dacă ești întrebat.]

// ================================================================== 16
= Scalare la hover și selectare

#cerinta("avansat")[Cartea de sub cursor se mărește puțin; cartea selectată, puțin mai mult.]

#pas("Tema1.cpp", 602, 611)[
- *L603–608:* 1,3 pentru cartea selectată, 1,15 pentru cea de sub cursor (hover, din `OnMouseMove`, L746–751), altfel 1.
- *L609–610:* dimensiunea țintă.
]
#pas("Tema1.cpp", 614, 615)[
- Lățimea și înălțimea curente se apropie de țintă cu aceeași animație ca poziția, deci mărirea e lină. `DrawCard` mută colțul cu jumătate din creștere (L417–418), ca mărirea să fie în jurul centrului.
]

// ================================================================== 17
= Shake după atac

#cerinta("avansat")[Cărțile implicate într-un atac se scutură: rotația lor alternează de câteva ori între două praguri.]

#idee[Atacul pune `shakeTimer = 0,6` (L202–203, L220–221). Cât timp e pozitiv, unghiul sare între `+0,15` și `−0,15` rad (≈ 8,6°), schimbând semnul la fiecare 0,05 s: `(int)(t · 20)` crește cu 1 la fiecare 1/20 s, iar paritatea alege semnul. În 0,6 s sunt 12 schimbări. La 0, unghiul revine la 0. Desenul rotește cartea în jurul centrului (L420–422, L474–476).]

#pas("Tema1.cpp", 616, 628)[
- Pentru cărțile tale: timer-ul scade cu `dt`; cât e pozitiv, unghiul alternează; la final, timer și unghi 0.
]
#pas("Tema1.cpp", 632, 644)[
- La fel pentru cărțile adversarului.
]
#pas("Tema1.cpp", 645, 668)[
- La fel pentru cei doi eroi, atacați prin `AttackHero` (L221).
]

#v(0.5cm)
#prezentare[Ordinea în care merge un cadru (`Update`): timer → inamic → animații (poziție, mărime, shake) → tabla → pachete → buton → timer → eroi și mana → cărțile tale → ale adversarului → cartea trasă → săgeata → ecranul de final. Ce e desenat mai târziu e deasupra, pentru că testul de adâncime e oprit (L558).]
