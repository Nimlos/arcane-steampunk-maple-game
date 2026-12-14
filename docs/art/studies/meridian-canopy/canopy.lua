-- Meridian station canopy: original static 336x160 orthographic study.
-- Sunset glass, botanical iron/brass and a contained violet aether line.
-- Architecture only; feet end at y147 above the shared ground anchor y148.
local curves = require('arcane.curves')
local lighting = require('arcane.lighting')
local materials = require('arcane.materials')
local palette = {}
for _, v in ipairs(require('palette')) do palette[#palette+1] = {v[1],v[2]} end
local extra = {
 {'void','#211723'}, {'steel0','#252435'}, {'steel1','#393447'},
 {'steel2','#575064'}, {'steel3','#807285'}, {'steelwarm','#9e7070'},
 {'gold0','#503024'}, {'gold1','#80502b'}, {'gold2','#b87b36'},
 {'gold3','#e5a84c'}, {'gold4','#ffd279'}, {'gold5','#ffe9b0'},
 {'pane0','#ac583b'}, {'pane1','#d27b43'}, {'pane2','#ef9c4b'},
 {'pane3','#ffbc62'}, {'pane4','#ffda85'}, {'pane5','#fff0af'},
 {'enamel0','#282439'}, {'enamel1','#3d3352'}, {'enamel2','#55405e'},
 {'enamel3','#795568'}, {'lamp','#fff7cb'},
 {'violet0','#35213f'}, {'violet1','#55305e'}, {'violet2','#80508c'},
 {'violet3','#b36cc7'}, {'violet4','#db95f2'}, {'violet5','#f2c2ff'},
 {'violet6','#fff0ff'},
 {'warm_air','#ffbc620c'}, {'warm_outer','#ffbc6218'},
 {'warm_mid','#ffda852c'}, {'warm_inner','#fff0af40'},
 {'violet_air','#b36cc718'}, {'violet_spill','#db95f238'},
 {'violet_reflect','#db95f270'},
}
for _, v in ipairs(extra) do palette[#palette+1] = v end
local s = px.sprite{w=336,h=160,palette=palette}
s:tag('Canopy',1,1)
s:duration(1,1000)
-- Low-alpha stepped falloff sits behind the opaque architecture.
local air = s:cel('local_light',1)
local c = s:cel('architecture',1)
local brass = {'gold0','gold1','gold2','gold3','gold4','gold5'}
local function rect(x,y,w,h,k) c:fill(x,y,w,h,k) end
local function line(x,y,xx,yy,k) c:line(x,y,xx,yy,k) end
local function poly(p,k) c:poly(p,k) end
local function bez(a,b,d,e,k) c:path(curves.cubic(a,b,d,e,100),k,false) end
local function stroke(points,r,k) lighting.glow(c,points,{{r,k}}) end
local function rivet(x,y,bright) materials.rivet(c,x,y,brass,bright) end
-- Vault is deliberately cropped at the top and sides, continuing off canvas.
local vault = curves.contour({
 {{0,19},{15,23},{34,29},{47,43}},
 {{47,43},{54,19},{96,9},{136,7}},
 {{136,7},{174,5},{219,5},{245,7}},
 {{245,7},{281,9},{296,20},{306,36}},
 {{306,36},{318,29},{326,22},{335,18}},
},100)
local glass = {{0,0},{335,0},{335,18}}
for i=#vault,1,-1 do glass[#glass+1] = vault[i] end
poly(glass,'pane2')
-- Hand-designed amber facets; no image pixels are read by this source.
-- Illumination concentrates in the left panes; the right roll is burnt orange.
for y=0,45 do
 for x=0,335 do
  if c:get(x,y) then
   local k = 'pane2'
   if x>85 then k='pane1' end
   if x>260 then k='pane2' end
   local sun = math.abs(x-27)*0.63 + math.abs(y-10)
   if sun<27 then k='pane3' end
   if sun<15 then k='pane4' end
   if sun<8 then k='pane5' end
   local facet = (x + math.floor(y/5)*3)%19
   if facet<3 and y%11<8 then
    k=({pane1='pane2',pane2='pane3',pane3='pane4',pane4='pane5',pane5='lamp'})[k]
   elseif facet>15 and y%13>6 then
    k=({pane1='pane0',pane2='pane1',pane3='pane2',pane4='pane3',pane5='pane4'})[k]
   end
   c:px(x,y,k)
  end
 end
end
-- Bowed ribs and two transverse leads describe the glass vault in elevation.
local ribs = {
 {{12,-4},{7,4},{3,11},{-1,19}},
 {{26,-4},{18,6},{16,15},{13,23}},
 {{40,-4},{30,9},{28,21},{26,29}},
 {{61,-5},{46,9},{40,25},{37,35}},
 {{61,-4},{70,1},{77,9},{82,19}},
 {{80,-4},{85,1},{89,7},{92,15}},
 {{100,-4},{103,0},{105,5},{108,11}},
 {{119,-4},{120,0},{121,4},{122,8}},
 {{142,-3},{143,0},{143,3},{143,7}},
 {{165,-3},{165,0},{166,3},{166,6}},
 {{189,-3},{189,0},{189,3},{189,6}},
 {{214,-3},{214,0},{213,3},{213,6}},
 {{238,-3},{237,0},{236,3},{235,7}},
 {{263,-3},{260,1},{258,5},{257,9}},
 {{287,-4},{282,2},{278,8},{275,14}},
 {{317,-3},{306,7},{298,16},{294,23}},
 {{338,-2},{330,7},{322,17},{316,28}},
}
for i,r in ipairs(ribs) do
 local path=curves.cubic(table.unpack(r))
 stroke(path,i==4 and 2 or 1,'gold0')
 c:path(path,'steel1',false)
end
bez({0,2},{22,7},{37,15},{48,29},'gold0')
bez({0,3},{22,8},{37,16},{48,30},'gold3')
bez({51,15},{86,-1},{111,-1},{137,-3},'gold0')
bez({298,13},{311,6},{320,2},{327,-2},'gold0')
-- Heavy diagonal left rib with a warm exposed edge and cool underside.
local diagonal=curves.cubic({40,-6},{24,9},{20,21},{17,26},75)
stroke(diagonal,2.4,'void'); stroke(diagonal,1.3,'steel1')
bez({38,-4},{24,10},{20,20},{18,24},'gold2')
-- Layered rolled iron soffit, with selective sunset rim rather than a gold outline.
stroke(vault,3.0,'void')
local function shifted(path,dy)
 local p={}; for _,v in ipairs(path) do p[#p+1]={v[1],v[2]+dy} end; return p
end
c:path(shifted(vault,-2),'gold2',false)
c:path(shifted(vault,-1),'steelwarm',false)
stroke(shifted(vault,1),1.2,'steel1')
c:path(shifted(vault,2),'steel2',false)
c:path(shifted(vault,3),'steel0',false)
-- Bolt plates on the arch; irregular small enamel wear stays on the lit edge.
for _,p in ipairs({{54,30},{78,17},{111,9},{159,6},{193,6},{230,7},{277,14},{295,25}}) do
 rect(p[1],p[2],3,4,'steel0'); rivet(p[1],p[2]+1,false)
end
for _,p in ipairs({{5,21},{23,28},{67,24},{99,13},{176,8},{260,11}}) do
 materials.scuff(c,p[1],p[2],4,'steelwarm','steel1')
end
-- Recessed left terminal pier, largely occluded when composited with the train.
rect(44,45,7,103,'void'); rect(45,46,5,101,'steel1')
rect(45,50,1,93,'steelwarm'); rect(48,50,1,93,'steel0')
rect(43,51,9,3,'gold0'); rect(43,51,8,1,'gold3')
rect(43,139,9,4,'gold0'); rect(43,139,8,1,'gold3')
rect(42,146,11,2,'steel0'); line(42,146,51,146,'steel2')
-- Open spandrel braces: only slender iron curves and foliage cross the view.
local braces = {
 {{136,48},{132,29},{115,19},{102,16}},
 {{136,43},{143,22},{159,15},{178,10}},
 {{306,47},{299,29},{287,21},{268,19}},
}
for _,b in ipairs(braces) do
 local p=curves.cubic(table.unpack(b)); stroke(p,1.1,'steel0'); c:path(p,'steel2',false)
end
-- Small scalloped ginkgo fan with deliberately broad, readable leaf lobes.
local function fan(x,y,scale)
 local function pt(dx,dy) return {x+dx*scale,y+dy*scale} end
 poly({pt(0,0),pt(-5,-4),pt(-5,-6),pt(-3,-7),pt(-1,-6),pt(0,-8),
       pt(2,-8),pt(3,-6),pt(5,-6),pt(6,-4),pt(5,-2),pt(2,-2)},'gold0')
 poly({pt(0,-1),pt(-4,-4),pt(-4,-5),pt(-2,-6),pt(0,-4),pt(1,-7),
       pt(2,-7),pt(2,-4),pt(4,-5),pt(5,-4),pt(4,-3),pt(2,-3)},'gold2')
 for _,dx in ipairs({-3,0,3}) do
  line(x,y-1,x+dx*scale,y-(dx==0 and 6 or 4)*scale,'gold3')
 end
 c:px(x-scale,y-6*scale,'gold4')
end
-- Branch stems have an exposed brass side and a quieter underside.
local function branch(a,b,d,e)
 local p=curves.cubic(a,b,d,e); stroke(p,0.65,'gold0'); c:path(p,'gold2',false)
end
branch({134,40},{125,31},{116,26},{107,22})
branch({138,35},{148,25},{156,21},{164,18})
branch({304,39},{293,29},{284,27},{275,25})
for _,p in ipairs({{108,22},{115,24},{123,29},{130,35},
 {144,29},{150,25},{157,22},{165,18},{275,25},{282,28},{291,31},{298,36}}) do
 fan(p[1],p[2],0.7)
end
-- Paired station banners; asymmetry is in the side folds and pointed hems.
local function banner(x,y)
 rect(x-3,y-2,20,2,'gold0'); line(x-3,y-2,x+15,y-2,'gold4')
 rivet(x-3,y-3,true); rivet(x+15,y-3,false)
 poly({{x,y},{x+12,y},{x+12,y+27},{x+6,y+33},{x,y+28}},'gold1')
 poly({{x+1,y+1},{x+11,y+1},{x+11,y+27},{x+6,y+30},{x+1,y+26}},'enamel1')
 rect(x+2,y+2,2,23,'enamel2'); rect(x+9,y+2,2,25,'enamel0')
 line(x,y+1,x,y+27,'gold3'); line(x+1,y+28,x+5,y+32,'gold3')
 line(x+6,y+29,x+6,y+13,'gold2'); fan(x+6,y+14,0.8)
 line(x+6,y+22,x+3,y+19,'gold2'); line(x+3,y+19,x+2,y+19,'gold3')
 line(x+6,y+25,x+9,y+22,'gold2'); line(x+9,y+22,x+10,y+22,'gold3')
 c:px(x+7,y+30,'gold4'); c:px(x+1,y+15,'gold1')
end
banner(116,56); banner(288,56)
-- Far aether pipe passes behind the right pier: warm brass elbows and glass.
local feed=curves.contour({
 {{242,-3},{242,3},{240,13},{249,14}},
 {{249,14},{260,14},{277,14},{286,14}},
 {{286,14},{293,14},{295,16},{295,23}},
 {{295,23},{306,23},{316,23},{327,23}},
 {{327,23},{327,28},{327,35},{327,40}},
},70)
stroke(feed,4.0,'void'); stroke(feed,3.0,'gold0'); stroke(feed,2.0,'gold2')
c:path(shifted(feed,-1),'gold4',false); c:path(shifted(feed,1),'gold1',false)
-- Horizontal glass is opaque-edged, containing weighted dark-purple mana.
rect(258,10,27,9,'void'); rect(259,11,25,7,'violet1')
rect(259,12,25,2,'violet3'); rect(259,15,25,3,'violet0')
lighting.glow(c,{{261,14},{263,14},{266,14},{269,14},{272,14},{275,14},{278,14},{281,14}},
 {{1.4,'violet3'},{0.6,'violet4'}})
line(259,11,282,11,'violet5'); line(262,12,267,12,'violet6')
line(278,12,281,12,'violet5'); line(260,17,283,17,'violet2')
for _,p in ipairs({{264,14},{274,15},{280,13}}) do
 c:px(p[1],p[2],'violet6'); c:px(p[1]+1,p[2]+1,'violet2')
end
local function coupling(x,y,w,h)
 rect(x,y,w,h,'void'); rect(x+1,y+1,w-2,h-2,'gold1')
 line(x+1,y+1,x+w-2,y+1,'gold4'); line(x+1,y+2,x+1,y+h-3,'gold3')
 line(x+w-2,y+2,x+w-2,y+h-2,'gold0')
 c:px(x+2,y+2,'gold5')
end
for _,x in ipairs({251,256,283,288}) do coupling(x,9,4,11) end
-- Main piers differ in weight and occlusion, but share the same ground anchor.
local function pier(x,w)
 local l=x-math.floor(w/2)
 rect(l,0,w,146,'void'); rect(l+1,0,w-2,146,'steel1')
 rect(l+1,0,2,143,'steel2'); rect(l+3,0,1,143,'steel0')
 rect(l+w-3,0,2,144,'enamel0')
 for _,y in ipairs({19,61,89,116}) do
  rect(l+1,y,w-2,2,'steel0'); line(l,y-1,l+w-2,y-1,'steel2')
 end
 for _,y in ipairs({24,53,73,112,139}) do
  local wide=(y==53 or y==139) and 2 or 1
  rect(l-wide,y,w+2*wide,4,'gold0')
  line(l-wide,y,l+w+wide-1,y,'gold3')
  rect(l-wide+1,y+1,2,2,'gold4'); rect(l+2,y+1,w-3,1,'gold2')
  c:px(l+w-2,y+1,'gold3')
 end
 for _,y in ipairs({14,35,66,101,132}) do rivet(l+1,y,false) end
 materials.enamel_patch(c,l+1,94,3,'steel2','steel0')
 -- Broken sunset reflections on the exposed roll; recessed faces stay cool.
 for _,g in ipairs({{29,3},{45,2},{79,4},{105,2},{124,3}}) do
  line(l+1,g[1],l+1,g[1]+g[2],'steelwarm')
 end
 c:px(l+1,45,'gold2'); c:px(l+1,105,'gold2')
 rect(l-2,144,w+4,4,'void'); rect(l-1,144,w+2,2,'steel1')
 line(l-1,144,l+w,144,'steel2')
end
pier(136,7); pier(306,13)
-- Cast capitals visibly carry the vault; the right one is deeper and wider.
for _,p in ipairs({{131,49,11},{297,20,19}}) do
 materials.molding(c,p[1],p[2],p[3],brass)
 rect(p[1]+2,p[2]+6,p[3]-4,3,'steel0')
 rivet(p[1]+3,p[2]+6,false)
end
-- Right glass downpipe is architecture, ending in a capped brass shoe.
local down=curves.contour({
 {{327,35},{327,48},{327,61},{327,70}},
 {{327,70},{327,75},{320,73},{320,81}},
 {{320,81},{320,98},{320,129},{320,144}},
},80)
stroke(down,3.3,'void'); stroke(down,2.3,'gold0'); stroke(down,1.3,'gold2')
bez({326,35},{326,51},{326,63},{326,69},'gold4')
bez({326,70},{326,74},{319,73},{319,81},'gold3')
line(319,82,319,142,'gold3'); line(321,83,321,142,'gold1')
rect(322,41,11,23,'void'); rect(323,42,9,21,'violet1')
rect(324,44,7,18,'violet0'); rect(324,45,2,16,'violet3')
rect(329,43,1,18,'violet4'); line(324,43,324,49,'violet6')
rect(327,53,3,7,'violet2'); line(327,52,330,52,'violet4')
lighting.glow(c,{{326,55},{327,57},{327,59}},{{1.2,'violet3'},{0.5,'violet5'}})
c:px(329,47,'violet5'); c:px(327,50,'violet4')
for _,y in ipairs({39,62}) do coupling(321,y,13,4) end
for _,y in ipairs({86,113,139}) do coupling(316,y,8,4) end
rect(315,145,10,3,'gold0'); line(315,145,324,145,'gold3')
-- Three pendant lamps: dark crowns, slender suspension, honey glass and white cores.
local function lamp(x,top,body)
 lighting.glow(air,{{x,body+8}},
  {{13,'warm_air'},{11,'warm_outer'},{9,'warm_mid'},{7,'warm_inner'}})
 rect(x-1,top,3,body-top,'void'); line(x,top,x,body-2,'gold2')
 for y=top+3,body-3,5 do
  rect(x-2,y,5,2,'gold0'); line(x-1,y,x+1,y,'gold3')
 end
 poly({{x-3,body-3},{x+3,body-3},{x+4,body},{x+8,body+2},
       {x+8,body+4},{x-8,body+4},{x-8,body+2},{x-4,body}},'void')
 line(x-3,body-2,x+2,body-2,'gold3')
 line(x-6,body+1,x+5,body+1,'gold2')
 line(x-8,body+3,x+7,body+3,'gold4')
 poly({{x-6,body+4},{x+6,body+4},{x+5,body+11},{x+2,body+14},
       {x-2,body+14},{x-5,body+11}},'gold0')
 poly({{x-5,body+5},{x+5,body+5},{x+4,body+10},{x+1,body+12},
       {x-1,body+12},{x-4,body+10}},'pane3')
 lighting.glow(c,{{x-1,body+7}},{{3,'pane4'},{2,'pane5'},{1,'lamp'}})
 rect(x-2,body+5,4,6,'lamp')
 line(x-3,body+5,x-3,body+10,'gold2'); line(x+3,body+5,x+3,body+11,'gold1')
 line(x-5,body+9,x+5,body+9,'gold3')
 line(x-2,body+13,x+2,body+13,'gold3')
 rect(x-1,body+14,3,3,'gold0'); c:px(x,body+14,'gold4')
end
lamp(94,18,38); lamp(205,7,28); lamp(285,20,40)
-- Central suspension's paired curved cast-iron hooks.
bez({197,10},{197,17},{202,18},{205,15},'steel0')
bez({213,10},{213,17},{208,18},{205,15},'steel0')
rivet(204,11,true)
-- Violet light remains local to the two glass sections and their fittings.
local horizontal = {{259,14},{263,14},{267,14},{271,14},{275,14},{279,14},{283,14}}
local vertical = {{327,43},{327,47},{327,51},{327,55},{327,59},{327,62}}
lighting.glow(air,horizontal,{{6,'violet_air'},{4,'violet_spill'}})
lighting.glow(air,vertical,{{8,'violet_air'},{6,'violet_spill'}})
local reflection = s:cel('brass_reflection',1)
lighting.glow(reflection,{{259,14},{283,14},{327,43},{327,62}},
 {{8,'violet_air'},{5,'violet_spill'},{3,'violet_reflect'}})
reflection:map(function(x,y,k)
 local metal = c:get(x,y)
 if k and (not metal or not metal:match('^gold')) then return false end
end)
-- Small source-facing specular accents retain the couplings' brass corners.
reflection:line(258,12,258,16,'violet3')
reflection:px(258,13,'violet5')
reflection:line(284,13,284,17,'violet3')
reflection:px(284,14,'violet5')
reflection:line(325,41,329,41,'violet3')
reflection:px(326,41,'violet5')
reflection:line(325,63,329,63,'violet3')
reflection:px(328,63,'violet5')
return s
