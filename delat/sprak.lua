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
