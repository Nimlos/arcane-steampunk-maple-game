-- Character combat row, 20 px Crit glint in the matching brass ramp.
local s = px.sprite{w=20, h=20, palette={
  {"o", "#875024"},
  {"g", "#d79337"},
  {"y", "#ffcc65"},
  {"l", "#ffedaa"},
}}
local rows = {
  "....................",
  ".........yg.........",
  ".........yg.........",
  "...y.....yg.....y...",
  "....yg...lg...gy....",
  "....gyg.ylgo.gyo....",
  ".....gygylgogyo.....",
  "......gyylgyyo......",
  ".....yyyllllygg.....",
  ".yyylllllllllllyyyg.",
  ".ggggggyllllygggggo.",
  ".....ooyyllygoo.....",
  "......gyylgygo......",
  ".....gygylgogyo.....",
  "....gyo.ylgo.gyo....",
  "....yo...yg...go....",
  "...g.....yg.....g...",
  ".........yg.........",
  ".........go.........",
  "....................",
}
local c = s:cel("icon", 1)
for y, row in ipairs(rows) do
  assert(#row == 20)
  for x = 1, #row do
    local key = row:sub(x, x)
    if key ~= "." then c:px(x-1, y-1, key) end
  end
end
s:tag("crit", 1, 1)
return s
