-- Bridge express. A right-facing 32 × 24 courier in cobalt with an
-- ochre parcel pack. Draw at native size above Veyra's market street.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink", "#21182f"}, {"indigo", "#202454"}, {"deep", "#213f84"},
  {"blue", "#155dc9"}, {"azure", "#358ff6"}, {"glint", "#8ddafa"},
  {"hide", "#773231"}, {"saddle", "#b25b2c"}, {"ochre", "#e58c32"},
  {"sun", "#ffcb5c"}, {"milk", "#fff1ce"},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=32, h=24, frames=8, palette=palette}
local lit = {
  e="outline", d="indigo", n="deep", b="blue", a="azure", A="glint",
  h="hide", l="saddle", o="ochre", g="sun", m="milk",
  c="skin_l", s="skin", r="skin_d",
}
local shade = {
  d="pants_d", n="indigo", b="deep", a="blue",
  m="linen_l", h="hair_d", l="hide", o="saddle", c="skin", s="skin_d",
}

-- The boot rolls onto its toe before lifting. The far leg uses the
-- same drawings half a stride later, with the blue and leather in shade.
local stride = {
  {15,13,{
    "bbn", ".bbn", "..abn", "...bn", "...nd",
    "...nn", "....ol", "....lh", "....lh", "....lloh",
  }},
  {15,14,{
    "bbn", ".abn", "..bn", "..bn", "..nd",
    ".nn", ".ol", "lh", "lloh",
  }},
  {12,13,{
    "...bbn", "...abn", "...abn", "...bn", "...nd",
    "..bn", ".ol", "lh", "lh", ".lh",
  }},
  {8,12,{
    "......bbn", "......ab", ".....abn", ".....bb", "....bbn",
    "....nn", ".olbn", "lh", "l", "lh",
  }},
  {8,13,{
    "......bbn", "......abn", ".....abn", ".....bn",
    "...nbbn", "ollln", "l", "lh",
  }},
  {11,14,{
    "....bbn", "....abn", ".....bn", "ollhnbn", "lhhnbnd", "lh",
  }},
  {15,13,{
    "bbn", ".abbbn", "..bbbnn", ".....nd", "....bn",
    "...ol", "..lh", "..lh", "...lh",
  }},
  {15,12,{
    "bbn", ".abbb", "..bbbn", "....bn", "....nd",
    ".....nn", ".....ol", "......lh", "......lloh",
  }},
}

-- Elbows sweep past the harness. A flash of white cuff leads each fist.
local pump = {
  {12,9, { "...aab", "..abn", ".bn", ".bm", "..cs" }},
  {15,9, { ".ab", "ab", "bn", "bb", ".bmc", "...s" }},
  {17,9, { "ab", "ab", ".bn.cs", ".bbbm" }},
  {17,9, { "ab", ".ab....cs", "..bb..ms", "...bbbn" }},
  {17,9, { "ab......cs", ".ab....ms", "..bbbbbn" }},
  {17,9, { "ab", ".ab....cs", ".bb...ms", "..bbbbn" }},
  {16,9, { "ab", "ab", "bn", "bbmc", ".bns" }},
  {14,9, { "..ab", ".abn", "ab", "bbm", "..cs" }},
}

local coat = {
  "...bhnd",
  "..aabbb",
  "..bbnb",
  ".abnbn",
  ".hlhg",
  "nbbd",
}
local cap = {
  ".Aabn",
  "abbbboo",
  "hhsce",
  ".hrccs",
  "...rs",
}
local pack = {
  "...mgg",
  "..mgghgg",
  "..ggohgo",
  ".gggloo",
  ".lhhmhl",
  "ggghlo",
  ".oohlo",
  "...hh",
}
-- The pack settles a beat behind the shoulders.
local rise = {0, 1, 0, -1}
for f=1,8 do
  local beat=(f-1)%4+1
  local opposite=(f+3)%8+1
  local y=rise[beat]
  local function draw(name, tile, offset, colours)
    local x,top,rows=table.unpack(tile)
    s:cel(name,f):grid(x,top+offset,rows,colours):outline("ink")
  end
  draw("far arm", pump[opposite], y, shade)
  draw("far leg", stride[opposite], 0, shade)
  draw("near leg", stride[f], 0, lit)
  draw("coat", {13,8,coat}, y, lit)
  draw("parcel pack", {8,5,pack}, rise[(beat-2)%4+1], lit)
  draw("cap and profile", {17,4,cap}, y, lit)
  draw("near arm", pump[f], y, lit)
  s:duration(f,50)
end
s:tag("Runner",1,8)
return s
