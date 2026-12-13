-- Meridian Gateway: 640x360 original orthographic arrival, three static light studies.
-- Provisional slender 48 px Beginner; no production skeleton changes.
local s = px.sprite{w=640,h=360,palette=require('palette')}
local lights = {
 {sky='linen_l',far='linen',mount='iron_l',city='iron',detail='iron_l',back='iron_l',glass='iron_l',metal='iron',edge='linen',ground='iron_d',face='pants_d',warm='linen_l'},
 {sky='skin',far='skin_d',mount='hair_l',city='pants_l',detail='linen_d',back='linen_d',glass='linen_d',metal='iron_d',edge='brass',ground='pants_d',face='outline',warm='brass_l'},
 {sky='pants_d',far='pants',mount='pants_l',city='iron_d',detail='iron',back='iron',glass='pants',metal='pants_d',edge='iron',ground='outline',face='outline',warm='linen'}
}
local function scene(c,l,n)
 local tint=n==3 and {coat='coat_d',coat_l='coat',brass='brass_d',leather='leather_d',linen_d='iron'} or {}
 local function r(x,y,w,h,k) c:fill(x,y,w,h,tint[k] or k) end
 local function line(x,y,a,b,k) c:line(x,y,a,b,tint[k] or k) end
 local function poly(p,k) c:poly(p,k,tint[k] or k) end
 local function rivet(x,y) r(x,y,2,1,l.edge) end
 r(0,0,640,360,l.sky)
 -- Broad quiet distance; no texture on mountains.
 poly({{0,180},{65,149},{112,174},{173,111},{226,158},{280,144},{333,175},{398,128},{454,163},{501,141},{574,175},{640,130},{640,280},{0,280}},l.far)
 poly({{0,207},{73,184},{121,210},{192,172},{241,200},{310,184},{362,213},{433,172},{505,203},{558,189},{640,216},{640,280},{0,280}},l.mount)
 r(0,215,640,68,l.back)
 local function ship(x,y,k)
  poly({{x,y},{x+8*k,y-5*k},{x+29*k,y-5*k},{x+39*k,y},{x+29*k,y+4*k},{x+9*k,y+4*k}},l.city)
  line(x+8*k,y-4*k,x+28*k,y-4*k,l.detail)
  poly({{x+31*k,y},{x+42*k,y-6*k},{x+40*k,y+3*k}},l.city)
  r(x+15*k,y+5*k,13*k,2*k,l.city); r(x+18*k,y+5*k,7*k,k,'coat_d')
 end
 ship(304,112,1); ship(486,63,1)
 -- Civic skyline: lower contrast than foreground, grouped windows.
 local function building(x,y,w,h,roof)
  r(x,y,w,h,l.city); r(x-2,y,w+4,3,l.detail)
  if roof then poly({{x-3,y},{x+w/2,y-14},{x+w+3,y}},l.city) end
  for a=x+5,x+w-5,10 do
   for b=y+10,y+h-6,13 do
    local lit=(math.floor((a-x)/10)+math.floor((b-y)/13))%4<2
    c:fill(a,b,3,5,n==3 and (lit and 'linen_d' or 'iron_d') or l.detail)
   end
  end
  r(x+3,y+4,2,h-4,l.detail)
  r(x+2,y+h-9,w-4,2,l.detail)
  r(x+8,y+h-7,w-16,7,l.city)
 end
 building(242,179,34,73,true); building(284,162,43,90,false)
 building(341,133,40,119,true); building(395,185,26,67,false)
 building(431,158,48,94,true); building(492,186,35,66,false)
 building(537,144,46,108,false); building(600,180,35,72,true)
 r(356,111,10,20,l.city); r(360,101,2,11,l.city)
 c:circle(361,149,7,l.detail,true); c:circle(361,149,5,l.city,true)
 line(361,145,361,149,l.detail); line(361,149,364,151,l.detail)
 r(228,253,412,4,l.city)
 for x=246,638,43 do r(x,257,5,20,l.city) end
 -- Glass roof and girders, all shown in elevation.
 r(0,0,640,23,'iron_d'); r(0,23,640,3,l.edge)
 for x=38,640,116 do
  poly({{x,26},{x+4,26},{x+77,74},{x+73,74}},l.metal)
  line(x+6,27,x+77,73,l.edge)
 end
 line(0,76,639,76,'iron_d'); line(0,77,639,77,l.edge)
 for x=2,635,28 do r(x,78,12,2,l.metal) end
 r(0,86,640,7,'iron_d'); r(0,86,640,1,l.edge)
 for x=12,640,32 do rivet(x,89) end
 -- Small triangular gussets and bolt rows articulate the roof structure.
 for x=39,640,116 do
  poly({{x,27},{x+15,27},{x+15,37}},l.metal)
  rivet(x+6,29); rivet(x+12,32)
 end
 r(23,30,9,253,'outline'); r(25,31,3,251,l.metal)
 r(20,103,15,7,'brass_d'); r(20,103,15,2,l.edge)
 -- Roof-hung station lamp, visibly above and separate from the carriage roof.
 r(185,93,9,3,'iron_d'); r(186,93,7,1,l.edge)
 line(189,96,189,109,'outline'); line(190,96,190,109,l.edge)
 poly({{180,110},{198,110},{204,118},{174,118}},'outline')
 r(180,110,18,2,'brass'); r(178,119,22,3,l.warm)
 if n==3 then r(186,119,7,2,'linen_l') end
 if n==3 then
  poly({{180,122},{198,122},{228,279},{166,279}},'linen_d')
 end
 -- Train carriage at left with exposed mana feed and an open door.
 poly({{0,135},{154,135},{172,145},{179,162},{179,268},{169,278},{0,278}},'outline')
 r(0,138,150,129,'coat_d'); r(0,141,151,3,'coat_l')
 r(0,201,115,41,'coat'); r(0,201,115,2,'coat_l')
 -- Restrained brass linework and winged transit seal on the maintained panels.
 r(6,207,104,1,'coat_d'); r(6,207,1,29,'coat_d'); r(6,235,104,1,'coat_l')
 poly({{44,218},{53,211},{62,218},{53,226}},'brass_d')
 line(45,218,53,212,'brass'); line(53,212,61,218,'brass')
 line(31,215,42,219,'brass_d'); line(64,219,75,215,'brass_d')
 r(51,216,4,5,'coat_d'); r(52,215,2,2,'brass')
 for x=10,106,32 do rivet(x,198); rivet(x,239) end
 r(0,244,117,6,'brass_d'); r(0,244,117,2,'brass')
 for x=9,99,44 do
  r(x,153,36,39,'outline'); r(x+2,155,32,35,'brass_d')
  r(x+4,157,28,30,l.glass); r(x+5,158,25,2,l.edge)
  line(x+7,177,x+22,162,l.detail); r(x+18,158,2,28,'iron_d')
 end
 r(120,148,48,115,'brass_d'); r(123,150,42,110,'outline')
 r(127,153,6,104,'leather_d'); r(137,155,25,96,'pants_d')
 r(159,153,3,105,'iron'); r(159,153,1,104,l.edge)
 r(121,261,53,5,'iron_d'); r(120,261,54,1,'brass')
 r(134,272,48,5,'outline'); r(134,272,48,1,l.edge)
 for x=10,100,18 do rivet(x,254) end
 r(0,265,114,10,'iron_d'); r(0,266,114,2,l.edge)
 r(8,270,99,3,'coat_d'); r(8,270,99,1,'coat_l')
 for x=10,106,32 do r(x,264,4,12,'brass_d'); r(x,264,4,1,'brass') end
 -- Luggage and fittings are grouped away from silhouettes.
 r(57,264,25,17,'outline'); r(59,266,21,14,'leather')
 r(64,266,2,14,'brass_d'); r(74,266,2,14,'brass_d'); r(65,261,9,3,'outline')
 r(86,270,25,11,'outline'); r(88,272,21,8,'linen_d'); r(92,272,2,8,'leather')
 for x=386,498,56 do
  r(x,257,3,25,'brass_d'); r(x,257,1,24,l.edge); r(x-2,278,7,3,'iron_d')
 end
 r(385,257,117,3,'brass_d'); r(385,257,117,1,l.edge)
 r(603,100,12,182,'outline'); r(605,102,8,178,'brass_d'); r(605,102,2,178,'brass')
 for y=112,272,39 do r(600,y,18,5,'iron_d'); r(600,y,18,1,l.edge) end
 r(615,194,16,62,'outline'); r(617,196,12,57,l.glass)
 r(619,216,8,35,'coat_d'); r(620,215,6,1,'coat'); r(619,216,8,1,'coat_l'); r(618,198,1,49,l.detail)
 r(614,191,18,5,'brass_d'); r(614,254,18,5,'brass_d')
 r(577,261,31,7,'outline'); r(577,262,29,4,'brass_d'); r(579,262,25,1,'brass')
 r(577,242,5,23,'iron_d')
 c:circle(579,248,9,'outline',false); c:circle(579,248,7,'brass',false)
 line(573,242,585,254,'brass_d'); line(573,254,585,242,'brass_d'); r(578,247,3,3,'brass')
 r(515,267,7,14,'iron_d'); r(516,269,5,4,'rune_d'); r(517,269,2,1,n==1 and 'iron_l' or 'rune')
 -- Continuous playable lip: seams, rivets and wear stay below y284.
 r(0,282,640,78,l.face); r(0,282,640,2,l.edge); r(0,284,640,7,l.ground)
 r(0,291,640,3,'iron_d'); r(0,291,640,1,l.metal)
 for x=10,639,70 do
  r(x,301,59,46,l.ground); line(x,301,x+58,301,l.metal)
  line(x,301,x,346,l.metal); line(x+59,301,x+59,347,'outline')
  rivet(x+5,306); rivet(x+51,306); rivet(x+5,341); rivet(x+51,341)
  r(x+12,316,34,16,l.face)
  for a=x+15,x+43,7 do r(a,319,2,10,'iron_d') end
 end
 r(0,352,640,8,'iron_d'); r(0,352,640,2,l.metal)
 for x=15,626,47 do r(x,287,8,1,l.metal) end
 local len = n==2 and 33 or 10
 local shadow=n==1 and 'iron' or l.ground
 r(193,280,27+len,2,shadow); r(325,280,16+len,2,shadow); r(548,280,20+len,2,shadow)
