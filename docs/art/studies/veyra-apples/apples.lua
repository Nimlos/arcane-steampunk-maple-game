-- Veyra's last crate, 40 × 26 in side elevation. The scene carries it
-- between the brass claws, then sets it on the moving fruit cart.
-- Visual target: veyra-v3
local materials = require("arcane.materials")
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink",     "#21182f"}, {"claret",   "#481f33"}, {"umber",   "#723038"},
  {"walnut",  "#99442a"}, {"cider",    "#c16b32"}, {"reed",    "#e59247"},
  {"maple",   "#ffbc6b"}, {"straw",    "#ffdf9a"}, {"flash",   "#fff9db"},
  {"copper",  "#a54b1c"}, {"amber",    "#ed861b"}, {"honey",   "#ffbc23"},
  {"gold",    "#ffdf58"}, {"glaze",    "#fff7af"},
  {"berry",   "#8b1636"}, {"crimson",  "#d51b32"}, {"apple",   "#ff3931"},
  {"blush",   "#ff8270"}, {"peel",     "#df6a18"}, {"lemon",   "#ffb918"},
  {"zest",    "#ffea46"}, {"holly",    "#164339"}, {"leaf",    "#43962e"},
  {"sprout",  "#b4e934"},
}) do palette[#palette+1] = colour end
local s = px.sprite{w=40,h=26,palette=palette}
local c = s:cel("structures",1)
local key = {
  i="ink", b="claret", u="umber", w="walnut", c="cider", r="reed",
  m="maple", t="straw", f="flash", C="copper", o="amber", h="honey",
  g="gold", G="glaze", B="berry", d="crimson", a="apple", p="blush",
  P="peel", l="lemon", z="zest", v="holly", e="leaf", L="sprout",
}

-- A single crown of green breaks the skyline between the two piles.
c:grid(0,0,{
  ".......................vvv..............",
  "...............vvv.vvvvGLv....vvv.......",
  "........vviibiiGLvvLLvGLv...ivLLv.......",
  ".......vLippbapiLLeeLLeevviibiiv........",
  ".......vipfpaaddiLLeLeevizGzzlzi........",
  ".....iiibpaaiibiiveeeviiGfGzzzlli.......",
  "...iipibiBipfpaaiviibzziizzllPiibi......",
  "..ipffpaBipaaaadiizGGzzzibPbizzlzzi.....",
  "..ipaaaddiaaaaaddbfGzzzzllibfGzzzlli....",
  "..iaaaddBidadddBiizzlllllPbizzzlllPi....",
  "...idddBBbiBBBbiibllllPPPbbllllPPbb.....",
},key)

-- Two short courses of boards sit back in the shadow of the rim.
c:grid(8,16,{
  "wccuwccccwubwccwuwccccwu",
  "rmmwrrmmrrcwrmmcrrrrrccw",
  "wuuuwwuwwuuwuuuwuuuuuwuu",
  "rrrrmwcrrrrmmrrwrrrccwrc",
  "wwcccuwccwcwcccucwcccuwc",
},key)
c:grid(2,16,{
  "iuwubi",
  "imcrwb",
  "itcmwb",
  "imcrwb",
  "irccub",
},key)
c:grid(32,16,{
  "ibuuwi",
  "bmrcci",
  "bmrwci",
  "brrwci",
  "bccwui",
},key)

-- The straps turn over the ends of the rails. Their studs catch the
-- same upper-left light as the brass wheel rims.
local brass = {"claret","copper","amber","honey","gold","glaze"}
local function rail(y,top)
  c:fill(1,y,38,5,"ink")
  c:fill(8,y+1,24,1,top and "straw" or "maple")
  c:fill(8,y+2,24,1,top and "maple" or "cider")
  c:fill(8,y+3,24,1,top and "cider" or "walnut")
  if top then
    c:line(9,y+1,14,y+1,"flash")
    c:line(24,y+2,30,y+2,"reed")
    c:line(12,y+3,17,y+3,"reed")
    c:grid(1,y+1,{"ifGGggb","ighhhgi","iohooCi"},key)
    c:grid(32,y+1,{"bGggghi","ihhhhoi","iCoCoCi"},key)
  else
    c:line(10,y+1,16,y+1,"straw")
    c:line(17,y+2,23,y+2,"reed")
    c:line(24,y+3,31,y+3,"umber")
    c:grid(1,y+1,{"iGgghhb","ihhohoi","ioCCoCi"},key)
    c:grid(32,y+1,{"bghhhoi","ihoooCi","ioCCubi"},key)
  end
  for _,x in ipairs({3,19,34}) do
    materials.rivet(c,x,y+2,brass,top or x==3)
    c:px(x+1,y+3,x==19 and "walnut" or "copper")
  end
end
rail(11,true)
rail(21,false)
return s
