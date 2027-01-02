-- Honey Lock. Axes and shading in native scene pixels.
local palette={table.unpack((require("palette")))}
local function ramp(prefix, colours)
  local r={"outline"}
  for hex in colours:gmatch("%x+") do
    local id=prefix..#r
    palette[#palette+1]={id,"#"..hex}
    r[#r+1]=id
  end
  return r
end
local wood=ramp("oak","352031 492737 623133 814131 a95c3b c57a50 e79d60 ffce87")
local brass=ramp("sun","4a2421 77351a a65319 d07a23 f3a83b ffd475 fff2b3 fffff0")
local copper=ramp("pot","48212c 69282a 903728 bc4a26 e66d33 ff984c ffc078 fff1bd")
local syrup=ramp("drop","6b210d 9b3107 cd4b01 ef7400 ff9b03 ffc410 ffe95f fff7ac fffff0")
local s=px.sprite{w=352,h=256,palette=palette}
local c=s:layer("Honey Lock")
local sin,cos,abs,min,max,sqrt=math.sin,math.cos,math.abs,math.min,math.max,math.sqrt
local function int(n) return math.floor(n+.5) end
local function put(x,y,r,v) c:px(int(x),int(y),r[min(#r,max(1,int(v)))]) end
local function stud(x,y,r)
  c:circle(x,y,r+1,wood[2],true)
  c:circle(x,y,r,brass[4],true)
  c:circle(x-1,y-1,r-1,brass[6],true)
  c:px(x-1,y-1,brass[9])
end

-- Oak frame with mortised braces and plated pins.
local function beam(x,y,u,v,r,light)
  local h=abs(u-x)>abs(v-y)
  local n=max(abs(u-x),abs(v-y))
  for i=0,n do
    for j=-r,r do
      local g=j+.56*sin(i*.09+x)+.23*sin(i*.19+j)
      local t=light+.5*sin(g*2.7)+.4*sin(g*1.6)+.25*sin(i*.26+j)
      if j>r*.5 then t=t-1.6 end
      if j==1-r then t=light+1.8+.6*sin(i*.2) end
      if abs(j)==r or i==0 or i==n then t=1 end
      put(x+i*(u-x)/n+(h and 0 or j),y+i*(v-y)/n+(h and j or 0),wood,t)
    end
  end
end
beam(114,94,114,255,9,4)
beam(41,222,128,133,9,4)
beam(285,140,332,209,10,4)
beam(329,114,329,255,8,4.7)
beam(275,213,338,213,7,5)
stud(329,213,3)
beam(39,255,39,111,8,5)
beam(31,119,74,119,6,5.4)
beam(30,222,72,222,7,5)
stud(39,119,2)
beam(39,222,68,247,7,4)
beam(74,114,140,164,8,4)
beam(77,122,160,40,9,6)
beam(73,119,177,119,10,5.5)
beam(71,93,71,255,11,6)
beam(60,119,84,119,11,5)
stud(71,119,4)
beam(276,155,332,99,11,5)
beam(281,144,281,255,11,5.5)
beam(106,167,292,167,10,4.7)
beam(269,167,293,167,11,5.6)
stud(281,167,4)
stud(71,192,2)

-- End grain on the barrel head and long staves on the lofted side.
local a,b=cos(.38),sin(.38)
local function grain(u,v)
  local z=u+sin(v*.07+u*.14)*.72+.35*sin(v*.21)
  return .49*sin(z*1.23)+.4*sin(z*2.4)+.43*sin(z*.44+v*.035)
end
local function hoop(d,w,l)
  if d<1 or d>w-1 then return 1 end
  if d<2 then return l+2 end
  if d>w-2 then return l-2 end
  return l
end
for y=1,178 do
  for x=111,350 do
    local dx,dy=x-210,y-95
    local u,v=a*dx+b*dy,a*dy-b*dx
    local radius=sqrt((u/89)^2+(v/68)^2)
    if radius<=1 then
      local d=(1-radius)*76
      local l=5.58-v*.019-u*.008
      if d<8 then
        put(x,y,brass,hoop(d,8,l+sin(u*.09+v*.035)))
      else
        local z=u+v*.08
        local p=z%14
        local t=l+.72*sin(math.floor(z/14)*7.6)+grain(z,v)
        if p<1 then t=2 elseif p<2 then t=t+1.4 end
        if d<11 or (u+2)^2+(v-7)^2<24^2 then t=t-2 end
        local brace=v-22-u*u*.005
        if abs(brace)<4.5 then
          put(x,y,brass,hoop(brace+4.5,9,l-1))
        else
          put(x,y,wood,t)
        end
      end
    else
      -- Project the side between two ellipses along the barrel's axis.
      local du,dv=a*53-b*19,-a*19-b*53
      local m=(du/89)^2+(dv/68)^2
      local q=(u*du/89^2+v*dv/68^2)/m
      local z=(u*dv-v*du)/(89*68*sqrt(m))
      if q>0 and abs(z)<=1 then
        local t=q-sqrt((1-z*z)/m)
        if t>=0 and t<=1 then
          local side=math.asin(z)*68
          local light=4.4+z*2
          local h=min(abs(t-.43),abs(t-.91))*52
          if h<4.2 then
            put(x,y,brass,hoop(h+4.2,8.4,light+.8+sin(side*.14)))
          else
            local l=light+grain(side,t*59)+.55*sin(math.floor(side/13)*3)
            if side%13<1.3 or h<6 or t<.05 then l=2 end
            if t>.97 or abs(z)>.989 then l=1 end
            put(x,y,wood,l)
          end
        end
      end
    end
  end
end
for i=0,15 do
  local t=i*math.pi/8
  local u,v=84*cos(t),64*sin(t)
  stud(int(210+a*u-b*v),int(95+a*v+b*u),2)
end

-- Tap with a bolted flange, rolled lip and T handle.
local function ring(x,y,r,h,w)
  for i=-r,r do
    for j=-h,h do
      local d=(1-sqrt((i/r)^2+(j/h)^2))*r
      if d>=0 and d<=w then
        local l=5.1-1.6*i/r-j/h+1.6*sin(i*.36+j*.12)
        put(x+i,y+j,brass,hoop(d,w,l))
      end
    end
  end
end
c:circle(210,95,24,wood[2],true)
c:circle(210,95,19,brass[4],true)
ring(210,95,24,24,10)
for i=-2,2 do stud(210+int(19*cos(i*.75)),95+int(19*sin(i*.75)),2) end
for i=0,30 do
  local x,y=217-i,92+int(i*.52)
  for j=-18,18 do
    local tone=4.8-j*.09+1.8*cos((j+12)*.45)
    if i%10==0 then tone=tone-2 elseif i%10==1 then tone=tone+2 end
    if abs(j)==18 then tone=1 end
    put(x,y,brass,tone)
  end
end
ring(196,102,21,21,4)
for y=58,88 do
  local r=(y>79 and 9 or y%12<5 and 7 or 5)
  for i=-r,r do put(189+i+int((y-58)*.13),y,brass,abs(i)==r and 1 or 5-i*.25+2*cos(i+2)-(y%12==0 and 4 or 0)) end
end
for i=-24,24 do
  for j=-4,4 do put(189+i,58+j-int(i*.14),brass,({1,7,9,7,6,5,4,3,1})[j+5]) end
end
for _,i in ipairs({-24,0,24}) do stud(189+i,58-int(i*.14),6) end
c:circle(187,106,21,wood[2],true)
ring(187,106,22,22,7)

-- Hammered copper vat. Compress the spiralling ridges of the pool in elevation.
for y=185,255 do
  for i=-92,92 do
    local r=sqrt((i/92)^2+((y-205)/17)^2)
    local l=4.9-i*.014+2.6*math.exp(-((i+44)^2)/175)+.55*sin(i*.21)
    local speck=sin(math.floor(i*.41)*3.1+math.floor(y*.39)*1.78)
    if abs(i)<89-(y-205)*.08 and y>=205 then
      put(176+i,y,copper,l+.59*speck+.35*sin(i*.4+y*.55)-(y<229 and 1.8 or 0))
    end
    if r<=1 then
      local h=y-206
      local d=sqrt(i*i+(h*6)^2)
      if r>.936 or d>83 then
        put(176+i,y,copper,r>.98 and 1 or r>.96 and l+2 or r>.94 and l+1 or l-1)
      else
        local phase=.59*d-math.atan(h*6,i)+.37*sin(i*.17)
        put(176+i,y,syrup,4.85+1.48*sin(phase)+.47*sin(phase*2)-i*.014+.62*sin(i*.26))
      end
    elseif y>205 and r<1.27 and abs(i)<=92 then
      local depth=y-205-17*sqrt(1-(i/92)^2)
      if depth<5 then put(176+i,y,copper,depth>4 and 1 or l+.5+speck*.5) end
    end
  end
end
for _,x in ipairs({91,261}) do
  stud(x,219,6)
  ring(x,230,9,14,5)
end

-- One viscous strand. The neck narrows and folds out into the pool.
for y=97,207 do
  local top=max(0,(124-y)/27)
  local base=max(0,(y-173)/34)
  local w=(13+3*top+26*base^4)*sqrt(min(1,(y-96)/10))
  local cx=176+11*top^2-6*base^3
  for x=int(cx-w),int(cx+w) do
    local u=(x-cx)/w
    local f=u+.09*sin(y*.08)+.04*sin(y*.17+u*5)
    local t=5.6+.98*sin(11*f+y*.08)+.55*sin(22*f)-top^6*3
    if abs(f+.68)<.09 and y>105 then t=t+2.4+.68*sin(y*.24) end
    if abs(f-.45)<.12 then t=t+1.8+.6*cos(y*.23) end
    if abs(u)>.84 then t=u<0 and 6.1+.68*cos(y*.1) or 4 end
    if abs(u)>.95 then t=2 end
    if y>200 then t=t+.95*cos(y*1.5+f*3) end
    if y>207-3*u*u then t=3.7+.55*cos(f*6) end
    put(x,y,syrup,t)
  end
end
for j=0,6 do
  for i=-42,42 do
    local ridge=j+3*(i/42)^2
    if ridge<4 then
      put(173+i,206+j,syrup,5.3+1.4*cos(ridge*1.8+i*.036)-i*.034)
    end
  end
end
-- Broken reflections hug the pressure fold and the brighter side of each ring.
for _,p in ipairs({
  {177,105,173,110},{172,113,171,116},{170,117,170,118},
  {166,141,166,144},{184,156,184,158},{166,180,165,184},
  {163,192,161,195},{157,199,151,202},{146,205,151,205},
  {139,209,146,210},{153,212,162,212},{117,208,120,209},
  {193,208,198,207},{168,215,178,215},{155,217,158,217}
}) do c:line(p[1],p[2],p[3],p[4],syrup[10]) end
for _,p in ipairs({{114,219,129,220},{131,220,135,220},{160,222,176,222},
                   {95,199,104,197},{125,232,125,234},{133,241,133,242}}) do
  c:line(p[1],p[2],p[3],p[4],copper[9])
end
c:outline("outline")
return s
