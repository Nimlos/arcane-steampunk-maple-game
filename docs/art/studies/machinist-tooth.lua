-- Copper Dividend. A pierced ratchet tooth above the open glove.
-- The 16 px cells pivot on (8,8), facing right. One glint per refund.
local palette = require("palette")
for _,swatch in ipairs({
  {"copper","#a04827"}, {"honey","#de7627"}, {"gold","#ffaf16"},
  {"sun","#ffdd8a"}, {"milk","#fff1ce"}, {"deep","#4b107e"},
  {"aether","#942bff"}, {"lilac","#ac88ff"}, {"glint","#ffd2ff"},
}) do palette[#palette+1] = swatch end
local s = px.sprite{w=16,h=16,palette=palette}
s:tag("Dividend",1,6)
local key = {
  i="outline", d="copper", c="honey", g="gold", s="sun", w="milk",
  p="deep", v="aether", l="lilac", u="glint",
}
local function cel(n)
  local c=s:cel("Dividend",n)
  s:duration(n,50)
  return c
end

-- The rim swings through the light before the tooth turns edge on.
cel(1):grid(4,4,{
  "........ii",
  ".....iiswi",
  "...iiswgci",
  "..iwggccii",
  ".iwgccddi.",
  "isgiidci..",
  "igi..isi..",
  "ici..igi..",
  "idgiiddi..",
  ".idcggi...",
  "..iiii....",
},key)
cel(2):grid(4,2,{
  ".......ii",
  ".....iisi",
  "....iwsgi",
  "..iiwggii",
  ".iwwgcii.",
  ".isggdi..",
  "isgiidi..",
  "igi..igii",
  "igi..isgi",
  "icgiiddi.",
  ".idccgi..",
  "..iiii...",
},key)
cel(3):grid(3,2,{
  ".....i.....",
  ".....w.....",
  ".....w.....",
  "...iswi....",
  "....swg....",
  "..igswsg...",
  "iwwwwwwwwwi",
  "...gswsgi..",
  "....gws....",
  "....iwg....",
  ".....w.....",
  ".....s.....",
  ".....i.....",
},key)
local flash=cel(4)
flash:grid(1,1,{
  ".......g.......",
  ".......s.......",
  ".......w.......",
  "...s..gwg..s...",
  "....s.sws.s....",
  ".....swwws.....",
  "...gswwwwwsg...",
  "gswwwwwwwwwwwsg",
  "...gswwwwwsg...",
  ".....swwws.....",
  "....s.sws.s....",
  "...s..gwg..s...",
  ".......w.......",
  ".......s.......",
  ".......g.......",
},key)
local fade=cel(5)
fade:grid(5,5,{
  "...v...",
  "...l...",
  "..usu..",
  "vlswslv",
  "..usu..",
  "...l...",
  "...v...",
},key)
-- Uneven arcs let the last violet drops separate from the star.
local last=cel(6)
for _,p in ipairs({{3,5,2,4},{12,4,13,2},{11,12,12,13}}) do
  fade:grid(p[1]-1,p[2]-1,{".p.","pup",".v."},key)
  last:grid(p[3]-1,p[4]-1,{".v.","vuv",".p."},key)
end
last:px(8,8,"glint")
return s
