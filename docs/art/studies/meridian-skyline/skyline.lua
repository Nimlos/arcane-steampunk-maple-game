-- Meridian Gateway: original orthographic city elevation, sunset, 368 x 148.
-- Scene-space coordinates throughout; the host places the sprite at (-16, 0).
-- One held Skyline frame. Transparent sky and arch apertures; no scenery fill.
local palette={}
for _,v in ipairs(require('palette')) do palette[#palette+1]={v[1],v[2]} end
local colors = {
 {'far','#a28ba9'}, {'far_l','#c5a1b3'}, {'far_w','#d4a4b0'},
 {'haze','#ad8fa9'}, {'haze_l','#bc99ad'}, {'haze_w','#cea3b0'},
 {'stone_d','#8d789c'}, {'stone','#ad88a2'}, {'stone_l','#d49aa5'},
 {'west','#e4aa9d'}, {'gold_d','#b58c9e'}, {'gold','#e9b282'},
 {'gold_l','#f6cc8b'}, {'roof_d','#786d8e'}, {'roof','#92809e'},
 {'roof_l','#b58aa1'}, {'glass','#b39bb9'}, {'glass_l','#dac1c5'},
 {'mana','#c2a2cd'}, {'mana_l','#e4c4df'}, {'dial','#f1c98b'},
}
-- Study-local extensions: no shared palette changes.
for _,v in ipairs(colors) do palette[#palette+1]=v end
local s = px.sprite{w=368,h=148,palette=palette}

local c
local function layer(name) c=s:cel(name,1) end
local function r(x,y,w,h,k) c:fill(x+16,y,w,h,k) end
local function p(x,y,k) c:px(x+16,y,k) end
local function l(x,y,xx,yy,k) c:line(x+16,y,xx+16,yy,k) end
local function poly(points,k)
 local q={}; for _,v in ipairs(points) do q[#q+1]={v[1]+16,v[2]} end
 c:poly(q,k)
end
local function oval(x,y,rx,ry,k) c:ellipse(x+16,y,rx,ry,k,true) end
local function path(points,k)
 local q={}; for _,v in ipairs(points) do q[#q+1]={v[1]+16,v[2]} end
 c:path(q,k,false)
end
local function slit(x,y,h,base,light)
 r(x,y+1,3,h-1,base); p(x+1,y,base)
 l(x+1,y+2,x+1,y+h-1,light)
end
local function pinnacle(x,y,h,body,edge)
 l(x,y,x,y+3,edge)
 poly({{x,y+3},{x-2,y+8},{x-2,y+h},{x+2,y+h},{x+2,y+8}},body)
 l(x-1,y+5,x-1,y+h,edge); r(x-3,y+h,7,1,body)
end
local function house(x,y,w,h,body,edge)
 r(x,y,w,h,body); r(x-1,y,w+2,1,edge)
 r(x+1,y+2,1,h-2,edge)
end

layer('remote-city')
-- A small distant western district, kept below the sun and ferry silhouettes.
poly({{67,88},{71,85},{77,85},{77,81},{79,81},{79,78},{80,78},
 {80,84},{83,84},{83,76},{84,76},{84,82},{87,82},{87,88},
 {91,88},{91,85},{96,85},{96,82},{98,82},{98,85},{104,85},
 {109,88},{120,88},{120,91},{67,91}},'far')
l(79,78,79,85,'far_l'); l(96,83,96,88,'far_l')
for x=70,120,5 do r(x,88,2,1,'far_w') end
-- Taller eastern district behind the civic tower; roofs remain in elevation.
poly({{241,95},{241,66},{246,66},{246,62},{251,62},{251,56},
 {253,56},{253,43},{255,43},{255,41},{256,41},{256,57},
 {261,57},{261,54},{263,54},{263,46},{265,46},{265,59},
 {270,59},{270,61},{278,61},{278,65},{283,65},{283,73},
 {288,73},{288,80},{297,80},{297,92},{305,92},{305,105},
 {241,105}},'far')
pinnacle(255,35,8,'far','far_l')
r(252,43,5,1,'far_w'); l(253,45,253,59,'far_l')
l(264,47,264,59,'far_l'); r(259,60,14,2,'far_l')
for x=250,279,6 do slit(x,66,8,'far','far_l') end
r(246,76,37,2,'far_l')
for x=251,278,7 do slit(x,80,10,'far','far_l') end
pinnacle(281,66,5,'far','far_w')
house(296,94,15,20,'far','far_l')
house(314,100,18,17,'far','far_l')
pinnacle(304,85,9,'far','far_l')

layer('upper-terraces')
-- The left wing steps up toward the clock, leaving the koi's rectangle open.
house(145,91,16,14,'stone_d','stone_l')
pinnacle(151,85,6,'stone','west')
house(163,86,17,20,'stone','west')
r(168,77,5,10,'stone'); r(167,76,7,2,'roof')
l(169,79,169,85,'gold'); l(172,79,172,84,'west')
house(179,86,14,18,'stone','stone_l')
house(186,79,22,25,'stone_d','west')
house(187,76,4,26,'stone','gold')
pinnacle(189,76,5,'stone','gold')
for x=194,204,5 do slit(x,83,10,'roof','stone_l') end
poly({{193,79},{195,78},{196,77},{201,77},{204,78},{208,79}},'stone_l')
l(193,79,207,79,'gold'); p(198,76,'gold')
house(210,69,9,30,'stone_d','stone_l')
house(210,66,4,33,'stone','gold')
pinnacle(212,53,13,'roof','west')
r(209,64,7,2,'stone_l'); r(211,60,2,4,'gold')
pinnacle(216,59,12,'roof','stone_l')
r(212,70,8,2,'west'); slit(213,75,11,'roof','gold')
-- Small elevated connecting colonnade, open sky visible beneath it.
r(173,82,13,1,'west'); r(173,83,13,1,'stone_d')
for x=175,185,4 do r(x,84,1,6,'stone_l') end

layer('clock-civic-gateway')
-- Main west-lit tower: sculpted multiple peaks, narrow lantern, indigo roof.
poly({{222,88},{222,39},{224,36},{224,32},{226,32},{226,27},
 {228,27},{228,23},{230,23},{230,20},{231,20},{232,14},
 {233,20},{234,20},{234,25},{236,25},{236,29},{238,29},
 {238,34},{240,34},{240,40},{242,42},{242,90}},'roof_d')
l(232,14,232,18,'gold'); p(232,13,'west')
l(230,21,230,26,'west'); r(231,21,2,3,'stone_l')
l(228,26,228,33,'gold_d'); l(234,25,234,32,'stone_l')
r(230,29,5,6,'stone'); slit(231,29,6,'roof_d','gold')
r(228,35,10,2,'stone_l'); r(229,36,8,1,'gold')
poly({{222,41},{225,39},{225,37},{228,37},{228,34},{233,34},
 {233,36},{237,36},{237,39},{241,41},{241,88},{222,88}},'stone_d')
r(224,40,4,48,'stone_l'); r(228,40,10,48,'stone')
r(238,42,3,46,'roof'); l(223,43,223,85,'west')
pinnacle(222,28,13,'roof','west')
pinnacle(240,29,15,'roof_d','stone_l')
r(220,41,5,2,'stone_l'); r(238,43,5,2,'stone')
l(221,35,221,39,'gold'); l(239,36,239,41,'west')
-- Clock bezel and face: 15 px diameter, four major ticks and readable hands.
oval(232,49,8,9,'roof_d')
oval(232,49,7,8,'gold')
oval(232,49,6,7,'dial')
path({{226,46},{227,43},{230,41},{233,41}},'gold_l')
for _,v in ipairs({{232,43},{232,55},{227,49},{237,49},
 {228,44},{236,44},{228,54},{236,54},{227,46},{237,46},
 {227,52},{237,52}}) do p(v[1],v[2],'gold_d') end
l(232,42,232,44,'roof'); l(232,54,232,56,'roof')
l(226,49,228,49,'roof'); l(236,49,238,49,'roof')
l(232,49,235,45,'roof_d'); l(232,49,229,47,'roof_d')
p(232,49,'roof_d'); p(231,48,'roof_d')
-- Recessed Gothic lancet, paired lights and fluted jambs below the clock.
poly({{228,83},{228,63},{229,60},{231,58},{233,58},{236,62},{236,83}},'roof_d')
path({{227,83},{227,63},{228,60},{231,57},{233,57},{237,62},{237,83}},'west')
slit(229,63,18,'stone','gold_l'); slit(233,63,18,'stone','gold')
l(232,61,232,81,'stone_l'); p(232,60,'gold')
r(226,84,12,2,'gold'); r(225,86,15,2,'stone_l')
-- Asymmetric flying buttresses descend into terraced civic buildings.
poly({{220,53},{222,53},{222,82},{218,86},{218,91},{212,96},
 {208,96},{208,91},{215,85},{217,79},{217,61}},'stone_d')
path({{219,54},{219,79},{216,86},{211,91},{211,95}},'west')
l(217,70,217,79,'gold_d'); r(215,86,4,2,'gold')
poly({{241,53},{244,54},{244,68},{247,70},{247,80},{252,84},
 {252,93},{247,93},{243,87},{241,82}},'stone_d')
path({{243,55},{243,70},{246,72},{246,81},{250,85},{250,90}},'stone_l')
house(239,68,6,20,'stone','west')
pinnacle(242,62,6,'roof','west')
slit(240,73,9,'roof','gold')
house(218,89,29,17,'stone_d','west')
r(222,91,3,15,'stone_l'); r(240,91,3,15,'stone')
poly({{228,106},{228,97},{229,94},{232,92},{235,94},{236,97},{236,106}},'roof')
path({{227,105},{227,97},{228,94},{232,91},{236,94},{237,97},{237,105}},'stone_l')
slit(219,94,7,'roof','gold_d'); slit(244,94,7,'roof','gold_d')

layer('glass-observatory')
-- Glass ribs use the shared deterministic cubic sampler.
local curves=require('arcane.curves')
local function curve(a,b,d,e,k)
 local pts=curves.cubic(a,b,d,e,32); path(pts,k)
end
house(248,89,37,19,'stone_d','gold')
r(249,91,3,16,'west'); r(282,91,3,16,'stone')
r(254,93,26,13,'stone')
for x=254,279,6 do slit(x,94,12,'roof','gold') end
-- Shallow hemispherical roof: gold west ribs, lavender eastern glass.
poly({{248,88},{249,84},{252,81},{257,78},{262,76},{267,75},
 {273,75},{279,77},{284,80},{288,84},{290,88}},'roof')
poly({{250,87},{252,83},{258,79},{264,77},{271,76},{278,78},
 {283,81},{287,85},{288,87}},'glass')
poly({{250,87},{253,82},{259,79},{265,77},{269,77},
 {263,80},{260,83},{259,87}},'glass_l')
curve({248,88},{252,70},{282,70},{290,88},'gold_d')
curve({249,87},{255,74},{276,71},{288,85},'gold')
curve({253,88},{255,81},{260,77},{269,75},'gold_l')
curve({260,88},{260,80},{265,76},{270,75},'gold')
curve({267,88},{267,80},{269,77},{271,75},'gold')
curve({274,88},{275,80},{273,77},{272,75},'gold_d')
curve({282,88},{280,81},{277,77},{273,75},'roof_l')
path({{251,83},{258,82},{280,82},{286,84}},'gold_d')
path({{256,79},{264,79},{278,79},{282,81}},'gold_d')
r(250,86,38,1,'gold_d'); r(248,89,43,2,'gold')
r(249,91,39,1,'stone_l'); l(250,88,261,88,'gold_l')
r(269,73,6,2,'gold_d'); r(270,72,4,1,'gold'); p(272,71,'gold')
-- Domed eastern belvedere with slender lantern and clear gaps between columns.
pinnacle(292,65,4,'stone','west')
poly({{286,71},{288,68},{292,67},{296,69},{298,72}},'roof')
path({{286,71},{288,69},{291,68}},'gold')
r(285,72,14,2,'stone_l')
for x=286,297,5 do r(x,74,2,12,'stone_l'); l(x,75,x,83,'gold') end
r(285,86,15,2,'stone'); r(291,74,3,12,'stone_d')
c:shift(4,0) -- The observatory's dome now centers at scene x273.

layer('viaduct')
-- Each aperture is erased only from this cel, revealing host hills and sky.
-- The more distant left run is lower contrast and narrower than the near run.
r(66,88,66,18,'far'); r(66,87,66,1,'far_l')
for _,v in ipairs({{70,95,5},{84,95,5},{99,95,6},{116,95,6}}) do
 oval(v[1]+v[3],v[2],v[3],4,nil)
 r(v[1],v[2],v[3]*2+1,13,nil)
end
for x=67,128,6 do r(x,85,1,2,'far_l') end
r(131,94,74,27,'stone_d'); r(131,93,74,1,'stone_l')
r(131,95,74,2,'stone'); r(131,97,74,1,'haze')
for _,v in ipairs({{137,105,7},{158,105,7},{180,105,8}}) do
 local x,y,a=v[1],v[2],v[3]
 oval(x+a,y,a,7,nil); r(x,y,2*a+1,17,nil)
 path({{x-1,118},{x-1,y},{x+1,y-4},{x+4,y-7},{x+a,y-8},
 {x+a+4,y-7},{x+2*a,y-3}},'stone')
 l(x-2,y+1,x-2,118,'stone_l')
end
for x=133,201,7 do r(x,91,2,2,'west'); r(x,94,2,1,'gold_d') end
-- Abutments transition into the citadel's descending stairs.
poly({{201,98},{207,98},{207,94},{215,94},{215,98},{211,98},
 {211,103},{206,103},{206,110},{200,113}},'stone')
path({{201,98},{207,98},{207,94},{215,94}},'gold')
path({{205,102},{210,102},{210,99},{214,99}},'stone_l')

layer('terraced-lower-city')
-- Sparse stepped elevations; warmer upper roofs dissolve into a quiet mauve base.
house(211,106,20,20,'haze','haze_w')
house(222,102,19,18,'stone','stone_l')
house(233,110,23,20,'haze','haze_w')
house(244,104,17,22,'stone','stone_l')
house(259,109,21,18,'haze','haze_w')
house(274,102,19,24,'stone','stone_l')
house(289,108,23,17,'haze','haze_w')
house(300,100,14,17,'haze','haze_w')
house(314,111,21,17,'haze','haze_w')
pinnacle(306,94,6,'haze','stone_l')
house(326,104,17,21,'haze','haze_l')
-- Broken roof shoulders and a few small dormers soften the terrace grid.
poly({{211,105},{215,101},{225,101},{230,105}},'roof_l')
path({{211,105},{215,101},{222,101}},'stone_l')
r(217,101,3,4,'stone'); p(218,100,'haze_w')
poly({{233,109},{237,106},{249,106},{255,109}},'haze_l')
l(237,106,247,106,'haze_w')
poly({{259,108},{264,105},{274,105},{279,108}},'roof_l')
l(264,105,272,105,'stone_l')
r(268,103,2,4,'stone_l'); p(268,102,'haze_w')
poly({{288,107},{292,104},{298,104},{302,107}},'haze_l')
l(292,104,297,104,'haze_w')
for _,v in ipairs({{213,110},{225,106},{246,108},{278,106},{301,104},
 {294,112},{317,115},{331,109}}) do
 r(v[1],v[2],2,4,'haze_w'); r(v[1]+5,v[2],2,4,'haze_l')
end
-- Terraced roof stairs, kept above the quiet base.
path({{192,120},{192,117},{199,117},{199,114},{205,114},
 {205,111},{213,111},{213,108},{219,108}},'stone_l')
path({{269,119},{269,116},{274,116},{274,113},{280,113},
 {280,110},{286,110}},'haze_w')
-- Aether service reservoirs: restrained glass, liquid, and exposed pipe fittings.
house(316,97,7,13,'haze','haze_w')
r(318,98,3,9,'glass'); r(318,103,3,4,'mana')
l(318,100,318,105,'mana_l'); r(317,107,5,1,'gold_d')
path({{321,105},{324,105},{324,112},{329,112}},'haze_w')
r(298,114,10,2,'stone'); r(300,114,6,1,'mana')
-- Low facades at the bottom, broad planes rather than a blanket sky rectangle.
poly({{-16,140},{1,140},{1,134},{18,134},{18,131},{27,131},
 {27,136},{45,136},{45,128},{56,128},{56,132},{69,132},
 {69,139},{92,139},{92,135},{104,135},{104,139},{121,139},
 {121,132},{139,132},{139,126},{150,126},{150,122},{160,122},
 {160,125},{173,125},{173,119},{188,119},{188,123},{205,123},
 {205,119},{221,119},{221,124},{240,124},{240,120},{255,120},
 {255,126},{270,126},{270,121},{286,121},{286,125},{308,125},
 {308,119},{325,119},{325,125},{341,125},{341,118},{351,118},
 {351,147},{-16,147}},'haze')
for _,v in ipairs({{1,134,17},{45,128,11},{121,132,18},{139,126,11},
 {150,122,10},{173,119,15},{205,119,16},{240,120,15},
 {270,121,16},{308,119,17},{341,118,11}}) do r(v[1],v[2],v[3],1,'haze_l') end
-- Subdued civic arcade in the middle distance, distinct from the grand viaduct.
house(150,115,23,10,'haze','haze_w')
pinnacle(152,106,9,'haze','haze_w'); pinnacle(169,108,7,'haze','haze_w')
for x=156,166,5 do slit(x,118,6,'haze_l','haze_w') end
-- Lower-band masonry is limited to grouped seams and a few soft pilasters.
for _,v in ipairs({{141,129,10},{175,124,11},{207,125,13},
 {244,126,9},{274,127,11},{313,125,10},{337,132,14}}) do
 r(v[1],v[2],v[3],1,'haze_l'); r(v[1]+2,v[2]+2,1,6,'haze_l')
end
s:tag('Skyline',1,1)
s:duration(1,1600)
return s
