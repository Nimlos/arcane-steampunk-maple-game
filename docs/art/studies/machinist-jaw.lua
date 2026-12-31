-- Snap Shut. Five right-facing parts on 64 × 40 cells, anchor (32,20).
-- A dark engraved panel is set into each hooked brass shell. The violet
-- spindle is independent, so the jaws can separate around a moving target.
local palette = require("palette")
for _,swatch in ipairs({
  {"sun","#ffdd8a"}, {"milk","#fff1ce"}, {"gold","#ffaf16"},
  {"honey","#de7627"}, {"copper","#a04827"}, {"umber","#57263a"},
  {"deep","#4b107e"}, {"aether","#942bff"}, {"lilac","#ac88ff"},
  {"glint","#ffd2ff"}, {"raspberry","#ed51f6"},
}) do palette[#palette+1] = swatch end
local s = px.sprite{w=64, h=40, palette=palette}
s:tag("Claw",1,5)
local key = {
  w="milk", s="sun", a="gold", g="honey", d="copper", b="umber",
  p="deep", v="aether", l="lilac", u="glint", r="raspberry",
}

-- Rows start on the outside curve. The top plate catches the sky on
-- its back, the lower one on the bevel facing the bite. Keep the three
-- petals of the fan legible as a single gold accent on the smaller cels.
local function shell(c, top, y, rows)
  for j, row in ipairs(rows) do
    local x = row[1]
    local str = top and row[2] or row[3]
    local h = y+j-1
    c:grid(x,top and h or 39-h,{str},key)
  end
end
local rest = {
  {29,"wwwwssssaa",          "ddgggggggd"},
  {26,"wsaagddsgddgas",      "saggdddagddgaa"},
  {25,"sagdsagagbgagas",     "agdgasagagbasgg"},
  {25,"ggddgsabdaas..gas",   "ggdasagdswws..saa"},
  {26,"gaaaag.........ga",   "sswwss.........ss"},
  {28,"dg..............g",   "sw..............w"},
}
local c=s:cel("claw",1)
shell(c,true,11,rest)
shell(c,false,11,rest)
c:grid(20,17,{
  ".wssa.",
  "swulvd",
  "alvppd",
  "gvrrvd",
  ".daag.",
},key)
c:outline("outline")

local flight = {
  {31,"wwwsssssssssaa",             "ddggggggggggdd"},
  {27,"wwssaaaaaaggggaaaags",       "dggaaaaaggggggggggag"},
  {24,"sssaaagggggddddgggggaaas",   "ggagggggggggddddgggdaaas"},
  {22,"wssagddgdsgdddbbddddgsggaa", "gaagddgdgagdddbbddddggggaa"},
  {20,"waaggdgdasaagasggddbddbaaasg","saaggdgdasaagasggddbddbaaasg"},
  {21,"gabdgggsaggaagdggaaaasgdgas","aabdgggsaggaagdawswwwssagss"},
  {21,"gdggddgssagdbgdd........dgsa","gdsagdgssagdggss........sssa"},
  {22,"ggggaaagd................gag","aassaasss................ssw"},
  {25,"gag","sws"},
}
c=s:cel("claw",2)
shell(c,true,9,flight)
shell(c,false,9,flight)
c:grid(14,17,{
  "..wssa.",
  ".sgllgg",
  "awulvvd",
  "slvpppd",
  "gvvrrvd",
  ".grvvg.",
  "..aaa..",
},key)
c:outline("outline")

-- The host moves both halves from ±8 toward zero at contact.
-- The inner tips meet across rows 19 and 20. The rear bevels leave
-- a pocket for the spindle even at full compression.
local full = {
  {27,"wwwwwwssssssaa",                 "ddddggggggggdd"},
  {23,"wwwsssaaaaaaaaaaaaaas",          "ddgggaaaaaaaaaagggggd"},
  {20,"wsssaaaagggggggggaaaaaaagsa",    "dgggaagggggggggggaaagggggaa"},
  {17,"wwsaaagggddddddddddddddgaaaaggs", "ggaggggggddddddddddddddgaaaaggs"},
  {15,"wsaaggddbdddddsadddddbbbddgggaaass", "gaagggddbdddddaadddddbbbddgggaaaag"},
  {13,"ssaaagdddgadddasaaddsggddddbddgggaaasg", "aaggggdddgadddasgaddaggddddbddgggaaasg"},
  {12,"saagdbbasasagdsasagsaagbddggbdgsaddgaaas", "saggdbbasasagdsasagsaagbddggbdgsaddgaaas"},
  {11,"sagdbbaggggsaggsaasaagddagasadgggadbdggsas", "asgdgdaggggsaggsaasaagddagasadgggadbdggsas"},
  {9, "ssagdgaggdddgggasaaagdggggggagaaasgddggdggaa", "sssagagggdddgggasaaagdggggssasswwwsaaagagsss"},
  {15,"aaaagdddgaaadgaaaaaaag.........dggdgasa", "wwsssgddgaaadgsswwwsss.........sswssssa"},
  {18,"aaaagggaaaagd.................dgaggg", "wsaaaagaaasss.................swsssa"},
  {21,"dggaaaag....................daggg", "sswwwwss....................sswss"},
  {24,"ddag......................dgag", "ssws......................ssws"},
  {52,"daa","sws"},
  {53,"ga","ss"},
}
for f=3,4 do
  local c=s:cel("claw",f)
  shell(c,f==3,4,full)
  c:outline("outline")
end

-- Full-size liquid spindle. Place at (-21,0) relative to the bite.
c=s:cel("claw",5)
c:grid(28,16,{
  "..wssss..",
  ".sgaaggg.",
  "sgblllgbd",
  "awullvvpd",
  "sulvppppg",
  "glppvrrpd",
  "dgvrurvgg",
  ".dgpppga.",
  "..gassa..",
},key)
c:outline("outline")
return s
