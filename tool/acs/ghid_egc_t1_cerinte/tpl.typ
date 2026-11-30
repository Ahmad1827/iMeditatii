// Șablonul ghidului scurt EGC · Tema 1, pe cerințe.
#let albastru = rgb("#1f5fa8")
#let verde = rgb("#1e7a46")
#let rosu = rgb("#b03a2e")
#let gri = rgb("#5d6d7e")
#let portocaliu = rgb("#b9770e")

#let cutie(titlu, culoare, corp) = block(
  width: 100%, inset: (x: 9pt, y: 7pt), radius: 3pt, breakable: true,
  stroke: (left: 3pt + culoare), fill: culoare.lighten(93%),
)[#if titlu != none [#text(weight: "bold", fill: culoare.darken(15%))[#titlu] #h(2pt)]#corp]

// Ce cere enunțul, cu punctajul din barem.
#let cerinta(puncte, corp) = cutie("Cerința (" + puncte + ").", portocaliu, corp)
// Ideea soluției, înainte de cod.
#let idee(corp) = cutie("Cum am făcut.", albastru, corp)
#let atentie(corp) = cutie("Atenție.", rosu, corp)
#let prezentare(corp) = cutie("La prezentare.", verde, corp)

// Liniile [de]..[pana] din src/[fisier], numerotate ca în fișier, urmate de explicație.
#let pas(fisier, de, pana, explicatie) = {
  let linii = read("/ghid_egc_t1/src/" + fisier).split("\n")
  let bucata = linii.slice(de - 1, calc.min(pana, linii.len())).join("\n")
  block(width: 100%, breakable: true, above: 0.9em, below: 0.4em)[
    #block(width: 100%, fill: gri.lighten(80%), inset: (x: 7pt, y: 3pt), radius: (top: 3pt), below: 0pt, sticky: true)[
      #text(8pt, weight: "bold", font: "DejaVu Sans Mono")[#fisier] #h(1fr) #text(7.5pt, fill: gri)[liniile #de–#pana]
    ]
    #block(width: 100%, fill: rgb("#f8f9f9"), stroke: 0.5pt + gri.lighten(60%), inset: (x: 7pt, y: 5pt), radius: (bottom: 3pt), breakable: true)[
      #set text(7.8pt)
      #show raw.line: it => [#box(width: 2.2em)[#align(right)[#text(fill: gri.lighten(20%))[#(it.number + de - 1)]]]#h(0.7em)#it.body]
      #raw(bucata, lang: "cpp", block: true)
    ]
  ]
  block(width: 100%, inset: (left: 6pt), below: 1em, breakable: true)[#set text(9.6pt); #explicatie]
}

#let ghid(corp) = {
  set document(title: "EGC · Tema 1 · pe cerințe", author: "iMeditații")
  set page(
    paper: "a4", margin: (x: 1.7cm, top: 1.8cm, bottom: 1.8cm),
    header: context if counter(page).get().first() > 1 [
      #set text(8pt, fill: gri)
      EGC · Tema 1 (Hearthstone) · codul pe cerințe #h(1fr) #counter(page).display()
      #v(-4pt) #line(length: 100%, stroke: 0.4pt + gri.lighten(50%))
    ],
  )
  set text(lang: "ro", size: 10pt, font: "Libertinus Serif")
  set par(justify: true, leading: 0.58em, spacing: 0.8em)
  set heading(numbering: "1.")
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    block(below: 0.8em)[
      #text(size: 17pt, fill: albastru, weight: "bold")[#if it.numbering != none [#counter(heading).display() ]#it.body]
      #v(-6pt) #line(length: 100%, stroke: 0.8pt + albastru)
    ]
  }
  show heading.where(level: 2): set text(size: 12pt, fill: albastru.darken(20%))
  show raw.where(block: false): set text(font: "DejaVu Sans Mono", size: 0.9em)
  show raw.where(block: true): set text(font: "DejaVu Sans Mono")
  set list(indent: 0.4em, spacing: 0.55em)
  corp
}
