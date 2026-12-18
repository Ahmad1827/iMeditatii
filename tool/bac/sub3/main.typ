// One paper: `typst compile main.typ --input test=3 --input fel=subiect` (or fel=barem).
// build.py makes all ten PDFs. The statements are in teste.typ, the code in sol/*.cpp.
#import "teste.typ": teste
#let k = int(sys.inputs.at("test", default: "1"))
#let fel = sys.inputs.at("fel", default: "subiect")
#let t = teste.at(k - 1)

#set document(title: "Subiectul al III-lea · Testul " + str(k) + (if fel == "barem" { " · Barem" } else { "" }), author: "iMeditatii")
#set page(paper: "a4", margin: (x: 2cm, top: 2.2cm, bottom: 2cm),
  header: context [
    #set text(8.5pt, fill: luma(90))
    Antrenament BAC · Informatică, profilul matematică-informatică, limbajul C/C++ #h(1fr) iMeditatii
    #v(-6pt) #line(length: 100%, stroke: 0.4pt + luma(150))
  ],
  footer: context [
    #set text(8.5pt, fill: luma(90))
    Subiectul al III-lea, peste nivelul BAC · Testul #k #if fel == "barem" [· Barem] #h(1fr) Pagina #counter(page).display() din #counter(page).final().first()
  ])
#set text(lang: "ro", size: 11pt, font: "Libertinus Serif")
#set par(justify: true, leading: 0.6em)
#show raw: set text(font: "DejaVu Sans Mono", size: 9.5pt)
#show raw.where(block: true): it => block(fill: luma(246), inset: 8pt, radius: 3pt, width: 100%, stroke: 0.4pt + luma(210), it)

#let cod(f) = {
  let s = read("sol/" + f + ".cpp")
  let i = s.position("// --- test")
  raw(if i == none { s } else { s.slice(0, i) }.trim(), lang: "cpp", block: true)
}

#align(center)[
  #text(15pt, weight: "bold")[Subiectul al III-lea · Testul #k #if fel == "barem" [· Barem de evaluare]] \
  #v(2pt)
  #text(10pt, fill: luma(70))[Subiecte originale, mai grele decât cele de la examen, în tiparul probei E.d) Informatică]
]
#v(4pt)

#if fel == "subiect" [
  #block(stroke: 0.5pt + luma(160), inset: 8pt, width: 100%, radius: 2pt, text(10pt)[
    - Toate cerințele sunt obligatorii. Se acordă 30 de puncte, ca la Subiectul al III-lea din examen.
    - Timpul de lucru recomandat este de 60 de minute.
    - În rezolvările cerute, identificatorii utilizați trebuie să respecte precizările din enunț (bold), iar în lipsa unor precizări explicite, notațiile trebuie să corespundă cu semnificațiile asociate acestora (eventual în formă prescurtată). Datele de intrare se consideră corecte, validarea lor nefiind necesară.
  ])
  #v(6pt)
  #text(12pt, weight: "bold")[SUBIECTUL al III-lea] #h(1fr) *(30 de puncte)*
  #v(2pt)
  #enum(numbering: "1.", spacing: 1.3em, t.p1, t.p2, t.p3)
] else [
  #block(stroke: 0.5pt + luma(160), inset: 8pt, width: 100%, radius: 2pt, text(10pt)[
    - Se punctează orice modalitate de rezolvare corectă a cerințelor.
    - Nu se acordă punctaje intermediare, altele decât cele precizate explicit în barem.
    - Programele de mai jos sunt doar o soluție posibilă; fiecare a fost verificată automat pe sute de teste, cu o rezolvare prin forță brută.
  ])
  #v(6pt)
  #text(12pt, weight: "bold")[SUBIECTUL al III-lea] #h(1fr) *(30 de puncte)*
  #for (i, b) in t.bareme.enumerate() [
    #v(8pt)
    #block(breakable: true)[
      #text(weight: "bold")[#(i + 1). #b.titlu]
      #table(columns: (1fr, auto), stroke: 0.4pt + luma(170), inset: 6pt, align: (left, right),
        ..b.puncte.map(r => (r.at(0), [#r.at(1)p.])).flatten())
      #if "note" in b { text(9.5pt)[#b.note] }
    ]
    #if "idee" in b [*Ideea.* #b.idee]
    #if "capcane" in b [#v(2pt) *Capcane.* #b.capcane]
    #v(2pt)
    #for f in b.cod { cod(f) }
  ]
  #v(6pt)
  #text(9.5pt)[1) Corectitudinea globală vizează structura, sintaxa, alte aspecte neprecizate în barem.]
]
