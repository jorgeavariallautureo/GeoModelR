-- Turn ::: {.note}, ::: {.tip} and ::: {.important} blocks into coloured
-- boxes (LaTeX environments gmnote, gmtip, gmimportant in tex/preamble.tex).
local kinds = { note = "gmnote", tip = "gmtip", important = "gmimportant" }

function Div(el)
  for _, cls in ipairs(el.classes) do
    local env = kinds[cls]
    if env and FORMAT:match("latex") then
      table.insert(el.content, 1, pandoc.RawBlock("latex", "\\begin{" .. env .. "}"))
      table.insert(el.content, pandoc.RawBlock("latex", "\\end{" .. env .. "}"))
      return el.content
    end
  end
end
