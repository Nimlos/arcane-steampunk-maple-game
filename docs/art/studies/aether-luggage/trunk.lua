-- Meridian luggage: original static 64x64 side elevation; ground anchor y56.
local curves = require('arcane.curves')
local lighting = require('arcane.lighting')
local materials = require('arcane.materials')
local palette = {}
for _,v in ipairs(require('palette')) do palette[#palette+1]={v[1],v[2]} end
local extra = {
 {'wine0','#351b2c'},{'wine1','#522338'},{'wine2','#732e43'},
 {'wine3','#944053'},{'wine4','#b05c65'},
 {'gold0','#503024'},{'gold1','#80502b'},{'gold2','#b87b36'},
 {'gold3','#e5a84c'},{'gold4','#ffd279'},{'gold5','#ffe9b0'},
 {'roll0','#575064'},{'roll1','#807285'},{'roll2','#b4a195'},
 {'violet0','#55305e'},{'violet1','#80508c'},{'violet2','#b36cc7'},
 {'violet3','#db95f2'},{'violet4','#f2c2ff'},
 {'mist0','#ba64f012'},{'mist1','#ba64f026'},{'mist2','#d47aff3c'},
 {'trace','#b36cc798'},{'trace_l','#db95f2c0'},
}
for _,v in ipairs(extra) do palette[#palette+1]=v end
local s = px.sprite{w=64,h=64,palette=palette}
s:tag('Trunk',1,1); s:duration(1,1000)
local light = s:cel('spill',1)
light:ellipse(32,54,18,3,'mist0',true)
light:ellipse(32,54,13,2,'mist1',true)
light:ellipse(32,54,7,1,'mist2',true)
lighting.glow(light,{{49,30}},{{3,'mist0'},{2,'mist1'}})
local c = s:cel('trunk',1)
local function r(x,y,w,h,k) c:fill(x,y,w,h,k) end
local function l(x,y,a,b,k) c:line(x,y,a,b,k) end
local brass={'gold0','gold1','gold2','gold3','gold4','gold5'}
-- Oxblood shell, rounded lid in elevation, no perspective roof.
c:poly({{17,20},{46,20},{48,22},{48,36},{46,38},{16,38},{15,36},{15,22}},'outline')
r(16,23,31,13,'wine2'); r(18,21,27,3,'wine3')
l(18,21,44,21,'wine4'); r(16,25,31,2,'wine0')
r(16,32,31,4,'wine1'); r(17,36,29,1,'wine0')
l(17,28,17,32,'wine3'); l(26,29,28,29,'wine3')
l(36,33,38,33,'wine2'); l(27,35,34,35,'wine0')
-- Narrow raised brass straps with warm upper lip and dark right bevel.
for _,x in ipairs({21,40}) do
 r(x,21,4,16,'gold0'); r(x,21,2,15,'gold2')
 l(x,22,x,34,'gold3'); l(x,21,x+1,21,'gold5')
 r(x,26,3,1,'gold0'); c:px(x,34,'violet2')
end
l(17,24,46,24,'gold1'); l(18,24,20,24,'gold3')
l(25,24,38,24,'gold2'); l(27,24,30,24,'gold4')
-- Asymmetric corner caps; deliberate wear clusters, quiet underside.
r(16,22,3,3,'gold2'); l(17,21,20,21,'gold4'); c:px(16,22,'gold5')
r(44,21,2,3,'gold2'); c:px(44,21,'gold4')
r(16,34,3,3,'gold1'); r(17,35,4,2,'gold2')
l(17,35,19,35,'gold4'); r(44,34,3,3,'gold1')
c:px(45,34,'gold3'); c:px(46,36,'violet2')
materials.rivet(c,18,28,brass,false)
materials.rivet(c,44,28,brass,false)
-- Readable central clasp with inset key slot.
r(30,24,5,7,'gold0'); r(30,24,4,6,'gold3')
l(30,24,33,24,'gold5'); r(31,26,2,3,'gold1')
c:px(31,26,'outline'); l(31,29,33,29,'gold4')
-- Strapped canvas roll, lit upper-left and spiralled end.
r(24,14,16,6,'outline'); r(22,15,20,4,'outline')
r(23,15,16,3,'roll2'); l(25,14,37,14,'linen_l')
r(24,18,16,1,'roll0'); l(24,17,36,17,'roll1')
c:ellipse(40,16.5,2,2.5,'roll0',true)
l(39,15,41,15,'roll2'); l(41,16,41,18,'roll1')
c:px(39,17,'outline'); c:px(40,17,'roll2')
for _,x in ipairs({26,35}) do
 r(x,14,2,5,'gold0'); l(x,14,x,17,'gold2'); c:px(x,14,'gold4')
end
-- Right-side violet socket, no outgoing cable.
c:ellipse(48,30,2,4,'gold0',true)
c:ellipse(48,30,1,3,'violet0',true)
l(48,28,48,31,'violet3'); c:px(49,29,'violet4')
c:px(47,32,'violet2'); c:px(46,31,'violet1')
-- Fine unequal ellipses, interrupted reflections and suspended diamond.
local t = s:cel('levitation',1)
local function arc(a,b,d,e,k) t:path(curves.cubic(a,b,d,e,32),k,false) end
arc({23,42},{26,40},{40,40},{43,42},'trace')
arc({23,42},{26,44},{39,44},{43,42},'trace_l')
arc({18,48},{19,45},{44,45},{47,48},'trace')
arc({18,48},{23,50},{42,50},{47,48},'trace_l')
t:line(23,48,26,48,'violet3'); t:line(39,49,42,49,'violet3')
t:path({{32,46},{34,49},{32,52},{30,49},{32,46}},'violet3',false)
t:px(32,48,'violet4'); t:px(32,49,'violet4')
t:path({{33,39},{34,41},{33,43},{32,41},{33,39}},'trace_l',false)
t:px(24,39,'trace'); t:px(39,38,'trace_l')
t:px(45,44,'violet2'); t:px(21,46,'trace_l'); t:px(37,44,'trace')
return s
