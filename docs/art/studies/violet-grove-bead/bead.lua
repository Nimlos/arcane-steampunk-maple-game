-- Violet grove. One ascending drop of healthy mana on a tree, 22 x 30.
-- Anchor the round head at (11,11). The compositor moves the entire cel.
local palette = {table.unpack((require("palette")))}
local colours = {
  {"deep", "#120924"}, {"wine", "#290e47"}, {"dusk", "#32205b"},
  {"sky", "#585095"}, {"lilac", "#b39bea"}, {"glint", "#fff6ff"},
  {"iris", "#51167d"}, {"violet", "#9228dc"}, {"flare", "#e7adff"}
}
for _, colour in ipairs(colours) do palette[#palette+1] = colour end

local s = px.sprite{w=22, h=30, palette=palette}
local c = s:layer("mana")
-- Broad sky reflection above a dark waist. The light gathered under the
-- surface narrows into a thread as the drop draws away from the bark.
c:grid(4, 2, {
  ".......d.......",
  ".......s.......",
  ".....ssssd.....",
  "...sllddddww...",
  "..slslggsdddw..",
  ".slslggglsdddw.",
  ".sdssgglsdddds.",
  "sdwddllsddwwwds",
  "sdwwwdddwwwwwws",
  "sdwwwwwkkkkkkwd",
  "ddwkkkkkkkkkkwd",
  "dkwkkkkkkkkkkws",
  ".kwkkkkkkkkkws.",
  ".dwwkkwwkkwwid.",
  "..dwwwiiwwiid..",
  "...dwivviiiw...",
  "....wivfviw....",
  ".....wiviw.....",
  "......ivw......",
  "......ivw......",
  "......vi.......",
  "......v........",
  "......i........",
  "......w........",
  "......d........"
}, {
  k="deep", w="wine", d="dusk", s="sky", l="lilac", g="glint",
  i="iris", v="violet", f="flare"
})
c:outline("outline")
return s
