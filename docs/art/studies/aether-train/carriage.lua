-- Aether Train: original 192x160 side-on, cropped passenger carriage at sunset.
-- One static frame. Local colour extension; no source-image sampling or shared edits.
local curves = require('arcane.curves')
local lighting = require('arcane.lighting')
-- Palette extension is private to this returned sprite.
local extra = {
 {'void','#211723'}, {'steel0','#252435'}, {'steel1','#393447'},
 {'steel2','#575064'}, {'steel3','#807285'},
 {'plum0','#342434'}, {'plum1','#4d3046'}, {'plum2','#674357'},
 {'plum3','#865768'}, {'plum4','#ab7279'}, {'plum5','#d39189'},
 {'wine0','#351b2c'}, {'wine1','#522338'}, {'wine2','#732e43'},
 {'wine3','#944053'}, {'wine4','#b05c65'},
 {'gold0','#503024'}, {'gold1','#80502b'}, {'gold2','#b87b36'},
 {'gold3','#e5a84c'}, {'gold4','#ffd279'}, {'gold5','#ffe9b0'},
 {'amber0','#412625'}, {'amber1','#653524'}, {'amber2','#93502c'},
 {'amber3','#c37c3c'}, {'amber4','#efad58'}, {'amber5','#ffd58a'},
 {'violet0','#35213f'}, {'violet1','#55305e'}, {'violet2','#80508c'},
 {'violet3','#b36cc7'}, {'violet4','#db95f2'}, {'violet5','#f2c2ff'},
 {'violet6','#fff0ff'}, {'glow0','#ba64f020'}, {'glow1','#d47aff34'},
 {'glow2','#e1a1ff50'}, {'glass','#cf8fc529'},
}
-- Construct a new palette table rather than mutating the shared module.
local palette = {}
for _, v in ipairs(require('palette')) do palette[#palette+1] = {v[1],v[2]} end
for _, v in ipairs(extra) do palette[#palette+1] = v end
local s = px.sprite{w=192,h=160,palette=palette}
s:tag('Carriage',1,1)
s:duration(1,1000)
local c = s:cel('carriage',1)
local function rect(x,y,w,h,k) c:fill(x,y,w,h,k) end
local function line(x,y,xx,yy,k) c:line(x,y,xx,yy,k) end
local function poly(p,k) c:poly(p,k) end
local function bez(a,b,d,e,k) c:path(curves.cubic(a,b,d,e),k,false) end
local function shape(segments,k) c:poly(curves.contour(segments),k) end
local materials = require('arcane.materials')
local brass = {'gold0','gold1','gold2','gold3','gold4','gold5'}
local function rivet(x,y,bright) materials.rivet(c,x,y,brass,bright) end
local function molding(x,y,w) materials.molding(c,x,y,w,brass) end
-- Rear chassis, hidden later by the skirt and steps.
rect(0,124,156,11,'void'); rect(0,130,148,5,'steel0')
rect(0,134,115,3,'steel1'); line(0,134,111,134,'steel2')
for _, x in ipairs({22,91}) do
 c:circle(x,135,12,'void',true)
 c:circle(x,135,10,'steel1',true)
 c:circle(x,135,7,'steel0',true)
 bez({x-9,137},{x-9,145},{x+5,147},{x+9,139},'steel3')
 bez({x-7,139},{x-3,145},{x+4,143},{x+6,139},'steel2')
 for _, a in ipairs({-1,1}) do
  line(x,135,x+a*6,140,'steel2'); line(x,135,x+a*7,134,'steel1')
 end
 c:circle(x,135,3,'gold0',true); c:px(x-1,134,'gold2')
 rect(x-12,126,25,5,'void')
 for y=127,131,2 do line(x-10,y,x+10,y,'steel2') end
 rect(x-3,124,6,9,'steel0'); rect(x-2,125,2,6,'steel2')
end
rect(39,134,33,3,'steel0'); rect(46,136,18,3,'steel1')
rect(149,122,7,18,'void'); rect(151,125,2,12,'steel2')
-- Burgundy shell. The left crop is the carriage continuing beyond the frame.
poly({{0,43},{156,43},{163,51},{163,122},{157,129},{0,129}},'void')
rect(0,49,160,77,'wine0'); rect(0,52,109,69,'wine2')
rect(0,55,109,6,'wine1'); rect(0,108,109,14,'wine1')
rect(1,62,7,43,'wine3'); rect(2,65,2,35,'wine4')
rect(9,53,4,70,'wine0'); rect(10,56,1,65,'wine3')
rect(98,54,10,69,'wine3'); rect(100,58,5,62,'wine2')
rect(107,52,5,76,'wine0'); rect(108,54,1,68,'wine4')
-- Recessed rounded roof: broad upper-left reflection and a deep shaded skirt.
shape({{{-15,12},{39,10},{118,13},{147,23}},
 {{147,23},{162,27},{172,37},{172,47}},
 {{172,47},{114,46},{31,45},{-15,42}},
 {{-15,42},{-15,32},{-15,19},{-15,12}}},'void')
shape({{{-12,14},{43,12},{121,15},{146,25}},
 {{146,25},{159,29},{167,35},{169,44}},
 {{169,44},{108,43},{36,42},{-12,39}},
 {{-12,39},{-12,30},{-12,22},{-12,14}}},'plum1')
shape({{{-10,15},{44,13},{119,16},{145,26}},
 {{145,26},{151,29},{159,34},{160,38}},
 {{160,38},{99,32},{46,31},{-10,29}},
 {{-10,29},{-10,24},{-10,19},{-10,15}}},'plum2')
shape({{{-10,15},{37,13},{104,15},{137,23}},
 {{137,23},{150,27},{151,29},{155,32}},
 {{155,32},{111,24},{49,24},{-10,23}},
 {{-10,23},{-10,20},{-10,17},{-10,15}}},'plum3')
shape({{{-10,15},{42,14},{103,16},{131,22}},
 {{131,22},{102,18},{31,18},{-10,19}},
 {{-10,19},{-10,18},{-10,16},{-10,15}}},'plum4')
bez({0,14},{47,14},{106,17},{131,23},'plum5')
-- Sparse reflected scuffs follow the curved enamel, avoiding uniform stippling.
for _, p in ipairs({{5,21,5},{15,22,3},{40,20,7},{54,22,4},{79,22,5},{93,24,7},{123,28,5},{135,30,3}}) do
 materials.scuff(c,p[1],p[2],p[3]+1,'plum4','plum3')
end
-- Grouped weathering on the roll of the roof. Each patch has a lit upper
-- break and a cool lower flake; the quiet underside carries no sparkle.
for _,p in ipairs({{3,25,4},{10,26,3},{24,23,3},{36,26,5},
 {44,28,4},{51,25,3},{57,29,4},{69,26,3},{87,29,5},
 {95,30,3},{105,28,4},{111,32,3},{135,33,4},{144,35,3}}) do
 materials.enamel_patch(c,p[1],p[2],p[3],'plum3','plum1')
end
for _,p in ipairs({{4,18,4},{36,17,5},{51,19,3},{87,21,4},{115,24,3},{143,29,3}}) do
 materials.enamel_patch(c,p[1],p[2],p[3],'plum5','plum3')
end
bez({0,35},{35,35},{65,37},{76,38},'plum0')
bez({83,38},{98,38},{112,39},{125,41},'plum0')
line(5,38,19,38,'plum2'); line(38,40,52,40,'plum2')
for _, rib in ipairs({{17,14,31,43},{64,16,80,44},{113,20,129,45},{148,27,163,46}}) do
 local x,y,xx,yy=table.unpack(rib)
 for d=3,-1,-1 do
  bez({x+d,y},{x+10+d,y+4},{xx+d,yy-11},{xx+d,yy},
   ({[3]='gold0',[2]='gold1',[1]='gold2',[0]='gold4',[-1]='gold0'})[d])
 end
 bez({x,y},{x+5,y+2},{x+9,y+7},{x+11,y+12},'gold5')
 rivet(xx,yy-4,false)
end
-- Cornice: uneven glints, brackets, dentils, bevel and cast shadow.
rect(0,45,174,3,'void'); molding(0,46,173)
rect(0,52,165,3,'gold0'); line(0,52,167,52,'gold2')
for x=5,163,13 do rect(x,51,5,4,'gold0'); rect(x,51,3,2,'gold3') end
-- Dents interrupt the strong light lip in a few places, never every interval.
for _,p in ipairs({{9,46},{43,47},{91,46},{137,47},{160,48}}) do
 rect(p[1],p[2],3,1,'gold1'); c:px(p[1]+3,p[2]+1,'gold4')
end
for _,x in ipairs({5,102,159}) do
 poly({{x-3,53},{x+5,53},{x+3,60},{x,63},{x-2,58}},'gold0')
 line(x-2,54,x+3,54,'gold4'); line(x-1,55,x,59,'gold2')
end
-- Small cast crest breaks the straight cornice above the crystal.
poly({{49,49},{54,43},{58,49},{62,51},{57,56},{51,56},{46,51}},'gold0')
poly({{51,49},{54,45},{56,49},{59,51},{55,54},{51,53},{49,51}},'gold3')
line(54,46,52,50,'gold5'); c:px(54,52,'gold1')
-- Inset showcase with its botanical arch silhouette and deep right reveal.
shape({{{17,105},{16,85},{14,65},{31,61}},
 {{31,61},{42,58},{48,61},{54,56}},
 {{54,56},{60,61},{68,58},{79,63}},
 {{79,63},{93,70},{93,86},{92,105}},
 {{92,105},{70,110},{37,110},{17,105}}},'gold0')
shape({{{20,104},{20,85},{17,67},{34,64}},
 {{34,64},{46,62},{49,63},{54,59}},
 {{54,59},{61,64},{67,61},{78,66}},
 {{78,66},{90,72},{89,87},{89,104}},
 {{89,104},{68,107},{39,108},{20,104}}},'gold3')
shape({{{23,102},{23,84},{21,70},{35,67}},
 {{35,67},{45,65},{50,65},{54,62}},
 {{54,62},{61,66},{67,65},{77,69}},
 {{77,69},{86,74},{86,87},{86,103}},
 {{86,103},{67,105},{39,106},{23,102}}},'void')
rect(26,77,57,25,'violet0'); rect(29,72,48,30,'violet0')
rect(27,81,3,20,'violet1'); rect(80,78,4,26,'wine0')
-- Reusable paired curling leaf: trunk and a teardrop tip in one elevation.
local function leaf(x,y,dx,dy)
 bez({x,y},{x+dx*0.2,y+dy*0.1},{x+dx*1.1,y+dy*0.4},{x+dx,y+dy},'gold2')
 poly({{x+dx,y+dy},{x+dx-3,y+dy+1},{x+dx-2,y+dy+5},{x+dx+1,y+dy+3}},'gold2')
 line(x+dx-2,y+dy+1,x+dx-1,y+dy+3,'gold4')
end
bez({22,85},{20,67},{43,60},{54,70},'gold4')
bez({86,84},{88,68},{65,61},{54,70},'gold2')
bez({54,70},{54,65},{54,61},{54,56},'gold3')
leaf(45,65,-10,-4); leaf(63,65,10,-3)
-- Ginkgo fan above the arch; broad petals with recessed central veins.
poly({{54,66},{47,59},{47,57},{50,57},{53,60},{54,55},{57,57},{57,61},{62,58},{63,61},{56,66}},'gold1')
line(48,58,53,64,'gold4'); line(54,57,54,64,'gold3')
line(61,60,56,64,'gold3'); c:px(48,57,'gold5')
bez({25,78},{29,69},{36,68},{42,69},'gold1')
bez({83,78},{80,70},{73,68},{66,69},'gold1')
line(19,80,19,100,'gold5'); line(22,102,37,106,'gold4')
line(89,86,89,101,'gold1'); rivet(18,103,true); rivet(91,104,false)
-- Lower lacquer panel and worn scrollwork; broad quiet wine shadows remain.
rect(0,110,107,13,'wine0'); rect(1,112,105,10,'wine1')
rect(2,112,37,2,'wine2'); rect(79,114,22,5,'wine2')
bez({2,122},{20,119},{19,109},{29,113},'gold2')
bez({29,113},{36,116},{31,120},{26,118},'gold3')
bez({73,122},{83,118},{83,111},{94,114},'gold2')
bez({94,114},{100,117},{95,120},{91,118},'gold3')
leaf(12,120,-6,-5); leaf(80,120,0,-8)
for _,p in ipairs({{4,104},{9,115},{98,72},{102,95},{39,115},{77,110}}) do
 rect(p[1],p[2],2,1,'wine4'); c:px(p[1]+2,p[2]+1,'wine0')
end
-- Narrow end panel: reflected sunset along the lacquer's raised left edge.
line(98,66,98,102,'wine4'); line(99,68,99,81,'wine3')
line(102,84,102,92,'wine0'); rect(99,105,5,2,'wine0')
rect(99,105,3,1,'gold1'); rivet(100,58,true)
-- Door arch: thick cast surround, warm right wall, a dark traversable opening.
shape({{{110,125},{110,103},{109,76},{111,66}},
 {{111,66},{113,52},{149,51},{156,65}},
 {{156,65},{159,76},{157,105},{157,125}},
 {{157,125},{142,128},{124,128},{110,125}}},'gold0')
shape({{{113,125},{113,100},{112,76},{114,66}},
 {{114,66},{119,55},{147,55},{153,66}},
 {{153,66},{156,78},{154,108},{154,125}},
 {{154,125},{140,126},{125,126},{113,125}}},'gold3')
shape({{{116,124},{116,102},{115,77},{117,68}},
 {{117,68},{123,59},{144,59},{150,68}},
 {{150,68},{152,80},{151,105},{151,124}},
 {{151,124},{141,125},{125,125},{116,124}}},'amber0')
rect(117,73,34,51,'amber1'); rect(117,75,22,49,'void')
rect(119,77,19,46,'amber0'); rect(119,79,12,38,'void')
rect(133,76,6,46,'amber1'); line(137,78,137,119,'amber2')
rect(118,71,20,3,'amber2'); rect(120,72,17,1,'amber3')
rect(120,74,16,2,'amber0'); line(118,76,118,116,'amber2')
rect(120,83,10,2,'amber0'); rect(120,104,10,2,'amber0')
-- The open door is parked to the right, with a luminous inset glass panel.
rect(139,67,12,57,'gold0'); rect(140,67,10,56,'amber2')
rect(141,69,8,31,'amber4'); rect(143,70,5,27,'amber5')
rect(140,69,2,32,'amber3'); rect(149,70,1,31,'amber1')
rect(141,82,8,1,'amber3'); rect(141,95,8,2,'gold2')
poly({{143,70},{146,70},{143,81},{142,81}},'gold5')
line(147,84,144,92,'amber5'); line(148,85,146,91,'gold5')
rect(141,103,8,17,'amber1'); rect(142,104,6,1,'amber3')
line(142,105,142,117,'amber2'); line(143,120,149,120,'gold2')
rect(140,101,2,5,'gold0'); c:px(140,102,'gold5')
rect(149,76,3,3,'gold2'); rect(149,112,3,3,'gold2')
line(149,76,151,76,'gold4'); line(149,112,151,112,'gold4')
bez({114,69},{117,55},{145,55},{153,66},'gold5')
line(113,73,113,120,'gold4'); line(115,82,115,123,'gold1')
line(154,72,154,121,'gold1'); line(151,78,151,121,'gold4')
rect(111,72,6,3,'gold0'); rect(111,72,5,1,'gold4')
rect(152,72,6,3,'gold0'); rect(152,72,5,1,'gold3')
-- Dark floorboards recede behind the sunlit threshold.
poly({{117,119},{138,115},{138,124},{117,124}},'amber1')
line(118,121,137,118,'amber2'); line(119,124,137,122,'amber2')
-- Steps occlude the right running gear, with warm treads and plum risers.
rect(112,124,45,4,'void'); molding(111,124,46)
rect(116,130,43,5,'plum1'); rect(116,130,43,1,'gold3')
rect(117,131,3,3,'gold1'); rect(121,132,35,2,'plum0')
rect(120,135,43,5,'plum1'); rect(120,135,43,1,'gold4')
rect(121,136,3,3,'gold2'); rect(125,137,35,2,'plum0')
rect(124,140,43,5,'gold0'); rect(124,140,43,1,'gold3')
rect(128,142,37,2,'plum1'); line(128,144,165,144,'void')
for _,p in ipairs({{118,130},{127,135},{145,135},{133,140}}) do rect(p[1],p[2],5,1,'gold5') end
-- Exterior grab rail, dark clearance from the shell behind it.
bez({160,85},{167,80},{168,88},{168,94},'void')
line(168,94,168,120,'void'); bez({168,120},{168,124},{164,125},{159,125},'void')
bez({159,85},{165,81},{166,86},{166,93},'gold3')
line(166,93,166,120,'gold2'); bez({166,120},{166,123},{162,123},{159,123},'gold3')
line(165,88,165,111,'gold5'); line(167,95,167,118,'gold0')
rect(158,84,3,3,'gold1'); rect(158,122,3,3,'gold1')
-- Bottom carriage molding is interrupted by the doorway and cast fittings.
molding(0,123,110); line(0,128,109,128,'wine0')
rect(111,125,3,1,'gold3') -- threshold glint beyond the end of the trim
for _, x in ipairs({6,35,81,102}) do rivet(x,126,true) end
-- Visible glass supply line leaves the crystal cup, bends below the carriage,
-- then runs back under the skirt. Shared cubic samples drive glass and glow.
local feed = curves.contour({{{55,102},{55,109},{54,114},{62,115}},
 {{62,115},{72,115},{73,119},{73,126}},
 {{73,126},{73,136},{71,138},{61,138}},
 {{61,138},{47,138},{35,138},{8,138}}})
lighting.glow(c,feed,{{3.4,'void'},{2.5,'gold0'},{1.6,'violet1'}})
-- Light sits on its own cel, avoiding damage to the opaque body silhouette.
local light = s:cel('local_light',1)
lighting.glow(light,{{54,85},{54,92}},{{16,'glow0'},{11,'glow1'},{6,'glow2'}})
lighting.glow(light,feed,{{4.2,'glow0'},{2.5,'glow1'}})
c = s:cel('crystal_and_fittings',1)
lighting.glow(c,feed,{{1.5,'violet3'},{0.6,'violet5'}})
-- Glass rim and deep-purple liquid are deliberately separated on the bends.
bez({57,106},{57,114},{62,112},{66,115},'violet6')
bez({75,126},{76,138},{70,140},{61,140},'violet2')
line(23,137,44,137,'violet6'); line(27,140,44,140,'violet1')
for _,p in ipairs({{54,106},{72,128},{48,138},{10,138}}) do
 if p[1]==48 or p[1]==10 then
  rect(p[1]-1,p[2]-3,3,7,'gold0'); line(p[1]-1,p[2]-2,p[1]-1,p[2]+2,'gold4')
 else
  rect(p[1]-3,p[2]-1,7,3,'gold0'); rect(p[1]-2,p[2]-1,5,1,'gold4')
 end
end
-- Orbit behind the gem; foreground arc is drawn after the facets.
bez({34,91},{29,81},{75,73},{77,83},'gold2')
bez({34,91},{37,93},{40,94},{44,94},'gold4')
-- Broad deliberately unequal facets keep the crystal readable at native size.
poly({{54,72},{64,85},{60,96},{54,102},{44,88}},'violet2')
poly({{54,72},{52,85},{44,88}},'violet5')
poly({{54,72},{64,85},{56,88},{52,85}},'violet3')
poly({{44,88},{52,85},{51,96},{54,102}},'violet3')
poly({{52,85},{56,88},{54,102},{51,96}},'violet5')
poly({{56,88},{64,85},{60,96},{54,102}},'violet2')
line(54,72,44,88,'violet6'); line(54,73,52,85,'violet6')
line(44,88,51,96,'violet4'); line(52,85,56,88,'violet6')
line(56,88,64,85,'violet5'); line(56,88,54,100,'violet4')
bez({77,83},{83,91},{37,103},{34,94},'gold4')
for _,p in ipairs({{35,84},{74,92},{40,98}}) do
 poly({{p[1]-2,p[2]+1},{p[1],p[2]-3},{p[1]+4,p[2]-2},{p[1]+2,p[2]+2}},'gold2')
 line(p[1]-1,p[2],p[1]+2,p[2]-2,'gold5')
end
-- Turned pedestal and violet reflections on adjacent brass and lacquer.
rect(47,103,15,2,'gold0'); rect(47,103,15,1,'gold5')
poly({{48,105},{61,105},{58,109},{51,109}},'gold2')
line(51,105,58,105,'violet5'); rect(52,109,6,2,'gold0')
line(50,108,54,108,'gold4')
line(24,90,24,98,'violet2'); line(28,103,35,104,'violet3')
line(80,96,81,102,'violet2'); line(60,113,64,113,'violet3')
line(65,121,69,121,'violet2'); line(68,132,68,135,'violet3')
line(30,134,38,134,'violet2'); line(53,141,60,141,'violet2')
return s
