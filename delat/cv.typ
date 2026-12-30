// Formen för CV-pdf:en. Texten kommer från sv/cv.qmd och en/cv.qmd.
#set document(title: "CV, Richard Öhrvall", author: "Richard Öhrvall")
#let petrol = rgb("#0b4f5c")
#let dov = rgb("#47656b")
#let grotesk = "Familjen Grotesk"

// Månaden då CV:t senast ändrades. sprak.lua läser den från Git och sätter
// cvdatum; annars används dagens datum.
#let cvdatum = state("cvdatum", datetime.today())
#let manad(sprak) = {
  let namn = if sprak == "sv" {
    ("januari", "februari", "mars", "april", "maj", "juni", "juli", "augusti", "september", "oktober", "november", "december")
  } else {
    ("January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December")
  }
  let d = cvdatum.final()
  namn.at(d.month() - 1) + " " + str(d.year())
}

// Sidhuvud från och med sida 2
#set page(numbering: none, header: context {
  let sida = counter(page).get().first()
  if sida > 1 {
    set text(font: grotesk, size: 8.5pt, fill: dov)
    grid(columns: (1fr, auto, 1fr), align: (left, center, right),
      "Richard Öhrvall", "CV, " + manad(text.lang), [#sida (#counter(page).final().first())])
    v(-0.5em)
    line(length: 100%, stroke: 0.5pt + petrol)
  }
})

#let cvrad(nar, vad) = block(below: 0.95em, breakable: false, grid(
  columns: (2.3cm, 1fr), column-gutter: 0.5cm,
  text(fill: dov, font: grotesk, size: 9pt, nar), { set par(spacing: 0.6em); vad }))
#set text(font: "Source Serif 4", size: 10pt)
#set par(leading: 0.62em, spacing: 0.95em)
#show link: set text(fill: petrol)
#show heading: set text(font: "Hedvig Letters Serif", weight: 400, fill: petrol)
#show heading.where(level: 1): it => block(above: 1.6em, below: 0.8em, text(size: 17pt, it.body))
#show heading.where(level: 2): it => block(above: 1.3em, below: 0.8em, text(size: 13pt, it.body))

#let cvhuvud(namn, titel, epost, webb, orcid, uppdaterat) = {
  let del = titel.split(", ")
  block(width: 100%, below: 2.8em, stroke: (bottom: 3pt + petrol), inset: (bottom: 0.6cm), grid(
    columns: (1fr, auto), column-gutter: 1cm, align: (left + bottom, left + bottom),
    [
      #text(font: "Hedvig Letters Serif", weight: 400, size: 32pt, fill: petrol, namn)
      #v(-0.55em)
      #strong(del.first()) \
      #del.slice(1).join(", ")
    ],
    {
      set text(font: grotesk, size: 9pt)
      set par(leading: 0.7em)
      [#link("mailto:" + epost)[#epost] \
      #link("https://" + webb)[#webb] \
      #link("https://orcid.org/" + orcid)[ORCID #orcid] \
      #context text(fill: dov)[#uppdaterat #manad(text.lang)]]
    }))
}
