-- Map 01, looking north along the ferry sound
local palette=require('palette')
for k,v in ([[
sky 9187bd mist cdc3df snow ffe3cd ridge 656596 far 424978
ink 201e38 shade 34294c plum 62417a iris 9856aa bloom d083d3 pink ffbbea
pine 153442 leaf 275653 moss 637241 grass 9d9c46 lime dbcb69
rock 514258 clay 85565a stone b77a62 sand daac78 gold ffc86a sun fff2b1
deep 102d52 bay 07476a blue 09618a teal 0786a0 surf 23aab6 foam 80e2d6
]]):gmatch('(%a+) (%x+)') do palette[#palette+1]={'rm_'..k,'#'..v} end
local s=px.sprite{w=468,h=268,palette=palette}
local c=s:layer('Sound')
local seed=9442
local function roll(n) seed=seed*16807%2147483647; return seed%n end
local function dot(k,x,y,w,h) c:fill(x,y,w or 1,h or 1,'rm_'..k) end
local function line(k,...) local a,t={...},{}; for i=1,#a,2 do t[#t+1]={a[i],a[i+1]} end; c:path(t,'rm_'..k) end
local function ball(k,x,y,w,h) c:ellipse(x,y,w,h,'rm_'..k,true) end
local function poly(k,...) local a,t={...},{}; for i=1,#a,2 do t[#t+1]={a[i],a[i+1]} end; c:poly(t,'rm_'..k) end
local function tuft(x,y,r,flower)
 local a,b,d,e='pine','leaf','moss','grass'
 if flower then a,b,d,e='shade','plum','iris','bloom' end
 ball(a,x,y,r,math.ceil(r*.7))
 for i=1,r do
  local u,v=x+roll(2*r)-r,y-roll(r)
  ball(b,u,v,3,2)
  dot(d,u-2,v-2,3,2); dot(roll(4)==0 and e or d,u-1,v-3,2)
 end
end
dot('mist',0,0,468,75)
for i=1,35 do ball('sky',roll(468),roll(23),26,5) end
for i=1,26 do
 local x,y=roll(468),roll(40)
 poly('ridge',x-55,y+45,x,y,x+17,y+18,x+21,y+15,x+59,y+45)
 poly('far',x,y,x+2,y+13,x-8,y+18,x+5,y+15,x+24,y+37,x+44,y+37)
 line('snow',x-13,y+11,x,y,x+8,y+10)
 line('mist',x-9,y+10,x-3,y+6,x-5,y+12,x,y+3)
end
ball('ridge',265,65,57,20)
for x=0,467,4 do
 local h=roll(13)+math.floor(8+6*math.cos(x*.06))
 poly('far',x-6,70,x,60-h,x+9,70)
 line('leaf',x-3,63,x,60-h,x+1,60)
end
-- Stepped, wind-streaked shallows
local water={'deep','bay','blue','teal','surf','foam'}
for y=68,267 do
 local x=0
 while x<468 do
  local u=math.abs(x-240+17*math.sin(y*.066))
  local z=2.2+u*.013+math.cos(y*.11+x*.033)*.53+math.sin(y*.041-x*.092)*.4
  if y<100 then z=z+(100-y)*.047 end
  local w=roll(8)+1
  dot(water[math.max(1,math.min(6,math.floor(z+roll(10)*.105)))],x,y,w)
  x=x+w
 end
end
local saved=seed
for i=1,88 do
 local x,y=roll(400),69+roll(188)
 if (x>285 or x<190) and roll(2)==0 then
  dot('foam',x,y,5); dot('surf',x+2,y-2,6)
 end
end
seed=saved
for i=1,670 do
 local x,y=roll(468),68+roll(200)
 dot(roll(15)==0 and 'foam' or 'teal',x,y,1+roll(5))
end
local function fall(x,y,b)
 for i=0,12 do
  dot(({'blue','surf','foam','mist','sky'})[1+roll(5)],x+i,y,1,b-y)
  dot('foam',x+i,b+3+roll(19),2)
 end
 for i=1,18 do ball(roll(2)==0 and 'foam' or 'mist',x-3+roll(19),b-roll(4),4,1) end
end
local function shelf(x,y,r,h)
 for i=-r,r,3 do
  local a=h-roll(math.max(1,h//2))-math.floor(math.abs(i)*h/r*.5)
  dot('shade',x+i,y,3,a); dot(roll(2)==1 and 'rock' or 'clay',x+i,y,1,a)
 end
 for i=-r,r,6 do tuft(x+i,y,5) end
end
shelf(160,29,69,44); fall(184,28,69); fall(212,30,70)
shelf(314,15,16,24); shelf(372,27,23,36)
local function tree(x,y,h,purple)
 line('ink',x,y,x-2,y-h//2,x+2,y-h,x+3,y-h,x,y-h//2,x+1,y)
 line('clay',x-1,y,x-3,y-h//2,x+1,y-h)
 for i=-1,1 do
  local u,v=x+i*h//2,y-h+math.abs(i)*h//4
  line('ink',x,y-h//2,u,v+3)
  tuft(u,v,h//3,purple)
 end
end
tree(369,27,17); tree(312,15,13)
-- Masonry with a pointed arch cut through each bay
local function arches(x,y,n,w,h,rise)
 for i=1,n do
  for j=0,w-1 do
   local v=y+math.floor(rise*j/w)
   local a=math.abs(j-w//2)
   local d=5+math.floor(a*a*.15)
   if a>=w//2-2 then d=h end
   dot('ink',x+j,v,1,d+2)
   dot(a>w//2-2 and 'clay' or 'rock',x+j,v,1,d)
   dot('sand',x+j,v,1,1); dot('stone',x+j,v+3)
   dot('clay',x+j,v+d-1)
   if j==1 then dot('sand',x+j,v+5,1,h-6) end
  end
  x,y=x+w,y+rise
 end
end
arches(74,19,10,12,30,1)
local function tower(x,y,w,h,roof)
 dot('ink',x-w,y-h,2*w+1,h)
 dot('clay',x-w+1,y-h,2*w-3,h-1)
 dot('sand',x-w+1,y-h,3,h-1)
 for i=-w+4,w-2,4 do
  dot('ink',x+i,y-h+4,3,h-6)
  dot(roll(3)==0 and 'gold' or 'ridge',x+i,y-h+5,1,h-9)
 end
 local v=y-h
 ball('ink',x,v,w+1,w)
 ball(roof,x,v-1,w,w-1)
 for i=-1,1 do line('stone',x,v-w,x+i*w//2,v-4,x+i*w//2,v) end
 dot('ink',x,v-w-7,1,8); dot('gold',x,v-w-6,1,3)
 dot('rock',x-w,v,2*w+1,w+1)
 for i=-w,w,4 do
  dot('clay',x+i,v,3,w)
  dot('sand',x+i,v,1,w)
  dot('ink',x+i+1,v+2,2,w)
  dot('gold',x+i+1,v+3,1,math.min(4,w//2))
 end
 dot('ink',x-w-2,v,2*w+5,3); dot('gold',x-w-1,v,2*w+1)
 dot('stone',x-w,y-3,2*w+1); dot('gold',x-w,y-3,w)
end
local function dock(x,y,n)
 for i=0,n do
  local u,v=x+i*5,y-i*2
  dot('ink',u,v,3,13); dot('stone',u,v,1,10)
  dot('clay',u,v+14+roll(5),1,3)
  dot('ink',u,v-1,5,6); dot('stone',u,v,5,3); dot('sand',u,v,4)
  if i%3==0 then
   dot('ink',u,v-12,2,13); dot('gold',u-1,v-11,4,4); dot('sun',u,v-10,2,3)
  end
 end
end
saved=seed
for x=0,152,3 do
 local y=201-math.floor(x*.41)+roll(13)
 dot('shade',x,48,3,y-48); dot('rock',x,48,1,y-48)
end
seed=saved
for i=1,15 do tuft(roll(180),59+roll(16),7,i%3==0) end
for i=1,12 do tower(roll(152),44+roll(38),4+roll(6),15+roll(18),'plum') end
tower(54,73,20,46,'plum'); tower(91,83,12,41,'clay')
for i=1,36 do tuft(roll(170),75+roll(18),7,i%3==0) end
arches(-6,61,11,15,42,3)
for i=1,5 do tower(roll(115),113,7+roll(5),25,'plum') end
dock(124,137,11); tower(148,130,9,24,'clay')
for i=1,20 do tuft(roll(129),124+roll(17),8,i%2==0) end
arches(-4,170,10,14,54,-5)
saved=seed
for i=1,29 do
 local x=roll(142)
 tuft(x,164-x//3,6,i%2==0)
end
seed=saved
for i=1,16 do tower(roll(100),202+roll(13),7,19+roll(25),'plum') end
dock(147,204,11); tower(158,200,11,31,'clay')
arches(-5,182,10,16,57,3); fall(110,216,253)
for i=1,24 do tuft(roll(150),210+roll(14),9,i%2==0) end
arches(-12,201,10,24,64,7)
tree(20,201,47,true); tree(10,128,40,true)
-- Eastern marsh islands
local function bank(x,y,w,r)
 ball('teal',x,y+5,w+5,r)
 ball('foam',x,y+3,w+2,r)
 ball('ink',x,y+2,w,r)
 ball('clay',x,y,w,r)
 ball('moss',x,y-2,w,r-1)
 for i=1,w*2 do
  local u,v=x+roll(w*2)-w,y+roll(r)-r//2
  dot(roll(2)==0 and 'grass' or 'leaf',u,v,3)
  if i%6==0 then
   dot('pine',u,v-roll(6)-3,1,8); dot('lime',u-1,v-5,1,5)
  end
 end
end
for _,a in ipairs{{397,73,73,10},{445,95,89,16},{413,137,67,13},{454,160,79,14},{426,205,105,24},{319,222,39,9},{414,253,75,18}} do
 local x,y,w,r=table.unpack(a)
 bank(x,y,w,r)
 for i=1,w//7 do tuft(x+roll(2*w)-w,y-roll(r),6+roll(6),i%3==0) end
end
for i=1,58 do
 local x=379+roll(100)
 tuft(x,108+roll(48),8,i%5==1)
end
for i=1,30 do
 local x=390+roll(88)
 tuft(x,172+roll(97),9,i%4==0)
end
tree(440,79,53); tree(387,89,29,true)
for i=0,104 do
 local x,y=355+i,148-math.floor(i*.81+9*math.sin(i*.103))
 if i%7==0 then
  dot('ink',x,y,3,14); dot('stone',x,y,1,11)
  dot('ink',x,y-5,2,6); dot('gold',x,y-5,2)
 end
 dot('rock',x,y,1,9); dot(i%4==0 and 'stone' or 'sand',x,y,1,5)
end
dock(301,151,13); tower(359,136,9,15,'clay')
tree(454,171,44); tree(368,217,33,true)
for i=1,39 do
 local x=150+roll(285)
 tuft(x,269-roll(14)+math.floor(17*math.cos(x*.047)),10,i%4==0)
end
-- Brass passenger launch
dock(219,136,5)
poly('ink',212,132,253,116,245,132,223,141)
line('gold',212,132,225,137,245,129,253,116)
for i=0,6 do
 local x,y=221+i*4,131-i*2
 dot('clay',x,y-9,4,10); dot('sun',x,y-6,2,6); dot('gold',x,y-10,4)
end
line('gold',239,117,239,101,245,112,239,110)
-- Break up long stone runs with flowering vines and warm window lights.
for i=1,90 do
 local x,y=roll(168),roll(246)
 if c:get(x,y)=='rm_rock' then
  for j=0,roll(8) do
   dot(j%3==0 and 'iris' or 'leaf',x+roll(3),y+j,2)
  end
 end
end
for i=1,1000 do
 local x,y=roll(182),roll(240)
 local col=c:get(x,y)
 if col=='rm_clay' or col=='rm_stone' then dot('gold',x,y) end
end
for i=1,520 do
 local x,y=roll(300)+88,roll(194)+71
 local k=c:get(x,y)
 if k=='rm_teal' or k=='rm_surf' then
  dot(roll(5)==0 and 'foam' or 'surf',x,y,1+roll(4))
 end
end
for i=1,15 do
 local x,y=roll(132)+178,roll(148)+87
 if c:get(x,y)=='rm_blue' then
  dot('foam',x-1,y,3); dot('foam',x,y-1,1,3); dot('sun',x,y)
 end
end
return s
