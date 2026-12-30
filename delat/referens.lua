-- Fullständiga referenser och BibTeX ur publikationer.yml. Används av publikationssidan
-- (innehall.lua) och av exporten (exportera.lua), så att allt kommer från samma uppgifter.
local S = pandoc.utils.stringify
local M = {}

-- Dubbla efternamn utan bindestreck. Övriga namn delas vid det sista mellanslaget.
local DUBBLA = {["Susanne Wallman Lundåsen"] = "Wallman Lundåsen", ["Andrea Bonomi Savignon"] = "Bonomi Savignon"}
local JAG = "Richard Öhrvall"
local ord = {
  sv = {i = "I ", red = "(red.)", reds = "(red.)", s = "s. "},
  en = {i = "In ", red = "(ed.)", reds = "(eds)", s = "pp. "}
}

-- Fält som kan vara text eller {sv: ..., en: ...}
function M.val(v, l)
  if v == nil then return nil end
  if pandoc.utils.type(v) == "table" then v = v[l] or v.sv end
  return v and S(v) or nil
end
local val = M.val

local function delanamn(n)
  local efter = DUBBLA[n] or n:match("(%S+)$")
  return efter, n:sub(1, #n - #efter):gsub("%s+$", "")
end

-- "Karl-Oskar Lindgren" blir "Lindgren, K.-O."; med omvant = false "K.-O. Lindgren"
local function kortnamn(n, omvant)
  local efter, for_ = delanamn(n)
  local init = {}
  for del in for_:gmatch("%S+") do
    local x = {}
    for bit in del:gmatch("[^%-]+") do x[#x + 1] = bit:match(utf8.charpattern) .. "." end
    init[#init + 1] = table.concat(x, "-")
  end
  local i = table.concat(init, " ")
  if i == "" then return efter end
  return omvant and efter .. ", " .. i or i .. " " .. efter
end

local function lista(namn, omvant)
  local ut = {}
  for _, n in ipairs(namn) do ut[#ut + 1] = kortnamn(S(n), omvant) end
  if #ut < 2 then return ut[1] end
  local sist = table.remove(ut)
  return table.concat(ut, ", ") .. (omvant and ", & " or " & ") .. sist
end

function M.forfattare(p) return p.forfattare or {JAG} end

function M.lank(p, l, webb)
  if p.doi then return "https://doi.org/" .. S(p.doi) end
  local u = p.url and S(p.url) or p.forlagssida and val(p.forlagssida, l) or p.pdf and S(p.pdf) or p.wp and S(p.wp)
    or p.diva and "https://urn.kb.se/resolve?urn=urn:nbn:se:liu:diva-" .. S(p.diva)
  if u and not u:match("^https?://") then u = webb .. "/" .. u end
  return u
end

-- Volym, nummer och sidor ur till exempel "40(3): 377–393", "nr 1, s. 30–31" eller "2013:1"
function M.delar(p, l)
  local d = val(p.detaljer, l) or ""
  local sidor = p.sidor and S(p.sidor)
  local v, n, s = d:match("^(%d+)%(([^)]+)%): (.+)$")
  if v then return v, n, s end
  local ar, nr = d:match("^(%d%d%d%d):(%d+)$")
  if ar then return nil, nr, sidor end
  v, s = d:match("^(%d+): (.+)$")
  if v then return v, nil, s end
  return nil, d:match("^n[ro]%.?%s*(%d+)"), d:match("s%. (.+)$") or sidor
end

-- Referensen som pandoc-text, med kursiv för tidskrift eller bok
function M.referens(p, l, webb)
  local L, ut = ord[l], pandoc.Inlines{}
  local function text(t) ut:insert(pandoc.Str(t)) end
  local function kursiv(t) ut:insert(pandoc.Emph{pandoc.Str(t)}) end
  local titel = val(p.titel, l)
  local slut = titel:match("[?!.]$") and " " or ". "
  text(lista(M.forfattare(p), true) .. " (" .. S(p.ar) .. "). ")
  if p.i then
    text(titel .. slut); kursiv(val(p.i, l))
    local v, n, s = M.delar(p, l)
    if v then text(", " .. v .. (n and "(" .. n .. ")" or "") .. ", " .. s)
    elseif p.detaljer then text(", " .. val(p.detaljer, l)) end
    text(".")
  elseif p.bok then
    text(titel .. slut .. L.i)
    if p.red then text(lista(p.red, false) .. " " .. (#p.red > 1 and L.reds or L.red) .. ", ") end
    kursiv(val(p.bok, l))
    if p.sidor then text(" (" .. L.s .. S(p.sidor) .. ")") end
    text(". " .. val(p.forlag, l) .. ".")
  else
    kursiv(titel); text(slut .. val(p.forlag, l) .. ".")
  end
  local u = M.lank(p, l, webb)
  if u then text(" " .. u) end
  return ut
end

local ASCII = {["å"]="a",["ä"]="a",["ö"]="o",["Å"]="a",["Ä"]="a",["Ö"]="o",["ø"]="o",["é"]="e",["ó"]="o",["Ó"]="o",["ü"]="u"}
local SMAORD = {}
for o in ("a an the on in of to does do why en ett den det de om och hur att som i av från"):gmatch("%S+") do SMAORD[o] = true end
local function ascii(s) return (s:gsub(utf8.charpattern, ASCII):lower():gsub("[^a-z0-9]", "")) end

-- Till exempel ohrvall2020practice. Samma nyckel på båda språken.
local function nyckel(p)
  local forsta = ""
  for o in val(p.titel, "sv"):gmatch("%S+") do
    if not SMAORD[pandoc.text.lower(o)] and ascii(o) ~= "" then forsta = ascii(o); break end
  end
  return ascii((delanamn(S(M.forfattare(p)[1])))) .. S(p.ar) .. forsta
end

-- Ger alla publikationer en egen nyckel. Krockar får b, c ... i filens ordning.
function M.nycklar(alla)
  local sedda = {}
  for _, p in ipairs(alla) do
    local k = nyckel(p); sedda[k] = (sedda[k] or 0) + 1
    p.nyckel = sedda[k] > 1 and k .. string.char(96 + sedda[k]) or k
  end
  return alla
end

function M.bibtex(p, l, webb)
  local function tex(s) return (s:gsub("([&%%#$_])", "\\%1")) end
  local function namn(v)
    local ut = {}
    for _, n in ipairs(v) do local e, f = delanamn(S(n)); ut[#ut + 1] = f == "" and e or e .. ", " .. f end
    return table.concat(ut, " and ")
  end
  local falt = {}
  local function lagg(k, v) if v and v ~= "" then falt[#falt + 1] = "  " .. k .. " = {" .. v .. "}" end end
  local function sidor(s) return s and (s:gsub("–", "--")) end
  -- Förlagsraden: "Rapport 2010:4. Linköping: CKS" ger not, ort och utgivare
  local forlag = val(p.forlag, l) or ""
  local not_, ort, utg = forlag:match("^(.*)%. ([^:.]+): (.+)$")
  if not ort then ort, utg = forlag:match("^([^:.]+): (.+)$") end
  if not utg then not_, utg = forlag:match("^(.*%d)%. (.+)$") end
  utg = utg or forlag
  -- "Rapport 2013:2. Expertgruppen ... Stockholm: Fritzes": rapporten är expertgruppens
  if S(p.typ) == "rapport" and not_ and not_:match("%d%. ") then not_, utg = not_:match("^(.-%d)%. (.+)$") end
  local avh = p.typ and S(p.typ) == "bok" and (val(p.forlag, "sv") or ""):match("^Doktorsavhandling")
  local v, n, s = M.delar(p, l)
  local typ
  lagg("author", namn(M.forfattare(p)))
  lagg("title", "{" .. tex(val(p.titel, l)) .. "}")
  lagg("year", S(p.ar))
  if S(p.typ) == "wp" then
    typ = "misc"; lagg("howpublished", tex(val(p.i, l) .. (p.detaljer and ", " .. val(p.detaljer, l) or "")))
  elseif p.i then
    typ = "article"; lagg("journal", tex(val(p.i, l))); lagg("volume", v); lagg("number", sidor(n)); lagg("pages", sidor(s))
  elseif p.bok then
    typ = "incollection"; lagg("booktitle", "{" .. tex(val(p.bok, l)) .. "}"); lagg("editor", p.red and namn(p.red))
    lagg("publisher", tex(utg)); lagg("address", ort); lagg("pages", sidor(s)); lagg("note", not_ and tex(not_))
  elseif avh then
    typ = "phdthesis"; lagg("school", forlag:match(", (.+)$"))
  elseif S(p.typ) == "bok" then
    typ = "book"; lagg("publisher", tex(utg)); lagg("address", ort); lagg("note", not_ and tex(not_))
  else
    typ = "techreport"; lagg("institution", tex(utg)); lagg("address", ort); lagg("note", not_ and tex(not_))
  end
  local u = M.lank(p, l, webb)
  local doi = u and u:match("^https?://doi%.org/(.+)$")
  if doi then lagg("doi", doi) else lagg("url", u) end
  return "@" .. typ .. "{" .. p.nyckel .. ",\n" .. table.concat(falt, ",\n") .. "\n}"
end

-- Urvalet i exportera.sh. Läser valen från kommandoraden; "egna" är de som skripten själva använder.
function M.stopp(text) io.stderr:write(text .. "\n"); os.exit(1) end
M.TYPER = {"artikel", "redaktion", "bok", "kapitel", "rapport", "wp", "popular", "valfard"}
local function lista(text, tillatna, fel)
  local ut = {}
  for t in text:gmatch("[^,%s]+") do
    if not tillatna[t] then M.stopp(fel .. ": " .. t) end
    ut[t] = true
  end
  return ut
end
function M.val_fran_rad(arg, egna, alla)
  local med = {typ = true, fran = true, till = true, sprak = true, nycklar = true}
  for _, k in ipairs(egna) do med[k] = true end
  local val, i = {sprak = "sv"}, 1
  while arg[i] do
    local k = arg[i]:match("^%-%-(%a+)$")
    if k == "utvalda" then val.utvalda = true
    elseif k and med[k] then
      i = i + 1; val[k] = arg[i]
      if not arg[i] or arg[i]:match("^%-%-") then M.stopp("Det saknas ett värde efter --" .. k) end
    else M.stopp("Okänt val: " .. arg[i] .. ". Exempel finns i INSTRUKTIONER.md.") end
    i = i + 1
  end
  if val.sprak ~= "sv" and val.sprak ~= "en" then M.stopp("--sprak ska vara sv eller en") end
  for _, k in ipairs{"fran", "till"} do
    if val[k] and not val[k]:match("^%d%d%d%d$") then M.stopp("--" .. k .. " ska vara ett årtal") end
  end
  local typer, nycklar = {}, {}
  for _, t in ipairs(M.TYPER) do typer[t] = true end
  for _, p in ipairs(alla) do nycklar[p.nyckel] = true end
  if val.typ then val.typ = lista(val.typ, typer, "Okänd typ") end
  if val.nycklar then val.nycklar = lista(val.nycklar, nycklar, "Ingen publikation har nyckeln") end
  return val
end
function M.med(p, val)
  local ar = tonumber(S(p.ar))
  return (not val.typ or val.typ[S(p.typ)] or false) and ar >= tonumber(val.fran or 0) and ar <= tonumber(val.till or 9999)
    and (not val.utvalda or p.utvald ~= nil and S(p.utvald) == "true") and (not val.nycklar or val.nycklar[p.nyckel] or false)
end

return M
