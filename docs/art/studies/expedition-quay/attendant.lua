-- Uniformed koi steward, left profile, white glove extended to the boarding hall.
-- Native 32x48, bottom centre at walking height, shared across both shores.
local p={table.unpack((require("palette")))}
for _,tone in ipairs({{"navy","#243460"},{"braid","#ffe394"},{"blue","#4766a4"}}) do
  p[#p+1]=tone
end
local s=px.sprite{w=32,h=48,palette=p}
local c=s:layer("uniform")
local ink,navy,blue,lit,gold="outline","navy","blue","braid","brass"
-- Two high boots, turned toward the arch.
for i=0,1 do
  local x=13+6*i
  c:fill(x,29,5,18,ink)
  c:fill(x+1,30,3,7,navy)
  c:line(x+1,33,x+1,36,blue)
  c:fill(x-3,45,7,3,ink)
  c:line(x+1,37,x+1,44,"pants")
  c:line(x-2,45,x,44,"iron")
  c:line(x,38,x+3,38,"brass_d")
end
-- High-collared coat, two pleats and a narrow gold piping.
c:poly({{15,13},{22,13},{24,18},{22,25},{26,34},{18,33},{17,31},{12,32},{12,18}},ink)
c:poly({{16,14},{21,14},{23,18},{21,25},{24,33},{19,32},{17,28},{13,31},{13,18}},navy)
c:path({{15,15},{13,19},{13,30}},blue)
c:path({{15,14},{16,23},{16,28},{13,31}},gold)
c:line(13,24,21,24,ink)
c:line(14,24,16,24,lit)
for y=17,23,3 do c:line(15,y,18,y,y==17 and lit or gold) end
-- Invitation and white cuff.
c:poly({{14,15},{10,19},{6,17},{5,21},{11,23},{14,21}},ink)
c:path({{14,16},{11,20},{7,18}},blue)
c:path({{13,18},{11,21},{7,19}},navy)
c:line(7,18,6,20,lit)
c:grid(0,15,{"..h...","w.hw..",".wwwwd","..llld","....d."},
       {h="linen_l",w="rune_l",l="iron_l",d=ink})
c:poly({{19,16},{23,16},{24,25},{21,29},{18,26}},ink)
c:fill(20,17,3,9,navy)
c:line(20,18,20,24,blue)
c:line(20,25,22,25,lit)
c:line(19,26,21,27,"linen_l")
c:line(19,27,20,28,"iron_l")
c:line(19,16,22,16,gold)
c:line(19,15,21,15,lit)
-- A peaked cap with the fan badge of the ticket kiosk.
c=s:layer("portrait")
c:grid(7,0,{
  ".....ddddddddd....",
  "..ddbbbbbbbbbbdd..",
  ".dbbnnglnnnnnnnnd.",
  ".dnnnnlglnnnnnnd..",
  "..dllllllllgggd...",
  ".ddggggggggddd....",
  "ddddddssshhhhhd...",
  "...dshsshahhhhd...",
  "...dwswswshhhd....",
  "..dwswswssshhd....",
  "...dsssssahhd.....",
  "...dhssssahhd.....",
  "....dsssaadd......",
  ".....ddallld......",
  "......dgggnd......",
},{d=ink,h="hair_d",a="skin_d",w="skin_l",s="skin",n=navy,b=blue,l=lit,g=gold})
c:line(12,8,12,9,ink)
c:px(16,8,"skin_l")
s:tag("Attendant",1,1)
s:duration(1,1000)
return s
