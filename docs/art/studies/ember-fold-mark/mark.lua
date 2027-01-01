-- Ember Fold. Copper-hooped felt refuge in the ice basins.
local pal={table.unpack((require("palette")))}
local function ramp(hex)
  local r={}
  for h in hex:gmatch("%x+") do
    pal[#pal+1]={"c"..h,"#"..h}
    r[#r+1]="c"..h
  end
  return r
end
local copper=ramp("311f30 55303a 743c36 9d5036 c77443 e99856 ffc979 ffe8b4")
local felt=ramp("423754 61506b 857188 a68e98 bea4a4 d8bbad eaccb6 f8dfc7")
local braid=ramp("4f334a 763e51 974952 bc5f55 e38561")
local snow=ramp("505685 728bd4 95aff5 b5cbff d3e2ff eaf5ff")
local heat=ramp("3f2128 6e3029 a34523 d86323 ff9527 ffc446 ffea85 fff9cc")
local s=px.sprite{w=265,h=177,palette=pal}
local c=s:layer("flue")
local floor,abs,sqrt,sin,cos=math.floor,math.abs,math.sqrt,math.sin,math.cos
local function shade(r,t)
  return r[math.min(#r,math.max(1,floor(t+.5)))]
end
local function box(x,y,w,h,paint)
  for j=y,y+h-1 do
    for i=x,x+w-1 do
      local color=paint
      if type(paint)=="function" then color=paint(i-x,j-y,i,j) end
      if color then c:px(i,j,color) end
    end
  end
end
local function oval(x,y,w,h,paint)
  box(x-w,y-h,2*w+1,2*h+1,function(_,_,i,j)
    local u,v=(i-x)/w,(j-y)/h
    local d=sqrt(u*u+v*v)
    if d<=1 then return paint(u,v,(1-d)*h,i,j) end
  end)
end
local function stud(x,y)
  box(x-1,y-1,3,3,copper[1])
  box(x-1,y-1,2,2,copper[5])
  c:px(x-1,y-1,copper[8])
end
local function tube(x,y,r,h,light)
  box(x-r,y,r*2+1,h,function(u,v)
    if u==0 or u==2*r or v==h-1 then return copper[1] end
    local f=u/r
    return shade(copper,light+(v==0 and 1 or 0)+3*math.exp(-((f-.62)*4)^2)-f+.45*sin(v*.3+u))
  end)
end
tube(163,2,7,55,4)
for _,y in ipairs{5,27} do
  tube(163,y,10,7,5)
  stud(168,y+3)
end
-- Bent return pipe. Ribbed turns and two loads of windblown snow.
local bends={{173,49},{204,49},{217,54},{224,68},{232,121},{240,129},{253,131},{257,143},{257,169}}
for j=2,#bends do
  local a,b=bends[j-1],bends[j]
  local dx,dy=b[1]-a[1],b[2]-a[2]
  local len=sqrt(dx*dx+dy*dy)
  box(a[1]-6,a[2]-6,dx+13,dy+13,function(_,_,x,y)
    local u,v=x-a[1],y-a[2]
    local t=math.max(0,math.min(1,(u*dx+v*dy)/(len*len)))
    local d=sqrt((u-t*dx)^2+(v-t*dy)^2)
    if d>6 then return end
    local k=(u*dy-v*dx)/len
    if d>=5 then return copper[1] end
    return shade(copper,3.8-.2*k+(abs(k+2)<1 and 2 or 0))
  end)
end
for _,p in ipairs{{227,79},{230,104},{255,146}} do tube(p[1],p[2],8,5,4) end
for _,x in ipairs{188,199,241} do
  local y=x==241 and 123 or 42
  box(x,y,5,15,function(u,v) return shade(copper,(u==0 or u==4) and 1 or 6-v*.23) end)
end
local function drift(x,y,w,h)
  oval(x,y,w,h,function(u,v,d)
    return shade(snow,4.2-u-1.6*v+.4*sin(11*u+v))
  end)
end
drift(206,43,17,5)
drift(216,46,8,5)
drift(247,124,11,4)

c=s:layer("wool")
-- The felt gores converge on the top button. Bands follow the wall.
box(21,27,215,149,function(_,_,x,y)
  local u,v=(x-128)/107,(y-132)/105
  local d=u*u+v*v
  if d>1 then return end
  if d>.977 or y==175 then return "outline" end
  local width=sqrt(1-v*v)
  local a=u/width
  local f=5.9-2.25*u-1.7*v-1.4*d+.28*sin(.37*x+.19*y)+.18*sin(.72*y-.14*x)
  local seam=math.min(abs(a-.22),abs(a+.77),abs(a-.91))*107
  if seam<2.1 then
    if y%21<4 then return shade(copper,5-seam) end
    return shade(copper,3.8-seam+sin(y*.2))
  end
  local b=y+4*u*u
  for _,row in ipairs{80,141} do
    local delta=abs(b-row)
    if delta<7 then
      if delta>5.8 then return braid[2] end
      local zig=abs((x+4*u*u)%16-8)-4
      if abs(b-row-zig)<1.2 or delta>4.7 then return shade(felt,f+1) end
      return shade(braid,f-1.6)
    end
  end
  if seam<5 or y>165 then f=f-1 end
  if (x-189)^2+(y-109)^2<23^2 then f=f-2 end
  return shade(felt,f)
end)
-- Snow ledge across the crown.
for x=43,170 do
  local u=(x-128)/109
  local y=floor(131-111*sqrt(1-u*u))
  local h=floor(10+sin(x*.26)+1.4*sin(x*.13)+3*cos(x*.08))
  box(x,y,1,h+3,function(_,v)
    if v>=h+1 then return felt[3] end
    return shade(snow,5.6-.23*v-u+.4*sin(x*.16+v*.5))
  end)
end
tube(119,31,9,7,5)
tube(119,27,6,5,4)
box(94,37,37,37,function(_,v,x)
  local u=abs(x-119+v*.61)
  if u>8 then return end
  if u>6 or v==36 then return copper[2] end
  return shade(copper,4+sin(v*.44)+u*.14)
end)
stud(109,53)
local function rim(x,y,w,h,r,n)
  oval(x,y,w,h,function(u,v,d)
    if d<1.25 or abs(d-r)<1 then return copper[1] end
    if d>r then return end
    local gloss=1.2*sin(8*math.atan(v,u))
    return shade(copper,4.6-.9*u-v+gloss+(d<2.6 and 1.6 or 0)-(d>r-2 and 1 or 0)+3.4*v^5)
  end)
  for j=0,n-1 do
    local t=j*2*math.pi/n
    stud(floor(x+w*(1-r/h*.5)*cos(t)+.5),floor(y+(h-r*.5)*sin(t)+.5))
  end
end
local function window(x,y,w,h)
  oval(x,y,w,h,function(u,v,d)
    if abs(u*w)<1.5 or abs(v*h)<1.5 then return shade(copper,3.8-u-v) end
    return shade(heat,5+d*.22+v+.3*sin(8*u+2*v))
  end)
  rim(x,y,w,h,5,4)
  stud(x,y)
end
window(186,106,18,19)
c=s:layer("hearth")
oval(92,123,48,52,function(u,v,d,x,y)
  if y>157 then return shade(heat,4.1+v*2+sin(y*1.6)*.6) end
  return shade(copper,4+.6*sin(x*.5)-1.4*u+.7*v+(x%12==1 and -2 or 0))
end)
-- Iron stove and damper.
tube(108,79,5,47,3)
for _,y in ipairs{95,114} do tube(108,y,6,4,4) end
box(91,120,34,37,function(u,v)
  if u==0 or u==33 or v==36 then return copper[1] end
  return shade(copper,2.4+.4*sin(u*.4)+(u<4 and 1 or 0))
end)
for _,y in ipairs{120,154} do tube(108,y,18,4,3) end
for _,x in ipairs{95,120} do tube(x,157,2,5,3) end
oval(108,141,13,13,function(u,v,d,x,y)
  if d<1 then return copper[1] end
  if d<3 then return shade(copper,5-u-v) end
  if x==104 or x==112 then return copper[3] end
  return shade(heat,5.3+3*v+1.4*sin(u*11+v)+.15*d)
end)
box(97,150,23,2,copper[3])
-- Tasseled wrap and wooden chest beside the fire.
box(64,89,26,34,function(u,v)
  if u+v*.12>25 then return end
  return shade(copper,6.1+sin(u*.52+v*.18)+.6*sin(v*.26+u*.6)-(v>29 and 1 or 0))
end)
for x=65,85,3 do box(x,123,2,4+x%4,copper[6+x%2]) end
box(62,142,24,17,function(u,v)
  if v==0 or u==23 or v==16 or v==5 then return copper[1] end
  if u==16 or u==17 then return copper[6] end
  return shade(copper,4.7+sin(v*.6+u*.1)-u*.06)
end)
stud(79,149)
rim(92,123,48,52,10,16)
box(69,169,47,7,function(u,v)
  if u<2*v or u>46-2*v then return end
  return shade(copper,7.8-.15*v-abs(u-19)*.064+.36*sin(u*.4+v))
end)
tube(144,120,8,7,5)
stud(147,123)
-- Open timber door, its lower lip reflecting the hearth.
c=s:layer("door")
oval(30,126,28,49,function(u,v,d)
  return d<2 and copper[1] or shade(copper,4-u-v+sin(v*9))
end)
oval(34,126,26,49,function(u,v,d,x,y)
  local grain=x+.8*sin(y*.18+x*.12)
  return shade(copper,4.1+2.9*v+u*.45+.45*sin(grain*1.9)+.25*sin(y*.34+grain)+(x%8==0 and -1.4 or 0))
end)
rim(34,126,26,49,8,14)
window(35,113,13,18)
oval(20,133,4,7,function(u,v,d)
  if d<2.8 then return shade(copper,4-u-v+sin(d*1.8)) end
end)
stud(20,127)
return s
