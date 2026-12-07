// Șablonul celor 3 teste rezolvate LFA · Testul 2 (limbaje independente de context).
#import "@preview/finite:0.5.0": automaton
#import "@preview/cetz:0.3.4"

#let albastru = rgb("#1f5fa8")
#let mov = rgb("#6a3fa0")
#let rosu = rgb("#b03a2e")
#let verde = rgb("#1e7a46")
#let gri = rgb("#5d6d7e")

#let cutie(titlu, culoare, corp) = block(
  width: 100%,
  inset: (x: 10pt, y: 8pt),
  radius: 3pt,
  stroke: (left: 3pt + culoare),
  fill: culoare.lighten(93%),
  breakable: true,
)[#if titlu != none [#text(weight: "bold", fill: culoare.darken(15%))[#titlu] #h(2pt)]#corp]

#let defn(t: "Definiție", corp) = cutie(t, albastru, corp)
#let teorema(t: "Teoremă", corp) = cutie(t, mov, corp)
#let capcana(corp) = cutie("Capcană.", rosu, corp)
#let petest(corp) = cutie("Pe test.", verde, corp)
#let idee(corp) = cutie("Idee.", gri, corp)

#let nrprob = counter("problema")
#let problema(titlu, enunt, solutie) = {
  nrprob.step()
  block(width: 100%, breakable: true, above: 1.3em)[
    #block(width: 100%, inset: (x: 10pt, y: 7pt), fill: albastru.lighten(88%), radius: (top: 3pt), below: 0pt, sticky: true)[
      #text(weight: "bold", fill: albastru.darken(25%))[Problema #context nrprob.display()#if titlu != none [ · #titlu]]
    ]
    #block(width: 100%, inset: (x: 10pt, y: 8pt), stroke: (left: 0.6pt + albastru.lighten(60%), right: 0.6pt + albastru.lighten(60%)), below: 0pt, sticky: true)[#enunt]
    #block(width: 100%, inset: (x: 10pt, y: 8pt), stroke: 0.6pt + albastru.lighten(60%), radius: (bottom: 3pt), breakable: true)[
      #text(weight: "bold", fill: verde)[Rezolvare.] #solutie
    ]
  ]
}

// Enunțul unui item, pe foaia de subiect.
#let item(nr, pct, tema, corp) = block(width: 100%, breakable: true, above: 1.1em, below: 0.6em)[
  #text(weight: "bold", fill: albastru.darken(20%))[Problema #nr (#pct)] #h(4pt) #text(9pt, fill: gri)[#tema]
  #v(-2pt)
  #corp
]

// Rezolvarea unui item: titlu, apoi corpul; baremul se scrie cu #pct[...] lângă fiecare parte.
#let rez(nr, pct, tema, corp) = block(width: 100%, breakable: true, above: 1.4em)[
  #block(width: 100%, inset: (x: 10pt, y: 7pt), fill: albastru.lighten(88%), radius: (top: 3pt), below: 0pt, sticky: true)[
    #text(weight: "bold", fill: albastru.darken(25%))[Problema #nr · #pct] #h(1fr) #text(9pt, fill: gri)[#tema]
  ]
  #block(width: 100%, inset: (x: 10pt, y: 8pt), stroke: 0.6pt + albastru.lighten(60%), radius: (bottom: 3pt), breakable: true)[#corp]
]
#let pct(x) = box(inset: (x: 4pt, y: 1pt), radius: 2pt, fill: verde.lighten(85%), text(8.5pt, weight: "bold", fill: verde.darken(10%))[#x])
#let barem(corp) = cutie("Barem.", verde, corp)

// Un automat desenat: spec = tranzițiile, poz = coordonatele stărilor,
// st = stiluri pe tranziții ("q0-q1": (curve: .6)), fara-start ascunde săgeata „Start”.
#let aut(spec, poz, final: auto, initial: auto, st: (:), etichete: (:), lungime: 0.95cm, raza: .42) = align(center, automaton(
  spec,
  labels: etichete,
  layout: poz,
  final: final,
  initial: initial,
  length: lungime,
  style: (
    state: (radius: raza, extrude: .85, label: (size: 0.9em), initial: (label: (text: ""))),
    transition: (curve: 0, label: (dist: .22, size: 0.85em, angle: 0deg)),
  ) + st,
))

