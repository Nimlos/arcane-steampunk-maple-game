-- Basic melee: 640x360 orthographic storyboard, 48 px violet-coated adventurer.
-- Healthy frontier practice yard. Five key poses; hit above, identical whiff below.
-- All colors use the master palette. Study only: no skeleton or production changes.
local s = px.sprite{w=640,h=360,palette=require("palette")}
local c = s:layer("storyboard")

-- Compact hand-drawn 3x5 lettering, always at native pixel size.
local glyph = {
 A={"010","101","111","101","101"}, B={"110","101","110","101","110"},
 C={"011","100","100","100","011"}, D={"110","101","101","101","110"},
 E={"111","100","110","100","111"}, F={"111","100","110","100","100"},
 G={"011","100","101","101","011"}, H={"101","101","111","101","101"},
 I={"111","010","010","010","111"}, J={"001","001","001","101","010"},
 K={"101","101","110","101","101"}, L={"100","100","100","100","111"},
 M={"101","111","111","101","101"}, N={"101","111","111","111","101"},
 O={"010","101","101","101","010"}, P={"110","101","110","100","100"},
 Q={"010","101","101","111","011"}, R={"110","101","110","101","101"},
 S={"011","100","010","001","110"}, T={"111","010","010","010","010"},
 U={"101","101","101","101","111"}, V={"101","101","101","101","010"},
 W={"101","101","111","111","101"}, X={"101","101","010","101","101"},
 Y={"101","101","010","010","010"}, Z={"111","001","010","100","111"},
 ["0"]={"111","101","101","101","111"}, ["1"]={"010","110","010","010","111"},
 ["2"]={"110","001","010","100","111"}, ["3"]={"110","001","010","001","110"},
 ["4"]={"101","101","111","001","001"}, ["5"]={"111","100","110","001","110"},
 ["6"]={"011","100","111","101","111"}, ["7"]={"111","001","010","010","010"},
 ["8"]={"111","101","111","101","111"}, ["9"]={"111","101","111","001","110"},
 ["-"]={"000","000","111","000","000"}, ["/"]={"001","001","010","100","100"},
 ["."]={"000","000","000","000","010"}, [":"]={"000","010","000","010","000"},
 ["+"]={"000","010","111","010","000"}
}
local function text(x,y,str,col,scale)
 scale=scale or 1
 for i=1,#str do
  local g=glyph[str:sub(i,i)]
  if g then for yy,row in ipairs(g) do for xx=1,3 do
   if row:sub(xx,xx)=="1" then c:fill(x+(i-1)*4*scale+(xx-1)*scale,y+(yy-1)*scale,scale,scale,col) end
  end end end
 end
