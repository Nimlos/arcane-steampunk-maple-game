-- Floating reed island: original 80x80 side-on scenery study, healthy wild mana.
-- Root crown (40,40). Static; behind patrols, never a landing platform.
local curves = require('arcane.curves')
local s = px.sprite{w=80,h=80,palette=require('palette')}
s:tag('Static',1,1)
s:duration(1,1000)
local c = s:cel('island',1)
local function curve(a,b,d,e,k)
  c:path(curves.cubic(a,b,d,e,32),k,false)
end
-- Thin irregular root curtains. Each strand separates below the crown.
local roots = {
 {{18,40},{14,46},{21,48},{17,55}},
 {{24,40},{22,48},{29,53},{25,62}},
 {{30,41},{33,49},{26,56},{31,66}},
 {{37,41},{33,48},{39,51},{36,57}},
 {{45,41},{48,49},{42,54},{46,63}},
 {{52,40},{50,47},{58,51},{53,59}},
 {{60,39},{63,43},{57,48},{60,52}},
}
for i,p in ipairs(roots) do
 curve(p[1],p[2],p[3],p[4],'leather_d')
 c:line(p[1][1],p[1][2]+2,p[1][1]-1,p[1][2]+6,'leather_l')
end
c:path({{25,49},{21,51},{21,56}},'leather',false)
c:path({{31,54},{35,59},{34,63}},'leather',false)
c:path({{47,49},{51,54},{50,57}},'leather',false)
-- An uneven, shallow peat lens: no rectangular platform face.
c:poly({{13,38},{19,35},{29,34},{38,35},{46,33},{56,35},{66,37},
 {64,41},{57,42},{52,45},{44,44},{38,47},{30,44},{23,45},{17,42}},'outline')
c:poly({{15,38},{27,36},{40,37},{53,35},{64,38},{59,41},
 {50,42},{43,42},{37,45},{28,42},{21,43}},'leather_d')
c:path({{19,39},{25,39},{28,41},{34,41}},'leather',false)
c:path({{40,40},{45,39},{52,40},{56,39}},'leather',false)
-- Curving golden reed stems, with staggered feathered seed heads.
local reeds = {
 {24,37,14,24,10,24}, {28,36,23,17,17,17},
 {33,36,31,11,25,11}, {37,35,43,9,47,9},
 {41,36,53,16,59,16}, {45,36,58,25,65,26},
 {48,37,53,21,56,20}, {31,37,36,23,39,22},
}
for i,r in ipairs(reeds) do
 local x,y,tx,ty,ex,ey=table.unpack(r)
 curve({x,y},{x-1,y-12},{tx,ty-2},{ex,ey},'brass')
 curve({tx,ty+5},{tx-1,ty+1},{tx,ty-1},{ex,ey},'brass_l')
 local dir=ex<tx and -1 or 1
 for n=0,3 do
  local xx=tx+dir*n
  local yy=ty+3-n
  c:line(xx,yy,xx+dir*3,yy-2,'brass_l')
  if n<2 then c:px(xx+dir*3,yy-3,'linen_l') end
 end
end
-- Blades and moss use cool teal shadows and muted olive-gold highlights
-- from the locked palette. Break each upper highlight into a small tuft.
for _,p in ipairs({{17,39,15,32},{22,38,23,29},{28,38,27,31},
 {36,38,33,30},{42,38,44,29},{51,38,49,32},{58,38,62,31}}) do
 c:line(p[1],p[2],p[3],p[4],'rune_d')
 c:line(p[1]+1,p[2],p[3]+2,p[4]+2,'brass_d')
end
c:poly({{12,38},{16,35},{21,36},{25,34},{30,35},{34,34},
 {39,36},{44,34},{50,35},{54,34},{58,36},{64,36},{67,38},
 {62,39},{59,41},{54,39},{48,40},{43,39},{38,41},{33,39},
 {28,40},{24,39},{20,41},{16,39}},'rune_d')
-- Overlapping moss cushions break the teal band into uneven shaded lobes.
for _,p in ipairs({{15,36},{23,35},{31,36},{39,37},{45,35},{53,36},{61,37}}) do
 local x,y=p[1],p[2]
 c:poly({{x-2,y+1},{x-1,y-1},{x+1,y-1},{x+2,y-2},
  {x+3,y},{x+5,y+1},{x+3,y+3},{x+1,y+2},{x,y+4},{x-1,y+2}},'brass_d')
 c:path({{x-1,y},{x,y-1},{x+1,y},{x+2,y-1},{x+3,y+1}},'brass',false)
 c:line(x,y+2,x+1,y+2,'rune_d')
end
c:px(15,35,'brass_l'); c:px(24,34,'brass_l'); c:px(45,34,'brass_l')
-- Recessed clefts and hanging moss interrupt both edges of the crown.
c:path({{20,37},{21,39},{23,40}},'leather_d',false)
c:path({{35,37},{36,39},{38,40}},'leather_d',false)
c:path({{50,37},{50,39},{52,40}},'leather_d',false)
c:line(29,39,28,42,'brass_d'); c:px(28,40,'brass')
c:line(55,39,54,42,'brass_d'); c:px(55,40,'brass')
c:line(18,40,18,44,'rune_d'); c:line(58,40,58,44,'rune_d')
c:path({{25,39},{26,41},{25,43}},'rune_d',false)
c:path({{32,39},{34,40},{34,42}},'rune_d',false)
c:path({{49,39},{48,41},{49,42}},'rune_d',false)
c:px(26,40,'brass_d'); c:px(33,40,'brass_d'); c:px(49,40,'brass_d')
-- Weighted violet mana pendant: narrow neck, broad liquid belly, upper-left glint.
c:path({{40,43},{40,48},{39,51}},'coat_l',false)
c:poly({{40,49},{42,53},{44,57},{43,60},{40,62},{37,60},{37,56}},'outline')
c:poly({{40,50},{41,54},{43,57},{42,60},{39,61},{38,59},{38,56}},'coat_d')
c:poly({{40,52},{41,55},{42,58},{40,60},{38,58},{38,56}},'coat')
c:path({{40,52},{39,54},{38,56},{38,58},{39,59}},'coat_l',false)
c:path({{39,54},{38,55},{38,57}},'linen_l',false)
c:px(40,53,'coat_l'); c:px(39,58,'coat_l')
-- Reflected violet on the nearest roots, kept local to the liquid.
c:line(35,52,36,54,'coat_l'); c:px(45,55,'coat_l')
return s