// Un APD desenat. muchii: ("p-q": ("a, e/A", "b, A/e"), ...) cu etichetele ca text matematic,
// poz = coordonatele stărilor, st = stiluri suplimentare pe tranziții ("p-q": (curve: .5)).
#let apd(muchii, poz, final: auto, initial: auto, st: (:), lungime: 0.95cm, raza: .42, marime: 0.85em) = {
  let spec = (:)
  for k in poz.keys() { spec.insert(k, (:)) }
  let stil = (:)
  for (cheie, et) in muchii {
    let (p, q) = cheie.split("-")
    spec.at(p).insert(q, "x")
    let linii = if type(et) == array { et } else { (et,) }
    let txt = linii.map(l => math.equation(eval(l.replace("/", "\\/"), mode: "math"))).join(linebreak())
    let extra = st.at(cheie, default: (:))
    // o buclă cu mai multe etichete: le împingem deasupra (sau dedesubtul) buclei, ca să nu acopere starea
    if p == q and linii.len() > 1 {
      let jos = st.at(cheie, default: (:)).at("anchor", default: top) == bottom
      let pad = (linii.len() - 1) * 1.15em
      txt = box(inset: if jos { (top: pad) } else { (bottom: pad) }, txt)
    }
    let lab = (text: txt, size: marime) + extra.at("label", default: (:))
    let e2 = extra
    if "label" in e2 { let _ = e2.remove("label") }
    stil.insert(cheie, e2 + (label: lab))
  }
  for (k, v) in st { if k not in stil { stil.insert(k, v) } }
  align(center, automaton(
    spec,
    layout: poz,
    final: final,
    initial: initial,
    style: (
      state: (radius: raza, extrude: .85, label: (size: 0.9em), initial: (label: (text: ""))),
      transition: (curve: 0, label: (dist: .25, angle: 0deg)),
    ) + stil,
    length: lungime,
  ))
}

// Un arbore de derivare: (rădăcină, copil, copil, ...), copiii fiind text sau alți arbori.
// Frunzele și nodurile se scriu ca text matematic: ("S", "a", ("S", "e"), "b").
#let arbore(t, spread: 1, grow: 1.15, scara: 0.55cm) = {
  let conv(x) = if type(x) == array { (conv(x.at(0)),) + x.slice(1).map(conv) } else { math.equation(eval(x, mode: "math")) }
  box(cetz.canvas(length: scara, {
    import cetz.draw: *
    cetz.tree.tree(conv(t), spread: spread, grow: grow,
      draw-node: (node, ..) => content((), node.content, padding: .12, name: "c"),
      draw-edge: (from, to, ..) => line(from + ".south", to + ".north", stroke: 0.45pt + gri))
  }))
}

#let tabel(..args) = align(center, table(
  stroke: 0.5pt + gri.lighten(40%),
  inset: (x: 7pt, y: 4pt),
  align: left + horizon,
  fill: (x, y) => if y == 0 { albastru.lighten(88%) },
  ..args,
))

#let ghid(corp) = {
  set document(title: "LFA · Testul 2 · 3 teste rezolvate", author: "iMeditații")
  set page(
    paper: "a4",
    margin: (x: 2cm, top: 2cm, bottom: 2cm),
    header: context if counter(page).get().first() > 1 [
      #set text(8.5pt, fill: gri)
      LFA · Testul 2 (LIC, GIC, APD) #h(1fr) 3 teste rezolvate
      #v(-4pt) #line(length: 100%, stroke: 0.4pt + gri.lighten(50%))
    ],
    footer: context [#set text(8.5pt, fill: gri); #h(1fr) #counter(page).display() #h(1fr)],
  )
  set text(lang: "ro", size: 10.5pt, font: "Libertinus Serif")
  set par(justify: true, leading: 0.62em, spacing: 0.9em)
  // capitolele încep de la 0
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
  show math.equation: set text(font: "New Computer Modern Math")
  corp
}
