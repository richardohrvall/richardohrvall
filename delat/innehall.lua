-- Kortkoder: {{< publikationer typ=artikel >}}, {{< publikationer utvald=true >}},
-- Knapparnas ordning: publicerad version, fri fulltext, working paper, data, kod. DiVA-posten visas bara när inget annat finns.
-- {{< projekt >}}, {{< studier >}}, {{< cv anstallningar >}}. Läser YAML-filerna i delat/.
-- {{< cv forskningsprojekt >}} hämtar projekten från projekt.yml, samma fil som projektsidan.
local S = pandoc.utils.stringify
local base = quarto.project.directory .. "/../delat/"
local R = dofile(base .. "referens.lua")
local label = {
  sv = {webb="Webbplats", logo="logotyp", ref="Referens", kopiera="Kopiera", kopbib="Kopiera BibTeX", klart="Kopierat", hela="Hela listan som BibTeX", bibfil="publikationer.bib", och=" och ", red="(red.)", red1="(red.)", i="I ", s="s.\u{a0}", diva="Mer information", pub="Publicerad version", pubfri="Publicerad version (fritt tillgänglig)", bok="Förlagets sida", fri="Fritt tillgänglig", wp="Working paper", pdf="PDF", data="Data", kod="Programkod",
        led="Projektledare", delt="Deltagande forskare", studier="Pågående studier", titel="Universitetslektor i statsvetenskap", univ="Linköpings universitet", med="Med", fin="Finansiering", url="Projektsida", tom="Inga poster ännu."},
  en = {webb="Website", logo="logo", ref="Cite", kopiera="Copy", kopbib="Copy BibTeX", klart="Copied", hela="Full list as BibTeX", bibfil="publications.bib", och=" and ", red="(eds)", red1="(ed.)", i="In ", s="pp.\u{a0}", diva="Details", pub="Published version", pubfri="Published version (open access)", bok="Publisher’s page", fri="Open access", wp="Working paper", pdf="PDF", data="Data", kod="Code",
        led="Principal investigator", delt="Participating researcher", studier="Work in progress", titel="Associate Professor of Political Science", univ="Linköping University", med="With", fin="Funding", url="Project page", tom="No entries yet."}
}

local function load(name)
  local f = assert(io.open(base .. name .. ".yml", "r"), "Hittar inte " .. name .. ".yml")
  local txt = f:read("a"); f:close()
  return pandoc.read("---\n" .. txt .. "\n---\n", "markdown").meta
end

local function lang(meta)
  local l = meta.lang and S(meta.lang):sub(1, 2) or "sv"
  return label[l] and l or "sv"
end

-- Fält som kan vara antingen text eller {sv: ..., en: ...}
local function inl(v, l)
  if v == nil then return nil end
  if type(v) == "string" then return pandoc.Inlines(v) end
  if pandoc.utils.type(v) == "table" then v = v[l] or v.sv end
  if v == nil then return nil end
  if pandoc.utils.type(v) == "Blocks" then return pandoc.utils.blocks_to_inlines(v) end
  if pandoc.utils.type(v) == "Inlines" then return v end
  return pandoc.Inlines(S(v))
end

local function row(when, body, klass)
  if quarto.doc.is_format("typst") then
    local out = pandoc.Blocks{pandoc.RawBlock("typst", "#cvrad[")}
    out:insert(pandoc.Plain(when or {}))
    out:insert(pandoc.RawBlock("typst", "][")); out:extend(body)
    out:insert(pandoc.RawBlock("typst", "]"))
    return out
  end
  return pandoc.Blocks{pandoc.Div({
    pandoc.Div({pandoc.Plain(when or {})}, pandoc.Attr("", {"nar"})),
    pandoc.Div(body, pandoc.Attr("", {"vad"}))}, pandoc.Attr("", {"post", klass}))}
end

local function links(list)
  local out = pandoc.Inlines{}
  for _, x in ipairs(list) do
    if x[2] then
      if #out > 0 then out:insert(pandoc.Str(" ")); if quarto.doc.is_format("typst") then out:extend{pandoc.Str("·"), pandoc.Space()} end end
      out:insert(pandoc.Link(x[1], S(x[2])))
    end
  end
  return #out > 0 and pandoc.Div({pandoc.Plain(out)}, pandoc.Attr("", {"lankar"})) or nil
