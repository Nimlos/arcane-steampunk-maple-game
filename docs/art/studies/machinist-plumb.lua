-- Ready stance. Original Codex Floating plates, isolated Gravity grenade layer.
-- Same eleven-pixel drawing centered in a transparent 16 px cell.
local palette = require("palette")
for _, swatch in ipairs({
  {"ink","#21182f"}, {"boot","#43263a"}, {"gold","#ffaf16"},
  {"sun","#ffdd8a"}, {"milk","#fff1ce"}, {"pane","#fff8ff"},
  {"deep","#4b107e"}, {"aether","#942bff"}, {"lilac","#ac88ff"},
  {"glint","#ffd2ff"},
}) do palette[#palette+1] = swatch end

local s = px.sprite{w=16, h=16, palette=palette}
local key = {
  i="ink", b="boot", g="brass_d", G="brass", a="gold", A="sun", w="milk",
  v="deep", V="aether", u="lilac", U="glint", W="pane",
}
local grenade = s:layer("Gravity grenade")
-- Brass petals cradle a drop and fold down to a plumb point.
grenade:grid(3,3,{
  "....iii....",
  "...iAAgi...",
  "..iibbbii..",
  ".iaWUuuVGi.",
  "iAauVVvvaGi",
  "iagVvvvvgGi",
  ".iAavvvAGi.",
  "..iaGvagi..",
  "...iGagi...",
  "....igi....",
  ".....i.....",
},key)
return s
