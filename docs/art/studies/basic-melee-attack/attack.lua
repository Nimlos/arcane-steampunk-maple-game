-- Revision 4: seven hit frames then seven miss frames, each 640x360.
-- Basic melee: 640x360 orthographic storyboard, 48 px violet-coated adventurer.
-- Healthy frontier practice yard. Seven poses per outcome; hit then miss.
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


-- Fourteen full 640x360 viewports: hit 1-7, miss 8-14.
local labels={"IDLE","ANTICIPATION","SWING","CONTACT","FOLLOW THROUGH","RECOVERY","READY"}
local function landscape()
 c:fill(0,0,640,360,"iron_l")
 poly({{32,88},{60,88},{73,79},{91,79},{100,84},{120,84},{131,90},{159,92},{32,92}},"linen_l",0,0)
 poly({{415,80},{449,80},{463,72},{489,72},{507,83},{540,86},{554,90},{414,90}},"linen_l",0,0)
 poly({{0,149},{46,135},{79,110},{120,144},{184,123},{224,155},{280,116},{312,102},{350,135},{394,116},{451,151},{502,112},{534,133},{590,117},{640,139},{640,215},{0,215}},"iron",0,0)
 poly({{262,131},{312,102},{336,124},{315,116},{306,123},{296,120}},"linen_d",0,0)
 poly({{0,184},{71,166},{132,182},{207,156},{261,177},{322,160},{386,181},{465,158},{533,174},{588,159},{640,176},{640,233},{0,233}},"pants_l",0,0)
 c:fill(0,214,640,39,"iron")
 c:line(195,237,224,237,"iron_l"); c:line(388,230,444,230,"iron_l")
 -- One elevation, level eaves, shared ground. Far scenery has reduced detail.
 c:fill(53,130,124,123,"outline")
 c:fill(56,134,118,117,"iron_d")
 c:fill(63,143,103,108,"pants_d")
 c:fill(53,130,124,4,"iron_l")
 c:fill(56,136,3,114,"iron"); c:fill(170,136,3,114,"pants_d")
 c:fill(70,150,47,101,"outline")
 c:fill(74,154,39,97,"iron"); c:fill(77,157,33,94,"iron_d")
 c:fill(82,170,23,39,"outline"); c:fill(84,172,19,35,"pants_l")
 c:line(92,173,92,206,"iron_l"); c:line(85,188,102,188,"iron_l")
 c:fill(103,222,3,3,"brass_l")
 -- Glass reservoir: purple meniscus, left glint, exposed copper outlet.
 c:fill(131,159,25,61,"outline"); c:fill(133,160,21,59,"iron_l")
 c:fill(136,163,15,51,"pants_d")
 poly({{136,188},{141,190},{146,190},{150,188},{150,214},{136,214}},"coat_d",0,0)
 c:path({{136,188},{141,190},{146,190},{150,188}},"coat_l")
 c:fill(134,164,2,43,"linen_l"); c:fill(138,193,2,4,"coat_l")
 for _,yy in ipairs({159,215}) do
  c:fill(129,yy,29,5,"outline"); c:fill(130,yy+1,27,3,"leather")
  c:line(131,yy+1,156,yy+1,"brass")
 end
 c:fill(141,220,7,30,"outline"); c:fill(143,220,3,30,"leather")
 c:fill(141,243,40,7,"outline"); c:fill(143,244,37,4,"leather")
 c:line(144,244,179,244,"brass")
 c:fill(177,239,5,14,"outline"); c:fill(178,240,3,12,"brass_d")
 text(74,140,"PUMP 01","linen")
 for _,xx in ipairs({18,29,43,552,563,578,590,612,621}) do
  c:path({{xx-3,252},{xx-4,245},{xx,250},{xx+2,239}},"linen_d")
 end
 ground(0,252,640)
 c:fill(0,264,640,47,"pants_d")
 poly({{0,269},{70,269},{91,276},{164,276},{182,271},{248,271},{271,282},{356,282},{391,271},{464,271},{476,279},{540,279},{560,272},{640,272},{640,285},{556,285},{541,291},{475,291},{462,283},{394,283},{361,294},{271,294},{247,284},{182,284},{166,289},{89,289},{69,282},{0,282}},"iron_d",0,0)
 c:line(12,302,86,302,"iron_d"); c:line(442,304,512,304,"iron_d")
end
for sequence=1,2 do
 local hit=sequence==1
 local durations={500,100,40,hit and 80 or 30,60,120,500}
 for f=1,7 do
 local frame=(sequence-1)*7+f
 c=s:cel("storyboard",frame)
 landscape()
 local ax,fy=284,252
 dummy(ax+(hit and 52 or 70),fy,hit and f>=4 and f<=5 and (f==4 and 3 or 5) or 0)
 actor(ax,fy,f); effects(ax,fy,f,hit)
 c:fill(0,0,640,48,"outline")
 text(16,12,"BASIC MELEE","linen_l",2)
 text(238,13,hit and "HIT / PRACTICE YARD" or "MISS / PRACTICE YARD","brass_l")
 text(238,27,"NATIVE 640 X 360 / 48 PX ADVENTURER","linen")
 c:line(16,43,623,43,"iron_d")
 c:fill(0,312,640,48,"outline")
 text(16,323,string.format("0%d / %s",f,(f==4 and not hit) and "EMPTY EXTENSION" or labels[f]),"linen_l")
 text(16,337,tostring(durations[f]).." MS","brass_l")
 for n=1,7 do
  local xx=204+(n-1)*59
  c:fill(xx,324,44,3,n==f and "brass_l" or "iron_d")
  text(xx,334,string.format("0%d",n),n==f and "linen_l" or "iron")
 end
 text(390,350,hit and "ATTACK 400 MS / 50 MS HIT STOP" or "ATTACK 350 MS / NO HIT STOP","linen_d")
 s:duration(frame,durations[f])
end
s:tag(hit and "basic_hit" or "basic_miss",(sequence-1)*7+1,sequence*7)
end
return s
