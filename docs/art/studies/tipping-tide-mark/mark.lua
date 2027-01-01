-- Two scallop cups on a pegged oak balance. Ground contact (173,211).
local p={table.unpack((require("palette")))}
local function ramp(prefix, colours)
  local out={}
  for hex in colours:gmatch("%x+") do
    local name=prefix..(#out+1)
    p[#p+1]={name,"#"..hex}
    out[#out+1]=name
  end
  return out
end
local wood=ramp("oak","281f2b 402938 593338 754439 965b40 b97b4e d99965 ffd28c")
local gold=ramp("pin","36232a 613624 8e4d25 b87227 dc9639 f7c45c ffe58b fff8c2")
local shell=ramp("lip","54283a 883648 b34a49 d85d50 f37e5b ff9e6d ffbe87 ffdaa5 fff1cc fffbe1")
local pearl=ramp("nacre","7a3944 a35154 c4776b e7997b fbb185 ffcca0 ffe1b7 fff7df")
local sea=ramp("tide","285c71 278594 38a8ae 60cace 93e8da c6f9e3 fffff0")
local s=px.sprite{w=360,h=212,frames=12,palette=p}
local sqrt,sin,cos,abs,min,max=math.sqrt,math.sin,math.cos,math.abs,math.min,math.max
local tau=2*math.pi
local function round(x) return math.floor(x+.5) end
local function shade(a,v) return a[max(1,min(#a,round(v)))] end
local c=s:cel("balance",1)

-- Resolve a cut timber in its own grain coordinates. The two straps at
-- each end of the arm clamp the cup saddles to the beam.
local function timber(x0,y0,x1,y1,r,arm)
  local dx,dy=x1-x0,y1-y0
  local length=sqrt(dx*dx+dy*dy)
  dx,dy=dx/length,dy/length
  for x=min(x0,x1)-r,max(x0,x1)+r do
    for y=min(y0,y1)-r,min(210,max(y0,y1)+r) do
      local u,v=(x-x0)*dx+(y-y0)*dy,(x-x0)*(-dy)+(y-y0)*dx
      local edge=min(u,length-u)
      local d=min(edge,r-abs(v))
      local b=arm and min(abs(u-16),abs(u-51),abs(u-length+21),abs(u-length+54)) or abs(u-30)
      local t=v+.55*sin(.12*u+.5*v)+.28*sin(.24*u)
      local col=4.8+.7*sin(2*t)+.47*sin(t*4.4)-v*.12
      if v>r-5 then col=col-1.6 end
      if v<2.5-r or u<5 then col=7+sin(u*.22) end
      if edge<1.2 or d<1 then col=1 end
      if arm and v<0 and b<12 then col=col-1.4 end
      if b<5 and not arm and abs(v)<r+2 then
        local g=4.6-.19*v+.6*sin(v*.8)
        if b>3.7 or abs(v)>r+.6 then g=1
        elseif b>2.7 or v<1-r then g=7
        elseif abs(v)<2 and b<2 then g=v<0 and 8 or 2 end
        c:px(x,y,shade(gold,g))
      elseif d>=0 then c:px(x,y,shade(wood,col)) end
    end
  end
end
timber(111,220,174,128,12)
timber(235,220,174,128,12)
timber(35,67,311,199,9)

local function pivot(x,y,r)
  for i=-r,r do
    for j=-r,r do
      local a=sqrt(i*i+j*j)/r
      local l=-(i+j)/r
      local g=4.2+l*1.65+.65*cos(math.atan(j,i)*5)
      if a>.94 or abs(a-.54)<.04 or abs(a-.23)<.035 then g=1
      elseif a>.86 or abs(a-.48)<.04 or a<.22 then g=5+l*2.7
      elseif a>.8 then g=4-l*2
      elseif a<.4 then g=4.7+4*l end
      if a<=1 then c:px(x+i,y+j,shade(gold,g)) end
    end
  end
end
pivot(173,133,24)
for i=0,9 do
  local a=tau*i/10
  local x,y=173+round(cos(a)*16),133+round(sin(a)*16)
  c:circle(x,y,2,gold[2],true)
  c:circle(x,y-1,1,gold[5],true)
  c:px(x-1,y-1,gold[8])
end

-- Rays meet below each hinge. Growth bands bend towards the scalloped
-- margin and the colour deepens in the lee of each flute.
local function cup(cx,cy,w,h,tilt,full)
  local front=full and 11 or 17
  local back=full and 13 or 19
  local base=full and -10 or 0
  for i=-w,w do
    local x=cx+i
    local u=i/w
    local q=sqrt(1-u*u)
    local rim=cy+tilt*i
    local foot=round(rim+h*q-(tilt+.09)*i*q)
    local function rib(y) return math.atan(i-base,cy+h+11-y)*27 end
    local top=round(rim-back*q-2*q*cos(29*u))
    local near=round(rim+front*q+2.6*q*cos(rib(rim+front*q)))
    for y=top,foot do
      local a=rib(y)
      local t=(y-near)/max(1,foot-near)
      local band=sin(21*t+.3*cos(a)+u*3)+.45*sin(38*t)
      local colour
      if y==top or y==foot or abs(i)==w then colour=shell[1]
      elseif y<near then
        local light=5.6+u*1.25+cos(29*u*(1+.012*(y-top)))*.85-(y-top)*.065
        colour=shade(pearl,light+.5*sin(.48*(y-top)))
        if y-top<4 then colour=shell[9] end
        if full and y-top>=4 or not full and y>=134+3*u*u and abs(u)<.64 then
          local wave=sin(.61*y+.1*x)+sin(1.37*y-.16*x)
          colour=shade(sea,3.8+wave)
          if y-top==4 or y==134 then colour=sea[7] end
        end
      else
        local light=4.7-1.6*u+1.65*cos(a+1.07)+t*1.9
        if cos(a)<-.90 then light=light-1.15 end
        if band>.7 then light=light+.95 elseif band<-.9 then light=light-.7 end
        if t>.79 then light=light-2.7*(t-.79)/.21 end
        if y==near then light=3
        elseif y-near<4 then light=9.35-.7*u+cos(a)*.5
        elseif y-near<6 then light=light-.85 end
        colour=shade(shell,light)
      end
      c:px(x,y,colour)
    end
  end
end
cup(84,26,79,54,.222,true)
cup(285,125,70,53,-.01,false)
-- The cupped brass seats curl up at the ends.
local function saddle(x,y)
  for i=-31,31 do
    local v=round(y+.42*i-.009*i*i)
    for k=0,5 do
      c:px(x+i,v+k,shade(gold,({1,7,5,4,3,1})[k+1]+.6*sin(i*.36)))
    end
    if abs(i)==27 then pivot(x+i,v,4) end
  end
end
saddle(74,77)
saddle(275,174)
-- Through-bolts lock the saddles against the beam face.
for _,x in ipairs({49,81,262,292}) do
  local y=133+round((x-173)*.478)
  for i=-16,16 do
    for j=-16,16 do
      local u,v=(i+.478*j)*.902,(j-.478*i)*.902
      if abs(u)<6 and abs(v)<12 then
        local light=5-v*.17+sin(v*.7)
        if abs(u)>4.8 or abs(v)>10.6 then light=1
        elseif u< -3.7 or v< -9 then light=7 end
        c:px(x+i,y+j,shade(gold,light))
      end
    end
  end
  pivot(x,y,4)
end
for f=1,11 do s:cel("balance",f+1):copy_from(c) end

for f=0,11 do
  local w=s:cel("water",f+1)
  local t=f/12
  local function arc(u)
    return 35+25*u+76*u*u
  end
  for i=-13,133 do
    local u=i/133
    local v=arc(u)
    local phase=tau*(u*5-3*t)
    local width=(3.6+2.2*(1-u)^6+.65*sin(phase))*min(1,(i+14)/18)
    for y=round(v-width),round(v+width) do
      local k=(y-v)/width
      local light=3.9-2*k+1.1*sin(phase+2*k)+sin(.4*i-tau*t*4)
      if k<-.7 then light=7 end
      w:px(138+i,y,shade(sea,light))
    end
  end
  for n=1,3 do
    local u=(n*.33+t)%1
    local x,y=round(138+u*133),round(arc(u)+9)
    w:circle(x,y,1,sea[4],true)
    w:px(x,y-1,sea[7])
  end
  for n=1,2 do
    local u=(2*t+n*.5)%1
    w:ellipse(271,136,round(3+u*21),round(1+u*1.5),sea[u>.7 and 5 or 7],false)
  end
  for n=1,9 do
    local u=(t*2+n*.37)%1
    local x=271+round((n%2==0 and 1 or -1)*(11+2*n)*u)
    local y=136-round((8+n%4*4)*4*u*(1-u))
    w:circle(x,y,2,sea[4],true)
    w:circle(x-1,y-1,1,sea[7],true)
    w:line(271,136,271+round((x-271)*.49),136-round((136-y)*.57),sea[7])
  end
  s:duration(f+1,200)
end
s:tag("Loop",1,12)
return s
