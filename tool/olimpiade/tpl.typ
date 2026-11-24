// Șablonul ghidurilor de olimpiadă: o problemă OJI rezolvată pe puncte, linie cu linie.
#import "@preview/mitex:0.2.5": mi

#let albastru = rgb("#1f5fa8")
#let mov = rgb("#6a3fa0")
#let rosu = rgb("#b03a2e")
#let verde = rgb("#1e7a46")
#let gri = rgb("#5d6d7e")
#let portocaliu = rgb("#b9770e")
#let auriu = rgb("#a67c00")

#let cutie(titlu, culoare, corp) = block(
  width: 100%,
  inset: (x: 10pt, y: 8pt),
  radius: 3pt,
  stroke: (left: 3pt + culoare),
  fill: culoare.lighten(93%),
  breakable: true,
)[#if titlu != none [#text(weight: "bold", fill: culoare.darken(15%))[#titlu] #h(2pt)]#corp]

#let idee(t: "Idee.", corp) = cutie(t, albastru, corp)
#let obs(t: "Observație.", corp) = cutie(t, mov, corp)
#let capcana(t: "Capcană.", corp) = cutie(t, rosu, corp)
#let dece(t: "De ce e corect.", corp) = cutie(t, verde, corp)
#let limita(t: "Unde se oprește.", corp) = cutie(t, portocaliu, corp)
#let sfat(t: "Sfat de concurs.", corp) = cutie(t, gri, corp)

#let mono(t) = text(font: "DejaVu Sans Mono", size: 0.92em, t)

#let tabel(..args) = align(center, table(
  stroke: 0.5pt + gri.lighten(40%),
  inset: (x: 6pt, y: 4pt),
  align: left + horizon,
  fill: (x, y) => if y == 0 { albastru.lighten(88%) },
  ..args,
))

// Un fișier de intrare sau de ieșire, așa cum e pe disc.
#let fisier(nume, continut) = block(width: 100%, breakable: false, above: 0.6em, below: 0.6em)[
  #block(width: 100%, fill: gri.lighten(80%), inset: (x: 8pt, y: 3pt), radius: (top: 3pt), below: 0pt)[
    #text(8pt, weight: "bold", font: "DejaVu Sans Mono")[#nume]
  ]
  #block(width: 100%, fill: rgb("#fbfcfc"), stroke: 0.5pt + gri.lighten(60%), inset: (x: 8pt, y: 5pt), radius: (bottom: 3pt))[
    #set text(8.4pt)
    #raw(continut, block: true)
  ]
]

#let sc = (mono: mono, mi: mi, fisier: fisier, tabel: tabel, albastru: albastru)

// Un exemplu: intrarea și ieșirea alăturate.
#let exemplu(nume, intrare, iesire) = grid(
  columns: (1fr, 1fr), column-gutter: 10pt,
  fisier(nume + ".in", intrare), fisier(nume + ".out", iesire),
)

// O sursă din gen.json, bloc cu bloc: textul blocului, apoi fiecare linie cu
// numărul ei, codul și ce face (rândurile fără notă rămân doar cu codul).
#let cod(g, nume) = {
  let s = g.surse.at(nume)
  block(width: 100%, above: 1em, below: 0.4em, sticky: true)[
    #box(fill: gri.lighten(80%), inset: (x: 8pt, y: 4pt), radius: 3pt)[
      #text(8.5pt, weight: "bold", font: "DejaVu Sans Mono")[#s.fisier]
    ]
    #h(6pt) #text(8.5pt, fill: gri)[#s.linii linii · #s.puncte puncte]
  ]
  for b in s.blocuri {
    if b.text != "" {
      block(above: 0.9em, below: 0.5em, sticky: true, eval(b.text, mode: "markup", scope: sc))
    }
    if b.randuri.len() > 0 {
      block(width: 100%, breakable: true, above: 0.3em, below: 0.6em, table(
        columns: (2.1em, 1.25fr, 1fr),
        stroke: none,
        inset: (x: 4pt, y: 2.6pt),
        fill: (x, y) => if x < 2 { rgb("#f6f8f9") } else if calc.odd(y) { rgb("#fdfefe") },
        ..b.randuri.map(r => (
          align(right, text(7.6pt, fill: gri.lighten(10%), font: "DejaVu Sans Mono")[#r.at(0)]),
          text(7.9pt, raw(r.at(1), lang: "cpp")),
          if r.at(2) == "" { [] } else { text(8.6pt, eval(r.at(2), mode: "markup", scope: sc)) },
        )).flatten(),
      ))
    }
  }
}

// Sursa întreagă, fără note: de copiat.
#let curat(g, nume) = {
  let s = g.surse.at(nume)
  block(width: 100%, breakable: true, above: 0.8em, below: 0.8em)[
    #block(width: 100%, fill: gri.lighten(80%), inset: (x: 8pt, y: 4pt), radius: (top: 3pt), below: 0pt, sticky: true)[
      #text(8.5pt, weight: "bold", font: "DejaVu Sans Mono")[#s.fisier]
    ]
    #block(width: 100%, fill: rgb("#f8f9f9"), stroke: 0.5pt + gri.lighten(60%), inset: (x: 8pt, y: 6pt), radius: (bottom: 3pt), breakable: true)[
      #set text(8.2pt)
      #show raw.line: it => [#box(width: 1.8em)[#align(right)[#text(fill: gri.lighten(20%))[#it.number]]]#h(0.8em)#it.body]
      #raw(s.cod, lang: "cpp", block: true)
    ]
  ]
}

