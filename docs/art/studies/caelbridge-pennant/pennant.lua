-- Founders' Plaza ferry pennant, 48x40 at (568,160). Goldwork on indigo silk.
local palette = {table.unpack((require("palette")))}
-- Match the existing expedition-square study's jewel tones.
for _,p in ipairs({
  {"navy","#252654"},{"indigo","#392d70"},{"blue","#394a87"},{"tile","#4965a3"},
  {"iris","#6241ae"},{"wine","#522639"},{"copper","#b56036"},{"bronze","#db8842"},
  {"gold","#ffb744"},{"foil","#ffdc75"},{"spark","#fff4b1"},{"lit","#fffbe7"},
}) do palette[#palette+1]=p end
local s = px.sprite{w=48,h=40,palette=palette}
local c = s:layer("pennant")
local thread = {n="navy", i="indigo", v="iris", b="blue", t="tile", w="wine",
                c="copper", r="bronze", g="gold", f="foil", s="spark", l="lit"}
-- Doubled loops around the fixed bar.
for _,x in ipairs({10,24,38}) do
  c:grid(x-2,2,{"gttbg","fvvir","gbbin","ribin","ciinn"},thread)
end
-- Narrow pleats under the loops and a double border following the point.
for x=7,41 do
  local d = math.abs(x-24)
  local hem = 37-math.floor((d+1)/2)
  local edge = x<16 and "foil" or x<32 and "gold" or "bronze"
  c:fill(x,6,1,hem-5,edge)
  if d<17 then
    c:fill(x,7,1,hem-7,"navy")
    if d<16 then
      local silk = (x<12 or x>=35 or (x>=18 and x<=20)) and "navy"
                   or (x>=13 and x<=15 or x>=23 and x<=26) and "blue" or "indigo"
      c:fill(x,8,1,hem-9,silk)
      c:px(x,hem-2,edge)
    end
  end
end
c:line(8,7,8,23,"iris")
c:line(40,8,40,27,"copper")
c:line(9,8,9,10,"spark")
c:line(9,25,9,27,"foil")
c:line(39,25,39,27,"bronze")
c:line(13,8,14,13,"iris")
c:line(23,8,24,11,"tile")
c:grid(22,29,{"..f..",".fsr.","..g.."},thread)
-- The vessel's high dorsal, forked tail, swept fins and trailing barbels.
c:grid(10,10,{
  ".........sfff................",
  "..........sggff..............",
  "sf.........fgrrgf............",
  ".sff........rrrcc..fffff.....",
  "..fggf.......cffsssssffgf....",
  "..fgrggf...fssssfffggggggf...",
  "...gfrggffsssffffgggrgglnfg..",
  "....gfrgfffffgggfggcgggnnfgf.",
  ".....gffffggfggggggcgggggfgfg",
  "....fggrrggggggrggggrggggrr..",
  "...fggrgrrrrgggggrrrcrrrgffg.",
  "..ffrggf..crrrrgfsfrrrg.r...g",
  "..fggf......ccgfggrcc....rg..",
  ".fgf........gffgr............",
  "fg.........fgrr..............",
  "..........fr.................",
},thread)
c:outline("outline")
return s
