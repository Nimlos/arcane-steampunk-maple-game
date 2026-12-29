-- Boughkeeper • mist crossing, hanging from a branch whose top is y=14.
-- 104x88, anchor (52,81). Move the host by 2 px per gait pose in the
-- facing direction. Both patrol and pursuit advance 32 px per loop.
-- At each end of the route, stop at pose 1 and turn toward the other bank.
-- Left and right in turn tags denote the incoming facing. Hold defeat's last cel.
local colors=require("palette")
for _,pair in ipairs({
 {"plum","#392135"},{"copper","#a05232"},{"amber","#df873b"},{"gold","#ffc957"},{"sun","#fff6bb"},
 {"pine","#143d49"},{"jade","#1f7776"},{"mint","#53b789"},{"bud","#bbdf67"},
 {"mana","#38165f"},{"wave","#7531a6"},{"spark","#d799ff"}
}) do colors[#colors+1]=pair end
local s=px.sprite{w=104,h=88,palette=colors}
local ink="outline"
local function round(x)return math.floor(x+0.5)end

-- Draw in local coordinates for each articulated part. Lighting on the
-- elbows and specular glints stays upper left on both sides of the machine.
local c,ox,oy
local function origin(x,y) ox,oy=x,y end
local function p(col,...)
 local v,pts={...},{}
 for i=1,#v,2 do pts[#pts+1]={ox+v[i],oy+v[i+1]} end
 c:poly(pts,col)
end
local function r(col,x,y,w,h)c:fill(ox+x,oy+y,w,h,col)end
local function l(col,x,y,X,Y)c:line(ox+x,oy+y,ox+X,oy+Y,col)end
local function e(col,x,y,w,h)c:ellipse(ox+x,oy+y,w,h,col,true)end

local function pivot(x,y)
 e(ink,x,y,5,5)
 e("copper",x,y,4,4)
 e("gold",x-1,y-1,3,3)
 e("plum",x,y,2,2)
 r("amber",x-1,y-1,2,2)
 r("sun",x-2,y-3,2,1)
end

-- Linear slide: a square armoured cuff near the shoulder, a brass rod
-- running in it. The shoulder, elbow and hanging hook have separate pins.
local function piston(ax,ay,bx,by)
 local dx,dy=bx-ax,by-ay
 local length=math.sqrt(dx*dx+dy*dy)
 local nx,ny=-dy/length,dx/length
 if nx+ny>0 then nx,ny=-nx,-ny end
 local function pin(t,w)
  return {round(ax+dx*t+nx*w),round(ay+dy*t+ny*w)}
 end
 local function band(col,t,u,w,v)
  c:poly({pin(t,w),pin(t,v),pin(u,v),pin(u,w)},col)
 end
 band(ink,0,1,-4,4)
 band("copper",0,1,-3,3)
 band("amber",0,1,0,3)
 band("gold",0,1,2,3)
 band(ink,0,0.49,-5,5)
 band("pine",0,0.42,-4,4)
 band("jade",0,0.4,2,3)
 band("gold",0.39,0.44,-3,4)
end

local function hook(x,y,side)
 origin(x,y)
 local function arc(col,...)
  local v={...}
  for i=1,#v,2 do v[i]=side*v[i] end
  p(col,table.unpack(v))
 end
 arc("plum",10,8,4,8,3,-2,-1,-1,-6,4,-5,-1,-3,-5,3,-5,7,-2)
 arc("copper",9,6,5,6,4,-2,0,-3,-5,1,-2,-5,3,-5,7,-1)
 arc("gold",7,1,5,0,3,-3,-1,-3,-5,1,-2,-5,3,-5,6,-2)
 l("sun",-2,-5,2,-5)
 l("sun",-5,-2,-3,-4)
 arc(ink,4,5,11,5,12,12,4,13)
 arc("plum",5,6,10,6,11,11,5,12)
 l("amber",6*side,7,9*side,10)
 l("gold",9*side,7,6*side,10)
 pivot(8*side,15)
end

-- The glass reflects a fixed highlight, while the purple surface continues
-- to tip after each weight transfer. A bubble rises during idle.
local function ballast(x,y,slope,bubble)
 origin(x-14,y-45)
 r(ink,9,32,10,8)
 r("gold",10,33,8,3)
 e("plum",14,33,2,2)
 r("amber",13,32,2,2)
 e(ink,14,45,10,11)
 e("jade",14,45,9,10)
 e("rune_l",13,44,8,9)
 e("pine",14,45,8,9)
 e("mana",14,46,8,8)
 local a,b=43+slope,43-slope
 p("jade",7,a,10,37,17,36,21,40,22,b,17,45,11,44)
 p("wave",6,a,11,44+slope,17,44,22,b,16,47,10,46)
 l("spark",7,a,12,44+slope)
 if bubble then r("spark",15,bubble,1,1) end
 l("rune_l",7,42,10,38)
 r("sun",7,43,2,3)
 l("spark",16,52,19,50)
 r("plum",10,54,9,3)
 r("amber",10,54,7,2)
 r("gold",10,54,3,2)
end

local function chassis(x,y)
 origin(x-43,y-41)
 e(ink,43,41,20,12)
 e("pine",43,41,19,11)
 e("jade",43,37,17,7)
 p("mint",30,33,36,30,49,30,54,33,38,32)
 for i=0,3 do l("pine",40+i*3,33,39+i*3,37)end
 l("brass",34,39,52,39)
 l("gold",40,47,49,41)
 for i=0,2 do
  l("amber",42+2*i,45-i,42+2*i,43-i)
  l("brass_l",45+2*i,45-i,47+2*i,45-i)
 end
 pivot(31,39)
 pivot(56,39)
end

-- Strike only. Two 15 px blades pivot around the same pin. The outside
-- edges are bevelled, the cutting edges meet along the centre line.
local function cuttingBlade(angle,side)
 local theta=math.rad(angle)
 local ux,uy=math.cos(theta),math.sin(theta)
 local function point(length,width)
  return {ox+78+round(length*ux-side*width*uy),
          oy+50+round(length*uy+side*width*ux)}
 end
 local tip=point(15,0)
 c:poly({point(0,0),point(1,4),point(7,3),point(12,2),tip},ink)
 c:poly({point(1,0),point(2,3),point(8,2),point(12,1),tip},
        side<0 and "iron_l" or "iron")
 c:path({point(3,0),point(10,0),tip},side<0 and "sun" or "linen_l")
end

local function surveyor(x,y,open,eye,droop,turn,cut)
 origin(x-70,y-42)
 local f=turn or 0
 p("plum",55+f,35,62,31,74,31,81,39,80,48,74,53,64,53,57+f,48)
 e(ink,70,42,10,10)
 e("pants_d",69,44,9,7)
 e("copper",73-f,43,5,5)
 e(ink,73-f,43,4,4)
 if cut and cut.flash>0 then
  e("copper",73,43,4,4)
  e("amber",73,43,3,3)
  e("gold",74,43,2,2)
  r("sun",73,42,2,2)
  if cut.flash==2 then
   l("gold",72,43,82,43)
   l("sun",70,43,79,43)
   l("sun",74,40,74,46)
  end
 elseif eye>0 then
  e("rune",73-f,43,3,eye)
  e("rune_l",74-f,42,2,math.min(eye,2))
  r("sun",73-f,41,2,1)
 elseif eye==0 then
  l("rune",71-f,43,75-f,43)
 else
  e("iron_d",73-f,43,3,3)
  l("iron",71-f,42,73-f,41)
 end
 p("copper",58,40,59,34,65,29,73,29,78,32,82,39,71,38)
 p("amber",58,38,60,33,65,29,72,29,77,32,79,36)
 p("gold",59,36,64,30,71,29,75,31,66,32)
 l("sun",63,31,67,29)
 l("gold",58,39,82,37)
 r("plum",61,40,3,7)
 r("amber",61,40,2,5)
 p("pine",61,31,65,27,73,29,69,32)
 l("bud",62,29,66,27)
 r("mint",67,28,3,2)
 local h=50-open+droop
 local j=50+open+droop
 if cut then
  cuttingBlade(cut.angle+open,1)
  cuttingBlade(cut.angle-open,-1)
 elseif f<3 then
  p(ink,77,47,86-2*f,h,92-5*f,h-3,90-4*f,h+1,83-2*f,50,78,51)
  p("iron_l",78,47,86-2*f,h,91-5*f,h-2,89-4*f,h+1,82-2*f,49)
  p("iron",77,49,85-2*f,j,91-5*f,j-1,86-3*f,j+2,77,54)
  l("linen_l",80,51,86-3*f,j)
 else
  p("iron_l",66,51,69,49,73,50,71,54,69,54)
 end
 e("plum",78-2*f,50,3,3)
 e("gold",77-2*f,49,2,2)
end

local function basket(x,y,dx,dy,flick)
 origin(x+dx-45,y+dy-41)
 p("plum",26,58,27,64,32,71,38,73,54,73,61,70,65,61,64,58)
 p("copper",28,60,31,68,37,71,55,71,61,67,63,60)
 p("amber",29,61,32,68,39,70,49,70,53,61)
 for v=63,69,3 do l("leather",31,v,60,v) end
 for i=0,4 do
  local u=32+6*i
  l("plum",u,62,u+1,70)
  l(i<3 and "gold" or "amber",u+1,62,u+2,69)
 end
 -- Reeds and flowers trail the bucket. Keep the tie on the stalks.
 p("pine",24,51,39,48,53,46,61,58,32,59)
 p("mint",40,55,27+flick,56,22+flick,50,33,51)
 l("gold",38,55,33+flick,49)
 e("sun",33+flick,49,2,2)
 r("amber",33+flick,49,1,1)
 l("bud",42,57,55+flick,45)
 p("mint",43,53,45+flick,47,50+flick,44,48,51)
 p("bud",47,54,52+flick,49,59+flick,49,54,53)
 l("leather_l",35,57,50,50)
 l("brass_l",38,58,56+flick,51)
 p("plum",40,53,44,51,49,57,45,59)
 p("linen_l",41,53,43,52,48,57,46,58)
 for _,u in ipairs({32,57}) do
  for i,tone in ipairs({ink,"brass_d","gold",ink}) do
   l(tone,u+i-2-dx,43-dy,u+i-2,59)
  end
 end
 r(ink,25,58,41,5)
 r("amber",26,59,39,3)
 r("gold",26,59,35,1)
 r("sun",28,59,10,1)
 for _,u in ipairs({32,57}) do
  r("plum",u-2,57,5,11)
  r("copper",u-1,58,3,9)
  r("gold",u-1,58,3,4)
  r("sun",u-1,58,2,1)
  r("gold",u,65,1,1)
 end
end

-- From pose 1 to 9, the right hook stays put on the branch. From
-- 9 to 1, the left hook stays put. The released wrist must clear the
-- bark before reaching. Hook offsets include the host's 2 px/pose.
local reach={0,-2,-3,-1,5,12,16,18}
local lift={0,2,5,6,6,5,3,1}
local function grip(i)
 local j=(i-1)%8+1
 local free,up=reach[j],lift[j]
 local fixed=-2*(j-1)
 if i<=8 then return 28+free,14-up,76+fixed,14 end
 return 44+fixed,14,60+free,14-up
end

-- Pose fields: chassis x/y; basket lag and drop; sprig tip drift;
-- fluid slope; head dip; shear opening, lens aperture and tool droop.
local idle={
 {0,0,0,0,0,0,0,4,3}, {0,0,1,0,0,0,-1,4,3},
 {0,-1,1,1,0,1,-1,4,3}, {0,-1,2,0,0,1,-1,3,3},
 {0,-1,1,0,1,1,0,2,3}, {0,0,1,-1,1,0,0,2,3},
 {0,0,0,0,1,0,1,3,3}, {0,1,-1,-1,1,0,1,4,3},
 {0,1,-1,0,0,-1,0,4,1}, {0,1,-2,0,-1,-1,0,4,3},
 {0,0,-1,1,-1,-1,0,4,3}, {0,0,-1,0,0,0,0,4,3},
}
local gait={
 {0,0,0,0,0,0,0,4,3}, {1,1,-2,-1,1,-1,0,3,3},
 {2,0,-3,1,1,-2,1,3,3}, {2,-2,-3,1,0,-2,1,3,3},
 {1,-3,-2,1,-1,-1,1,4,3}, {0,-3,0,0,-2,0,0,5,3},
 {-1,-2,2,-1,-2,1,-1,5,3}, {-1,-1,3,-1,-1,2,-1,4,3},
 {0,0,2,0,1,1,0,4,3}, {1,1,1,-1,2,0,0,3,3},
 {1,0,-1,1,2,-1,1,3,3}, {0,-2,-2,1,1,-1,1,3,3},
 {-1,-3,-2,1,0,-1,1,4,3}, {-2,-3,-1,0,-1,0,0,5,3},
 {-2,-2,1,-1,-1,1,-1,5,3}, {-1,-1,1,-1,0,1,-1,4,3},
}
local turn={
 idle[1], {1,1,0,-1,0,1,1,3,3}, {1,2,2,-1,-1,2,1,2,3},
 {0,1,3,0,-1,2,0,1,3}, {0,-1,2,1,1,1,0,1,3},
 {0,-2,0,1,0,0,0,1,3},
 {0,-1,2,0,0,-1,0,1,3}, {0,0,3,-1,-1,0,0,2,3},
 {1,1,2,0,0,2,1,3,3}, {1,0,1,1,1,1,1,4,3}, idle[1],
}
local hurt={
 {-3,-2,4,2,0,-2,-1,2,0}, {-6,-3,8,2,2,-3,-2,1,0},
 {-5,-1,5,0,3,-2,0,1,1}, {-2,1,-1,-1,2,1,1,2,2},
 {1,2,-5,-1,0,3,1,3,3}, {1,1,-3,0,-2,1,0,4,3}, idle[1],
}
local defeat={
 hurt[1],hurt[2], {-4,-1,3,0,2,-1,0,1,2},
 {-1,3,-3,-2,1,2,2,1,0,2}, {0,5,-4,0,-1,2,4,1,-1,5},
 {0,4,-2,1,-2,1,5,1,1,6}, {0,3,1,1,-1,0,6,1,-1,7},
 {0,4,2,0,1,-1,6,1,-1,8}, {0,4,1,0,1,-1,6,1,-1,8},
 {0,4,0,0,0,0,6,1,-1,8},
}

local function draw(name,i,pose,left,cut)
 local dx,dy,lag,drop,flick,slope,dip,open,eye,droop=table.unpack(pose)
 local x,y=52+dx,47+dy
 local a,b,u,v=28,14,76,14
 if name=="patrol" or name=="pursuit" then a,b,u,v=grip(i) end
 piston(x-12,y-2,a-8,b+15)
 piston(x+13,y-2,u+8,v+15)
 hook(a,b,-1)
 hook(u,v,1)
 local angle=name=="turn" and math.min(i,12-i) or 1
 local retreat=({0,0,3,10,19,25})[angle]
 local pivoting=({0,0,0,1,2,3})[angle]
 local bubble=name=="idle" and i<8 and 52-i or nil
 c:fill(x-23,y,8,7,"plum")
 c:fill(x-23,y+1,8,4,"amber")
 c:fill(x-22,y+1,3,1,"sun")
 ballast(x-32+retreat,y+4,slope,bubble)
 chassis(x,y)
 basket(x,y,lag,drop,flick)
 local lean=name=="pursuit" and 1 or 0
 surveyor(x+23-retreat+lean,y+1+dip+lean,open,eye,droop or 0,pivoting,cut)
 c:outline(ink)
 if left then
  for row=0,87 do
   for col=1,51 do
    local tone=c:get(col,row)
    c:px(col,row,c:get(104-col,row))
    c:px(104-col,row,tone)
   end
  end
 end
end

local frame=0
for _,face in ipairs({"right","left"}) do
 for _,clip in ipairs({
  {"idle",idle,12}, {"patrol",gait,6}, {"turn",turn,3},
  {"pursuit",gait,3}, {"hurt",hurt,3}, {"defeat",defeat,6},
 }) do
  local tag,poses,ticks=table.unpack(clip)
  local start=frame+1
  for i,pose in ipairs(poses) do
   frame=frame+1
   c=s:cel("Boughkeeper",frame)
   local reverse=tag=="turn" and i>6
   draw(tag,i,pose,(face=="left")~=reverse)
   s:duration(frame,ticks*1000//60)
  end
  s:tag(tag.."_"..face,start,frame)
 end
end

-- Optional Pruning Strike draft. The two hooks remain planted throughout.
-- The first seven fields follow the original pose format above. Then:
-- half jaw spread (degrees), lens aperture, cutting axis (degrees), flash.
-- Only the snap is an attack. Ordinary idle tool motions remain harmless.
local pruning={
 -- 0–600 ms: pull up and back. The amber signal repeats at full spread.
 { 0, 0, 0, 0, 0, 0, 0,18,3,-4,2},
 {-1,-1, 1, 1, 0, 1,-1,24,3,-4,1},
 {-3,-3, 3, 1, 1, 2,-2,32,3, 0,1},
 {-5,-4, 3, 1, 1, 1,-2,42,3, 6,1},
 {-6,-5, 2, 0, 0, 0,-1,51,3,12,2},
 {-6,-5, 0, 0,-1,-1, 0,55,3,16,1},
 -- 600–750 ms: extend, let the basket and ballast trail behind.
 {-4,-4,-2,-1,-1,-2, 1,53,3,18,1},
 { 0,-1,-5,-2,-1,-3, 3,42,3,24,1},
 { 3, 3,-5,-3, 1,-3, 6,25,3,38,1},
 -- 750 ms: jaws shut. The weight catches up as the brake engages.
 { 7, 5,-6,-2, 2,-2, 7, 0,2,46,2},
 { 7, 5,-2,-1, 3, 0, 7, 0,2,46,1},
 { 6, 4, 2, 1, 2, 2, 6, 0,1,44,0},
 { 4, 3, 5, 1, 1, 3, 5, 0,2,40,0},
 { 2, 1, 6, 2, 0, 3, 4, 0,3,33,0},
 { 0,-1, 5, 2,-1, 2, 2, 0,3,25,0},
 {-1,-2, 3, 1,-2, 1, 1, 0,3,15,0},
 -- 1100 ms: soft latch. Release and settle in the original idle pose.
 {-1,-2, 0, 0,-2,-1, 0, 0,3, 6,0},
 { 0,-1,-2, 0,-1,-2, 0, 5,3, 1,0},
 { 0, 0,-1,-1, 1,-1, 0,12,3,-2,0},
 idle[1],
}
for _,face in ipairs({"right","left"}) do
 local start=frame+1
 for i,pose in ipairs(pruning) do
  frame=frame+1
  c=s:cel("Boughkeeper",frame)
  local cut=i<#pruning and {angle=pose[10],flash=pose[11]} or nil
  draw("pruning_strike",i,pose,face=="left",cut)
  local ticks=(i<=6 or i>=17) and 6 or 3
  s:duration(frame,ticks*1000//60)
 end
 s:tag("pruning_strike_"..face,start,frame)
end
return s
