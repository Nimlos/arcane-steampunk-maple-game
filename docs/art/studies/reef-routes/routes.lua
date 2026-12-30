-- Reef shallows, N15. Five side-on field studies at 640 x 360.
-- A line of surf beyond the protected pools. Keep the tread at y=266.
local palette=require('palette')
local views={
 -- name, sun, horizon, zenith, haze, sun, cloud shadow, island, cut,
 -- lagoon, glint, ink, rock, sand, leaf, tip, bloom
 {'dusk',167,100,144,'705097 ffa257 fff9b0 bf6683 7f537a 734d89 edaaa2 ffd888 382443 a65b65 ffbd77 953f64 fc7c77 ffcb59'},
 {'channel',218,49,131,'167ac7 9af6f3 ffffd9 82d4ea 3a8c94 0c6493 64decd e2ffeb 23314b a78270 ffe1a2 08715b b9e636 f9a43c'},
 {'nursery',115,58,117,'4780cd ffd5ad ffffe2 accee2 538aab 2569a3 77ded9 eaffff 352a54 b97571 ffda9d cf4065 ff9a85 fff1ac'},
 {'markers',246,53,143,'2a5caa ffe1b4 ffffd5 91bde1 426698 184c91 74c8d8 ddfaff 1d264e 82788a ffd096 206176 70be92 f57736'},
 {'breaker',189,49,128,'3c5180 ffd78a fffedc 66678d 465b81 17466e 70c9cf f3ffff 222642 90788a ffe1a2 224567 5ca894 ff9754'},
}
local function mix(a,b,k)
 local result=''
 for j=1,5,2 do
  local u,v=tonumber(a:sub(j,j+1),16),tonumber(b:sub(j,j+1),16)
  result=result..('%02x'):format((u*(100-k)+v*k)//100)
 end
 return result
end
for _,view in ipairs(views) do
 local p={}
 for hex in view[5]:gmatch('%x+') do p[#p+1]=hex end
 local sky,haze,sun,cloud,isle,sea,water,foam,ink,rock,sand,leaf,tip=table.unpack(p)
 for _,hex in ipairs({mix(haze,sun,45),mix(cloud,sun,48),mix(isle,haze,53),
       mix(sea,water,36),mix(sea,water,70),mix(water,foam,30),mix(water,foam,61),
       mix(ink,rock,49),mix(rock,sand,51),mix(sand,sun,52),mix(ink,leaf,59),
       mix(leaf,tip,54)}) do p[#p+1]=hex end
 for j=0,10 do
  local hue=mix(sky,haze,j*10)
  p[#p+1]=hue
  p[#p+1]=mix(hue,sun,22)
 end
 for _,hex in ipairs(p) do palette[#palette+1]={hex,'#'..hex} end
 view[5]=p
end
local s=px.sprite{w=640,h=360,palette=palette}
for index,view in ipairs(views) do
 local name,sx,sy,horizon,p=table.unpack(view)
 local sky,haze,sun,cloud,isle,sea,water,foam,ink,rock,sand,leaf,tip,bloom,
  gold,pearl,mist,tide,shoal,ripple,glint,shade,lip,light,root,shoot=table.unpack(p)
 local c=s:cel('reef',index)
 local seed=2381*index
 local function r(a,b) seed=seed*16807%2147483647;return a+seed%(b-a+1) end
 local function box(x,y,w,h,t) c:fill(x,y,w,h,t) end
 local function oval(x,y,w,h,t) c:ellipse(x,y,w,h,t,true) end
 local function line(x,y,u,v,t) c:line(x,y,u,v,t) end
 local function poly(t,...) c:poly({...},t) end
 local function spark(x,y,t)
  box(x-2,y,5,1,t);box(x,y-2,1,5,t)
 end
 local function bank(x,y,w,h,top,face,base)
  -- Draw a complete scalloped edge first, then its cooler underside.
  local lobes={}
  for k=-5,5 do
   local a=x+w*k//5
   local b=h*(6-math.abs(k))//6
   local size=r(b//2,b)+1
   lobes[#lobes+1]={a,y-size//2,r(w//7,w//3),size}
  end
  for j,t in ipairs({top,face,base}) do
   for _,lobe in ipairs(lobes) do
    local a,b,u,v=table.unpack(lobe)
    local f=j==1 and 0 or j==2 and 4 or v*3//4
    local height=j==3 and math.max(3,v//2) or v
    oval(a+2*j,b+f-(v-height),u,height,t)
   end
  end
  for j=1,10 do
   local a,b=x+r(-w,w),y+r(-5,9)
   box(a,b,r(15,62),2,base);box(a-9,b+3,r(4,16),1,base)
  end
 end
 local function skyway()
  for j=0,10 do
   local y=j*12
   local t=p[27+j*2]
   box(0,y,640,12,t)
   for k=1,14 do box(r(-30,620),y-r(1,3),r(15,80),r(1,3),t) end
   if name=='dusk' or name=='breaker' then
    for _,angle in ipairs({-21,-16,-7,4,11,15,32}) do
     for v=y,y+11 do
      local dist=math.abs(sy-v)+8
      box(sx+(v-sy)*angle//10,v,dist*(angle%4+1)//10+1,1,p[28+j*2])
     end
    end
   end
  end
  box(0,132,640,28,haze)
  local d=name=='dusk' and 34 or 22
  oval(sx,sy,d+8,d+8,haze);oval(sx,sy,d+3,d+3,gold);oval(sx,sy,d,d,sun)
  for j=1,25 do
   local x,y=r(-55,620),r(9,115)
   local t=j%3==0 and sun or pearl
   box(x,y,r(28,92),1,t);box(x+18,y-2,r(8,41),2,t);box(x-9,y+3,17,1,t)
  end
  for x=-10,690,120 do bank(x,r(114,135),68,r(11,24),gold,pearl,cloud) end
  if name=='breaker' then
   bank(500,28,197,72,pearl,cloud,sky)
   bank(9,15,98,48,gold,cloud,sky)
   for j=1,19 do
    local x=r(403,710)
    line(x,52,x-28,r(97,130),pearl)
   end
  elseif name=='dusk' then
   bank(521,71,120,54,sun,haze,cloud);bank(-9,100,65,41,gold,haze,cloud)
  else
   local x=name=='channel' and 516 or name=='nursery' and 302 or 77
   bank(x,85,124,54,sun,gold,pearl)
   bank(x+95,103,84,29,sun,gold,pearl)
  end
 end
 local function island(x,y,w,h,t)
  poly(t,{x-w,y},{x-w//2,y-h//2},{x-w//3,y-h//2},{x-w//4,y-h},
    {x+w//6,y-h+2},{x+w//4,y-h//3},{x+w//2,y-h//3},{x+w,y})
  for a=-w//2,w//2,6 do
   local v=y-h//3-r(0,3)
   if math.abs(a)<w//4 then v=y-h end
   oval(x+a,v,r(3,10),r(1,5),t)
  end
  poly(mist,{x-w,y},{x-w//2,y-h//2},{x-w//3,y-h//2},{x-w//4,y-h},
    {x-w//5,y-h+2},{x-w//4,y-h//4})
  box(x-w,y,w*2,2,haze)
 end
 local function surf(a,b,y)
  for x=a,b,11 do
   local h=r(2,6)
   oval(x,y,15,h,glint)
   for j=1,5 do oval(x+r(-6,7),y-h+r(-2,3),r(2,6),r(1,3),foam) end
   box(x,y+r(2,6),r(8,23),1,foam)
  end
 end
 local function pools()
  -- The open sea gives way to a deeper cut and then a still pool.
  local width=name=='markers' and 48 or 24
  local edge=horizon+width
  box(0,horizon,640,266-horizon,sea)
  for j,t in ipairs({tide,shoal,water}) do
   local y=edge+10*(j-1)
   box(0,y,640,266-y,t)
   for k=1,27 do oval(r(0,640),y,r(17,89),r(1,6),t) end
  end
  for j=1,215 do
   local x,y=r(-21,639),r(horizon+2,265)
   local t=y<edge and tide or y<edge+10 and shoal or y<edge+20 and water or ripple
   box(x,y,r(4,35),1,t)
   if j%4==0 then box(x+9,y-2,8,1,t) end
  end
  for j=1,96 do
   local y=r(horizon+1,264)
   local w=10+(y-horizon)//3
   box(sx+r(-w,w)-8,y,r(3,22),1,j%3==0 and sun or glint)
  end
  for j=1,12 do spark(sx+r(-39,38),r(horizon+7,251),sun) end
  if name=='markers' then surf(0,185,horizon+6);surf(437,639,horizon+6)
  else surf(0,639,horizon+5) end
 end
 local function spar(x,y)
  local red=bloom
  box(x-3,y-59,7,60,isle)
  for j=0,5 do
   box(x-2,y-57+j*9,4,9,j%2==0 and red or light)
   box(x-2,y-57+j*9,1,9,j%2==0 and sand or sun)
  end
  poly(isle,{x-9,y-54},{x,y-74},{x+10,y-54})
  poly(red,{x-7,y-56},{x,y-72},{x+7,y-56})
  line(x-6,y-57,x,y-70,sand)
  box(x-8,y-51,17,2,isle);box(x-5,y-3,11,4,isle)
  oval(x,y+1,14,2,foam)
  for j=1,8 do box(x+r(-5,0),y+3*j,r(4,11),1,j%2==0 and lip or glint) end
 end
 local function curl(x,y,d,h)
  -- An overhanging lip folds back around a dark hollow.
  local function at(u,v) return {x+d*u*h//100,y-v*h//100} end
  poly(sea,at(-116,0),at(-97,36),at(-58,73),at(-27,88),at(10,95),
    at(42,83),at(55,64),at(59,38),at(44,55),at(20,54),at(6,43),
    at(4,24),at(22,9),at(79,0))
  poly(tide,at(-116,0),at(-97,36),at(-58,73),at(-27,88),at(10,95),
    at(42,83),at(55,64),at(29,69),at(3,59),at(-15,36),at(-16,14),
    at(-11,7),at(-24,17),at(-23,39),at(-45,0))
  poly(shoal,at(-113,0),at(-101,36),at(-58,73),at(-27,88),at(10,96),
    at(42,83),at(49,72),at(17,81),at(-16,71),at(-36,51),at(-58,12),
    at(-45,54),at(-69,34),at(-102,0))
  poly(foam,at(-110,38),at(-57,80),at(-15,100),at(12,98),at(45,86),
    at(56,73),at(61,41),at(48,52),at(38,70),at(15,84),at(-25,79),at(-75,55))
  for j=1,3 do
   local q=-102+j*10
   c:path({at(q,19),at(q+14,39),at(q+34,57),at(q+47,63)},glint)
  end
  for j=-100,53 do
   local u,v=table.unpack(at(j,96-(j+2)^2//161))
   local size=r(2,6)
   oval(u,v,size+2,size,foam)
   oval(u-d*r(0,15),v-r(4,18),r(1,3),r(1,2),foam)
  end
  for k=1,38 do
   local a=x+d*r(h//2,4*h//5)
   local b=y-r(1,h//6)
   oval(a,b,r(3,10),r(2,7),glint)
   oval(a-2,b-2,r(3,8),r(2,5),foam)
  end
  surf(x-h,x+h,y-2)
 end
 local function grass(x,y,h,t,u)
  -- Blades drift together at their tips.
  for j=-4,4 do
   local a=x+j*h//7
   local b=y-r(h//2,h)
   local k=(x+a)//2-r(2,7)
   local m=(y+b)//2
   poly(t,{x-3,y},{k-2,m},{a+4,b},{a+2,b+8},{k+3,m},{x+3,y})
   if j%2==0 then line(k-2,m,a+4,b,u) end
  end
 end
 local function kelp(x,y,h)
  for j=0,h do
   local a=x+math.floor(7*math.sin(j/14))
   box(a-1,y-j,3,1,leaf)
   if j%9==2 then
    local d=j%2==1 and 1 or -1
    local w=r(9,18)
    local v=y-j
    poly(leaf,{a,v+2},{a+d*4,v-8},{a+d*w,v-13},{a+d*(w+4),v-19},
         {a+d*w,v-5},{a+d*7,v-2})
    poly(shoot,{a,v},{a+d*4,v-8},{a+d*w,v-13},{a+d*(w+4),v-19},{a+d*(w-4),v-7})
    line(a+d*4,v-8,a+d*w,v-13,tip)
    oval(a,v,2,2,bloom);box(a-1,v-1,2,1,sun)
   end
  end
 end
 local function coral(x,y,h,d)
  local function branch(a,b,u,v,w)
   for j=-w,w do
    local t=j==-w and tip or j<w-1 and leaf or root
    c:path({{a+j,b},{u+j,v+9},{u+j,v}},t)
   end
   oval(u,v,w,w+2,shoot);oval(u-1,v-2,w-1,2,tip)
   box(u-2,v-w,3,1,bloom)
  end
  branch(x,y,x+d*7,y-h,5)
  for j=1,5 do
   local a,b=x+d*j,y-h*j//7
   local q=j%2==1 and 1 or -1
   local u,v=a+q*r(12,28),b-r(16,26)
   branch(a,b,u,v,3)
   branch(u,v+9,u+q*9,v-r(1,11),2)
   branch(u-q*6,v+14,u-q*7,v+r(-3,4),2)
  end
 end
 local function fry(x,y,d)
  poly(glint,{x-d*3,y},{x-d*8,y-3},{x-d*7,y},{x-d*8,y+3})
  oval(x,y,5,2,ripple);box(x-3,y-2,7,1,foam)
  box(x-1,y+1,4,1,gold);box(x+2*d,y-1,2,2,tide)
 end
 local function rim(x,y,w,h)
  -- Sheltered reef edges catch a little foam at the base.
  oval(x,y,w+13,3,glint)
  oval(x,y-2,w,4,shoal)
  poly(tide,{x-w,y},{x-w+8,y-h},{x+w-12,y-h},{x+w,y})
  for j=1,18 do box(x+r(-w+11,w-9),y-h+1,r(2,7),r(2,h-1),shoal) end
  oval(x,y-h,w-8,5,sand);oval(x-3,y-h-2,w-10,4,light)
  for k=1,9 do
   local a=x+r(-w+18,w-19)
   oval(a,y-h-r(1,4),r(7,18),r(2,5),light)
   box(a-9,y-h,r(5,14),1,sand)
  end
  box(x-w+4,y-h,2*w-8,1,sun)
  if y<168 then
   -- Sand spits extend just clear of the tide.
   for j=1,3 do
    local a=x+r(-w//2,w//2)
    local v=y-h-r(7,11)
    poly(sand,{a-35,y-h-3},{a-4,v},{a+12,v-1},{a+39,y-h-3})
    line(a-35,y-h-3,a-4,v,sun)
   end
  end
  for j=1,6 do box(x+r(-w,w),y+r(0,6),r(7,29),1,foam) end
 end
 local function beds()
  for _,d in ipairs({1,-1}) do
   local edge=d==1 and 0 or 639
   local count=name=='breaker' and 1 or name=='markers' and 2 or 3
   for j=1,count do
    local x=edge+d*r(1,66)
    local y=252-(count-j)*33+r(-8,5)
    local w=r(59,89)
    local h=r(7,17)
    rim(x,y,w,h)
    local b=y-h-2
    if name=='nursery' then
     coral(x+r(-26,22),b,r(42,78),d)
     coral(x+d*43,b,r(21,36),-d)
    elseif name=='channel' then
     for k=-1,1 do kelp(x+35*k,b,r(24,78)) end
    elseif name=='dusk' then
     for k=1,10 do
      grass(x+r(-w+15,w-15),b,r(17,51),leaf,tip)
     end
     for k=1,6 do grass(x+r(-w+14,w-13),b,r(9,25),shoot,bloom) end
    else
     for k=1,7 do
      local a=x+r(-w+22,w-22)
      local u=b-r(9,32)
      poly(isle,{a-16,b+1},{a-8,u},{a+5,u-2},{a+12,b+1})
      poly(lip,{a-16,b+1},{a-8,u},{a+5,u-2},{a-3,u+5},{a-9,b-2})
      line(a-9,u,a+4,u-2,light)
     end
     for k=1,6 do grass(x+r(-w+19,w-17),b,r(6,19),leaf,shoot) end
    end
    if name=='nursery' then
     for k=1,4 do fry(edge+d*r(105,176),y-r(3,22),d) end
    end
   end
   for k=1,17 do spark(edge+d*r(6,147),r(157,260),foam) end
  end
 end
 local function shell(x,y)
  oval(x,y+2,7,5,ink);oval(x,y,6,5,lip)
  for k=-2,2 do line(x,y+4,x+k*3,y-5+math.abs(k),sand) end
  box(x-3,y-5,6,1,light);box(x-2,y+4,5,1,rock)
 end
 local function shelf()
  -- Undercut, porous limestone with shells in the seams.
  box(0,266,640,94,ink)
  for row=262,359,30 do
   local x=r(-83,-12)
   while x<640 do
    local w,h=r(38,112),r(27,41)
    local y=math.max(267,row+r(-3,4))
    poly(shade,{x,y},{x+w-10,y},{x+w,y+8},{x+w-8,y+h-4},
      {x+w//2,y+h-7},{x+9,y+h},{x+2,y+h-5})
    poly(rock,{x,y},{x+w-12,y},{x+w-7,y+6},{x+w//2,y+16},{x+12,y+15},
      {x+6,y+h-7},{x+3,y+h-4})
    poly(lip,{x,y},{x+w-12,y},{x+w-24,y+6},{x+14,y+8},{x+4,y+12})
    box(x+8,y+2,w//3,2,sand)
    for k=1,6 do
     local a=x+r(5,w-19)
     box(a,y+r(2,9),r(3,14),1,lip)
     box(a,y+r(13,20),r(4,12),2,rock)
    end
    for k=1,6 do
     local a,b=x+r(9,w-11),y+r(11,h-6)
     oval(a,b,r(1,5),r(1,2),shade);box(a-2,b,4,1,ink)
    end
    if w>59 and r(1,3)==1 then
     local a=x+r(15,w-22)
     shell(a,y+14);if r(1,2)==1 then shell(a+11,y+17) end
    end
    x=x+w
   end
  end
  for x=0,650,13 do
   local y=r(273,278)
   oval(x,y,14,6,lip);oval(x-2,y-2,13,5,sand)
   box(x-9,y+1,7,1,light)
  end
  box(0,266,640,8,sand);box(0,266,640,2,sun)
  for j=1,139 do box(r(0,639),r(269,274),r(2,10),1,j%3==0 and lip or light) end
  for x=-7,662,17 do
   local y=r(347,366)
   oval(x,y+9,19,14,ink)
   if x<117 or x>524 or r(1,4)==1 then
    grass(x,365,r(19,44),root,leaf)
    grass(x+10,368,r(15,35),root,leaf)
    if r(1,3)==1 then
     oval(x-2,y,4,4,bloom);box(x-4,y-2,4,2,light)
    end
   end
   grass(x,365,r(11,24),ink,root)
  end
 end
 skyway()
 if name=='dusk' then
  island(72,144,79,13,mist);island(564,144,148,34,isle)
 elseif name=='channel' then
  island(58,131,110,24,isle);island(429,131,119,17,mist);island(611,131,90,25,isle)
 elseif name=='nursery' then
  island(24,117,91,16,isle);island(510,117,137,19,mist)
 elseif name=='markers' then
  island(38,143,158,26,isle);island(578,143,79,13,mist)
 end
 pools()
 if name=='breaker' then
  curl(99,151,1,47);curl(470,153,-1,83)
 elseif name=='markers' then spar(450,164)
 elseif name=='channel' then rim(411,161,120,7)
 elseif name=='nursery' then rim(268,144,102,6)
 end
 beds()
 shelf()
 s:duration(index,1200);s:tag(name,index,index)
end
return s