end

local function add(t, x) if x and #x > 0 then t:extend(x) end end

-- Lista med namn: "A, B och C"
local function namn(v, L)
  if v == nil then return nil end
  if pandoc.utils.type(v) ~= "List" then return S(v) end
  local n, ut = #v, ""
  for i, x in ipairs(v) do
    ut = ut .. (i == 1 and "" or (i == n and L.och or ", ")) .. S(x)
  end
  return n > 0 and ut or nil
end

-- Författare. Fältet forfattare har alla i rätt ordning; saknas det är Richard ensam.
local JAG = "Richard Öhrvall"
local function medforfattare(v, L)
  local ut = pandoc.List{}
  for _, x in ipairs(v or {}) do if S(x) ~= JAG then ut:insert(S(x)) end end
  return namn(ut, L)
end
local function allaforfattare(v, L)
  v = v or {JAG}
  local ut = pandoc.Inlines{}
  for i, x in ipairs(v) do
    if i > 1 then ut:insert(pandoc.Str(i == #v and L.och or ", ")) end
    ut:insert(S(x) == JAG and pandoc.Strong((JAG:gsub(" ", "\u{a0}"))) or pandoc.Str(S(x)))
  end
  return ut
end

-- Lokala filer (pdf/...) ligger i sidans rot. PDF-versionen av CV:t behöver hela adressen.
local function adress(u, l, meta)
  if u == nil then return nil end
  u = S(u)
  if u:match("^https?://") then return u end
  if quarto.doc.is_format("typst") then return S(meta.webbadress) .. "/" .. u end
  return (l == "sv" and "" or "../") .. u
end

-- Knappen "Referens" / "Cite" och rutan den öppnar, på publikationssidan. Rutan ligger
-- redan i sidan; skriptet visar den och sköter kopieringen.
local function html(s) return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;")) end
local function referens(p, l, L, webb)
  local id = "ref-" .. p.nyckel
  local function kop(vad, text) return '<button type="button" class="kopiera" data-fran="' .. id .. vad .. '" data-klart="' .. L.klart .. '">' .. text .. "</button>" end
  local ref = pandoc.write(pandoc.Pandoc{pandoc.Plain(R.referens(p, l, webb))}, "html", {wrap_text = "none"})
  return pandoc.RawBlock("html", '<div class="ref"><button type="button" class="refknapp" aria-expanded="false" aria-controls="' .. id .. '" aria-label="' ..
      L.ref .. ": " .. html(R.val(p.titel, l)) .. '">' .. L.ref .. "</button></div>"),
    pandoc.RawBlock("html", '<div class="refruta" id="' .. id .. '" hidden><p id="' .. id .. '-text">' .. ref .. "</p>" .. kop("-text", L.kopiera) ..
      '<pre id="' .. id .. '-bib">' .. html(R.bibtex(p, l, webb)) .. "</pre>" .. kop("-bib", L.kopbib) .. "</div>")
end
local SKRIPT = [[<script>
document.addEventListener("click", async e => {
  const visa = e.target.closest(".refknapp"), kop = e.target.closest(".kopiera");
  if (visa) {
    const ruta = document.getElementById(visa.getAttribute("aria-controls"));
    ruta.hidden = !ruta.hidden; visa.setAttribute("aria-expanded", String(!ruta.hidden));
  } else if (kop) {
    const fran = document.getElementById(kop.dataset.fran), text = kop.textContent;
    try { await navigator.clipboard.writeText(fran.textContent.trim()); }
    catch { const s = getSelection(); s.selectAllChildren(fran); document.execCommand("copy"); s.removeAllRanges(); }
    kop.textContent = kop.dataset.klart; setTimeout(() => kop.textContent = text, 1600);
  }
});
</script>]]
local harskript = false

-- Länk till hela listan som BibTeX. Filen skapas av bygg.sh.
local function bibtex(args, kw, meta)
  local L = label[lang(meta)]
  return pandoc.Link(L.hela, L.bibfil, "", pandoc.Attr("", {"bibfil"}, {download = L.bibfil}))
end

-- Länk till en av profilerna i profiler.yml: {{< profil googlescholar >}}
local function profil(args, kw, meta)
  for _, p in ipairs(load("profiler").profiler) do
    if S(p.ikon) == S(args[1]) then local l = lang(meta); return pandoc.Link(inl(p.namn, l), S(inl(p.url, l))) end
  end
  error("Hittar inte " .. S(args[1]) .. " i delat/profiler.yml", 0)
end

local function publikationer(args, kw, meta)
  local l = lang(meta); local L = label[l]
  local typ, utvald = S(kw.typ or ""), S(kw.utvald or "") == "true"
  -- {{< publikationer nyckel nyckel ... >}} visar bara de uppräknade, som i CV-versionerna i privat/
  local bara = #args > 0 and {} or nil
  for _, a in ipairs(args) do bara[S(a)] = false end
  -- En tom lista, {{< publikationer >}}, blir när alla rader i en CV-version är strukna
  if #args == 0 and typ == "" and not utvald then return pandoc.Blocks{} end
  local hits = {}
  for i, p in ipairs(R.nycklar(load("publikationer").publikationer)) do
    if (typ == "" or S(p.typ) == typ) and (not utvald or (p.utvald and S(p.utvald) == "true")) and (not bara or bara[p.nyckel] ~= nil) then
      if bara then bara[p.nyckel] = true end
      hits[#hits + 1] = {p = p, y = tonumber(S(p.ar or "")) or 9999, i = i}
    end
  end
  for k, funnen in pairs(bara or {}) do
    if not funnen then error("Ingen publikation har nyckeln " .. k .. " (se delat/publikationer.yml och Referens på publikationssidan)", 0) end
  end
  table.sort(hits, function(a, b) if a.y ~= b.y then return a.y > b.y end return a.i < b.i end)
  if #hits == 0 then return pandoc.Para(L.tom) end
  local out = pandoc.Blocks{}
  for _, h in ipairs(hits) do
    local p = h.p
    local forl = p.forlagssida and S(inl(p.forlagssida, l))
    local url = forl or p.url and S(p.url) or (p.doi and "https://doi.org/" .. S(p.doi))
    local wp, pdf = adress(p.wp, l, meta), adress(p.pdf, l, meta)
    local diva = p.diva and "https://urn.kb.se/resolve?urn=urn:nbn:se:liu:diva-" .. S(p.diva)
    local mal2 = url or pdf or wp
    local mal = mal2 or diva
    local t = inl(p.titel, l)
    local titel = pandoc.Span(mal and {pandoc.Link(t, mal)} or t, pandoc.Attr("", {"titel"}))
    local body = pandoc.Blocks{pandoc.Para{titel}}
    local med = medforfattare(p.forfattare, L)
    local rad = pandoc.Inlines{}
    local function lagg(...) for _, x in ipairs{...} do
      if type(x) == "string" then rad:insert(pandoc.Str(x)) else rad:extend(x) end end end
    if p.bok then
      lagg(L.i); if p.red then lagg(namn(p.red, L), " ", #p.red > 1 and L.red or L.red1, " ") end
      lagg({pandoc.Emph(inl(p.bok, l))}, ". ")
    end
    if p.i then lagg({pandoc.Emph(inl(p.i, l))}) end
    if p.detaljer then lagg(", ", inl(p.detaljer, l)) end
    if p.forlag then lagg(inl(p.forlag, l)) end
    if p.sidor then lagg(", ", L.s, S(p.sidor)) end
    lagg(".")
    -- Startsidans urval visar "Med ...". Publikationssidan och CV:t visar alla författare i ordning.
    if not utvald then body:insert(pandoc.Div({pandoc.Para(allaforfattare(p.forfattare, L))}, pandoc.Attr("", {"forfattare"})))
    elseif med then body:insert(pandoc.Para(L.med .. " " .. med)) end
    body:insert(pandoc.Div({pandoc.Para(rad)}, pandoc.Attr("", {"kalla"})))
    if p.utmarkelse and not quarto.doc.is_format("typst") then
      body:insert(pandoc.Div({pandoc.Para(inl(p.utmarkelse, l))}, pandoc.Attr("", {"utmarkelse"})))
    end
    -- Är den publicerade versionen fri att läsa (oppen: true) räcker en länk, annars visas den fria kopian bredvid
    local oppen = url and not forl and p.oppen and S(p.oppen) == "true"
    local lk = not quarto.doc.is_format("typst") and links{{forl and L.bok or oppen and L.pubfri or L.pub, url}, {url and L.fri or L.pdf, not oppen and pdf or nil}, {L.wp, wp}, {L.data, p.data}, {L.kod, p.kod}, {L.diva, not mal2 and diva or nil}}
    if lk then body:insert(lk) end
    if not utvald and quarto.doc.is_format("html") then
      body:extend{referens(p, l, L, S(meta.webbadress))}
      if not harskript then quarto.doc.include_text("after-body", SKRIPT); harskript = true end
    end
    -- Hela listan är tät, urvalet på startsidan luftigare
    out:extend(row(inl(p.ar, l), body, not utvald and "tat" or nil))
  end
  return out
end

-- Första meningen, för startsidan: allt till och med första ordet som slutar med punkt.
local function forsta(t)
  local ut = pandoc.Inlines{}
  for _, x in ipairs(t) do
    ut:insert(x)
    if x.t == "Str" and x.text:match("%.$") then break end
  end
  return ut
end

local function projekt(args, kw, meta)
  local l = lang(meta); local L = label[l]
  local out = pandoc.Blocks{}
  local status = S(kw.status or "")
  local start = pandoc.path.filename(quarto.doc.input_file) == "index.qmd"
  for _, p in ipairs(load("projekt").projekt) do if status == "" or S(p.status) == status then
    local n = inl(p.namn, l)
    local body = pandoc.Blocks{pandoc.Para{pandoc.Span(p.url and {pandoc.Link(n, S(p.url))} or n, pandoc.Attr("", {"titel"}))}}
    if p.text then local t = inl(p.text, l); body:insert(pandoc.Para(start and forsta(t) or t)) end
    for _, x in ipairs{{L.led, p.ledare}, {L.med, namn(p.med, L)}, {L.fin, p.finansiar}} do
      if x[2] then local r = pandoc.Inlines{pandoc.Str(x[1] .. ":"), pandoc.Space()}; add(r, inl(x[2], l)); body:insert(pandoc.Para(r)) end
    end
    local ll = pandoc.List{{L.url, p.url}}
    for _, r in ipairs(p.rapporter or {}) do ll:insert({inl(r.namn, l), adress(r.pdf, l, meta)}) end
    ll:extend{{L.data, p.data}, {L.kod, p.kod}}
    local lk = links(ll)
    if lk then body:insert(lk) end
    out:extend(row(inl(p.period, l), body))
  end end
  return out
end

-- Pågående studier som inte hör till ett visst projekt. Rubriken skrivs bara ut när
-- studier.yml har något att visa, så att sidan aldrig får ett tomt avsnitt.
local function studier(args, kw, meta)
  local l = lang(meta); local L = label[l]
  local lista = load("studier").studier
  if pandoc.utils.type(lista) ~= "List" or #lista == 0 then return pandoc.Blocks{} end
  local out = pandoc.Blocks{pandoc.Header(2, L.studier)}
  for _, p in ipairs(lista) do
    local wp = adress(p.wp, l, meta)
    local t = inl(p.titel, l)
    local body = pandoc.Blocks{pandoc.Para{pandoc.Span(wp and {pandoc.Link(t, wp)} or t, pandoc.Attr("", {"titel"}))}}
    body:insert(pandoc.Para(allaforfattare(p.forfattare, L)))
    if p.text then body:insert(pandoc.Para(inl(p.text, l))) end
    local lk = links{{L.wp, wp}}
    if lk then body:insert(lk) end
    out:extend(row(inl(p.status, l), body))
  end
  return out
end

-- Data, R-paket och andra resurser ur resurser.yml
local function resurser(args, kw, meta)
  local l = lang(meta); local L = label[l]
  local out = pandoc.Blocks{}
  for _, p in ipairs(load("resurser").resurser) do
    local n = inl(p.namn, l)
    local body = pandoc.Blocks{pandoc.Header(2, n), pandoc.Para(inl(p.text, l))}
    local lk = links{{L.webb, p.webb}, {L.data, p.data}, {"GitHub", p.github}}
    if lk then body:insert(lk) end
    local delar = pandoc.Blocks{pandoc.Div(body)}
    if p.logo then
      delar:insert(1, pandoc.Plain{pandoc.Image({pandoc.Str(S(n) .. " " .. L.logo)}, (l == "en" and "../" or "") .. S(p.logo))})
    end
    out:insert(pandoc.Div(delar, pandoc.Attr("", {"resurs", p.logo and "paket" or nil})))
  end
  return out
end

-- CV:ts projektlista ur projekt.yml: senast påbörjade först, med Richards roll.
local function cvprojekt(l)
  local L, ut = label[l], {}
  for i, p in ipairs(load("projekt").projekt) do
    local jag = S(p.ledare) == JAG
    local r = pandoc.Inlines{}
    if p.cvtext then add(r, inl(p.cvtext, l)); r:insert(pandoc.Space()) end
    if not jag then r:extend{pandoc.Str(L.led .. ": " .. S(p.ledare) .. "."), pandoc.Space()} end
    r:insert(pandoc.Str(L.fin .. ": ")); add(r, inl(p.finansiar, l)); r:insert(pandoc.Str("."))
    ut[#ut + 1] = {period = p.period, vad = pandoc.Inlines(jag and L.led or L.delt), var = p.namn, text = r,
                   start = tonumber(S(p.period):match("%d%d%d%d")) or 0, i = i}
  end
  table.sort(ut, function(a, b) if a.start ~= b.start then return a.start > b.start end return a.i < b.i end)
  return ut
end

local function cv(args, kw, meta)
  local l = lang(meta); local out = pandoc.Blocks{}
  local del = S(args[1])
  for _, p in ipairs(del == "forskningsprojekt" and cvprojekt(l) or load("cv")[del] or {}) do
    local r = pandoc.Inlines{pandoc.Strong(inl(p.vad, l))}
    if p.var then r:extend{pandoc.Str(","), pandoc.Space()}; add(r, inl(p.var, l)) end
    local body = pandoc.Blocks{pandoc.Para(r)}
    if p.text then body:insert(pandoc.Para(inl(p.text, l))) end
    out:extend(row(inl(p.period, l), body))
  end
  return out
end

-- Antal publikationer, så att siffran på startsidan alltid stämmer
-- för språket. De populärvetenskapliga texterna visas bara på svenska.
-- {{< antal typ=valfard >}} räknar en enda typ.
local function antal(args, kw, meta)
  local l, typ, n = lang(meta), S(kw.typ or ""), 0
  for _, p in ipairs(load("publikationer").publikationer) do
    local t = S(p.typ)
    if typ ~= "" and t == typ or typ == "" and (l == "sv" or (t ~= "popular" and t ~= "valfard")) then n = n + 1 end
  end
  return pandoc.Str(tostring(n))
end

-- Rad med ikonlänkar från delat/profiler.yml
local function profiler(args, kw, meta)
  local l = lang(meta); local h = {'<ul class="profiler">'}
  for _, p in ipairs(load("profiler").profiler) do
    local f = assert(io.open(base .. "ikoner/" .. S(p.ikon) .. ".svg", "r"), "Saknar ikonen " .. S(p.ikon))
    local svg = f:read("a"):gsub("<title>.-</title>", ""):gsub("^%s*<svg", '<svg aria-hidden="true"', 1); f:close()
    h[#h + 1] = '<li><a href="' .. S(inl(p.url, l)) .. '">' .. svg .. "<span>" .. S(inl(p.namn, l)) .. "</span></a></li>"
  end
  h[#h + 1] = "</ul>"
  -- Uppgifter om personen för sökmotorer (schema.org), med länkarna ovan som "samma person".
  local samma = {}
  for _, p in ipairs(load("profiler").profiler) do
    local u = S(inl(p.url, l)); if u:match("^https") then samma[#samma + 1] = u end
  end
  quarto.doc.include_text("in-header", '<script type="application/ld+json">' .. quarto.json.encode({
    ["@context"] = "https://schema.org", ["@type"] = "Person", name = JAG, jobTitle = label[l].titel,
    affiliation = {["@type"] = "CollegeOrUniversity", name = label[l].univ},
    url = S(meta.webbadress) .. (l == "sv" and "/" or "/en/"), sameAs = samma}) .. "</script>")
  return pandoc.RawBlock("html", table.concat(h))
end

return {profiler = profiler, profil = profil, antal = antal, publikationer = publikationer, projekt = projekt, studier = studier, resurser = resurser, bibtex = bibtex, cv = cv}