end
local function people(c,n)
 local tint = {}
 local function r(x,y,w,h,k) c:fill(x,y,w,h,tint[k] or k) end
 local function p(t,k) c:poly(t,tint[k] or k) end
 local function ln(x,y,a,b,k) c:line(x,y,a,b,tint[k] or k) end
 -- Beginner: hair y234, soles y281 = 48 px. Right profile, two empty hands.
 p({{202,257},{209,258},{204,270},{196,278},{192,276},{198,267}},'outline')
 p({{202,259},{206,260},{201,269},{195,275},{194,274}},'pants_d')
 p({{208,257},{213,258},{214,270},{218,277},{216,280},{211,278},{209,270}},'outline')
 p({{209,260},{212,260},{212,270},{216,277},{213,277},{210,269}},'pants')
 r(210,278,12,4,'outline'); r(211,278,7,2,'leather'); r(211,278,6,1,n==3 and 'brass_l' or 'leather_l')
 p({{193,273},{196,276},{193,280},{188,280},{188,278}},'outline'); ln(190,277,193,275,'leather')
 r(188,281,3,1,'outline')
 p({{204,245},{197,246},{192,251},{184,252},{191,260},{199,258},{205,252}},'outline')
 p({{202,246},{197,247},{192,253},{187,253},{192,257},{199,255}},'coat')
 ln(196,248,201,246,'coat_l'); ln(190,254,195,255,'coat_d')
 p({{202,244},{210,245},{213,251},{212,262},{201,262},{199,253}},'outline')
 p({{203,246},{207,246},{209,258},{202,258},{201,251}},'linen')
 r(202,246,3,3,n==3 and 'linen_l' or 'skin_l'); r(208,248,3,10,'linen_d')
 r(202,259,10,3,'leather_d'); r(206,259,2,1,'brass')
 p({{198,251},{201,253},{197,261},{194,262},{193,259}},'outline')
 ln(198,254,196,258,'linen_d'); r(194,259,2,2,'skin_d')
 p({{210,247},{213,248},{216,255},{220,257},{219,261},{215,259},{211,254}},'outline')
 ln(212,249,214,254,'linen'); r(216,257,3,2,'skin'); r(218,257,1,1,'skin_l')
 p({{203,234},{209,234},{212,237},{212,240},{214,241},{211,243},{209,245},{204,244},{201,240},{201,237}},'outline')
 r(204,237,6,6,'skin'); r(210,240,3,2,'skin'); r(206,243,3,2,'skin_d')
 p({{202,236},{204,235},{209,235},{211,237},{206,237},{204,241},{202,240}},'hair')
 ln(204,235,208,235,n==3 and 'brass_l' or 'hair_l'); r(210,239,1,1,'outline')
 -- Officer: upright left profile, peaked cap, straight hem and ledger at ribs.
 r(326,264,5,14,'outline'); r(336,264,5,14,'outline')
 r(327,265,3,11,'pants'); r(337,265,3,11,'pants_d')
 r(323,278,8,4,'outline'); r(334,278,8,4,'outline'); r(324,278,5,1,'leather')
 p({{327,246},{337,246},{340,251},{340,267},{325,267},{324,252}},'outline')
 r(327,248,10,17,'coat_d'); r(327,248,3,15,'coat'); r(326,264,13,2,'coat')
 ln(329,250,329,258,'brass_d'); r(329,251,1,1,'brass'); r(329,255,1,1,'brass')
 r(325,235,11,11,'outline'); r(326,238,8,6,'skin_d'); r(325,239,5,4,'skin'); r(324,240,3,2,'skin')
 r(325,233,12,5,'outline'); r(326,234,10,2,'coat'); r(321,237,15,2,'outline'); r(324,236,12,1,'brass_d')
 r(325,240,1,1,'outline')
 r(333,251,8,13,'outline'); r(334,252,6,10,'leather'); r(334,252,1,10,'linen_d')
 ln(339,249,342,257,'coat'); r(338,258,4,3,'skin_d')
 r(323,251,3,10,'outline'); r(323,260,3,3,'skin_d')
 -- Mechanic: tilted trunk, rolled sleeves, wide apron, open elbow.
 -- Outside the night lamp pool: retain material clusters in subdued ambient light.
 if n==3 then
  tint = {skin='leather_l',skin_d='leather',linen='iron',linen_d='iron_d',
          leather='leather_d',leather_l='leather',leather_d='hair_d',hair_l='hair'}
 end
 p({{549,260},{557,262},{552,275},{550,280},{544,280},{547,272}},'outline')
 p({{554,263},{561,261},{564,275},{568,278},{567,281},{560,281},{558,272}},'outline')
 ln(550,266,548,275,'pants'); ln(559,267,562,275,'pants')
 r(542,278,9,4,'outline'); r(560,278,10,4,'outline')
 p({{551,245},{558,245},{563,253},{563,267},{546,267},{546,256}},'outline')
 p({{551,247},{556,247},{560,252},{550,255},{548,252}},'linen_d')
 r(550,249,4,3,'linen'); p({{551,252},{558,251},{561,265},{548,265}},'leather')
 ln(552,253,550,262,'leather_l'); r(551,260,7,3,'leather_d')
 p({{557,247},{562,248},{569,256},{576,249},{579,251},{570,261},{566,261},{559,254}},'outline')
 ln(562,250,568,257,'skin_d'); ln(569,258,576,251,'skin'); r(559,248,4,4,'linen')
 r(576,249,3,3,'skin')
 p({{551,240},{553,236},{560,237},{563,240},{562,246},{556,248},{551,245}},'outline')
 r(554,239,7,6,'skin_d'); r(556,239,5,3,'skin'); r(561,242,2,2,'skin')
 p({{552,239},{554,237},{560,238},{561,240},{555,240},{553,243}},'hair_d')
 r(554,238,4,1,'hair_l'); r(560,241,1,1,'outline')
end
for f,l in ipairs(lights) do
 scene(s:cel('station',f),l,f)
 people(s:cel('people',f),f)
 s:duration(f,1600)
end
s:tag('Morning',1,1); s:tag('Sunset',2,2); s:tag('Night',3,3)
return s
