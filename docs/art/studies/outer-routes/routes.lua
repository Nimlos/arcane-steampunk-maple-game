-- Outer routes. Fifteen 640 x 360 field-guide elevations sharing a y=266 tread.
-- Local study colours run from atmosphere to cliff face and plant accents.
local palette=require('palette')
local stations={
 -- name, sun x, horizon, sky, haze, sunlight, far, near, sea, shallows,
 --                     foam, deep, ledge, shade, path, leaf, reed, flower
 {'reedbed',205,175,'428fcb ffd691 fffcd0 98c9ad 4d8883 2e98a8 8dd6ad d9ffd1 204958 a97746 482f47 f3c570 257451 b1d944 e78239'},
 {'columns',256,184,'784579 ff8864 fff6b5 be7789 7d5278 61598c d99e93 ffddb7 382d54 56435d 211f38 ac7467 ff5422 ffa035 ffe479'},
 {'cinders',181,159,'428cc4 ffb978 fffac6 b999ac 64658a 397ea0 9bccd2 fff6cd 383556 766677 2a263e e9b793 ee7740 ffb752 ffe7b8'},
 {'fern',231,186,'248fa8 ffbc6a fff7b5 a5c592 477c7d 537c8b 9ccfba f3ffcc 273553 50465a 221e35 a0b44a 19715c 98cd36 ff7438'},
 {'wharf',331,186,'605ca2 ff9587 fff7bc b47883 725476 575998 e6ac93 ffd49f 343057 92534d 251e3b ed9a4f b85a40 ffb54f c34c2f'},
 {'pine',244,178,'2664b0 ffc6a2 ffffd9 a2bbde 5578af 2c5e95 97c6dc dffbff 263957 5b5b79 232443 d3efff 185164 409585 e86539'},
 {'rib',389,147,'32489a ff978b fff8bc aea8db 7672b4 373f87 8c9dd1 efefff 343362 685882 282145 c9dfff 365e92 78afd6 fc9348'},
 {'beacon',195,175,'594282 fe926f ffffcb b690bc 775da3 4d4382 b088be ffcaa5 342d59 725576 241d42 c9daff 9e413d ee7643 ffd966'},
 {'gull',201,200,'156bb1 ffd592 ffffd9 7bb7dc 3273a7 224b85 80c6d9 e4fcff 29467a 5f6b90 232747 cceaff 295778 68b8ce ff9259'},
 {'window',230,199,'60bdac fcd876 fffaca bccc77 5d9767 56ada2 c7d985 fcede9 154558 755046 29243e d9ac57 16704c 93c932 ff7536'},
 {'rope',352,190,'5c79a5 f1ad87 fff2b0 a9b4b1 50747e 4b6884 c39794 fde7cc 203651 6d4948 241e39 db8e4a 216063 61ae60 ff9133'},
 {'lichen',312,174,'38799d 9bdbb3 eaffcb 8bc6b6 418589 4799a6 90c6b0 dcfba0 163b4b 5c514b 1c2039 a2b455 157059 75c44a ff8e48'},
 {'surf',155,151,'48619d fda885 fff3ba a396b9 546790 326896 87c6c7 f5ffed 233b57 65536a 20213d bda858 1b6557 82bb48 fc8948'},
 {'coral',257,142,'0b88ce ffcea1 ffffdc 88cfc9 3e9d9a 056092 47d8cd dffff6 1d5564 cb7460 34284c ffcf85 ed4454 ff8567 ffff84'},
 {'grass',403,151,'238abf ffd37a fffdcc 87cfc7 3b989c 0a6692 5de2c4 ecffcf 17546a c48b5b 3f3851 ffdf87 077e78 98cc3e ff8a42'},
}
local function mix(a,b,k)
 local t=''
 for j=1,5,2 do
  local u,v=tonumber(a:sub(j,j+1),16),tonumber(b:sub(j,j+1),16)
  t=t..('%02x'):format((u*(100-k)+v*k)//100)
 end
 return t
end
for _,row in ipairs(stations) do
 local p={}
 for hex in row[4]:gmatch('%x+') do p[#p+1]=hex end
 local sky,haze,sun,far,near,sea,water,foam,deep,ledge,shade,path,leaf,reed=table.unpack(p)
 -- Short hue ramps for separate depth planes. Keep the central water quiet.
 for _,t in ipairs({mix(haze,sky,33),mix(haze,sun,53),mix(near,far,50),mix(sea,water,55),
                    mix(foam,water,63),mix(ledge,shade,50),mix(ledge,path,42),mix(leaf,reed,50),
                    mix(deep,leaf,46),mix(near,deep,45),mix(path,sun,60)}) do p[#p+1]=t end
 for j=1,8 do p[#p+1]=mix(sky,haze,j*11) end
 for _,hex in ipairs(p) do palette[#palette+1]={hex,'#'..hex} end
 row[4]=p
end
local s=px.sprite{w=640,h=360,palette=palette}
for i,row in ipairs(stations) do
 local name,sx,horizon,p=table.unpack(row)
 local sky,haze,sun,far,near,sea,water,foam,deep,ledge,shade,path,leaf,reed,flower,
       dusk,peach,hill,tide,glint,rock,lip,shoot,moss,bark,light=table.unpack(p)
 local c=s:cel('shelves',i)
 local seed=i*5021
 local function r(a,b) seed=seed*16807%2147483647;return a+seed%(b-a+1) end
 local function box(x,y,w,h,t) c:fill(x,y,w,h,t) end
 local function dot(x,y,w,h,t) c:ellipse(x,y,w,h,t,true) end
 local function line(x,y,u,v,t) c:line(x,y,u,v,t) end
 local function poly(t,...) c:poly({...},t) end
 local function band(x,y,w,h,t)
  dot(x,y,w,h,t)
  for n=1,9 do dot(x+r(-w,w),y+r(-h,0),r(3,w//2+2),r(2,h+1),t) end
 end
 local basalt=i>=2 and i<=5
 local snow=i>=6 and i<=9
 local forest=i>=10 and i<=13
 local reef=i>=14
 local function skyway()
  for j=0,8 do
   local y=j*16
   local t=j==0 and sky or p[26+j]
   box(0,y,640,16,t)
   for k=1,12 do box(r(-20,639),y-r(1,4),r(15,86),r(1,3),t) end
  end
  box(0,144,640,122,haze)
  local y=name=='rib' and 47 or name=='gull' and 49 or 69
  dot(sx,y,46,46,p[34]);dot(sx,y,39,39,haze)
  dot(sx,y,34,34,peach);dot(sx,y,32,32,sun)
  -- Low banks, lit upper edges and wind-shredded wisps.
  for x=-23,694,83 do
   local v=r(104,143)
   for j=1,5 do
    local u,h=x+r(-38,38),r(7,28)
    dot(u,v,h+14,h,peach);dot(u+6,v+5,h+13,h,haze)
    box(u-h-21,v+3,h*3+13,3,haze)
    dot(u-10,v+15,h+12,7,dusk)
   end
  end
  for k=1,23 do
   local x,v=r(-30,604),r(8,132)
   local t=k%3==0 and sun or peach
   box(x,v,r(19,100),1,t);box(x+14,v-2,r(8,43),2,t)
   box(x-12,v+3,18,1,t)
  end
 end
 local function waterline()
  box(0,horizon,640,266-horizon,sea)
  local fade=horizon+(266-horizon)//4
  box(0,fade,640,266-fade,tide);box(0,fade+12,640,254-fade,water)
  for j=1,200 do
   local x,y=r(-24,637),r(horizon+1,264)
   local t=y<fade and tide or y<fade+12 and water or glint
   box(x,y,r(3,34),1,t)
   if j%5==1 then box(x+9,y-2,7,1,t) end
  end
  for j=1,81 do
   local y=r(horizon+1,259)
   local w=14+(y-horizon)//2
   box(sx+r(-w,w)-6,y,r(2,22),1,j%3==0 and sun or glint)
  end
 end
 local function coast(x,y,w,b,t,cap)
  poly(t,{x-w,b},{x-w//2,y+8},{x-w//4,y+11},{x,y},
       {x+w//3,y+8},{x+w//2,b-13},{x+w,b})
  poly(cap,{x-w,b},{x-w//2,y+8},{x-w//4,y+11},{x,y},
       {x+w//5,y+5},{x,y+5},{x-w//3,y+25},{x-w//4,y+14})
  box(x-w,b,2*w,2,cap)
 end
 local function fleck(x,y,t)
  box(x-2,y,5,1,t);box(x,y-2,1,5,t)
 end
 local function breaker(y)
  for x=-15,652,17 do
   local h=r(2,7)
   dot(x,y,r(8,31),h,glint)
   for j=1,6 do dot(x+r(-11,11),y-h+r(-2,3),r(3,9),r(1,4),foam) end
   box(x+6,y+r(2,6),r(5,37),1,foam)
  end
 end
 local function tuft(x,y,h,t,u)
  for j=-4,4 do
   local a=x+(j*h)//10+r(-3,4)
   local b=y-r(h//3,h)
   poly(t,{x-3,y},{a,b},{(a+x)//2+2,b+6},{x+3,y})
   line(a,b,(a+x)//2,(b+y)//2,u)
  end
 end
 local function fern(x,y,h)
  for j=-2,2 do
   local a,b=x+j*h//2,y-h+math.abs(j)*h//6
   local d=j<0 and -1 or 1
   for k=1,10 do
    local u=x+(a-x)*k*k//100
    local v=y+(b-y)*k//10
    local w=(11-k)*h//40+2
    poly(leaf,{u,v+3},{u+d*w,v-w//2},{u,v},{u-d*w,v-w//2-2})
    line(u,v,u+d*w,v-w//2,reed);line(u,v,u-d*w,v-w//2-2,shoot)
    line(u,v,x+(a-x)*(k-1)^2//100,y+(b-y)*(k-1)//10,shoot)
   end
   dot(a,b,3,4,reed);dot(a+d,b+1,2,2,leaf)
  end
 end
 local function steam(x,y,h)
  for j=0,h do
   local w=1+j//8
   local a=x+math.floor(math.sin(j/9)*w)+j//3
   box(a-w,y-j,w*2,1,peach)
   if j%11==4 then
    dot(a+2,y-j,w+1,w+3,peach)
    dot(a-w,y-j-2,w,w+2,sun)
    dot(a-w*2,y-j-7,1,2,sun)
   end
  end
 end
 local function pipe(x,y,w,b)
  local v=y+r(3,9)
  poly(deep,{x,y},{x+w-5,y},{x+w,v},{x+w,b},{x,b})
  poly(ledge,{x,y},{x+w//2,y+2},{x+w//2,v+27},{x+3,b},{x,b})
  poly(rock,{x+w//2,y+2},{x+w-3,v},{x+w-3,b},{x+w//2,b})
  poly(lip,{x,y},{x+w-5,y},{x+w,v},{x+w//2,v+1},{x,v-2})
  line(x,y,x+w-5,y,path)
  for n=1,6 do
   local a=x+r(2,w-5)
   box(a,v+r(0,20),r(1,3),r(6,23),a<x+w//2 and lip or deep)
  end
  if name=='columns' or name=='fern' then
   local t=name=='fern' and shoot or leaf
   local u=x+r(4,w//2+2)
   c:path({{x,y+11},{u,y+25},{u-4,y+38},{u+6,y+44},{u+2,y+57}},t)
   box(x,y+6,2,r(20,53),t)
   box(x,y+6,1,16,reed)
   if name=='columns' then
    c:path({{u,y+25},{u-4,y+38},{u+6,y+44}},reed)
    line(u,y+25,u+8,y+21,leaf)
   end
  end
 end
 local function crane(x,y,d)
  -- A heron's folding reach carries the block over the quay.
  local function truss(u,v,a,b)
   for j=-5,5 do line(u,v+j,a,b+j,deep) end
   line(u,v-5,a,b-5,reed);line(u,v-3,a,b-3,ledge)
   for j=0,9 do
    local q=u+(a-u)*j//10
    line(q,v+(b-v)*j//10+3,q+(a-u)//10,v+(b-v)*(j+1)//10-3,lip)
   end
  end
  local m,n=x+58*d,x+132*d
  line(x-39*d,y+55,m,y-22,deep);line(m,y-22,n,y+28,deep)
  line(m,y-22,m,y,deep);truss(x,y+89,m,y);truss(m,y,n,y+28)
  box(x-14,y+78,29,149,deep);box(x-10,y+78,8,149,ledge)
  for _,joint in ipairs({{x,y+83},{m,y},{n,y+28}}) do
   local a,b=table.unpack(joint)
   dot(a,b,9,9,shade);dot(a,b,7,7,lip);dot(a,b,4,4,deep);dot(a-2,b-2,2,2,reed)
  end
  box(n-2,y+35,1,49,deep);box(n+2,y+35,1,49,deep)
  for _,a in ipairs({-16,16}) do line(n,y+84,n+a,y+94,deep) end
  box(n-17,y+94,35,27,deep);box(n-15,y+96,31,20,ledge)
  for j=-12,13,12 do box(n+j,y+95,3,22,lip);box(n+j,y+95,1,22,reed) end
  box(n-17,y+94,35,2,path)
  box(x-80,y+138,175,10,deep);box(x-80,y+138,175,2,reed)
  for j=-70,90,25 do box(x+j,y+146,7,96,deep) end
 end
 local function lava()
  for j=1,2 do
   local x=(name=='wharf' and 250 or 385)+r(-33,23)
   local v=r(54,80)+j*13
   if j==1 then steam(x,v,55) end
   local t=j==1 and far or near
   poly(t,{x-230,horizon},{x-67,v+46},{x-20,v},{x+12,v+3},{x+84,v+51},{x+230,horizon})
   poly(j==1 and peach or far,{x-173,horizon-12},{x-67,v+46},{x-20,v},
        {x+12,v+3},{x-14,v+5},{x-35,v+47},{x-31,v+23},{x-78,v+61})
   for n=1,9 do
    local a=x+r(-15,11)
    local f,b=a+r(-15,50),v+r(20,60)
    poly(hill,{a,v+6},{f,b},{f-4,b-16})
   end
  end
  for x=-20,680,16 do
   local v=horizon-r(16,54)+math.max(0,130-math.abs(x-270))//5
   box(x,v,16,horizon+4-v,near);box(x,v,r(3,9),horizon-v,bark)
   box(x,v,16,2,far)
  end
  waterline()
  if name=='cinders' then breaker(horizon+25) end
  if name=='wharf' then
   crane(56,58,1); crane(585,39,-1)
   return
  end
  for _,d in ipairs({-1,1}) do
   local x=d==1 and 0 or 640
   for j=0,7 do
    local u=x+d*j*20-14
    local y=({columns=33,cinders=119,fern=88})[name]+j*12+r(-24,17)
    pipe(u,y,29,250)
    if name=='fern' then fern(u+14,y+2,r(18,39)) end
   end
   for j=1,6 do
    local a=x+d*r(38,150)
    dot(a,247,40,9,deep);box(a-37,249,80,2,foam)
   end
   local a=x+d*(d==1 and 111 or 83)+r(-19,16)
   dot(a,246,24,5,ledge);dot(a-34,247,11,4,ledge)
   steam(a,246,(d==1 and 64 or 94)+(i-3)*11)
   steam(a-34,245,r(18,34))
   for j=1,7 do
    local q=x+d*r(54,159)
    box(q,r(248,263),r(7,22),1,j%2==0 and foam or near)
   end
  end
 end
 local function pine(x,y,h)
  local a=x+h//3
  poly(deep,{x-12,y},{x-6,y-h//2},{a,y-h},{x+7,y-h//3},{x+13,y})
  line(x-6,y,x,y-h//2,lip);line(x,y-h//2,a,y-h,lip)
  for j=3,9 do
   local v=y-j*h//10+r(-6,6)
   local u=x+math.max(0,j-5)*h//15
   local w=h*(13-j)//17+r(-12,10)
   local n=u+w+r(1,9)
   poly(deep,{u-13,v+9},{u,v-14},{n,v-18},{n-12,v-8},{n+11,v-9},{u+23,v+7})
   for k=1,12 do
    local q=r(u-9,n-6)
    local f=v-(q-u)*16//w
    poly(leaf,{q-7,f+6},{q+4,f-11},{q+15,f+2},{q+8,f+2},{q+13,f+7})
    box(q-3,f-6,13,3,shoot)
   end
   poly(path,{u-14,v},{u-2,v-12},{n,v-18},{n-22,v-11},{u+13,v-6})
   line(u-2,v-12,n,v-18,sun)
   line(u-11,v+6,n-21,v-2,bark)
   for k=1,4 do dot(u+r(-4,19),v-r(6,12),6,4,foam) end
  end
 end
 local function beacon()
  local x=530
  poly(deep,{x-35,173},{x-18,66},{x+18,66},{x+35,173})
  poly(leaf,{x-33,173},{x-16,66},{x+8,66},{x+14,173})
  poly(reed,{x-31,171},{x-16,66},{x-8,66},{x-15,171})
  for j=1,2 do
   local y=70+j*34
   box(x-20-j*4,y,40+j*8,13,path);box(x+8,y,12+j*4,13,hill)
   box(x-8,y-7,7,13,deep);box(x-7,y-6,4,9,flower)
  end
  box(x-30,65,60,8,shade);box(x-30,65,60,2,foam)
  box(x-19,34,38,31,deep);box(x-15,37,30,26,reed)
  box(x-10,38,19,24,flower);dot(x-2,50,8,10,sun)
  for j=-14,14,7 do box(x+j,35,1,29,deep) end
  poly(deep,{x-25,35},{x,13},{x+25,35})
  poly(leaf,{x-25,33},{x,13},{x+10,33});line(x-25,33,x,13,foam)
  box(x-1,6,2,10,deep);dot(x,5,3,3,flower)
  for j=-27,27,9 do box(x+j,54,1,12,deep) end
  box(x-27,53,54,1,deep)
  for j=1,5 do box(x-60-j*44,48,29,1,flower) end
 end
 local function headlands()
  for k=-80,740,123 do
   local y=horizon-r(56,117)
   local x=k+(y%47)-22
   if name=='gull' then y=y+46 end
   local h=horizon-y
   poly(far,{x-h*2,horizon},{x-31,y+23},{x-23,y+24},{x,y},{x+55,y+h//2},{x+138,horizon})
   poly(foam,{x-h,y+h*3//4},{x-31,y+23},{x-23,y+24},{x,y},{x+45,y+h//3},{x+13,y+10},
        {x+26,y+h//2},{x-2,y+7},{x-13,y+33},{x-22,y+29},{x-46,y+h*2//3},{x-36,y+32})
   poly(hill,{x+4,y+11},{x+94,horizon},{x+33,horizon})
   line(x-2,y+10,x-h//2,horizon-12,peach)
  end
  waterline()
  for _,d in ipairs({1,-1}) do
   local x=d==1 and 0 or 640
   for j=1,3 do
    local u=x+d*(237-66*j)
    local y=horizon+10-j*13+r(-19,0)
    if name=='rib' then y=y-j*15 end
    coast(u,y,76,horizon+6+j*10,j==1 and hill or near,path)
    for k=1,4 do
     local a=u+r(-22,30)
     poly(bark,{a,y+23},{a+7,y+28},{a+29,horizon+j*10})
    end
   end
   if name=='beacon' and d==-1 then beacon() end
   local b=({pine=216,rib=132,gull=219,beacon=165})[name]
   if name=='pine' then pine(x+d*82,245,134);pine(x+d*25,238,198) end
   for j=0,4 do
    local u=x+d*j*30
    local y=b+j*10+r(-14,10)
    if name=='beacon' and d==-1 then y=math.min(166,y) end
    poly(deep,{u-33,y},{u+19,y-4},{u+31,258},{u-19,266})
    poly(ledge,{u-28,y},{u-16,y},{u+4,245},{u-18,209})
    band(u,y,23,5,path);box(u-26,y-3,46,3,foam)
    for k=1,4 do
     local a=u+r(-19,14)
     poly(path,{a,y},{a+6,y},{a+6,y+r(7,29)})
    end
   end
  end
  for j=1,23 do
   local x,y=r(-26,624),r(8,212)
   box(x,y,r(6,47),1,foam);box(x-7,y+2,4,1,foam)
  end
  if name=='gull' then
   for j=1,11 do
    local x,y=r(337,519),r(41,104)
    c:path({{x-8,y-2},{x-3,y-2},{x,y+1},{x+4,y-4},{x+9,y-5}},deep)
    box(x-2,y,4,2,deep);line(x+1,y,x+8,y-4,sun)
   end
  end
 end
 local function crown(x,y,w,t,u,v)
  band(x,y,w,11,t)
  for n=1,16 do
   local a=x+r(-w,w)
   local b=y+r(-17,-5)
   dot(a,b,13,9,u)
   for j=1,6 do dot(a+r(-10,6),b-r(1,8),r(2,6),r(1,4),v) end
  end
 end
 local function strand(x,y,h)
  box(x,y,1,h,shoot)
  for j=0,h,6 do
   local a=x+r(-2,1)
   dot(a,y+j,2,5,leaf);box(a-1,y+j-4,2,5,reed)
   line(a-2,y+j,a-4,y+j-4,shoot)
  end
  dot(x,y+h+7,2,3,foam);box(x-1,y+h+6,1,2,sun)
 end
 local function cable(y,depth)
  for x=0,639 do
   local v=y+depth-depth*(x-320)^2//102400
   box(x,v,1,3,deep);box(x,v,1,1,lip)
   if x%84==28 then
    box(x,v,1,15,deep)
    dot(x,v+19,7,9,deep);dot(x,v+19,5,8,flower);dot(x-1,v+18,3,6,sun)
    box(x-8,v+12,17,3,deep);box(x-5,v+26,11,2,lip)
   end
  end
 end
 local function trunks()
  if name~='surf' then
   for x=0,650,48 do
    local a=x+r(-16,18)
    poly(hill,{a-17,243},{a,0},{a+8,0},{a+6,189},{a+26,232})
    poly(hill,{a,123},{a-51,64},{a,98},{a+41,49},{a+5,119})
    crown(a,54,32,hill,far,hill)
   end
   for k=1,3 do
    local a=75+k*43
    poly(name=='window' and peach or far,{a,0},{a+k*6,0},{a+135+k*12,232},{a+123,232})
   end
   for x=0,639,45 do
    local y=r(166,198)
    box(x-33,y,85,266-y,far);band(x,y,38,12,far)
   end
   for j=1,24 do band(r(0,636),r(143,181),60,4,far) end
   for j=1,89 do box(r(-15,617),r(166,250),r(12,65),1,water) end
   for x=0,639,17 do
    local y=r(182,224)
    poly(hill,{x-23,233},{x-18,y+13},{x-5,y+15},{x,y},{x+15,y+25},{x+33,233})
    band(x,y+13,11,6,hill)
   end
   box(0,225,640,41,far)
   for j=1,33 do band(r(0,639),r(219,232),36,5,far) end
  else
   breaker(196)
   for j=1,26 do band(r(0,639),r(126,149),48,4,far) end
   for j=1,43 do box(r(0,639),r(129,153),r(11,85),1,dusk) end
  end
  if name=='rope' then cable(6,84);cable(91,-55) end
  for _,d in ipairs({1,-1}) do
   local x=d==1 and 0 or 640
   for j=1,2 do
    local a=x+d*(j==1 and 110 or 24)
    if name=='surf' and d==1 then a=a-59 end
    local u,v=a-29*d,a+39*d
    local t=j==1 and bark or deep
    poly(t,{a-26,-1},{a+25,-1},{a+32,89},{a+16,207},{a+68,266},
        {a+13,241},{a-73,266},{a-20,210},{a-16,116})
    poly(near,{a-23,0},{a-16,0},{a-11,126},{a-13,213},{a-48,248},{a-17,206})
    for k=1,18 do
     local q,b=a+r(-13,15),r(34,179)
     box(q,b,r(1,4),r(6,51),k%3==0 and near or moss)
    end
    poly(t,{u,174},{v+d*70,87},{v+d*80,65},{v+d*68,70},{a,133})
    local h=r(73,98)
    crown(v+d*23,h,50,moss,leaf,shoot)
    for k=1,10 do
     strand(v+r(-26,56),h+r(-9,6),r(9,name=='lichen' and 108 or 44))
    end
    for k=1,4 do crown(x+d*r(9,88),r(213,252),37,deep,moss,leaf) end
   end
  end
  for x=0,660,37 do
   local v=math.abs(x-sx)//6
   if name=='window' then v=v-12 end
   crown(x,v,32,deep,moss,leaf)
   if name=='lichen' or v>35 then strand(x,v,r(19,72)) end
  end
  for j=1,55 do
   local x,y=r(55,571),r(48,198)
   if j%7==1 then fleck(x,y,sun) else box(x,y,2,2,peach) end
  end
 end
 local function coral(x,y,h,d)
  local a=x+d*h//4
  poly(leaf,{x-6,y},{a-2,y-h},{a+4,y-h},{x+7,y})
  line(x-4,y,a-2,y-h,reed)
  for j=1,5 do
   local u=x+d*j*h//28
   local b=y-h*j//6
   local q=j%2==0 and -1 or 1
   local v=u+q*r(9,24)
   local ht=r(16,28)
   for n=-3,3 do
    local t=n==-3 and reed or leaf
    c:path({{u+n,b},{v+n,b-9},{v+n,b-ht}},t)
   end
   dot(v,b-ht,3,4,reed);dot(v-1,b-ht-2,2,1,light)
   line(v,b-12,v+q*7,b-18,leaf)
   dot(v+q*7,b-19,2,4,reed)
  end
 end
 local function lagoon()
  for j=1,4 do
   local a=({42,151,459,584})[j]
   local b=horizon-r(16,23)
   if name=='reedbed' then b=b-16 end
   coast(a,b,94,horizon,near,far)
   for x=a-36,a+41,26 do band(x,b+3,21,5,near) end
   poly(near,{a-67,b+4},{a+66,b+5},{a+33,horizon-1},{a-38,horizon-1})
  end
  if reef then
   breaker(horizon+7)
   for j=1,6 do
    local x,y=r(-26,630),r(horizon+22,190)
    dot(x,y,76,3,peach);dot(x-12,y-2,52,2,sun)
   end
  end
  for _,d in ipairs({-1,1}) do
   local x=d==1 and 0 or 639
   for j=1,3 do
    local u=x+d*r(44,119)
    local b=185+24*j
    dot(u,b,92,7,lip);dot(u,b-3,95,5,path);box(u-79,b+6,178,2,foam)
    if name=='coral' then
     for k=1,2 do coral(u+r(-36,38),b,r(30,75),d) end
    else
     for k=1,10 do
      local a=u+r(-59,56)
      local h=r(16,name=='grass' and 49 or 85)
      tuft(a,b,h,leaf,shoot)
      if not reef then
       line(a,b,a+5,b-h-14,reed)
       dot(a+5,b-h-13,3,9,flower);box(a+3,b-h-18,2,7,light)
      end
     end
    end
   end
  end
  for j=1,29 do fleck(r(0,638),r(horizon+18,251),foam) end
 end
 skyway()
 if basalt then lava()
 elseif snow then headlands()
 else
  for j=1,6 do
   local x=(j-1)*133+r(-21,32)
   coast(x,horizon-r(reef and 20 or 48,reef and 45 or 90),138,horizon,far,dusk)
  end
  waterline()
  if forest then trunks() else lagoon() end
 end
 -- Broken ledge with a continuous two-pixel walking edge.
 box(0,266,640,94,shade)
 for rowY=268,359,32 do
  local x=r(-61,0)
  while x<640 do
   local y=math.max(266,rowY+r(-6,8))
   local w,h=r(25,106),r(23,44)
   poly(rock,{x,y+4},{x+w-7,y},{x+w,y+8},{x+w-4,y+h-5},{x+11,y+h},{x,y+h-10})
   poly(ledge,{x,y+4},{x+w-7,y},{x+w-3,y+8},{x+12,y+15},{x+5,y+h-7})
   if w>54 then
    poly(ledge,{x+18,y+19},{x+w-7,y+11},{x+w-16,y+17},{x+38,y+18})
    box(x+w-31,y+16,13,1,lip)
   end
   box(x+8,y+5,w//3,2,lip)
   for j=1,5 do box(x+r(8,w-12),y+r(9,24),r(3,8),1,shade) end
   if name=='columns' and r(1,3)>1 then
    c:path({{x,y},{x+6,y+12},{x-6,y+22},{x-3,y+h}},leaf)
    box(x+5,y+11,2,3,reed)
   end
   x=x+w+1
  end
 end
 if name=='wharf' then
  for x=0,639,64 do
   box(x,268,62,20,ledge);box(x+4,272,48,3,lip)
   for _,a in ipairs({x+4,x+54}) do
    dot(a,282,3,3,deep);dot(a-1,281,1,1,path)
   end
  end
 elseif snow then
  for x=-11,663,14 do
   dot(x,277,18,r(5,11),hill);dot(x-4,274,16,r(5,10),path)
   local h=r(14,32)
   if r(1,4)==1 then
    poly(hill,{x,280},{x+8,280},{x+4,280+h})
    line(x+1,279,x+4,277+h,foam)
   end
  end
 elseif forest or name=='fern' or name=='reedbed' or name=='grass' then
  for x=-6,663,14 do
   dot(x,283,15,r(5,10),moss);dot(x-3,278,12,r(5,9),leaf)
   dot(x-4,274,12,r(3,6),shoot)
   if r(1,5)==1 then strand(x,281,r(4,23)) end
  end
 end
 if name=='reedbed' or reef then
  for j=1,63 do
   local x=r(0,639)
   local y=r(290,306)+math.floor(math.sin(x/55)*5)
   dot(x,y,7,5,deep);dot(x,y-2,6,5,peach)
   for k=-1,1 do line(x,y+2,x+4*k,y-5,lip) end
   box(x-4,y-6,5,2,sun)
  end
 end
 box(0,266,640,8,path);box(0,266,640,2,sun)
 for j=1,157 do box(r(0,639),r(269,273),r(2,11),1,j%3==0 and lip or light) end
 for j=1,2 do
  for column=-6,670,18 do
   local x=column+r(-5,5)
   local y=j==1 and 266 or 360
   local h=r(12,30)+math.max(0,math.abs(x-320)-210)//4
   if (j==2 or math.abs(x-320)>205) and (j==1 or r(1,4)>1) then
    if snow or (basalt and name~='fern') then
     local a=y-h//2+r(-5,6)
     if name=='cinders' and r(1,3)~=1 then
      dot(x,a+4,17,13,rock);dot(x-2,a+1,15,12,lip);dot(x-7,a-4,11,7,peach)
      for k=1,8 do dot(x+r(-12,7),a+r(-6,4),2,1,ledge) end
     else
      local w=r(3,19)
      poly(rock,{x-17,y},{x-10,a},{x+w,a-4},{x+17,y})
      if snow and j==2 then dot(x,y-2,17,7,deep) end
      poly(snow and path or ledge,{x-17,y},{x-10,a},{x+w,a-4},{x+2,a+4},{x-10,a+6})
      line(x-10,a,x+w-1,a-4,snow and sun or lip)
      box(x-6,a+2,w//2+2,1,snow and hill or rock)
     end
    elseif name=='coral' then
     if column%36==12 and r(1,3)~=1 then coral(x,y,h,r(-1,1)) end
    else
     if column%72==12 and name~='grass' then fern(x,y,h) else tuft(x,y,h,moss,reed) end
     if r(1,4)==1 then
      line(x,y,x-5,y-h,shoot)
      dot(x-5,y-h,4,5,flower);dot(x-6,y-h-2,2,2,sun)
     end
    end
   end
  end
 end
 s:duration(i,1200);s:tag(name,i,i)
end
return s
