-- N08 / D2. First sun on the exposed trail, 640 x 360, side elevation.
-- Study only. The creature, shadow and loose stones are separate cues.
local p = require("palette")
for _,swatch in ipairs({
 {"air","87d3e2"},{"sky","b5e7e3"},{"haze","ddf3da"},{"sun","fff4c6"},{"white","ffffe2"},
 {"peak","b8e3d6"},{"ridge","99d6cf"},{"sea","80c7c7"},{"rain","66b5bd"},
 {"lake","509ca9"},{"wood","3d7e8d"},{"teal","296073"},{"foam","e4ffeb"},
 {"water","b4f1e6"},{"pool","92dddb"},{"mist","cef1dc"},
 {"slate","243047"},{"cool","334761"},{"rock","46627b"},{"edge","64828b"},
 {"sand","b09576"},{"ochre","dfb369"},{"gold","ffdd77"},{"light","fff0a1"},
 {"vine","1e4850"},{"ivy","24645b"},{"leaf","39865e"},{"bud","72ac4b"},
 {"lime","b6d84e"},{"sprout","eced76"},{"petal","f67239"}
}) do p[#p+1] = {swatch[1],"#"..swatch[2]} end
local s = px.sprite{w=640,h=360,palette=p}
local c = s:layer("sky")
local function rect(...) c:fill(...) end
local function blob(x,y,w,h,t) c:ellipse(x,y,w,h,t,true) end
local function poly(t,...) c:poly({...},t) end
local function line(...) c:line(...) end
local seed = 913
local function r(lo,hi)
 seed = seed*48271 % 2147483647
 return lo + seed % (hi-lo+1)
end
local function bank(x,y,w,h,t)
 blob(x,y,w,h,t)
 for i=-w,w,math.max(2,w//6) do
  blob(x+i,y-r(0,h),r(2,w//2+2),r(1,h),t)
 end
end

rect(0,0,640,360,"air")
for i,t in ipairs({"sky","haze","sun"}) do
 local y = i*28
 rect(0,y,640,340,t)
 for x=0,650,80 do bank(x,y,62,r(4,13),t) end
end
for _,a in ipairs({{74,18,104,14},{176,42,93,13},{482,28,69,6},{605,12,120,23},{381,62,107,8}}) do
 local x,y,w,h = table.unpack(a)
 bank(x,y,w,h,"sun")
 bank(x+8,y+6,w,4,"white")
end
for i=1,38 do rect(r(0,625),r(7,76),r(8,55),1,"sun") end
for i,t in ipairs({"haze","sun","white"}) do blob(219,51,78-i*19,78-i*19,t) end

-- Wind bent crowns, with a second branch reaching out over the water.
local function crown(x,y,w,h,t)
 local backup=seed
 if h>=4 then
  local tint=({lake="rain",rain="sea",sea="ridge"})[t]
  if tint then
   for i=-w,w,4 do
    local b=y-h+r(-3,1)+i*i*h//(w*w)
    blob(x+i,b,r(3,6),r(2,4),t)
    blob(x+i-1,b-2,r(2,5),r(1,2),tint)
    rect(x+i-3,b+r(1,4),r(2,4),1,tint)
    rect(x+i-2,b-6,2,1,tint)
    if r(1,3)==1 then
     rect(x+i,y+h,1,r(6,15),t)
     rect(x+i-2,y+h+1,3,r(2,6),t)
    end
   end
  end
 end
 seed=backup
end
local function tree(x,y,h,t,u,d)
 local a,b = x+d*(h//7),y-h
 local w=math.max(1,h//9)
 poly(t,{x-w,y},{x-1,y-h//2},{a-w//2,b},{a+w//2,b},{x+w,y-h//2},{x+2*w,y})
 for i=1,4 do
  local m = (i%2==0 and 1 or -1)*d
  local tx,ty = a+m*(h//3+r(0,h//6)),b+(i*h)//8
  poly(t,{x,y-h//3},{x,y-h//2},{tx-m*w,ty+w},{tx,ty},{tx-m*w,ty+2*w})
  bank(tx,ty,2*w+2,w,t)
  bank(tx-2,ty-w,2*w,w,u)
  crown(tx-2,ty-w,2*w,w,u)
 end
 bank(a,b,3*w+1,w+2,t)
 bank(a-2,b-w,3*w+1,w+1,u)
 crown(a-2,b-w,3*w+1,w+1,u)
end

c = s:layer("far")
for i,t in ipairs({"peak","ridge","sea"}) do
 local x=-15
 while x<660 do
  local w = r(12,40)
  local y = 55+36*i+r(-29,24)-math.abs(300-x)//6
  poly(t,{x-w,270},{x,y+27},{x+6,y},{x+w,y+8},{x+w+5,y+68},{x+w+44,270})
  tree(x+w//2,y+7,r(9,24),t,t,1)
  x = x+w+r(9,44)
 end
end
local function cloudline(y,t)
 rect(0,y,640,270-y,t)
 for x=0,680,39 do bank(x,y,30,r(4,13),t) end
 for i=1,24 do rect(r(0,628),y-r(10,22),r(8,48),1,t) end
end
cloudline(173,"ridge")

-- Basalt walls break into a chain of narrow, tree-topped islands.
local function mesa(x,y,w,t,u,v)
 rect(x,y,w,275-y,t)
 for i=x,x+w,12 do
  local a,b=i+r(-5,5),y+r(-5,6)
  poly(t,{a-14,270},{a,b},{a+16,b},{a+11,270})
  poly(u,{a,b},{a+7,b},{a+4,b+r(29,88)},{a-4,b+112})
  rect(a+2,b+2,r(2,6),r(3,29),v)
  bank(a,b+r(8,16),7,3,t)
  tree(a,b,r(13,28),t,u,1)
 end
end
mesa(254,139,92,"sea","ridge","peak")
tree(300,144,44,"sea","ridge",-1)
mesa(-10,95,198,"rain","sea","ridge")
mesa(405,81,245,"rain","sea","ridge")
tree(464,86,67,"rain","sea",1)
tree(145,99,66,"rain","sea",-1)
mesa(326,187,78,"rain","sea","ridge")
local function fall(x,y,w,b)
 rect(x-3,y-2,w+5,b-y,"pool")
 for j=0,w do
  local a=x+j
  local k=r(1,8)
  rect(a,y,2,b-y,k<=2 and "pool" or "water")
  rect(a,y,2,r(7,44),k<6 and "foam" or "water")
  rect(a,y+r(27,65),1,r(7,56),"foam")
  if k==1 then rect(a,y+12,1,18,"white") end
 end
 rect(x-2,y-2,w+4,3,"white")
 for j=-4,w+6,3 do
  local a=x+j
  blob(a,y-r(1,3),3,r(1,3),"foam")
  blob(a,b-r(0,9),r(4,10),r(6,14),"foam")
  rect(a+r(-8,8),b-r(19,31),1,2,"foam")
 end
 for j=1,12 do
  local a=x+(j%2==0 and -r(3,9) or w+r(2,6))
  rect(a,y+r(3,61),1,r(4,20),"water")
 end
end
fall(151,99,9,205)
fall(166,99,20,205)
fall(414,84,38,201)
fall(459,84,6,205)
cloudline(211,"mist")
mesa(39,146,69,"lake","rain","sea")
mesa(501,128,150,"lake","rain","sea")
tree(551,136,82,"wood","lake",-1)
tree(85,158,96,"wood","lake",1)
mesa(187,218,58,"sea","ridge","peak")
tree(217,222,48,"rain","sea",1)
mesa(365,213,122,"sea","ridge","peak")
tree(402,215,53,"lake","rain",-1)
fall(197,219,16,270)
fall(385,215,28,265)
cloudline(253,"peak")
for _,a in ipairs({{137,235,44},{457,243,57},{270,268,40},{570,226,63},{54,226,74}}) do
 tree(a[1],a[2]+38,a[3],"rain","sea",1)
end

for _,a in ipairs({{238,129},{306,161},{274,206},{357,229},{188,188},{429,184}}) do
 local x,y=table.unpack(a)
 rect(x-49,y,60,1,"mist")
 rect(x-20,y-3,51,2,"mist")
 rect(x+37,y-3,9,1,"mist")
end
c = s:layer("near")
-- Long fern blades with a stepped midrib. Orange flowers gather on the sunny side.
local function fern(x,y,h,t,u,v)
 for j=-3,3 do
  local a=x+j*h//3
  local b=y-h+r(-2,3)+math.abs(j)*h//6
  local m=(x+a)//2
  local n=(y+b)//2-h//5
  poly(t,{x,y},{m-3,n},{a,b},{m+3,n+1})
  poly(u,{x,y},{m-3,n},{a,b},{m,n+1})
  line(m-1,n,a,b,v)
 end
end
local function spikes(x,y)
 for i=-1,1 do
  local a,b=x+6*i,y-r(14,26)
  line(x,y,a,b,"ivy")
  for j=0,3 do
   local q=a+j%2*4-2
   blob(q,b+3*j,2,2,"petal")
   rect(q-1,b+3*j-2,2,2,"gold")
  end
 end
end
local function rock(x,y,w,h,t,u,v)
 local k=r(3,7)
 poly(t,{x,y+4},{x+w-k,y},{x+w,y+6},{x+w-3,y+h-k},{x+6,y+h},{x-2,y+h//2})
 poly(u,{x,y+4},{x+w-k,y},{x+w-8,y+7},{x+w//2,y+h//2},{x+5,y+h-4},{x,y+h//2})
 poly(v,{x,y+4},{x+w-k,y},{x+w-9,y+3},{x+5,y+8})
 line(x+6,y+h//2,x+w//2,y+7,t)
end
local function ivy(x,y,h)
 for i=0,h do
  local a=x+math.floor(2*math.sin(i/9))
  rect(a,y+i,2,1,"ivy")
  if i%5==1 then
   local d=i%2==0 and 1 or -1
   poly("ivy",{a,y+i},{a+6*d,y+i-1},{a+3*d,y+i+5},{a,y+i+6})
   line(a,y+i,a+4*d,y+i-1,i<18 and "bud" or "leaf")
  end
 end
end
local function moss(l,rgt,y,cover)
 for x=l,rgt do
  local shade=cover or x<139 or x>501
  local a = math.floor(4*math.sin(x/11)+2*math.sin(x/3))
  local d = r(0,2)+a
  rect(x,y,1,18+d,"vine")
  rect(x,y,1,13+d,"ivy")
  rect(x,y,1,9+d,shade and "leaf" or "bud")
  rect(x,y,1,6+r(0,2)+a//2,shade and "bud" or "lime")
  rect(x,y,1,r(2,4),shade and "lime" or "gold")
  rect(x,y,1,1,shade and "sprout" or "light")
 end
end

-- The two overhangs end at x138 and x502. Open air starts on row 196.
for _,left in ipairs({true,false}) do
 local function at(a) return left and a or 639-a end
 local tip=left and 138 or 137
 local y=left and 151 or 158
 local l,m=math.min(at(0),at(tip)),math.max(at(0),at(tip))
 for i=0,tip,13 do
  fern(at(i),y,r(9,26),"ivy","leaf","lime")
 end
 for _,a in ipairs({21,64,97}) do spikes(at(a),y) end
 rect(l,y,m-l+1,196-y,"pants_d")
 for i=0,tip-19,19 do
  local x=at(i)
  rock(left and x or x-18,y,19,191-y-r(0,6),"slate","cool","rock")
 end
 rock(left and m-24 or l+2,y,23,190-y,"cool","rock","sand")
 for i=0,tip-12,9 do
  local x=at(i)
  local a=left and x or x-9
  rect(a,190+r(-4,1),10,3,"slate")
  rect(a,194,10,1,"cool")
 end
 local hold=seed
 for i=0,tip-16,14 do
  local x=at(i)
  if not left then x=x-14 end
  local b=r(180,188)
  poly("cool",{x,b},{x+15,b-3},{x+10,b+2},{x+3,b+3})
  rect(x,b,7,1,"rock")
  rect(x+3,b+5,7,1,"slate")
 end
 seed=hold
 moss(l,m,y,true)
 for i=4,tip-4,9 do
  local x=at(i)
  blob(x,y-1,r(3,6),r(2,4),"bud")
  blob(x-1,y-3,3,2,"lime")
 end
 for _,i in ipairs({16,24,76,108,116}) do ivy(at(i),y+5,r(14,26)) end
 for i=0,69,12 do
  fern(at(i),265,r(11,25),"vine","ivy","leaf")
 end
end

rect(0,266,640,94,"slate")
for y=352,268,-28 do
 local x=r(-30,0)
 while x<640 do
  local w=r(19,54)
  local b=y+r(-6,4)
  rock(x,b,w,r(27,49),"pants_d","cool","rock")
  if r(1,3)==1 then rock(x+4,b+2,w//2,18,"cool","rock","edge") end
  x=x+w-1
 end
end
local hold=seed
for y=298,356,16 do
 for x=-15,640,27 do
  local b=y+r(-5,5)
  if r(1,4)>1 then
   poly("slate",{x,b},{x+31,b-4},{x+23,b+1},{x+5,b+6})
   line(x+6,b,x+21,b-2,"rock")
  end
 end
end
seed=hold
moss(0,639,266,false)
for i=1,160 do
 local x,y=r(2,636),r(268,275)
 rect(x,y,r(2,5),1,x>139 and x<502 and "ochre" or "ivy")
end
for _,x in ipairs({8,13,31,96,116,124,159,230,242,313,322,333,423,452,460,470,510,535,614,626}) do
 ivy(x,275,r(18,71))
end
for x=0,655,9 do
 local y=math.floor(349-15*math.cos(x/31))+r(0,11)
 fern(x,y+5,r(12,25),"vine","ivy","leaf")
 blob(x,y,14,9,"vine")
 rect(x,y,11,45,"vine")
end
for x=0,655,15 do
 local y=math.floor(355-12*math.cos(x/31))
 fern(x,y+11,r(12,29),"pants_d","slate","vine")
end
for _,x in ipairs({19,37,198,397,557,609}) do
 spikes(x,358)
 fern(x,365,22,"ivy","leaf","bud")
end
return s
