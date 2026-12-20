-- Meridian luggage: hovering 64x64 side elevation; ground anchor y56.
local motion = require('arcane.motion')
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
-- Translucent bands brighten in steps while the body lifts.
for i=1,8 do
 palette[#palette+1]={'rim'..i,string.format('#e9baff%02x',192+7*i)}
 palette[#palette+1]={'halo'..i,string.format('#bd6aff%02x',6*i)}
end
local s = px.sprite{w=64,h=64,palette=palette}
s:cel('spill',1) -- behind the leather and brass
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
-- Keep the floor contact stationary. The upper ring follows the socket,
-- while the lower ring spreads outward as the trunk settles.
local function hover(frame,phase)
 local dy = -motion.bob(phase,2)
 local power = math.floor(8*motion.pulse(phase)+0.5)
 -- The lower loop tightens during ascent. The socket loads first,
 -- then a broad pressure wave reaches the floor after the case settles.
 -- Rejoin the original still at the seam.
 local key=frame-1
 local load=motion.ease((key-16)/11)
 local release=motion.ease((key-27)/5)
 local echo=load*(1-release)
 local tuck=motion.pulse(math.min(1,key/18))
 local pressure=math.floor(8*echo+.5)
 local w=math.floor(6*echo-2*tuck+.5)
 local level=48+math.floor(2*load*(1-release)+.5)
 local lower=pressure>0 and 'rim'..pressure or 'trace_l'
 local glow = s:cel('spill',frame):clear()
 glow:ellipse(32,54,18,3,'mist0',true)
 glow:ellipse(32,54,13,2,'mist1',true)
 glow:ellipse(32,54,7,1,'mist2',true)
 lighting.glow(glow,{{49,30+dy}},{{3,'mist0'},{2,'mist1'}})
 local body = s:cel('trunk',frame):shift(0,dy)
 local rings = s:cel('levitation',frame)
 local rim = power>0 and 'rim'..power or 'trace_l'
 if power>0 then
  glow:ellipse(33,42+dy,10,3,'halo'..power,true)
 end
 if pressure>0 then
  glow:ellipse(32,level,15+w,4,'halo'..pressure,true)
 end
 if power>=4 then
  body:line(48,28+dy,48,31+dy,'violet4')
  body:px(21,35+dy,'violet3'); body:px(40,35+dy,'violet3')
 end
 rings:clear()
 local function band(a,b,d,e,k) rings:path(curves.cubic(a,b,d,e,32),k,false) end
 local h = 42+dy
 band({23,h},{26,h-2},{40,h-2},{43,h},'trace')
 band({23,h},{26,h+2},{39,h+2},{43,h},rim)
 -- Draw the back lip under the small central gem. Reflections
 -- slide apart along the front lip as its radius increases.
 band({18-w,level},{19-w,level-3},{44+w,level-3},{47+w,level},'trace')
 band({18-w,level},{23-w,level+2},{42+w,level+2},{47+w,level},lower)
 local spark=math.floor(3*tuck-1.6*w+.5)
 rings:line(23+spark,level,26+spark,level,'violet3')
 rings:line(39-spark,level+1,42-spark,level+1,'violet3')
 rings:path({{32,level-2},{34,level+1},{32,level+4},{30,level+1},{32,level-2}},pressure>=5 and 'violet4' or 'violet3',false)
 rings:px(32,level,'violet4'); rings:px(32,level+1,'violet4')
 rings:path({{33,h-3},{34,h-1},{33,h+1},{32,h-1},{33,h-3}},rim,false)
 rings:px(24,39+dy,'trace'); rings:px(39,38+dy,rim)
 rings:px(45,44,'violet2'); rings:px(21-w,level-2,lower); rings:px(37,44,'trace')
end
hover(1,0)
motion.loop(s,'Trunk',32,80,hover)
return s
