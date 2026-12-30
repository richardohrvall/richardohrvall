-- Export ur publikationer.yml. Körs av bygg.sh (hela listan som BibTeX på webbplatsen) och av
-- exportera.sh (CSV, BibTeX och Word på datorn). Se INSTRUKTIONER.md.
local S = pandoc.utils.stringify
local R = dofile("delat/referens.lua")

local function meta(fil)
  local f = assert(io.open(fil, "r")); local t = f:read("a"); f:close()
  return pandoc.read("---\n" .. t .. "\n---\n", "markdown").meta
end
local function skriv(fil, t) local f = assert(io.open(fil, "wb")); f:write(t); f:close(); return fil end
local webb = S(meta("delat/format.yml").webbadress)
local alla = R.nycklar(meta("delat/publikationer.yml").publikationer)
local val = R.val_fran_rad(arg, {"bib", "ut"}, alla)
local l = val.sprak

local RUBRIK = {
  {"artikel", "Artiklar med refereegranskning", "Peer-reviewed articles"},
  {"redaktion", "Artiklar granskade av redaktionsråd", "Articles reviewed by editorial boards"},
  {"bok", "Böcker", "Books"}, {"kapitel", "Bokkapitel", "Book chapters"}, {"rapport", "Rapporter", "Reports"},
  {"wp", "Opublicerade working papers", "Unpublished working papers"},
  {"popular", "Populärvetenskapligt", "Popular science"}, {"valfard", "Artiklar i Välfärd (SCB)", "Articles in Välfärd (Statistics Sweden)"}}
local ordning = {}
for n, r in ipairs(RUBRIK) do ordning[r[1]] = n end

local poster = {}
for n, p in ipairs(alla) do
  local t, ar = S(p.typ), tonumber(S(p.ar))
  if R.med(p, val)
    and not (val.bib and l == "en" and (t == "popular" or t == "valfard")) then
    poster[#poster + 1] = {p = p, t = ordning[t], ar = ar, n = n}
  end
end
table.sort(poster, function(a, b)
  if a.t ~= b.t then return a.t < b.t end
  if a.ar ~= b.ar then return a.ar > b.ar end
  return a.n < b.n
end)

local bib = {}
for _, x in ipairs(poster) do
  bib[#bib + 1] = R.bibtex(x.p, l, webb)
end
bib = table.concat(bib, "\n\n") .. "\n"
if val.bib then skriv(val.bib, bib); os.exit(0) end

local function namn(v) local ut = {}; for _, n in ipairs(v or {}) do ut[#ut + 1] = S(n) end; return table.concat(ut, ", ") end
local rader = {}
local function rad(t) for k, c in ipairs(t) do t[k] = '"' .. c:gsub('"', '""') .. '"' end; rader[#rader + 1] = table.concat(t, ";") end
rad{"typ", "ar", "forfattare", "titel", "tidskrift", "volym", "nummer", "sidor", "bok", "redaktorer", "forlag", "doi", "lank", "fulltext", "working_paper", "utvald", "bibtex_nyckel", "referens"}
local dok, forra = pandoc.Blocks{}, nil
for _, x in ipairs(poster) do
  local p = x.p
  local function f(k) return R.val(p[k], l) or "" end
  local v, n, s = R.delar(p, l)
  local ref = R.referens(p, l, webb)
  local pdf = f("pdf"); if pdf ~= "" and not pdf:match("^https?:") then pdf = webb .. "/" .. pdf end
  rad{f("typ"), f("ar"), namn(R.forfattare(p)), f("titel"), f("i"), v or "", n or "", s or "", f("bok"), namn(p.red), f("forlag"),
      f("doi"), R.lank(p, l, webb) or "", pdf, f("wp"), f("utvald"), p.nyckel, S(ref)}
  if x.t ~= forra then dok:insert(pandoc.Header(1, RUBRIK[x.t][l == "sv" and 2 or 3])); forra = x.t end
  dok:insert(pandoc.Para(ref))
end
local bas = val.ut .. "/publikationer"
skriv(bas .. ".bib", bib)
skriv(bas .. ".csv", "\u{feff}" .. table.concat(rader, "\r\n") .. "\r\n")   -- Excel med svenska inställningar läser semikolon
skriv(bas .. ".docx", pandoc.write(pandoc.Pandoc(dok), "docx"))
print(#poster .. " publikationer ligger i " .. val.ut .. "/ som Word (.docx), Excel (.csv) och BibTeX (.bib)")
