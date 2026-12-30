-- Låter språkvalet i menyn peka på samma sida på det andra språket, och skriver
-- uppgifter för sökmotorer och delning. Överst i varje sida anges:
--   andra-spraket: en/publications.html
--   open-graph:
--     description: "En mening om sidan." (syns i sökträffar, inte på sidan)
local function attr(s) return (s:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;")) end

local function metadata(m, l, annan)
  local text = pandoc.utils.stringify
  local rot = text(m.webbadress) .. "/"
  local fil = pandoc.path.filename(quarto.doc.input_file):gsub("%.qmd$", ".html")
  local function hel(vag) return rot .. vag:gsub("^%.%./", ""):gsub("index%.html$", "") end
  local har = hel((l == "en" and "en/" or "") .. fil)
  local dar = hel(annan)
  local namn = "Richard Öhrvall"
  local ut = {'<link rel="canonical" href="' .. har .. '">'}
  local function lagg(typ, nyckel, varde) ut[#ut + 1] = '<meta ' .. typ .. '="' .. nyckel .. '" content="' .. attr(varde) .. '">' end
  local function sprak(kod, url) ut[#ut + 1] = '<link rel="alternate" hreflang="' .. kod .. '" href="' .. url .. '">' end
  sprak(l, har); sprak(l == "sv" and "en" or "sv", dar); sprak("x-default", l == "sv" and har or dar)
  -- Quarto skriver själv og:title, og:site_name och og:description utifrån open-graph.
  local om = m["open-graph"] and m["open-graph"].description
  if om then lagg("name", "description", text(om)) end
  lagg("name", "author", namn)
  lagg("property", "og:type", "website"); lagg("property", "og:url", har)
  lagg("property", "og:locale", l == "sv" and "sv_SE" or "en_GB")
  lagg("property", "og:locale:alternate", l == "sv" and "en_GB" or "sv_SE")
  lagg("property", "og:image", rot .. "bilder/delning-" .. l .. ".png")
  lagg("property", "og:image:width", "1200"); lagg("property", "og:image:height", "630")
  lagg("property", "og:image:alt", namn)
  lagg("name", "twitter:card", "summary_large_image")
  quarto.doc.include_text("in-header", table.concat(ut, "\n"))
end

function Meta(m)
  if quarto.doc.is_format("html") then
    local rot = (quarto.project.offset or ".") .. (pandoc.utils.stringify(m.lang or "sv"):sub(1, 2) == "sv" and "/" or "/../")
    -- 404-sidan visas på alla adresser och behöver räkna från roten.
    if pandoc.path.filename(quarto.doc.input_file) == "404.qmd" then rot = "/" end
    quarto.doc.include_text("in-header", '<link rel="stylesheet" href="' .. rot .. 'typsnitt.css">')
  end
  local a = m["andra-spraket"]
  if a and quarto.doc.is_format("html") then
    local url = pandoc.utils.stringify(a)
    local l = pandoc.utils.stringify(m.lang or "sv"):sub(1, 2) == "sv" and "en" or "sv"
    metadata(m, l == "en" and "sv" or "en", url)
    quarto.doc.include_text("after-body", '<script>document.querySelectorAll(".navbar a").forEach(a=>{const t=a.textContent.trim();if(t==="English"||t==="Svenska"){a.href="' .. url .. '";a.lang=a.hreflang="' .. l .. '"}})</script>')
  end
end

-- CV:t: datum för den senaste incheckade ändringen av CV:ts innehåll. Dagens
-- datum om något av det är ändrat men inte incheckat, eller om Git saknas.
local function cvdatum(l)
  local rot = quarto.project.directory .. "/.."
  -- Egna versioner i privat/ får månaden de skapas.
  if pandoc.path.filename(quarto.project.directory) == "privat" then return nil end
  local filer = {"--", "delat/cv.yml", "delat/projekt.yml", "delat/publikationer.yml", l .. "/cv.qmd"}
  local function git(...)
    local a = pandoc.List{"-C", rot, ...}
    a:extend(filer)
    local ok, ut = pcall(pandoc.pipe, "git", a, "")
    return ok and ut or nil
  end
  local andrat = git("status", "--porcelain")
  if andrat == nil or andrat:match("%S") then return nil end
  return (git("log", "-1", "--format=%cs") or ""):match("(%d%d%d%d)%-(%d%d)")
end

function Pandoc(doc)
  if not quarto.doc.is_format("typst") then return nil end
  local ar, man = cvdatum(pandoc.utils.stringify(doc.meta.lang or "sv"):sub(1, 2))
  if ar then
    doc.blocks:insert(1, pandoc.RawBlock("typst",
      "#cvdatum.update(datetime(year: " .. ar .. ", month: " .. tonumber(man) .. ", day: 1))"))
  end
  return doc
end
