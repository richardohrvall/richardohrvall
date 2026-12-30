# Webbsida, Richard Öhrvall

Quarto-webbplats på svenska (`sv/`) och engelska (`en/`) med gemensamt innehåll i `delat/`.

## Vanliga ändringar

| Jag vill ... | Ändra i |
|---|---|
| lägga till en publikation | `delat/publikationer.yml` (syns på båda språken, och i CV:t) |
| ändra anställningar, utbildning m.m. | `delat/cv.yml` |
| göra ett kortare eller anpassat CV | `privat/cv-svenska.qmd` eller `privat/cv-engelska.qmd` (se nedan) |
| lägga till eller avsluta ett projekt | `delat/projekt.yml` (syns på projektsidan, startsidan och i CV:t) |
| visa en pågående studie utan eget projekt | `delat/studier.yml` (avsnittet syns först när listan har något; filen är publik även när den inte visas) |
| ändra presentationen | `sv/index.qmd` och `en/index.qmd` |
| ändra undervisning, akademiska uppdrag och samverkan i CV:t (bara PDF) | `sv/cv.qmd` och `en/cv.qmd` |
| byta färg eller typsnitt | `delat/stil.scss` (webben) och `delat/cv.typ` (pdf) |
| lägga till eller ändra ett R-paket, data eller en annan resurs | `delat/resurser.yml` (syns på sidan Data och program på båda språken) |
| ändra ikonlänkarna, till exempel visa Substack | `delat/profiler.yml` |
| byta profilbild | ersätt `bilder/portratt.png` (stående, 4:5, gärna minst 800 × 1000 bildpunkter; andra format beskärs. Bakgrunden får finnas kvar) |
| ändra beskrivningen i sökträffar och vid delning | `open-graph: description` överst i varje sida |
| lägga till en ny sida | ny `.qmd`-fil, och raden under `render:` i `sv/_quarto.yml` eller `en/_quarto.yml` (sidor som inte står där publiceras inte) |
| byta bilden som visas när sidan delas | ersätt `bilder/delning-sv.png` och `bilder/delning-en.png` (1200 × 630) |

Datumet i CV:t sätts automatiskt till månaden då CV:ts innehåll senast ändrades
(`cv.yml`, `projekt.yml`, `publikationer.yml` eller `cv.qmd`). Andra ändringar på sidan påverkar det inte.

Lokala pdf:er ligger i `pdf/` och anges som `pdf: "pdf/filnamn.pdf"`. Bara pdf:er som anges
i `publikationer.yml` eller `projekt.yml` kommer med på sidan. Allt i mappen syns däremot på GitHub.

## Referenser och egna publikationslistor

Referensen och BibTeX-posten vid varje publikation, och filen med hela listan, skapas ur
`publikationer.yml` när sidan byggs. Listor till ansökningar görs i Terminal och hamnar i `export/`,
som Word, Excel (CSV) och BibTeX. Mappen följer inte med till GitHub.

    bash exportera.sh                                  # alla publikationer
    bash exportera.sh --typ artikel,bok --fran 2020    # ett urval (även --till)
    bash exportera.sh --utvalda --sprak en             # de utvalda, på engelska

Typerna är de som används i `publikationer.yml`. En medförfattare med dubbelt efternamn utan
bindestreck läggs till i listan överst i `delat/referens.lua`, så att hela efternamnet kommer med.

## Egna versioner av CV:t

Öppna `privat/cv-svenska.qmd` eller `privat/cv-engelska.qmd` i RStudio, stryk eller ändra det du vill och
tryck på Render. Pdf:en hamnar bredvid filen. Spara gärna en kopia per ansökan. CV:t på webbplatsen ändras inte.

Varje publikation har en egen rad. Stryk raden för att ta bort publikationen. En ny publikation läggs
till med sin nyckel, som står först i BibTeX-posten under "Referens" på publikationssidan.
`{{< publikationer typ=artikel >}}` ger i stället alla av en typ. Anställningar, utbildning och projekt
hämtas från `delat/`, precis som på webbplatsen.

Mappen `privat/` följer inte med till GitHub. Saknas den på en annan dator: kopiera den hela.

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
