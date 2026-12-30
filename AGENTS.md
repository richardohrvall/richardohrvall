# Instruktioner för AI-assistenter

Richard Öhrvalls webbplats: Quarto, svenska i `sv/`, engelska i `en/`, gemensamt innehåll i `delat/`.
Läs `README.md` först. Där står vad som ändras i vilken fil, hur man förhandsgranskar och hur sidan publiceras.

## Arbetssätt

- Läs och ändra bara filer i den här mappen, inte i andra projekt eller på resten av datorn. Behövs något därifrån, fråga först.
- Fråga innan du raderar filer, installerar program eller ändrar Git-historiken.
- Richard gör själv Commit och Push om han inte säger något annat.
- Hämta grenen (`git pull`) innan du ändrar något, och skriv inte över ändringar som inte är incheckade.
- Kör `bash bygg.sh` före push. Den ska sluta med "Klart" och inte ge några varningar. Titta på de ändrade sidorna på båda språken, i bred och smal ruta, och i `_site/cv.pdf` och `_site/en/cv.pdf` om CV:t berörs.
- Redigera aldrig `_site/`. Den skapas av bygget.
- Pusha eller slå ihop till `master` bara när Richard har sagt ja. Det som ligger i `master` publiceras.
- Repot är publikt. Lägg inte in utkast, ansökningar, intyg eller annat privat material. Sådant kan ligga i mappen `privat/`, som Git hoppar över.

## Innehåll

- Ändra alltid båda språken. Undantag: populärvetenskapliga texter visas bara på svenska.
- Publikationer, projekt och CV ändras i `delat/*.yml`, inte på de enskilda sidorna. Forskningsprojekt står både i `projekt.yml` och i `cv.yml`; ändra båda.
- Hitta inte på uppgifter om Richard, publikationer eller projekt. Kontrollera mot källan (DOI, förlag, tidskrift) eller fråga.
- Skriv inte ut hemadress, telefonnummer, personnummer eller anslagsbelopp.
- Titeln är universitetslektor, på engelska Associate Professor. Inte docent.

## Publikationer

- Fältet `forfattare` har alla författare i publikationens ordning. Webbsidan visar "Med ..." utan Richard, CV:t visar alla med Richards namn i fetstil.
- Länkarna är textlänkar, inte knappar: Publicerad version, Förlagets sida (böcker), Fritt tillgänglig, Working paper, PDF. "Mer information" visas bara när andra länkar saknas. Namnen finns på båda språken i `delat/innehall.lua`.
- Typen `wp` är bara för opublicerade working papers. Till en publicerad text anges det i fältet `wp`.
- `utvald: true` styr urvalet på startsidan. Ändra det bara när Richard ber om det.

## Form

- Rubriker i Hedvig Letters Serif, webbtext i Familjen Grotesk, CV-text i Source Serif 4. Typsnitten ligger i `delat/fonts/`.
- Färger och mått finns överst i `delat/stil.scss`. CV:ts form finns i `delat/cv.typ`.
- CV:t finns bara som PDF. Månaden i det sätts automatiskt från Git-historiken.