// Ce teste trece fiecare sursă (calculat de build.py, pe toate testele de verificare).
#let rezultate(g) = [
  Fiecare sursă a fost compilată și rulată pe toate cele #g.teste teste de verificare, cu limita de timp a concursului (cu o mică marjă). Un subtask se punctează doar dacă trec toate testele lui, ca la OJI. #if g.teste_app < g.teste [În aplicație sunt #g.teste_app dintre ele; cele mai mari au rămas doar pentru verificare, ca problema să se încarce repede.] else [Aceleași teste sunt și în aplicație.]
  #tabel(
  columns: (auto, auto, auto, 1fr),
  [*Sursa*], [*Punctaj OJI*], [*Teste trecute*], [*Ce o oprește*],
  ..g.ordine.map(n => {
    let s = g.surse.at(n)
    (mono(s.fisier), [#s.puncte], [#s.trecute / #g.teste], [#s.oprita])
  }).flatten(),
)
]

#let subtaskuri(g) = tabel(
  columns: (auto, auto, 1fr),
  [*\#*], [*Puncte*], [*Restricții*],
  ..g.subtaskuri.map(s => ([#s.nr], [#s.puncte], eval(s.text, mode: "markup", scope: sc))).flatten(),
)

#let ghid(g, corp) = {
  set document(title: g.titlu_doc, author: "iMeditații")
  set page(
    paper: "a4",
    margin: (x: 1.7cm, top: 2cm, bottom: 1.9cm),
    header: context if counter(page).get().first() > 1 [
      #set text(8.5pt, fill: gri)
      #g.antet #h(1fr) rezolvare pe puncte
      #v(-4pt) #line(length: 100%, stroke: 0.4pt + gri.lighten(50%))
    ],
    footer: context [#set text(8.5pt, fill: gri); #h(1fr) #counter(page).display() #h(1fr)],
  )
  set text(lang: "ro", size: 10.5pt, font: "Libertinus Serif")
  set par(justify: true, leading: 0.62em, spacing: 0.9em)
  set heading(numbering: "1.1")
  show heading.where(level: 1): it => block(above: 1.6em, below: 0.9em)[
    #text(size: 15pt, fill: albastru, weight: "bold")[#if it.numbering != none [#counter(heading).display() · ]#it.body]
    #v(-6pt) #line(length: 100%, stroke: 0.8pt + albastru)
  ]
  show heading.where(level: 2): set text(size: 12pt, fill: albastru.darken(20%))
  show heading.where(level: 3): set text(size: 10.8pt)
  show raw.where(block: false): set text(font: "DejaVu Sans Mono", size: 0.9em)

  // prima pagină
  block(width: 100%, inset: (x: 14pt, y: 14pt), fill: albastru.lighten(90%), radius: 4pt)[
    #text(9.5pt, fill: albastru.darken(10%), weight: "bold", tracking: 0.5pt)[#upper(g.concurs)]
    #v(2pt)
    #text(24pt, weight: "bold", fill: albastru.darken(30%))[#g.titlu]
    #v(-4pt)
    #text(10.5pt, fill: gri.darken(20%))[#g.subtitlu]
    #v(4pt)
    #text(9pt, fill: gri.darken(10%))[Fișiere: #mono(g.fisier + ".in") / #mono(g.fisier + ".out") · timp: #g.timp · memorie: #g.memorie#if g.autor != "" [ · propusă de #g.autor]]
  ]
  v(6pt)
  corp
}

// Enunțul, convertit din Markdown de build.py.
#let enunt(g) = eval(g.enunt, mode: "markup", scope: sc)
