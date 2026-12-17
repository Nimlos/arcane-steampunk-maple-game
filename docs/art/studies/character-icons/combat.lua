-- Character 03 combat bonuses. Same local colours as the attribute insignia.
local s = px.sprite{w=20, h=20, palette={
  {"o", "#875024"},
  {"g", "#d79337"},
  {"y", "#ffcc65"},
  {"l", "#ffedaa"},
  {"n", "#373450"},
  {"d", "#505171"},
  {"e", "#808ab3"},
  {"t", "#a1cbec"},
  {"f", "#cef5ff"},
}}

local function icon(frame, name, rows)
  local c = s:cel("icon", frame)
  assert(#rows == 20)
  for y, row in ipairs(rows) do
    assert(#row == 20)
    for x = 1, #row do
      local key = row:sub(x, x)
      if key ~= "." then c:px(x-1, y-1, key) end
    end
  end
  s:tag(name, frame, frame)
end
icon(1, "defence", {
  "........gyyg........",
  ".....gyylllyyyg.....",
  "..gylllyggoogyyygg..",
  ".yllgoooddeeddogyog.",
  ".ygoftttteedddddogo.",
  ".ygetttteeddddnnogo.",
  ".ygeteteeygdddnnogo.",
  ".lgettdeylggddnnogo.",
  ".ygdeeyyllyyggnnogo.",
  ".ygdeeeglygoonnoggo.",
  "..goedddygondnnoggo.",
  "..ygodddygoonnnoggo.",
  "...ygoddggonnnoggo..",
  "...lygodgonnooggo...",
  "....gygodnnooggo....",
  ".....gygooooggo.....",
  "......gyyggggo......",
  ".......gyyygo.......",
  ".........gg.........",
  "....................",
})

icon(2, "attack", {
  "....................",
  ".fftt..........ttff.",
  ".tffte........etfft.",
  ".etffte......etffte.",
  ".detffte....etffted.",
  "..detffte..etffted..",
  "...detffteetffted...",
  "....detfftfffted....",
  ".....detffftted.....",
  "....ygdetfftedgy....",
  "....lygdetfftegl....",
  ".....lygeetffgy.....",
  ".....tlygglygy......",
  "....egdlyggylege....",
  "...gyo..lgol..oyg...",
  "..gyo...goog...oyg..",
  ".lyo............oyl.",
  ".gg..............gg.",
  "....................",
  "....................",
})
return s
