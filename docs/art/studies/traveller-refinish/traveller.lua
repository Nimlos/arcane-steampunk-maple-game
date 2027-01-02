-- First Crossing Traveller study. Copper hair, ivory linen, violet wool.
-- Right-facing 64 x 64. Anchor (32,56). Keep effects and travel with the host.
local palette = require("palette")
for _, entry in ipairs({
  {"ink","#21182f"}, {"boot","#45233a"}, {"hide","#883745"},
  {"russet","#c35639"}, {"copper","#ff9345"}, {"sun","#ffdd83"},
  {"milk","#fff5d5"}, {"fold","#c4897e"}, {"peach","#ffb47d"},
  {"cream","#ffdfac"}, {"indigo","#30205c"}, {"iris","#5433aa"},
  {"blue","#7757ef"}, {"lilac","#b6a0ff"}, {"wine","#8126d1"},
  {"glass","#f9ccff"}, {"dusk","#383359"}, {"slate","#595783"},
  {"sky","#878ac0"}, {"chestnut","#90323c"}, {"amber","#da5840"},
}) do palette[#palette+1] = entry end
if FITTING then palette[#palette+1] = {"shadow","#834036"} end
local s = px.sprite{w=64, h=64, palette=palette}
local motion = require("arcane.motion")
local function round(x) return math.floor(x+0.5) end
local function mix(a,b,t) return a+(b-a)*t end

-- One dark eye, a short nose, and a warm cheek beneath the fringe.
-- The ponytail flexes around a fixed tie. Leave air below its loose end.
local function head(c,x,y,lag,hurt)
  local dy = y+5+lag
  local knot = y+1+round(lag/3)
  -- Taper the top lock into the air and curl the lower one beneath it.
  c:poly({{x,y+3},{x-4,knot},{x-6,knot},{x-9,dy-1},{x-12,dy},
          {x-9,dy+1},{x-6,dy},{x-4,knot+3}}, "hair_d")
  c:poly({{x-2,y+3},{x-4,knot},{x-6,knot+1},{x-10,dy-1},
          {x-12,dy},{x-8,dy},{x-5,knot+3}}, "chestnut")
  c:path({{x-10,dy-1},{x-6,knot+1},{x-4,knot+1},{x-2,y+3}}, "amber")
  c:line(x-6,knot+1,x-5,knot,"copper")
  c:path({{x-4,knot+1},{x-4,knot+4},{x-6,dy+2},{x-8,dy+3}}, "hair_d")
  c:line(x-5,knot+2,x-6,dy+1,"chestnut")
  c:line(x-6,dy+1,x-7,dy+2,"amber")
  c:fill(x-1,y+2,1,2,"sun")
  c:outline("ink")
  c:grid(x,y,{
    "..iiii..", ".icsari.", "icaarrri", "iarhlpi.",
    "ihrlemi.", ".ihfppli", "..ihfpi.", "..ihii.."
  },{i="ink",h="hair_d",c="copper",a="amber",r="chestnut",s="sun",
     p="peach",l="cream",f="fold",e="outline",m="milk"})
  if hurt then
    c:px(x+3,y+(hurt<6 and 4 or 3),"ink")
    if hurt>=6 then c:px(x+4,y+3,"ink") end
  end
end

-- Two free corners of one split mantle. The shoulder pulls the ridge
-- first, then the valley near the back, then the trailing gold binding.
local function mantle(c,sx,sy,u,m,x,y,curl)
  local a = round(mix(sx,x,0.37))
  local b = round(mix(sx,x,0.68))
  local endY = y+curl
  local fold = round(mix(m,y,0.5))
  c:poly({{sx,sy-3},{a,u},{b,m},{x+3,y-3},{x-2,endY},
          {x+5,y-1},{x,endY+5},{b+1,m+8},{a+1,u+9},{sx,sy+4}}, "indigo")
  c:poly({{sx-1,sy-3},{a,u},{b,m},{x+2,y-2},{x-2,endY},
          {x+5,y-1},{b+1,m+4},{a+1,u+6},{sx,sy}}, "iris")
  c:poly({{sx-2,sy-3},{a,u},{b,m},{x+2,y-2},{x-1,endY},
          {x+5,fold},{b,m+2},{a,u+3}}, "blue")
  c:path({{sx-2,sy-3},{a,u},{b,m},{x+2,y-2}}, "lilac")
  c:line(a,u,round(mix(a,sx-2,0.35)),round(mix(u,sy-3,0.35)),"milk")
  c:poly({{a,u+4},{b+1,m+4},{x+1,endY+4},{b+2,m+6},{a+3,u+5}}, "blue")
  c:line(b+1,m+4,b+4,m+3,"lilac")
  c:line(b+1,m+8,a,u+9,"russet")
  c:path({{x-2,endY},{x+3,y-1},{x,endY+5},{b+1,m+8}}, "copper")
  c:line(x,endY+5,round(mix(x,b+1,0.55)),round(mix(endY+5,m+8,0.55)), "sun")
  c:line(x-2,endY,x+1,y-1,"sun")
  c:outline("ink")
end

-- Light across a sleeve or shin, always from upper left. Keep the
-- cross section when a bent elbow or knee carries the limb sideways.
local function planes(c,x,y,u,v,light,base,shade)
  local vertical = math.abs(v-y)>=math.abs(u-x)
  local dx,dy = vertical and 1 or 0,vertical and 0 or 1
  c:line(x-dx,y-dy,u-dx,v-dy,light)
  c:line(x,y,u,v,base)
  if shade then c:line(x+dx,y+dy,u+dx,v+dy,shade) end
  return dx,dy
end

-- The Spring boot peels up from a flat sole. Each row count measures
-- from the ankle through the last leather pixel. Ink adds one below.
local boots = {
  flat  = {".rhb...",".hhbcc.","bbbbbbb"},
  toe1  = {".rhb...",".bhhc..","..bbcc.","....bbb"},
  toe2  = {".rhb...",".bhhb..","..bhc..","...bcc.",".....bb"},
  push  = {".rhb...",".bhhb..","..bhh..","...bhc.","....bc.",".....bb"},
  trail = {".rhb...",".bhhb..","..bhb..","...bhc.","....bh.","....bb."},
  point = {".rhb...",".bhb...","..bhb..","..bhc..","...bh..","...bb.."},
  hang  = {".rhb...",".hhb...",".chb...",".hb....",".hb....",".bb...."},
  skim  = {".rhb...",".bhhb..","..bhc..","...bcc.",".....bb"},
  reach = {".rhbcc.",".bhhbb.",".bbb..."},
}

-- Smooth and combat have different toe rolls. Keep the sole on
-- row 55 while the ankle rises. Stamps here include the contour.
local stance = {
  flat = {"irbi...","ihhii..","ibbcci.","iiiiiii"},
  heel = {"irbcci.","ihhbbii","ibii...","i......"},
  toe1 = {"irbi...","ihhi...","ibhii..","iibcci.","..iiiii"},
  toe2 = {"irbi...","ihhi...","ibhi...",".ihi...",".ibcci.","...iiii"},
}
local function shoe(c,ax,ay,roll,map)
  local stamp = stance[roll]
  if roll=="toe1" and ay==50 then stamp=stance.toe2 end
  if roll=="toe2" and ay>=51 then
    stamp = ay==51 and {"irbi...","ihhi...","ibhi...",".ibcci.","...iiii"}
                      or {"irbi...","ihhi...","iibcci.","..iiiii"}
  end
  if stamp then
    c:grid(ax-2,ay,stamp,map)
  elseif roll=="push" then
    c:poly({{ax-2,ay},{ax+1,ay},{ax+4,53},{ax+4,55},{ax+3,55},{ax-2,ay+1}},"ink")
    c:line(ax-1,ay,ax+3,54,map.h)
    c:line(ax,ay,ax+3,53,map.b)
    c:line(ax+2,52,ax+3,53,map.c)
  end
end

local function leg(c,near,hx,hy,key,run)
  local ax,ay,kx,ky,roll = table.unpack(key)
  local function tone(a,b) return near and a or b end
  local dx,dy = planes(c,hx,hy,kx,ky,tone("sky","slate"),tone("slate","dusk"),tone("dusk","pants_d"))
  c:line(hx-dx,hy-dy,mix(hx,kx,0.48)-dx,mix(hy,ky,0.48)-dy,tone("slate","dusk"))
  local bx,by = round(mix(kx,ax,0.25)),round(mix(ky,ay,0.25))
  planes(c,kx,ky,bx,by,tone("slate","dusk"),tone("dusk","pants_d"))
  local i,j = planes(c,bx,by,ax,ay,tone("hide","boot"),tone("boot","hair_d"))
  c:line(bx-i,by-j,bx+i,by+j,tone("russet","hide"))
  c:px(bx-i,by-j,tone("copper","russet"))
  local tx,ty = round(mix(bx,ax,0.65)),round(mix(by,ay,0.65))
  c:line(tx-i,ty-j,tx,ty,tone("brass","hide"))
  c:px(tx-i,ty-j,tone("sun","russet"))
  local stamp = roll=="air" and boots.flat or boots[roll]
  local map = {b=tone("boot","hair_d"),h=tone("hide","boot"),
               r=tone("russet","hide"),c=tone("copper","russet"),i="ink"}
  if not run and (stance[roll] or roll=="push") then
    c:outline("ink")
    shoe(c,ax,ay,roll,map)
  else
    c:grid(ax-2,ay,stamp,map)
    c:outline("ink")
  end
end

-- Preserve the contact edge on the original combat keys.
local palm = {
  [4]={"....ii","...ili","..isi.",".iai..","igi...",".i...."},
  [5]={"..ii.","..ili","..isi","iiasi","igasi",".iai.","..i.."},
  [6]={".ii..",".ili.",".isi.","iiasi","igasi",".iai.","..i.."},
  [7]={".ii..",".ili.","..isi",".iasi","igsi.",".ii.."},
  [8]={"...ii","..ili",".iasi","igsi.",".ii.."},
}
local function arm(c,near,sx,sy,key,clip,n)
  local ex,ey,hx,hy = table.unpack(key)
  ey,hy = ey+sy-20,hy+sy-20
  local function tone(a,b) return near and a or b end
  planes(c,sx,sy,ex,ey,tone("fold","hide"),tone("hide","boot"),tone("boot","hair_d"))
  local i,j = planes(c,ex,ey,hx,hy,tone(FITTING and "skin_l" or "cream","skin_d"),
    tone(FITTING and "skin" or "peach",FITTING and "shadow" or "hide"))
  c:line(mix(ex,hx,0.65),mix(ey,hy,0.65),hx,hy,"boot")
  local tx,ty = round(mix(ex,hx,0.64)),round(mix(ey,hy,0.64))
  c:line(tx-i,ty-j,tx,ty,tone("sun","brass"))
  c:outline("ink")
  local pale,mid,dark,deep = "cream","peach","fold","hide"
  if FITTING then pale,mid,dark,deep = "skin_l","skin","skin_d","shadow" end
  local shape = near and clip=="BasicAttack" and palm[n]
  local edge = 3
  if near and clip=="PalmWave" and n>=2 and n<=12 then
    edge = 2
    if n<=5 then shape={"...ii","..ili",".iasi","igsi.",".ii.."}
    elseif n>=8 and n<=10 then shape={".ii..",".ili.","issi.",".iasi","igsi.",".ii.."}
    else shape={"..ii.","..ili",".iasi","igsi.",".ii.."} end
  end
  if shape then
    c:grid(hx-1,hy-#shape+edge,shape,{i="ink",l="milk",s=mid,a=pale,g="brass_l"})
  elseif near and clip=="HeavyStrike" and n>=3 and n<=12 then
    c:grid(hx-1,hy-2,{"iiiii","immai","iaapi","ippfi","iiiii"},
      {i="ink",m="milk",a=pale,p=mid,f=dark})
  else
    c:grid(hx-1,hy-1,{"iiii","iapi","ipfi","iiii"},
      {i="ink",a=tone(pale,mid),p=tone(mid,"skin_d"),f=tone(dark,deep)})
  end
end

local function torso(c,sx,sy,hx,hy)
  c:poly({{sx-2,sy-2},{sx+3,sy-2},{sx+4,sy},{hx+2,hy-3},
          {hx+3,hy},{hx-3,hy+1},{hx-2,hy-4},{sx-3,sy}}, "indigo")
  c:poly({{sx,sy-1},{sx+3,sy-1},{sx+3,sy+1},{hx+2,hy-3},{hx,hy-3}}, "fold")
  c:line(sx+3,sy,hx+2,hy-5,"cream")
  c:line(sx-3,sy,hx-2,hy-3,"iris")
  c:line(sx-2,sy,hx+2,hy-4,"hide")
  c:line(sx-1,sy,hx+2,hy-5,"russet")
  c:fill(hx-3,hy-3,7,2,"boot")
  c:line(hx-3,hy-3,hx+3,hy-3,"hide")
  c:px(hx+2,hy-3,"sun")
  c:fill(sx,sy-5,3,4,"skin_d")
  c:outline("ink")
end

local function kit(c,sx,sy,x,y)
  c:line(sx-2,sy,x+2,y+1,"boot")
  c:line(sx-3,sy,x+1,y+1,"russet")
  c:grid(x,y,{
    "iiiiii...", "icccri...", "irrrhigi.", "ihgbiivi.",
    "irhbiiwi.", ".iiiiial.", "......gi."
  },{i="ink",b="boot",h="hide",r="russet",c="copper",g="sun",
     v="glass",w="wine",a="iris",l="lilac"})
end

local function collar(c,sx,sy)
  c:grid(sx-6,sy-4,{
    ".iii.....ii", "..immmiimi.", ".immmclgri.", "imcffisbhi.", "ifi..iii..."
  },{i="ink",m="milk",c="cream",f="fold",g="sun",s="brass",
     l="linen_l",r="copper",h="hide",b="boot"})
end

local frame = 0
local function paint(clip,n,body,near,far,front,rear,shift,run,rise)
  frame = frame+1
  local function layer(name) return s:cel(name,frame) end
  local dip,lean,lag,u,m,x,y,curl = table.unpack(body)
  local sx,sy = 32+lean,20+dip
  local hx,hy = 32+(shift or 0),run and run.hip or 29+(rise or dip)
  local twist = run and run.twist or 0
  local flinch = clip=="Hurt" and n
  local faceX = sx-((clip=="Idle" or (flinch and n<=5)) and 1 or 0)
  local bagY = run and run.bag or hy+math.max(-1,math.min(1,lag))
  arm(layer("far arm"),false,sx+(run and 1+twist or 3),sy,far,clip,n)
  mantle(layer("mantle"),sx,sy,u,m,x,y,curl or 0)
  leg(layer("far leg"),false,hx-1,hy,rear,run)
  leg(layer("near leg"),true,hx+1,hy,front,run)
  torso(layer("torso"),sx,sy,hx,hy)
  local crown = run and run.top or sy-12
  if FITTING then
    -- Cut the shoulder and lapel around the same belt and elbow pivots.
    local coat = layer("broad")
    coat:poly({{sx-5,sy-2},{sx+5,sy-2},{sx+5,sy+1},{hx+3,hy-4},
      {hx-3,hy-4},{sx-5,sy+1}},"indigo")
    coat:line(sx-4,sy-1,hx-3,hy-4,"iris")
    coat:line(sx+4,sy-1,hx+2,hy-4,"fold")
    coat:line(sx+3,sy-1,hx+1,hy-4,"cream")
    coat:line(sx-1,sy,hx+1,hy-4,"russet")
    coat:outline("ink")
    FITTING(layer("head"),faceX+4,crown+4,lag,flinch)
  else
    head(layer("head"),faceX,crown,lag,flinch)
  end
  kit(layer("bag and vial"),sx,sy,hx-6,bagY-2)
  arm(layer("near arm"),true,sx-(run and 2+twist or 1),sy,near,clip,n)
  collar(layer("collar"),sx,sy)
end

local function clip(name,count,ms,pose)
  local first = frame+1
  for t=0,count-1 do
    paint(name,t+1,pose(t))
    s:duration(frame,round((t+1)*ms)-round(t*ms))
  end
  s:tag(name,first,frame)
end

clip("Idle",24,100,function(t)
  local q = t/24
  local b = motion.pulse(q)>0.65 and 1 or 0
  return {b,0,motion.bob(q-3/24,1),20+b,24+motion.bob(q-1/24,1),
          18+motion.bob(q-0.18,2),32+motion.bob(q-2/24,1),motion.bob(q-3/24,1)},
          {32,26,35,31},{36,26,39,30},{35,52,35,41,"flat"},{28,52,31,40,"flat"}
end)

-- Curves pass through the drawn joint positions. Tangents span the keys on
-- either side, wrapping continuously through the heel strike at distance 0.
local function track(keys, distance)
  local n = #keys
  local t = distance/72*n
  local k = math.floor(t)
  local a,b,c,d = keys[(k-1)%n+1],keys[k%n+1],keys[(k+1)%n+1],keys[(k+2)%n+1]
  t = t-k
  local values = {}
  for i,v in ipairs(b) do
    local u,w = (c[i]-a[i])/2, (d[i]-v)/2
    values[i] = v + t*(u + t*(3*(c[i]-v)-2*u-w + t*(2*(v-c[i])+u+w)))
  end
  return table.unpack(values)
end

-- One leg, every 3 px. Knee drives first, heel folds up to clear the
-- passing shin, then the boot opens ahead of the knee and sweeps back.
-- Knee x/y and ankle x/y. The stance boot is pinned separately below.
local legs = {
  {40,40,40,52}, {40,41,37,52}, {39,42,34,52}, {38,42,31,52},
  {36,42,28,51}, {33,41,25,50}, {29,40,22,48}, {27,39,19,46},
  {26,38,16,43}, {26,38,15,40}, {27,38,16,38}, {29,39,18,37},
  {32,41,21,37}, {35,42,24,38}, {38,42,27,40}, {40,41,29,42},
  {42,39,32,44}, {43,36,35,45}, {44,34,38,44}, {44,33,41,43},
  {44,32,44,43}, {44,33,46,44}, {43,35,46,46}, {41,38,43,49},
}
-- Elbow and fist relative to the shoulder. At full reach the forearm
-- folds up. The wrist trails the elbow on the way back past the belt.
local arms = {
  {-9,3,-6,10}, {-8,5,-4,11}, {-5,7,1,11}, {0,8,7,7},
  {4,7,10,3}, {6,5,10,0}, {6,5,10,-1}, {5,6,10,1},
  {2,8,8,4}, {-3,8,3,9}, {-7,6,-2,11}, {-8,4,-4,10},
}
-- Hips, shoulders, crown, forward lean. Two landings per stride. The head
-- trails the compression of the knees and travels a smaller vertical arc.
local body = {
  {29.5,20,8,4}, {31.7,21.5,9,5}, {31,22,10,5},
  {29,20,9,4}, {27.6,19,7.5,4}, {27.8,18.8,7,4},
}

-- Spring G. Ground contact for the first 20 px of each step.
local function runningLeg(t)
  local kx,ky,ax,ay = track(legs,t)
  local roll
  if t<10 or t==71 then roll="flat"
  elseif t<14 then roll="toe1"
  elseif t<17 then roll="toe2"
  elseif t<22 then roll="push"
  elseif t<26 then roll="trail"
  elseif t<31 then roll="point"
  elseif t<44 then roll="hang"
  elseif t<49 then roll="point"
  elseif t<52 then roll="trail"
  elseif t<55 then roll="push"
  elseif t<59 then roll="toe2"
  elseif t<62 then roll="toe1"
  elseif t<64 then roll="flat"
  else roll="reach" end
  if t<20 then ax,ay = 40-t,55-#boots[roll]
  else ay = math.min(ay,54-#boots[roll]) end
  return {round(ax),round(ay),round(kx),round(ky),roll}
end

local function runningArm(t,sx)
  local ex,ey,wx,wy = track(arms,t+3)
  return {sx+round(ex),20+round(ey),sx+round(wx),20+round(wy)}
end

clip("Run",72,1000/150,function(t)
  local function wave(delay) return math.sin((t-delay)*math.pi/18) end
  local hip,sy,top,lean = track(body,t*2)
  local twist = round(math.cos((t+4)*math.pi/36))
  local sx = 32+round(lean)
  local pose = {round(sy)-20,round(lean),12+round(2.2*wave(11))-round(top)-4,
    19+round(1.6*wave(4)),22+round(2.3*wave(10)),
    9+round(1.4*wave(20)),25+round(3*wave(19)+math.sin(t*math.pi/36)),round(1.5*wave(24))}
  local timing = {twist=twist,hip=round(hip),top=round(top),bag=round(29.5+1.6*wave(3))}
  return pose,runningArm(t,sx-2-twist),runningArm(t+36,sx+1+twist),
    runningLeg(t),runningLeg((t+36)%72),0,timing
end)

-- Smooth F walk, leap and braking landing.
-- Round only after sampling. A tangent shared by adjacent spans keeps a
-- swinging limb moving through the key, slowing as it changes direction.
local function tangent(a,b)
 if a*b<=0 then return 0 end
 return 2*a*b/(a+b)
end
local function curve(a,b,c,d,t)
 local u=1-t
 return round(b+(c-b)*t*t*(3-2*t)+u*t*(u*tangent(b-a,c-b)-t*tangent(c-b,d-c)))
end
local function sample(keys,q,loop)
 local i=math.floor(q)
 local function at(j)
  return keys[loop and j%#keys+1 or math.max(1,math.min(#keys,j+1))]
 end
 local a,b,c,d=at(i-1),at(i),at(i+1),at(i+2)
 local result={}
 for j,v in ipairs(b) do
  if type(v)=='number' then result[j]=curve(a[j],v,c[j],d[j],q-i)
  else result[j]=q-i<0.5 and v or c[j] end
 end
 return result
end
local function dip(x)
 return round(math.sin(x*math.pi/18)*1.15)
end
-- The walk rolls from heel to toe without an airborne beat. Open the
-- arm swing below the satchel and let the mantle drift once per stride.
local walking={
 {40,52,37,40,'heel'}, {37,52,38,41,'flat'},
 {34,52,37,41,'flat'}, {31,52,35,41,'flat'},
 {28,51,33,40,'toe1'}, {25,49,31,40,'push'},
 {22,48,30,40,'push'}, {23,46,33,40,'trail'},
 {26,45,37,39,'trail'}, {35,46,41,38,'skim'},
 {40,49,40,39,'reach'}, {42,51,38,40,'reach'},
}
local swing={
 {29,26,26,30},{29,26,26,31},{30,26,28,32},{31,26,31,33},
 {33,26,35,32},{35,26,38,31},{36,26,40,29},{35,26,40,29},
 {34,26,38,30},{33,26,35,31},{31,26,31,33},{30,26,28,32},
}
local function walkLeg(x)
 x=x%36
 local leg=sample(walking,x/3,true)
 if x<=18 then
  leg[1]=40-x
  leg[5]=x<2 and 'heel' or x<=10 and 'flat' or x<14 and 'toe1' or 'push'
  if x<=10 then leg[2]=52 end
 elseif x>=34 then leg[2],leg[5]=51,'reach' end
 return leg
end
local function between(keys,q)
 local result={}
 for part=1,5 do
  local track={}
  for i,key in ipairs(keys) do track[i]=key[part] end
  result[part]=sample(track,q)
 end
 return result
end

clip("Walk",36,1000/60,function(x)
  local q = x/3
  local h = math.pi*x/18
  local b = round(math.sin(h*2+0.4)*0.85)
  local m = round(math.sin(h-0.8))
  local pose = {b,0,m,20+dip(2*x-5),24+m,14+round(math.sin(h)*2),31+round(2*math.sin(h-1))}
  return pose,sample(swing,q,true),sample(swing,q+6,true),walkLeg(x),walkLeg(x+18)
end)

-- Forward leap, near leg opposed by the far fist. Slow the hand before
-- the descent and let the forward shin open when crossing the apex.
local travelling={
 {{ 2,3, 0,24,27,16,34},{32,27,25,31},{40,26,44,26},{36,51,40,41,'air'},  {27,49,31,40,'push'}},
 {{ 0,4, 1,23,28,15,36},{30,26,24,30},{41,25,46,23},{37,49,41,39,'skim'}, {25,49,30,39,'trail'}},
 {{-1,4, 2,23,29,14,37},{29,25,23,29},{42,24,47,20},{38,46,42,36,'skim'}, {24,48,29,38,'trail'}},
 {{-1,4, 3,22,29,13,38},{28,24,22,28},{43,23,48,18},{39,43,43,34,'trail'},{22,47,28,37,'trail'}},
 {{-1,4, 3,22,28,12,37},{27,23,21,27},{44,22,48,16},{40,41,44,32,'trail'},{20,44,28,36,'hang'}},
 {{-1,4, 2,21,26,10,34},{27,22,20,25},{44,21,49,15},{41,40,44,31,'trail'},{19,41,29,36,'hang'}},
 {{ 0,4, 2,20,24, 9,30},{27,21,20,23},{44,20,50,15},{42,40,44,31,'skim'}, {19,39,30,37,'hang'}},
 {{ 0,4, 1,20,23, 8,28},{27,21,20,22},{44,20,50,16},{43,40,44,31,'air'},  {20,39,31,38,'hang'}},
 {{ 0,4, 1,20,22, 8,27},{27,21,20,22},{44,20,51,17},{44,41,44,32,'air'},  {20,39,31,38,'hang'}},
 {{ 0,4, 0,19,21, 8,25},{27,22,20,23},{44,21,51,19},{45,42,44,33,'reach'},{20,40,31,38,'hang'}},
 {{ 0,4,-1,18,19, 8,22},{27,23,20,24},{44,22,51,21},{46,44,44,35,'reach'},{20,41,31,39,'hang'}},
 {{ 0,3,-2,17,17, 8,18},{27,24,20,26},{43,23,50,23},{45,47,43,37,'reach'},{21,42,32,40,'hang'}},
 {{ 0,3,-3,17,15, 9,15},{27,25,21,28},{42,24,49,25},{44,49,42,39,'reach'},{22,43,32,40,'hang'}},
 {{ 0,3,-3,16,14,10,12},{27,25,22,29},{41,25,48,26},{43,51,41,40,'air'},  {22,44,32,40,'hang'}},
 {{ 3,4,-3,19,14,10,12},{27,25,23,30},{41,25,47,26},{40,52,42,42,'flat'}, {22,44,33,42,'hang'}},
}
local function airPose(keys,q)
  local row = between(keys,q)
  local folded = row[1]
  folded[4],folded[5],folded[7] = folded[4]-2,folded[5]-3,folded[7]-3
  return row
end

clip("Leap",40,1000/60,function(t)
  local q
  if t<3 then q=t
  elseif t<18 then q=3+(t-3)/3
  elseif t<20 then q=8+(t-18)/2
  else q=9+(t-20)*4/19 end
  local row = airPose(travelling,q)
  if t>0 then
    for i=4,5 do
      local key = row[i]
      if key[5]=="trail" or key[5]=="hang" then key[2]=math.min(48,key[2]) end
      if key[5]=="skim" then key[2]=math.min(49,key[2]) end
    end
  end
  return table.unpack(row)
end)

local braking = {travelling[15],
  {{6,4,-3,24,18,11,13},{28,26,25,28},{40,26,45,26},{40,52,43,44,'flat'},{25,49,34,44,'push'}},
  {{3,2,0,25,26,12,23},{31,27,31,30},{38,26,41,29},{39,50,42,42,'air'},{28,52,34,43,'flat'}},
  {{0,0,2,22,29,17,37},{33,26,37,31},{33,26,31,31},{35,52,36,41,'flat'},{28,52,31,41,'flat'}},
  {{0,0,0,22,27,17,34},{32,26,35,31},{35,26,36,31},{35,52,35,41,'flat'},{28,52,31,40,'flat'}}}
clip("BrakeLeap",15,1000/60,function(t)
  local row = airPose(braking,t<3 and t/3 or 1+(t-3)/4)
  if t>=4 and t<=6 then row[5][5]="toe2" end
  return table.unpack(row)
end)

-- Stationary poses from motion/play/combat.lua, column 0. Each row is
-- torso and cloth, near and far arms, near and far legs, then hip shift.
-- Use the First Crossing drawing durations, omitting the return to idle.
local function action(name,ms,keys)
  local first = frame+1
  for n,key in ipairs(keys) do
    paint(name,n,table.unpack(key))
    s:duration(frame,ms[n])
  end
  s:tag(name,first,frame)
end

action("BasicAttack",{33,33,50,34,50,33,34,33,50,50,50},{
  {{1,0,0,20,25,17,31},{30,26,34,29},{37,26,41,26},{35,52,37,41,'flat'},{28,52,31,41,'flat'},0},
  {{3,-1,-1,20,24,17,30},{26,25,32,25},{37,24,41,21},{36,51,39,42,'air'},{28,52,30,42,'flat'},-1},
  {{4,-2,-1,21,24,16,29},{24,25,31,22},{37,23,42,19},{39,50,41,42,'reach'},{28,52,31,43,'flat'},-1},
  {{3,2,1,22,26,16,31},{36,23,40,22},{37,25,40,22},{42,52,42,42,'heel'},{28,51,32,42,'toe1'},1},
  {{2,6,1,22,26,14,31},{44,21,52,20},{32,26,27,28},{42,52,43,42,'flat'},{28,49,32,40,'push'},2},
  {{2,6,0,19,24,11,31},{44,21,52,19},{32,26,26,28},{42,52,43,42,'flat'},{28,49,32,40,'push'},2},
  {{3,5,-1,19,21,9,27},{43,22,50,19},{32,26,27,28},{42,52,43,42,'flat'},{28,50,32,41,'toe2'},2},
  {{3,4,-1,20,21,10,23},{39,23,46,19},{33,26,30,29},{42,52,43,42,'flat'},{28,51,31,41,'toe1'},1},
  {{2,2,0,21,23,12,23},{34,26,41,21},{35,26,36,29},{40,50,41,41,'reach'},{28,52,30,41,'flat'},1},
  {{1,1,1,20,25,15,29},{31,27,38,25},{36,26,39,29},{37,51,39,41,'air'},{28,52,31,41,'flat'},0},
  {{0,0,0,20,25,17,32},{31,26,36,29},{36,26,37,31},{35,52,36,41,'flat'},{28,52,31,41,'flat'},0},
})

action("HeavyStrike",{50,50,66,67,34,33,50,50,34,33,33,50,50,66,67},{
  {{1,0,0,20,25,17,31},{30,26,34,29},{37,26,41,26},{35,52,37,41,'flat'},{28,52,31,41,'flat'},0},
  {{2,-1,-1,20,24,17,30},{26,25,32,28},{37,24,41,21},{36,51,39,42,'air'},{28,52,31,42,'flat'},-1},
  {{5,-3,-1,22,25,16,29},{22,25,28,28},{36,22,43,19},{39,50,42,42,'reach'},{28,52,32,44,'flat'},-2},
  {{8,-3,-2,24,26,14,29},{21,25,26,28},{36,21,44,17},{42,52,44,44,'heel'},{28,52,34,45,'flat'},-2},
  {{10,0,-2,26,28,13,31},{24,25,29,28},{37,21,45,17},{42,52,45,45,'flat'},{28,52,36,46,'flat'},-1},
  {{8,5,0,27,30,13,34},{34,27,41,28},{36,25,39,26},{42,52,46,44,'flat'},{28,51,36,44,'toe1'},1},
  {{3,8,2,24,31,12,36},{44,26,50,20},{34,26,27,29},{42,52,45,42,'flat'},{28,49,35,41,'push'},3},
  {{-1,8,3,21,30,12,37},{47,20,51,12},{32,26,25,30},{42,52,42,40,'flat'},{27,47,36,38,'trail'},4},
  {{-4,6,3,17,27,13,39},{48,15,51,7},{30,26,23,29},{42,49,40,37,'push'},{25,44,36,36,'trail'},4},
  {{-4,4,2,15,23,13,37},{47,14,49,7},{29,26,22,27},{42,49,40,37,'push'},{25,43,36,36,'trail'},4},
  {{-2,2,0,15,19,12,32},{45,16,48,9},{30,26,23,26},{42,51,40,39,'toe1'},{26,46,35,38,'trail'},3},
  {{2,3,-2,18,17,9,25},{42,20,47,14},{32,26,26,27},{42,52,42,41,'flat'},{28,49,34,40,'push'},2},
  {{4,3,-1,22,20,8,20},{38,24,44,17},{35,26,34,28},{40,50,42,42,'reach'},{28,52,32,43,'flat'},1},
  {{1,1,1,21,24,12,23},{34,26,41,20},{36,26,39,29},{37,51,39,41,'air'},{28,52,31,41,'flat'},0},
  {{0,0,0,20,25,15,30},{31,27,37,27},{36,26,37,31},{35,52,36,41,'flat'},{28,52,31,41,'flat'},0},
})

action("PalmWave",{50,50,50,50,33,34,33,50,50,50,50,50,50,50,50},{
  {{1,0,0,20,25,17,31},{30,26,34,29},{37,26,41,26},{35,52,37,41,'flat'},{28,52,31,41,'flat'},0},
  {{2,-1,-1,20,24,17,30},{29,26,35,22},{39,25,40,20},{36,51,39,42,'air'},{28,52,31,42,'flat'},-1},
  {{3,-2,-1,21,23,16,28},{27,26,34,21},{38,25,41,20},{39,50,42,42,'reach'},{28,52,32,44,'flat'},-1},
  {{5,-2,-1,22,24,16,27},{26,26,33,20},{37,24,40,19},{42,52,44,44,'heel'},{28,52,34,45,'flat'},-2},
  {{6,-1,0,24,26,16,29},{26,26,33,20},{37,25,40,19},{42,52,44,44,'flat'},{28,52,35,45,'flat'},-2},
  {{6,1,1,25,28,15,32},{30,26,37,20},{36,26,41,21},{42,52,45,44,'flat'},{28,51,35,44,'toe1'},0},
  {{5,5,2,24,29,13,34},{38,24,45,21},{33,26,29,28},{42,52,45,44,'flat'},{28,49,35,42,'push'},2},
  {{4,7,2,22,27,10,33},{44,22,52,22},{32,25,25,26},{42,52,44,43,'flat'},{28,49,35,42,'push'},3},
  {{4,6,1,20,23,8,28},{43,22,51,22},{31,24,24,24},{42,52,44,43,'flat'},{28,49,35,41,'push'},3},
  {{5,5,0,20,19,7,23},{42,22,50,21},{31,24,23,23},{42,52,44,43,'flat'},{28,50,34,42,'toe2'},3},
  {{4,4,-1,20,17,8,19},{41,23,49,22},{31,25,24,25},{42,52,43,43,'flat'},{28,51,33,42,'toe1'},2},
  {{3,3,-2,19,18,10,20},{39,24,46,22},{33,26,29,28},{42,52,42,42,'flat'},{28,51,32,41,'toe1'},1},
  {{2,2,0,21,24,13,25},{34,25,40,22},{35,26,36,29},{40,50,41,41,'reach'},{28,52,32,43,'flat'},0},
  {{1,1,1,20,25,15,29},{31,26,37,26},{36,26,39,29},{37,51,39,41,'air'},{28,52,31,41,'flat'},0},
  {{0,0,0,20,25,17,32},{31,26,35,30},{36,26,37,31},{35,52,36,41,'flat'},{28,52,31,41,'flat'},0},
})

action("Hurt",{33,34,50,50,33,50,50,67,66},{
  {{1,-2,0,20,25,18,32},{31,26,37,21},{38,25,42,23},{35,51,37,41,'air'},{28,52,31,41,'flat'},0},
  {{-1,-5,2,18,25,19,33},{28,25,33,18},{35,23,41,20},{37,49,39,39,'reach'},{28,52,31,41,'flat'},-1},
  {{-1,-6,2,17,24,18,34},{26,24,31,17},{35,23,42,19},{39,47,40,38,'reach'},{28,52,30,41,'flat'},-2},
  {{1,-5,1,17,22,16,33},{26,25,32,18},{36,24,43,22},{41,49,41,39,'reach'},{27,52,30,42,'flat'},-2},
  {{4,-2,-1,19,20,13,29},{29,26,36,21},{37,25,43,25},{41,52,42,43,'heel'},{26,52,31,43,'flat'},-1},
  {{6,1,-2,23,21,10,24},{32,26,39,22},{38,25,43,27},{41,52,43,44,'flat'},{26,52,32,44,'flat'},0},
  {{3,2,-1,22,24,10,22},{33,26,40,24},{38,25,42,28},{41,52,41,42,'flat'},{26,52,31,42,'flat'},1},
  {{1,1,0,20,25,13,27},{32,26,38,26},{37,26,41,29},{38,50,40,41,'reach'},{27,52,30,41,'flat'},1},
  {{1,0,1,20,26,16,32},{31,26,36,29},{36,26,39,31},{35,52,37,41,'flat'},{28,52,31,41,'flat'},0},
})

return s
