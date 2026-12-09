// Șablonul ghidului APD · testul de curs (semafoare).
#let albastru = rgb("#1f5fa8")
#let mov = rgb("#6a3fa0")
#let rosu = rgb("#b03a2e")
#let verde = rgb("#1e7a46")
#let gri = rgb("#5d6d7e")
#let portocaliu = rgb("#b9770e")

#let cutie(titlu, culoare, corp) = block(
  width: 100%,
  inset: (x: 10pt, y: 8pt),
  radius: 3pt,
  stroke: (left: 3pt + culoare),
  fill: culoare.lighten(93%),
  breakable: true,
)[#if titlu != none [#text(weight: "bold", fill: culoare.darken(15%))[#titlu] #h(2pt)]#corp]

#let defn(t: "Definiție.", corp) = cutie(t, albastru, corp)
#let regula(t: "Regulă.", corp) = cutie(t, mov, corp)
#let capcana(corp) = cutie("Capcană.", rosu, corp)
#let petest(corp) = cutie("La test.", verde, corp)
#let idee(corp) = cutie("Idee.", gri, corp)
#let verificat(corp) = cutie("Verificat.", portocaliu, corp)

// Problemele de sincronizare, numerotate S1, S2, …
#let probleme(..xs) = block(width: 100%, inset: (x: 10pt, y: 7pt), radius: 3pt, fill: rosu.lighten(94%), stroke: 0.5pt + rosu.lighten(60%))[
  #text(weight: "bold", fill: rosu.darken(10%))[Probleme de sincronizare]
  #for (i, x) in xs.pos().enumerate() [
    #v(1pt) *S#(i + 1).* #x
  ]
]

#let nrprob = counter("problema")
#let problema(titlu, enunt, solutie, nivel: none) = {
  nrprob.step()
  block(width: 100%, breakable: true, above: 1.3em)[
    #block(width: 100%, inset: (x: 10pt, y: 7pt), fill: albastru.lighten(88%), radius: (top: 3pt), below: 0pt, sticky: true)[
      #text(weight: "bold", fill: albastru.darken(25%))[Problema #context nrprob.display()#if titlu != none [ · #titlu]]
      #if nivel != none [#h(1fr) #text(size: 9pt, fill: gri)[#nivel]]
    ]
    #block(width: 100%, inset: (x: 10pt, y: 8pt), stroke: (left: 0.6pt + albastru.lighten(60%), right: 0.6pt + albastru.lighten(60%)), below: 0pt, sticky: true)[#enunt]
    #block(width: 100%, inset: (x: 10pt, y: 8pt), stroke: 0.6pt + albastru.lighten(60%), radius: (bottom: 3pt), breakable: true)[
      #text(weight: "bold", fill: verde)[Rezolvare.] #solutie
    ]
  ]
}

#let tabel(..args) = align(center, table(
  stroke: 0.5pt + gri.lighten(40%),
  inset: (x: 7pt, y: 4pt),
  align: left + horizon,
  fill: (x, y) => if y == 0 { albastru.lighten(88%) },
  ..args,
))

// Barem: rânduri (text, puncte)
#let barem(..xs) = {
  let rows = xs.pos()
  let total = rows.map(r => r.at(1)).sum()
  tabel(columns: (1fr, auto),
    [*Barem*], [*%*],
    ..rows.map(r => ([#r.at(0)], [#r.at(1)])).flatten(),
    [*Total*], [*#total*],
  )
}

#let ghid(corp) = {
  set document(title: "APD · Testul de curs · Semafoare (Little Book of Semaphores)", author: "iMeditații")
  set page(
    paper: "a4",
    margin: (x: 2cm, top: 2cm, bottom: 2cm),
    header: context if counter(page).get().first() > 1 [
      #set text(8.5pt, fill: gri)
      APD · Testul de curs (seria CD) #h(1fr) semafoare, pseudocod
      #v(-4pt) #line(length: 100%, stroke: 0.4pt + gri.lighten(50%))
    ],
    footer: context [#set text(8.5pt, fill: gri); #h(1fr) #counter(page).display() #h(1fr)],
  )
  set text(lang: "ro", size: 10.5pt, font: "Libertinus Serif")
  set par(justify: true, leading: 0.62em, spacing: 0.9em)
  set heading(numbering: (..n) => numbering("1.1", ..n.pos().enumerate().map(((i, x)) => if i == 0 { x - 1 } else { x })))
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    block(below: 1em)[
      #text(size: 20pt, fill: albastru, weight: "bold")[#if it.numbering != none [#counter(heading).display() · ]#it.body]
      #v(-6pt) #line(length: 100%, stroke: 1pt + albastru)
    ]
  }
  show heading.where(level: 2): set text(size: 13pt, fill: albastru.darken(20%))
  show heading.where(level: 3): set text(size: 11pt)
  set list(indent: 0.6em)
  set enum(indent: 0.6em)
  show raw.where(block: false): box.with(fill: gri.lighten(88%), inset: (x: 2pt), outset: (y: 2pt), radius: 2pt)
  show raw.where(block: false): set text(size: 9.5pt)
  show raw.where(block: true): it => block(width: 100%, inset: (x: 9pt, y: 7pt), radius: 3pt, fill: rgb("#f6f8fa"), stroke: 0.5pt + gri.lighten(60%), breakable: true, text(size: 8.6pt, it))
  show math.equation: set text(font: "New Computer Modern Math")
  corp
}

#let enunt(corp) = cutie("Enunț.", albastru, corp)
#let solutie(corp) = block(width: 100%, inset: (left: 10pt), stroke: (left: 1.5pt + verde.lighten(40%)), breakable: true)[#text(weight: "bold", fill: verde)[Rezolvare.] #corp]
