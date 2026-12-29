#let cvrad(nar, vad) = block(below: 0.85em, breakable: false, grid(
  columns: (2.6cm, 1fr), column-gutter: 0.5cm,
  text(fill: rgb("#47656b"), font: "Familjen Grotesk", size: 9pt, nar), { set par(spacing: 0.55em); vad }))
#set text(font: "Familjen Grotesk", size: 10pt)
#set par(leading: 0.6em, spacing: 0.95em)
#show link: set text(fill: rgb("#0b4f5c"))
#show heading: set text(font: "Hedvig Letters Serif", weight: 400, fill: rgb("#0b4f5c"))
#show heading.where(level: 2): it => block(above: 1.7em, below: 0.9em, text(size: 15pt, it.body))
#show heading.where(level: 3): it => block(above: 1.2em, below: 0.7em, text(size: 12pt, it.body))
#let cvhuvud(namn, titel, epost, webb) = block(below: 1.6em)[
  #text(font: "Hedvig Letters Serif", weight: 400, size: 28pt, fill: rgb("#0b4f5c"), namn)
  #v(0.2em)
  #titel \
  #link("mailto:" + epost)[#epost] · #link("https://" + webb)[#webb]
]
