-- From the violet woods to the floating meadows. Native 640x360 stages.
-- Keep x=195..450 just above the path quiet for the fight.
local palette=require('palette')
local stations={
 -- sky, cloud, sun, far, near, mist, dew, deep, ledge, shadow, path, leaf, reed, flower
 {'beadjack','8096dc f7bfcd fff2ae d49ecc 9063ad f0b5b4 fddba0 593673 995266 48234f e39760 3d6575 8bb252 f4a53a'},
 {'puffmantle','ffc489 ffdc9a fff9cb d09191 a86793 f9c694 ffe7a2 6c396a 98536b 4a2755 f0ae57 704a7a b06192 ffffab'},
 {'duskfan','424781 c078ae ffc588 8169ac 554989 9c94cc eabed7 392c67 664574 271b48 c07883 305474 42ad9b 8efcef'},
 {'silk-vanehoof','62b0d1 ffd498 ffffd4 95c8bf 75a595 cfdda5 fff7be 30586b 955746 513042 fbbd69 6b9045 c6d965 fdf6b9'},
 {'rime-mudspring','78b7e0 fdd9da fff9e7 a6c9e6 668cb4 7bc8d8 ddfdff 355977 696799 312c54 bdeefa 287b85 95d8ff feae77'},
 {'terrace-pennantback','53abc1 ffe3bd fff6cd 9fc7bf 6390a1 b7d9bb ffffb9 254962 975550 4a2d49 f2b454 438047 a7ce47 fd834a'},
 {'crag-podskip','8eb4d5 ffce99 fffff3 9fadb8 748c91 ead599 fffad1 414e5d a46443 513437 f6c257 927342 efd053 eb661f'},
 {'scree-sodwheel','ef9874 ffd588 fff5bd c6858c 975672 e4a782 ffd6a4 532f53 934a49 422839 e49c68 526155 8a9936 f46652'},
 {'belltusk','75c2bb f9dfa5 fffdd2 92c9a9 4a988f 93d3b6 cdffee 285778 736160 303450 fab259 387963 89c952 ffe65d'},
 {'tetherkite','6277bf f69d9d fff1ac b784ab 785d90 e4b7c3 ffd9ad 4a3a6e 814964 352348 e99963 635471 a37380 f9b152'}
}
local function colors(row)
 local set={}
 for hex in row[2]:gmatch('%x+') do set[#set+1]=hex end
 return set
end
for _,row in ipairs(stations) do
 for _,hex in ipairs(colors(row)) do palette[#palette+1]={hex,'#'..hex} end
end
local s=px.sprite{w=640,h=360,palette=palette}
for i,row in ipairs(stations) do
 local sky,cloud,sun,far,near,mist,dew,deep,ledge,shade,path,leaf,reed,flower=table.unpack(colors(row))
 local c=s:cel('shelves',i)
 local seed=i*5021
 local function r(a,b) seed=seed*16807%2147483647;return a+seed%(b-a+1) end
 local function box(x,y,w,h,t) c:fill(x,y,w,h,t) end
 local function dot(x,y,w,h,t) c:ellipse(x,y,w,h,t,true) end
 local function line(x,y,u,v,t) c:line(x,y,u,v,t) end
 local function poly(t,...) c:poly({...},t) end
 local function grove(x,y,w,t)
  for n=1,16 do dot(x+r(-w,w),y+r(-5,5),r(5,17),r(3,14),t) end
 end
 local function island(x,y,w,face,lip)
  local h=w*2//3
  poly(face,{x-w,y},{x+w,y-2},{x+w//2,y+h//2},{x-w//5,y+h},{x-w*2//3,y+h//2})
  poly(near,{x-w,y},{x-w//3,y+1},{x-w//5,y+h},{x-w*2//3,y+h//2})
  for j=1,w//4 do
   local u=x+r(-w,w)
   box(u,y-r(1,4),5,r(6,11),lip)
  end
  box(x-w,y-2,2*w,4,lip)
  for j=1,7 do
   local a,b=x+r(-w,w),y+r(h,h+24)
   poly(face,{a,b},{a+r(5,9),b-3},{a+3,b+r(3,8)})
  end
 end
 box(0,0,640,360,sky)
 local sx=({245,148,355,470,423,170,488,312,301,145})[i]
 dot(sx,70,42,42,cloud);dot(sx,70,35,35,sun)
 for j=1,2 do
  local t=j==1 and cloud or sun
  local y=70+j*38
  for x=0,649,52 do grove(x,y-r(0,25),44,t) end
  box(0,y-9,640,148,t)
 end
 for k=1,24 do
  local x,y=r(-16,608),r(16,129)
  box(x,y,r(26,98),r(1,3),sun);box(x-12,y+4,36,1,sun)
 end
 for layer=1,2 do
  local tint=layer==1 and far or near
  for x=-30,710,83 do
   local y=r(87,148)+layer*24
   if i<=3 then
    local u=x+r(-32,32)
    local height=r(75,125)
    local bend=r(-36,37)
    poly(tint,{u-13,220},{u-6+bend,height},{u-12,0},{u+31,0},{u+7+bend,height},{u+6,195},{u+28,222})
    local d=r(0,1)*2-1
    poly(tint,{u+bend,height+21},{u+bend,height-8},{u+bend+d*52,height-39},{u+bend+d*28,height-6})
    for j=0,3 do grove(u+bend+d*52,height-44-j*21,35,tint) end
    for j=0,6 do
     local a=u+bend+d*52+r(-24,24)
     box(a,height-55,1,r(27,65),tint)
    end
   elseif i==4 then
    dot(x,y+80,142,87,tint)
   elseif i==5 then
    y=y-42
    poly(tint,{x-114,245},{x,y},{x+92,245})
    poly(layer==1 and dew or far,{x-60,y+68},{x,y},{x+21,y+35},{x+3,y+19},{x+1,y+36},{x-22,y+29})
   else
    box(x-49,y,100,148,tint)
    for k=1,4 do box(x+r(-63,22),y-r(4,22),r(22,58),86,tint) end
    box(x-40,y-24,69,3,layer==1 and cloud or far)
   end
  end
 end
 box(0,203,640,63,mist)
 for x=0,660,37 do grove(x,206,23,mist) end
 for j=1,99 do
  local x,y=r(-20,638),r(200,265)
  box(x,y,r(2,34),1,j%3==0 and dew or far)
 end
 if i<=3 then
  for _,x in ipairs({-4,120,500,630}) do
   local y=r(58,162)
   poly(deep,{x-25,0},{x+30,0},{x+15,179},{x+38,239},{x+88,266},{x-72,266},{x-25,210})
   poly(near,{x-20,0},{x-3,0},{x-15,210},{x-53,266},{x-27,183})
   for _,d in ipairs({1,-1}) do
    poly(deep,{x,y+55},{x,y+16},{x+d*100,y-14},{x+d*78,y+7})
    grove(x+d*88,y-12,31,near);grove(x+d*79,y-21,28,far)
   end
   for k=1,22 do box(x+r(-15,9),r(1,195),2,r(8,38),near) end
   grove(x,247,57,leaf);grove(x,237,38,reed)
  end
  for x=4,640,16 do
   local y=r(0,34)
   grove(x,y,30,deep)
   grove(x,y+21,28,near)
   local u=x+r(0,14)
   for k=1,r(3,10) do
    line(u,y+k*7,u+1,y+k*7+7,near)
    dot(u+(k%2==1 and 2 or -2),y+k*7,3,2,far)
   end
  end
  for j=1,102 do
   local x,y=r(2,638),r(4,246)
   dot(x,y,r(1,2),1,sun)
  end
 elseif i==4 then
  for _,x in ipairs({53,176,508}) do
   box(x,92,5,183,deep);box(x+1,92,2,172,path)
   poly(dew,{x+4,103},{x+71,135},{x+115,143},{x+45,157},{x+4,142})
   poly(cloud,{x+4,125},{x+71,145},{x+45,157},{x+4,142})
   box(x-3,103,10,5,ledge)
  end
 elseif i==5 then
  for _,x in ipairs({20,142,524,610}) do
   local y=r(136,189)
   box(x-18,y,44,130,deep);box(x-22,y,51,13,dew)
   for k=1,12 do box(x+r(-18,20),y,3,r(8,40),dew) end
   for k=1,4 do
    local h=y-k*10
    poly(leaf,{x-22,h},{x,h-41},{x+22,h})
   end
  end
 else
  for j=0,4 do island(53+128*j,r(21,101),r(13,36),near,far) end
  for _,x in ipairs({113,539}) do
   local y=r(84,131)
   island(x,y,r(61,74),deep,leaf)
   if i==9 then
    box(x-16,y,27,161,mist)
    for k=1,10 do box(x+r(-16,8),y,2,r(105,155),dew) end
    grove(x,249,41,dew)
   elseif i==8 or i==10 then
    box(x,y-57,5,57,shade);box(x-2,y-58,53,4,deep)
    line(x,y-34,x+32,y-55,deep);line(x+44,y-54,x+44,y-14,shade)
    box(x+38,y-17,12,10,ledge)
    box(x+2,y-70,24,8,flower)
   else grove(x-23,y-8,20,reed) end
  end
 end
 local function grass(x,y,h)
  for j=-4,4 do
   local a=x+j*3+(i>=4 and -8 or 0)
   local b=y-r(h//3,h)
   poly(leaf,{x-4,y},{a,b},{x+3,y});line(a,b,x,y,reed)
   if j%3==0 then dot(a,b,2,4,flower);box(a-1,b-4,2,2,sun) end
  end
 end
 box(0,266,640,94,shade)
 for y=266,359,20 do
  for x=-61,656,64 do
   local a=x+r(-5,7)
   poly(ledge,{a,y+4},{a+58,y},{a+62,y+11},{a+37,y+19},{a+6,y+16})
   box(a+8,y+5,r(4,28),2,near)
   for j=1,4 do box(a+r(7,42),y+r(8,15),r(4,10),1,shade) end
  end
 end
 box(0,266,640,9,path);box(0,266,640,2,sun)
 for j=1,180 do box(r(0,641),r(269,274),r(2,7),1,j%2==1 and dew or ledge) end
 for x=-8,654,14 do
  if i==5 then
   poly(path,{x,275},{x+7,277+r(4,20)},{x+13,275})
  else
   dot(x,278,12,6,leaf);dot(x-3,275,9,4,reed)
  end
  if math.abs(x-320)>197 then grass(x,266,r(26,79)) end
 end
 for x=-10,648,14 do grass(x,360,r(14,32)+math.max(0,math.abs(x-320)-210)//4) end
 s:duration(i,1200);s:tag(row[1],i,i)
end
return s
