# Webbsida, Richard Öhrvall

Quarto-webbplats på svenska (`sv/`) och engelska (`en/`) med gemensamt innehåll i `delat/`.

## Vanliga ändringar

| Jag vill ... | Ändra i |
|---|---|
| lägga till en publikation | `delat/publikationer.yml` (syns på båda språken, och i CV:t) |
| ändra anställningar, utbildning m.m. | `delat/cv.yml` |
| lägga till eller avsluta ett projekt | `delat/projekt.yml` |
| ändra presentationen | `sv/index.qmd` och `en/index.qmd` |
| ändra undervisning och övrigt i CV:t (bara PDF) | `sv/cv.qmd` och `en/cv.qmd` |
| byta färg eller typsnitt | `delat/stil.scss` (webben) och `delat/cv.typ` (pdf) |
| ändra sidan om data och R-paket | `sv/data.qmd` och `en/data.qmd` |
| ändra ikonlänkarna, till exempel visa Substack | `delat/profiler.yml` |
| byta profilbild | ersätt `bilder/portratt.png` (stående, 4:5, gärna minst 800 × 1000 bildpunkter; andra format beskärs. Bakgrunden får finnas kvar) |

Datumet i CV:t sätts automatiskt till månaden då CV:ts innehåll senast ändrades
(`cv.yml`, `publikationer.yml` eller `cv.qmd`). Andra ändringar på sidan påverkar det inte.

Lokala pdf:er ligger i `pdf/` och anges som `pdf: "pdf/filnamn.pdf"`.

## Förhandsgranska

Öppna `webbsida.Rproj` i RStudio och kör i fliken Terminal:

    bash bygg.sh           # bygger hela sidan till _site/
    quarto preview sv      # visar den svenska sidan medan du skriver (engelska: quarto preview en)

Kör `bygg.sh` en gång först, annars saknas typsnitt och bilder i förhandsvisningen.
Kräver Quarto 1.10 eller senare (https://quarto.org), men varken R-paket eller LaTeX.

## Publicering

GitHub bygger sidan vid varje push (`.github/workflows/webbsida.yml`) och
publicerar den på GitHub Pages när ändringen ligger i `master`. Första gången:
välj **GitHub Actions** under Settings > Pages > Source.

### Egen domän

1. Kör `bash byt-adress.sh richardohrvall.com` och pusha.
2. Skriv domänen under Settings > Pages > Custom domain.
3. Lägg in de DNS-poster hos domänleverantören som GitHub anger.

### Netlify

`netlify.toml` säger åt Netlify att inte bygga något, så den gamla sidan ligger
kvar. När den nya adressen fungerar kan mappen `netlify/` läggas upp där, så
skickas gamla länkar vidare.