end
local function poly(points,col,x,y)
 local p={}; for _,v in ipairs(points) do p[#p+1]={v[1]+x,v[2]+y} end
 c:poly(p,col)
end
local function limb(x1,y1,x2,y2,r,col)
 -- Solid pixel bands avoid checkerboard shading on diagonal arms.
 local dx,dy=x2-x1,y2-y1; local n=math.max(math.abs(dx),math.abs(dy),1)
 for i=0,n do
  local x=math.floor(x1+dx*i/n+0.5); local y=math.floor(y1+dy*i/n+0.5)
  c:fill(x-r,y-r,r*2+1,r*2+1,col)
 end
end
local poses={
 {lean=0,drop=0,back=-5,front=6,elbow={6,-27},hand={12,-24},angle=48},
 {lean=-4,drop=3,back=-8,front=8,elbow={-10,-32},hand={-6,-44},angle=200},
 {lean=2,drop=1,back=-9,front=12,elbow={5,-30},hand={12,-40},angle=300},
 {lean=7,drop=3,back=-10,front=16,elbow={12,-27},hand={20,-25},angle=8},
 {lean=8,drop=4,back=-10,front=16,elbow={15,-27},hand={22,-29},angle=56},
 {lean=2,drop=1,back=-8,front=10,elbow={10,-25},hand={14,-23},angle=40},
 {lean=0,drop=0,back=-5,front=6,elbow={6,-27},hand={12,-24},angle=48},
}
local function sword(x,y,angle)
 local a=math.rad(angle); local ux,uy=math.cos(a),math.sin(a)
 local function point(u,v)
  return {math.floor(x+u*ux-v*uy+0.5),math.floor(y+u*uy+v*ux+0.5)}
 end
 local function blade(points,col)
  local q={}; for _,p in ipairs(points) do q[#q+1]=point(p[1],p[2]) end; c:poly(q,col)
 end
 blade({{-5,-2},{4,-2},{4,-5},{7,-5},{7,-3},{25,-3},{29,0},{25,3},{7,3},{7,5},{4,5},{4,2},{-5,2}},"outline")
 blade({{-4,-1},{4,-1},{4,1},{-4,1}},"leather")
 blade({{5,-4},{6,-4},{6,4},{5,4}},"brass")
 -- Select the lit edge in world space; illumination does not rotate with the wrist.
 local upperLit=ux-uy>=0
 blade({{7,-2},{24,-2},{27,0},{7,0}},upperLit and "iron_l" or "iron")
 blade({{7,1},{26,1},{24,2},{7,2}},upperLit and "iron" or "iron_l")
 local edge=upperLit and -1 or 1
 local p,q=point(8,edge),point(22,edge); c:line(p[1],p[2],q[1],q[2],"linen_l")
 local p=point(-4,0); c:px(p[1],p[2],"brass_l")
end
local function actor(x,y,index)
 local p=poses[index]; local a,b=p.lean,p.drop
 c:ellipse(x+2,y,16,2,"pants_d",true)
 -- Far arm and both articulated legs precede the coat.
 limb(x+a-3,y-31+b,x+a-10,y-20+b,2,"outline")
 limb(x+a-3,y-31+b,x+a-10,y-20+b,1,"coat_d")
 c:fill(x+a-11,y-20+b,3,3,"skin_d")
 for i,foot in ipairs({p.back,p.front}) do
  local hip=x+a+(i==1 and -3 or 3)
  limb(hip,y-18+b,x+foot,y-6,3,"outline")
  limb(hip,y-18+b,x+foot,y-6,2,i==1 and "pants_d" or "pants")
  c:fill(x+foot-3,y-6,10,6,"outline")
  c:fill(x+foot-2,y-5,5,3,"leather")
  c:fill(x+foot-2,y-5,4,1,"leather_l")
  c:fill(x+foot+3,y-3,3,2,"leather_d")
 end
 poly({{-5,-34},{5,-34},{7,-23},{9,-14},{2,-15},{0,-18},{-3,-14},{-9,-15},{-6,-24}},"outline",x+a,y+b)
 poly({{-4,-33},{4,-33},{5,-23},{7,-16},{2,-17},{0,-20},{-4,-16},{-7,-16},{-5,-24}},"coat",x+a,y+b)
 poly({{-4,-33},{1,-33},{0,-30},{-3,-29},{-4,-23},{-5,-19},{-6,-17},{-7,-17}},"coat_l",x+a,y+b)
 poly({{4,-30},{5,-23},{7,-16},{3,-17},{1,-23}},"coat_d",x+a,y+b)
 c:fill(x+a+2,y-31+b,2,9,"linen")
 c:fill(x+a-5,y-23+b,11,2,"leather_d")
 c:fill(x+a+2,y-23+b,2,2,"brass_l")
 -- Fixed profile head: 13 px including auburn hair, one eye, projecting nose.
 poly({{-6,-47},{2,-48},{6,-45},{7,-41},{9,-39},{7,-37},{5,-35},{0,-34},{-5,-36},{-7,-40}},"outline",x+a,y+b)
 poly({{-4,-44},{3,-45},{5,-43},{5,-40},{7,-39},{5,-38},{4,-36},{0,-35},{-3,-37}},"skin",x+a,y+b)
 c:fill(x+a-2,y-43+b,6,2,"skin_l")
 c:fill(x+a+4,y-41+b,1,2,"outline")
 c:fill(x+a+1,y-36+b,3,1,"skin_d")
 poly({{-5,-46},{2,-47},{5,-44},{1,-44},{-1,-41},{-4,-41},{-4,-37},{-6,-39},{-6,-43}},"hair",x+a,y+b)
 c:line(x+a-4,y-45+b,x+a+1,y-46+b,"hair_l")
 c:fill(x+a-4,y-40+b,2,2,"skin_d")
 -- Near shoulder, elbow and wrist remain connected in every pose.
 local ex,ey=x+p.elbow[1],y+p.elbow[2]; local hx,hy=x+p.hand[1],y+p.hand[2]
 limb(x+a+1,y-31+b,ex,ey,3,"outline")
 limb(ex,ey,hx-2,hy,2,"outline")
 limb(x+a+1,y-31+b,ex,ey,2,"coat")
 limb(ex,ey,hx-2,hy,1,"coat_l")
 c:fill(x+a-1,y-33+b,4,2,"coat_l")
 sword(hx,hy,p.angle)
 -- The hand overlays the grip, with the guard ahead of the knuckles.
 c:fill(hx-2,hy-2,5,5,"outline")
 c:fill(hx-1,hy-1,3,3,"skin")
 c:fill(hx-1,hy-1,2,1,"skin_l")
end
local function dummy(x,y,recoil)
 local r=recoil or 0
 c:ellipse(x,y,13,2,"pants_d",true)
 c:fill(x-3,y-18,6,17,"outline"); c:fill(x-2,y-17,2,15,"iron")
 c:fill(x-10,y-3,21,3,"outline"); c:fill(x-8,y-2,17,1,"brass")
 poly({{-12,-31},{-7,-35},{6,-35},{11,-30},{10,-18},{5,-14},{-7,-16},{-12,-21}},"outline",x+r,y)
 poly({{-11,-30},{-6,-34},{5,-34},{10,-29},{9,-19},{4,-15},{-6,-17},{-11,-22}},"brass_d",x+r,y)
 poly({{-10,-30},{-5,-33},{4,-33},{7,-30},{-6,-29},{-8,-23},{-10,-24}},"brass",x+r,y)
 c:line(x+r-7,y-32,x+r+3,y-32,"brass_l")
 -- Clear upright reservoir: dark-purple liquid with a curved meniscus and glint.
 c:fill(x+r-4,y-29,9,13,"outline")
 c:fill(x+r-3,y-28,7,11,"iron_l")
 c:fill(x+r-2,y-27,5,9,"pants_d")
 poly({{-2,-23},{0,-22},{2,-23},{2,-18},{-2,-18}},"coat_d",x+r,y)
 c:line(x+r-1,y-22,x+r+1,y-22,"coat_l")
 c:fill(x+r-3,y-27,1,6,"linen_l")
 c:line(x+r-5,y-30,x+r+5,y-30,"brass")
 c:line(x+r-5,y-16,x+r+5,y-16,"brass")
 c:fill(x+r+6,y-25,3,4,"iron_d")
 c:px(x+r+7,y-24,"brass_l")
end
local function effects(x,y,index,hit)
 if index==3 then
  c:path({{x-8,y-54},{x+3,y-56},{x+15,y-52},{x+27,y-43}},"linen")
  c:path({{x+7,y-51},{x+17,y-47},{x+22,y-42}},"iron_l")
 elseif index==4 then
  c:path({{x+32,y-49},{x+40,y-42},{x+45,y-34}},"linen")
  if hit then
   poly({{-1,-9},{2,-3},{7,-5},{4,0},{8,4},{2,3},{0,8},{-2,3},{-7,5},{-4,0},{-7,-4},{-2,-3}},"brass",x+44,y-20)
   poly({{0,-6},{1,-1},{5,0},{1,1},{0,5},{-1,1},{-4,0},{-1,-1}},"linen_l",x+44,y-20)
   c:line(x+49,y-36,x+52,y-39,"brass_l")
   c:line(x+49,y-17,x+52,y-15,"brass")
  end
 end
end
local function ground(x,y,w)
 c:fill(x,y+1,w,11,"iron_d")
 c:line(x,y+1,x+w-1,y+1,"linen_d")
 c:line(x,y+3,x+w-1,y+3,"pants_d")
 for xx=x+8,x+w-5,23 do c:line(xx,y+5,xx+9,y+5,"iron") end
end

-- OVERVIEW: each vignette is a native-size crop, never a scaled character.
c:fill(0,0,640,360,"outline")
text(16,14,"BASIC MELEE", "linen_l",2)
text(238,16,"01 / SINGLE CUT", "brass_l")
text(238,27,"48 PX ADVENTURER - NATIVE 640 X 360", "linen")
c:line(16,43,623,43,"iron_d")
text(16,54,"HIT / TARGET IN REACH", "brass_l")
text(390,54,"ONE SMALL SPARK + 50 MS HIT STOP", "linen")
local names={"01 IDLE","02 ANTICIPATION","03 SWING","04 CONTACT","06 RECOVERY"}
local times={"HOLD","100 MS","40 MS","80 MS","120 MS"}
for row=1,2 do
 local hit=row==1; local top=hit and 70 or 210; local floor=top+85
 if not hit then
  text(16,194,"MISS / TARGET 18 PX FARTHER", "iron_l")
  text(390,194,"SAME CUT / NO SPARK OR HIT STOP", "linen")
 end
 for i=1,5 do
  local left=16+(i-1)*124
  c:fill(left,top,118,99,"pants_d")
  c:fill(left,top+42,118,43,"iron_d")
  c:line(left,top+41,left+117,top+41,"iron")
  local ax=left+36
  local pose=i==5 and 6 or i
  dummy(ax+(hit and 52 or 70),floor,hit and pose==4 and 3 or 0)
  actor(ax,floor,pose); effects(ax,floor,pose,hit); ground(left,floor,118)
  text(left,top+108,names[i],"linen_l")
  text(left,top+118,(not hit and i==4) and "30 MS / AIR" or times[i],i==4 and "brass_l" or "linen_d")
 end
end
c:line(16,340,623,340,"iron_d")
text(16,349,"FOLLOW THROUGH + READY IN ATTACK.PNG", "linen_d")
text(422,349,"HIT 400 MS / MISS 350 MS", "brass_l")
s:duration(1000)
return s
