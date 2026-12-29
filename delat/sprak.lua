-- Låter språkvalet i menyn peka på samma sida på det andra språket.
-- Sätt "andra-spraket: en/publications.html" överst i sidan.
function Meta(m)
  if quarto.doc.is_format("html") then
    local rot = (quarto.project.offset or ".") .. (pandoc.utils.stringify(m.lang or "sv"):sub(1, 2) == "sv" and "/" or "/../")
    quarto.doc.include_text("in-header", '<link rel="stylesheet" href="' .. rot .. 'typsnitt.css">')
  end
  local a = m["andra-spraket"]
  if a and quarto.doc.is_format("html") then
    local url = pandoc.utils.stringify(a)
    local l = pandoc.utils.stringify(m.lang or "sv"):sub(1, 2) == "sv" and "en" or "sv"
    quarto.doc.include_text("in-header", '<link rel="alternate" hreflang="' .. l .. '" href="' .. url .. '">')
    quarto.doc.include_text("after-body", '<script>document.querySelectorAll(".navbar a").forEach(a=>{const t=a.textContent.trim();if(t==="English"||t==="Svenska"){a.href="' .. url .. '";a.lang=a.hreflang="' .. l .. '"}})</script>')
  end
end

-- CV:t: datum för den senaste incheckade ändringen av CV:ts innehåll. Dagens
-- datum om något av det är ändrat men inte incheckat, eller om Git saknas.
local function cvdatum(l)
  local rot = quarto.project.directory .. "/.."
  local filer = {"--", "delat/cv.yml", "delat/publikationer.yml", l .. "/cv.qmd"}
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
