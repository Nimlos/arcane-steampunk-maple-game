-- Hairline crack. A mended terracotta cistern feeds a few scarlet poppies.
-- 425 x 247 side view behind the path. Light travels over the left shoulder.
local palette = {table.unpack((require("palette")))}
local function ramp(name, hexes)
  local colours = {}
  for hex in hexes:gmatch("%x+") do
    local id = name..(#colours+1)
    palette[#palette+1] = {id, "#"..hex}
    colours[#colours+1] = id
  end
  return colours
end
local clay = ramp("clay", "40212a 5a2c2c 763530 903e31 ad4c34 c95b39 e57344 f99055 ffae6d ffd698")
local slip = ramp("slip", "884033 a75841 c17351 da9161 edab76 fbc992 ffdea4 fff0c0")
local metal = ramp("band", "442426 814323 b57330 d69a40 f5c668 ffe597 fffbd0")
local water = ramp("silver", "304156 508299 8fbfe0 d0f5ff fffffe")
local green = ramp("leaf", "37351a 47500e 657d10 92ae12 bdd12a e5ed62")
local red = ramp("poppy", "65172a 9f1121 cf1014 f4260a ff501b ff9751")
local s = px.sprite{w=425,h=247,palette=palette}
local c = s:layer("cistern")
c:line(35,246,413,246,clay[1])
c:line(36,245,342,245,clay[2])
local abs, sqrt, sin, floor = math.abs, math.sqrt, math.sin, math.floor
local function round(x) return floor(x+.5) end
local function shade(r,t)
  return r[math.max(1,math.min(#r,round(t)))]
end

-- Broken patches of fired colour and scuffs follow the wheel marks.
local function grain(x,y)
  local a = sin(.084*x+.052*y)*sin(.105*y-.044*x)
  local b = sin(floor((x+y*.3)/5)*9+floor((y+a*4)/3)*7)
  local d = sin(floor((x-y*.3)/2)*33+floor(y/2)*15)
  return a*.46+b*.18+d*.13+(b+d>1.82 and .67 or 0)
end

-- The arches, fans and pointed leaves are painted onto the curved surface.
local function petal(x,y,u,v,r)
  local t=(x*u+y*v)/(u*u+v*v)
  if t<=0 or t>=1 then return false end
  local w=abs(x*v-y*u)/sqrt(u*u+v*v)
  return w<r*(sin(math.pi*t)^.65)*(.6+t*.67) and (w>.56 or t>.73)
end
local function paint(u,y)
  if y<90 then
    local v=y-54
    local a=abs((u+16)%32-16)
    return abs(v+4)<1.9 or abs(v-23)<1.9 or
      (v>=0 and v<=19 and a>=v*.75-8 and a<=v*.81+1)
  end
  if y>160 then return false end
  local x=abs((u+55)%110-55)
  local h=156-y
  if abs(h)<1.8 then return true end
  if h<0 then return false end
  local arc=sqrt(x*x+h*h)
  if abs(arc-53)<2.8 then return true end
  return petal(x,h,0,40,9) or petal(x,h,21,30,7) or petal(x,h,31,13,6) or
    petal(55-x,h-25,0,43,7) or petal(55-x,h-25,20,33,5)
end
for y=14,245 do
  local radius = 109*sqrt(1-((y-142)/122)^2)
  if y<42 then radius=62+((y-34)/6)^2 end
  local r=round(radius)
  for x=111-r,111+r do
    local u=(x-111)/radius
    local nx,ny=(x-111)/109,(y-142)/122
    local nz=sqrt(math.max(0,1-nx*nx-ny*ny))
    local light=4.4+2.9*nz-2.4*nx-2.95*ny
    local g=grain(x,y)
    local v=y-6*u*u*(1-y/173)
    local band=math.asin(math.max(-1,math.min(1,u)))*103
    local tone
    if y<42 then
      light=5.1+1.4*sqrt(math.max(0,1-u*u))-2*u
      if y<31+u*5-3*u*u then light=light-2.65 end
      tone=shade(clay,light+g)
    elseif paint(band,v) and g>-.69 then
      tone=shade(slip,light-2+g)
    else
      if abs(v-46)<1 or abs(v-80)<1 or abs(v-159)<.9 then light=light-.88 end
      if v>159 then light=light-.53 end
      tone=shade(clay,light+g)
    end
    if abs(x-111)==r then tone=clay[1] end
    c:px(x,y,tone)
  end
end
-- Rolled lip. A narrow, polished top plane turns under at the ends.
for x=34,188 do
  local u=(x-111)/77
  local k=math.max(0,abs(u)-.91)*10
  local edge=round(2+7*u*u+6*k*k)
  local bottom=round(20+7*u*u-6*k*k)
  for y=edge,bottom do
    local t=8-2*u-2.8*u*u+grain(x,y)
    if y-edge<=2 then t=t+2 end
    if y>=bottom-5 then t=t-2.8 end
    if y==bottom-6 then t=t-1.6 end
    if y==edge or y==bottom or abs(u)==1 then t=1 end
    c:px(x,y,shade(clay,t))
  end
end

local function fissure(path)
  for _,p in ipairs({{-2,slip[4]},{2,clay[3]},{-1,clay[2]},{1,clay[1]},{0,"outline"}}) do
    local line={}
    for _,q in ipairs(path) do line[#line+1]={q[1]+p[1],q[2]} end
    c:path(line,p[2])
  end
end
fissure({{61,6},{58,12},{58,17},{67,26},{69,39},{63,52},{65,58},{63,72},{71,85}})
c:path({{71,85},{74,96},{85,105},{85,111},{95,119}},clay[2])
c:path({{144,84},{157,87},{165,93},{178,96}},clay[2])
c:path({{173,68},{172,76},{176,82},{174,87},{178,96}},clay[2])
fissure({{178,96},{188,106},{189,116},{196,131},{198,142},{193,159},{194,176},{190,191}})
local function staple(x,y,w,dy)
  for i=0,w do
    local j=y+round(dy*i/w)-round(sin(math.pi*i/w))
    local bevel=math.max(0,2-math.min(i,w-i))
    for k=-5+bevel,7-bevel do
      local t=4.8+.65*sin(i*.36)+.27*sin(i*1.17)-i/w
      if k>=5 then t=1 elseif k>=3 then t=2 elseif k==-4 then t=6.6 end
      if i==0 or i==w or k==-5+bevel or k==5-bevel then t=1 end
      c:px(x+i,j+k,shade(metal,t))
    end
  end
  for _,i in ipairs({6,w-6}) do
    local a,b=x+i,y+round(dy*i/w)-1
    c:circle(a,b+1,3,metal[1],true)
    c:circle(a,b,3,metal[2],true)
    c:circle(a,b,2,metal[5],true)
    c:line(a-1,b-1,a,b-2,metal[7])
    c:line(a,b+2,a+2,b,metal[3])
  end
end
staple(46,34,41,-5)
staple(43,67,43,-1)
staple(170,116,34,3)
staple(176,164,32,3)

-- A fallen length of terracotta carries the trickle. Water stays two pixels
-- wide at the foot of the channel so the bright thread survives at 1x.
local channel={{185,196},{191,198},{203,204},{226,210},{255,215},
               {268,219},{283,227},{297,231},{318,234},{338,242},{352,244}}
for i=2,#channel do
  local a,b=channel[i-1],channel[i]
  for x=a[1],b[1] do
    local h=round(a[2]+(x-a[1])*(b[2]-a[2])/(b[1]-a[1]))
    local width=round(4.5-2.7*(x-185)/167)
    for y=h-width,245 do
      local v=y-h
      local grainValue=grain(x,y)
      local t=4.5+grainValue-.046*v+sin(.22*x+.052*y)*.57
      local crack=(x+sin(y*.43)+.24*v+sin(.061*x)*6)%26
      if crack<2 then t=t-1.6 elseif crack<4 then t=t+.85 end
      local col=shade(clay,t)
      if v==-width or x==185 or y==245 then col=clay[1]
      elseif v==-width+1 then col=slip[4]
      elseif v==-2 or v==2 then col=water[1]
      elseif v==-1 then col=water[3]
      elseif v==0 then col=water[5]
      elseif v==1 then col=water[2]
      elseif v<=width+1 then col=shade(slip,6+grainValue)
      elseif v==width+2 then col=clay[2] end
      c:px(x,y,col)
    end
  end
end
c:path({{190,188},{189,194},{190,197},{194,199}},water[2])
c:path({{191,188},{190,194},{191,198},{194,199}},water[5])
c:path({{191,193},{192,197},{194,198}},water[3])
local function shard(x,y,w,h,t)
  c:poly({{x-w,y-2},{x-w+2,y-h+3},{x,y-h},{x+w-3,y-h+2},{x+w,y-2},{x+1,y}},clay[2])
  c:poly({{x-w+1,y-2},{x-w+3,y-h+3},{x,y-h+1},{x+w-4,y-h+3},{x+2,y-2}},clay[t])
  c:path({{x-w+2,y-h+3},{x,y-h},{x+w-4,y-h+2}},slip[5])
  c:line(x-w+2,y-h+4,x+2,y-h+2,clay[t+1])
end
shard(185,245,21,15,5)
shard(216,245,17,13,6)
shard(238,245,11,9,5)
shard(272,245,17,8,4)
shard(150,245,13,9,6)
-- Broken painted pot at the foot, still carrying part of a fan.
c:poly({{14,219},{39,205},{62,197},{82,195},{77,208},{77,232},{63,244},{37,245}},clay[1])
c:poly({{16,219},{39,206},{63,198},{80,196},{75,207},{75,232},{61,243},{37,244}},clay[6])
c:path({{17,220},{39,207},{63,199},{80,197},{76,206}},slip[7])
c:path({{22,225},{43,213},{61,207},{75,206}},clay[3])
for y=210,241 do
  for x=33,74 do
    local u,v=x-64,239-y
    if petal(u,v,-10,28,5) or petal(u,v,6,26,4) or petal(u,v,-24,14,4) then
      c:px(x,y,shade(slip,5.6+grain(x,y)))
    end
  end
end
shard(42,245,12,8,5)
shard(86,245,16,12,4)
shard(114,245,12,17,7)

-- The only green in the dry wash. Bright leaf tips surround dark stems.
local heads={{363,202,12},{386,211,10},{402,217,8},{372,220,12},{390,230,7}}
local buds={{342,216},{350,209},{383,194},{397,203},{411,216}}
for _,group in ipairs({buds,heads}) do
  for _,p in ipairs(group) do
    local x,y=p[1],p[2]
    local lean=round((378-x)*.19)
    c:path({{x,y},{x+1,y+5},{x+lean,245}},green[1])
    c:line(x,y+5,x+lean-1,244,green[3])
    if not p[3] then
      c:ellipse(x,y,2,3,green[2],true)
      c:ellipse(x-1,y-1,1,2,green[5],true)
      c:line(x,y-2,x+1,y-1,red[4])
    end
  end
end
local function leaf(x,y,dx,dy,k)
  local tx,ty=x+dx,y+dy
  local mx,my=x+round(dx*.67),y+round(dy*.67)
  local p,q=round(-dy*.18),round(dx*.18)
  c:poly({{x,y},{mx+p,my+q},{tx,ty},{mx-p,my-q}},green[k])
  c:poly({{x,y},{mx-p,my-q},{tx,ty}},green[k+1])
  c:line(mx-p,my-q,tx,ty,green[k+2])
end
for i=0,5 do
  local x=348+i*12
  c:ellipse(x,240,10,5,green[1],true)
  for j=-3,3 do
    leaf(x,243,j*4,-12-round(5*sin(i+j*3)),1+(i+j)%2)
  end
end
for i=1,16 do
  leaf(342+i*4,245,round(10*sin(i*8)),-6-i%7,2+i%3)
end
for _,p in ipairs(heads) do
  local x,y,r=table.unpack(p)
  local tilt=round(2*sin(x))
  for _,pet in ipairs({{-.61,-.12},{.61,-.15},{-.25,-.36},{.19,-.37}}) do
    local a,b=x+round(pet[1]*r),y+round(pet[2]*r+tilt*pet[1])
    local w,h=round(.43*r),round(.39*r)
    c:ellipse(a,b,w,h,red[1],true)
    c:ellipse(a,b,w-1,h-1,red[4],true)
    c:line(a-1,b-h+1,a-w+1,b-1,red[5])
    c:line(a,b+1,x,y+2,red[3])
  end
  c:ellipse(x,y+1,round(.38*r),round(.22*r),"outline",true)
  c:line(x-1,y+1,x+1,y,metal[6])
  c:px(x-2,y,metal[4])
  for _,dir in ipairs({-1,1}) do
    local a,b=x+dir*round(.36*r),y+round(.31*r+tilt*dir*.6)
    local w,h=round(.58*r),round(.28*r)
    c:ellipse(a,b,w,h,red[2],true)
    c:ellipse(a,b,w-1,h-1,red[3],true)
    local reach=dir*(w-1)
    c:poly({{a-reach,b},{a,b-h+1},{a+reach,b-h},{a+reach,b-1},{a,b+h-1}},red[4])
    c:line(a,b-h+1,a+reach,b-h,red[5])
    if dir<0 then c:px(a+reach,b-h,red[6]) end
  end
end
return s
