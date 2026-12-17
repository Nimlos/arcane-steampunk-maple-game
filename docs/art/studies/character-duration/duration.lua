-- Brass pocket watch and continuous ribbon. Character insignia colours.
local s = px.sprite{w=18, h=18, palette={
  {"o", "#875024"}, {"g", "#d79337"}, {"y", "#ffcc65"},
  {"l", "#ffedaa"}, {"n", "#373450"}, {"e", "#808ab3"},
  {"t", "#a1cbec"}, {"f", "#cef5ff"},
}}

local function draw(frame, name, rows)
  local c = s:cel("duration", frame)
  assert(#rows == 18)
  for y, row in ipairs(rows) do
    assert(#row == 18)
    for x = 1, #row do
      local key = row:sub(x, x)
      if key ~= "." then c:px(x-1, y-1, key) end
    end
  end
  s:tag(name, frame, frame)
  return c
end

local watch = {
  "......lyyyg.......",
  "......gyggo.......",
  ".......ogo........",
  "......lyyyg.......",
  "....lyygggyyg.....",
  "...lygntetngyg....",
  "..lygfffnffftyg...",
  "..ygffffnffftgo...",
  ".lyntfffnffftngg..",
  ".ygfffffnfffftgo..",
  ".ygeffffnnfftego..",
  ".ygtffftttnnftgo..",
  ".ggntftttttttngo..",
  "..ygttttttttego...",
  "..gygettttteggg...",
  "...gygneetnggo....",
  "....gyygggggo.....",
  "......gggoo.......",
}
draw(1, "timed", watch)
local urgent = draw(2, "expiring", watch)
for y, row in ipairs({
  "nnnnn", "nllln", "nlyyn", "nlyyn", "nlyyn", "nlyyn",
  "ngygn", "nngnn", "nnnnn", "nlyyn", "nyygn", "nnnnn",
}) do
  for x = 1, #row do urgent:px(12+x, 5+y, row:sub(x,x)) end
end

draw(3, "permanent", {
  "..................",
  "..................",
  "..................",
  "..................",
  "...lyy......lyy...",
  ".lylyyy....lylyyg.",
  ".lyg.gyy..lyg.ogy.",
  "lyg...gyylyg...gyg",
  "yg.....lyyg.....gg",
  "yg.....lyyy.....yg",
  "ggg...lyggyg...lyg",
  ".gyg.lyg..gyg.lyg.",
  ".gylyyg....gylyyg.",
  "...ggg......ggg...",
  "..................",
  "..................",
  "..................",
  "..................",
})
return s
