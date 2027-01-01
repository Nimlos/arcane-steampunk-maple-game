-- Outer Reef, 166 × 184. Wind-blown kelp and a brass cage around a mana float.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"umber","#4d2d32"}, {"bronze","#854226"}, {"ochre","#bb6b30"},
  {"honey","#e69c40"}, {"gilt","#ffcf6a"}, {"sun","#fff2b0"},
  {"deep","#3b5261"}, {"sea","#537e94"}, {"surf","#79aec2"},
  {"sky","#96d3e2"}, {"foam","#c4eeeb"}, {"opal","#fff7da"},
  {"shine","#fffffc"}, {"ink","#2a183e"}, {"plum","#411952"},
  {"wine","#632570"}, {"grape","#913789"}, {"rose","#d863b1"},
  {"pearl","#ffb5ce"}, {"spruce","#263e39"}, {"kelp","#4b6235"},
  {"olive","#859237"}, {"lime","#c6bd47"}, {"tip","#ffdc72"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=166,h=184,palette=palette}
local c=s:layer("buoy")
local floor,abs,sqrt,sin=math.floor,math.abs,math.sqrt,math.sin
local function round(n) return floor(n+.5) end
local function pick(r,t) return r[math.min(#r,math.max(1,round(t)))] end
local gold={"umber","bronze","ochre","honey","gilt","sun"}
local leaf={"spruce","kelp","olive","lime","tip"}
local water={"deep","sea","surf","sky","foam","opal"}
local mana={"ink","plum","wine","grape","rose","pearl"}

-- The chain curves away from the swivel. Broad links alternate with edge views.
for i=8,0,-1 do
  local t=i/8
  local x,y=round(99-19*t-14*t*t),round(137+40*t)
  if i%2==0 then
    c:circle(x,y,3.4,"umber",true)
    c:circle(x,y,2.7,"ochre",true)
    c:circle(x,y,1.5,nil,true)
    c:line(x-3,y,x-1,y-2,"gilt")
    c:line(x+2,y,x+1,y+2,"iron_d")
  else
    for j=-2,2 do
      c:line(x+2+j,y-3,x-2+j,y+3,pick(gold,({1,4,2,2,1})[j+3]))
    end
  end
end

-- A ribbon rolls around its stem, turning bright side outward at each twist.
local function weed(ax,ay,bx,by,cx,cy,dx,dy,w,phase,light)
  for i=0,240 do
    local t=i/240
    local u=1-t
    local x=ax*u^3+3*bx*t*u*u+3*cx*t*t*u+dx*t^3
    local y=ay*u^3+3*by*t*u*u+3*cy*t*t*u+dy*t^3
    local wave=phase+t*(dy-ay)*.19+8*t
    local side=sin(wave)
    x=x+3*sin(wave*.73)*sin(t*3.14)
    local r=w*(.38+abs(side))*(1-t^4)
    for j=-round(r),round(r) do
      local a=j/math.max(.5,r)
      local col=pick(leaf,2.8+light+side*.8-a*.8)
      if r>.7 and j==round(r) then col="spruce"
      elseif j==-round(r) then col=pick(leaf,4+light+side)
      elseif j==0 and r>2 then col=pick(leaf,2+light) end
      c:px(round(x)+j,round(y),col)
    end
  end
end
weed(100,16,63,-7,65,41,38,38,2,1,0)
weed(71,35,13,35,21,62,6,98,2,1,.6)
weed(84,32,31,34,41,82,17,129,2,4,0)
weed(80,34,41,57,51,124,39,154,3,5,0)
weed(78,39,41,28,47,105,34,146,3,2,-.6)
weed(67,63,49,71,49,102,49,171,3,1,0)
weed(62,78,40,113,62,107,55,138,4,0,-.7)
weed(62,78,40,107,74,114,64,158,3,2,-.7)
weed(81,87,56,118,73,118,78,146,2,2,0)
weed(141,94,137,123,128,130,124,153,2,6,-.3)
weed(112,33,125,18,135,31,135,42,2,2,0)

-- The back ribs are seen in refraction above the meniscus.
local function glass(x,y,r,z)
  local level=y-3-.002*x*x+sin(x*.15)*1.25+sin(x*.35)*.45
  local edge=52-r
  local reflection=abs(.75*x+.66*y+38)
  local col
  if level<0 then
    local lit=4.25-.019*x+.023*y
    if y> -15+sin(x*.14)*4 then lit=lit+.65 end
    if y< -29+.08*x then lit=lit-.6 end
    if edge<6 then lit=lit-1.6 end
    if abs(abs(x+6*z)-28*z)<2 or abs(x+5*z)<1.6 then lit=lit-1 end
    col=pick(water,lit)
    if reflection<6 and y< -10 and x< -11 then col="foam" end
    if reflection<3 and (x+24)^2+(y+29)^2<84 then col="shine" end
    if (x+34)^2+(y+17)^2<8 then col="opal" end
    if (x+17)^2+(y+24)^2<7 then col="shine" end
    if abs(x-32)<3 and y< -9 and y> -23 then col="foam" end
  else
    local shade=1.6-.015*x+.38*sin(x*.21+y*.17)+.25*sin(y*.57-x*.1)
    if r>37+sin(x*.15)*3 then shade=shade+1 end
    if r>44 then shade=shade+1 end
    if level<9 then shade=shade+1.6-level*.16 end
    if level<1.6 then shade=5.3+sin(x*.3) end
    if edge<5 then shade=shade-1.4 end
    col=pick(mana,shade)
    if (x+22)^2+(y-28)^2<10 then col="rose" end
    if (x+23)^2+(y-27)^2<4 or (x+27)^2+(y-23)^2<3 then col="pearl" end
  end
  if edge>2 and edge<3.6 and (x<0 or y<18) then col=level>0 and "rose" or "opal" end
  if edge<1.6 then col="deep" end
  return col
end

for y=-52,52 do
  local w=sqrt(52^2-y*y)
  local z=w/52
  for x=-floor(w),floor(w) do
    local r=sqrt(x*x+y*y)
    local col=glass(x,y,r,z)
    local band=y-.002*x*x
    local rib=x-4*z
    if abs(x+37*z)<abs(rib) then rib=x+37*z end
    if abs(x-40*z)<abs(rib) then rib=x-40*z end
    local light=3.1-.01*x-.024*y+.5*sin(.29*y+.15*x)
    if abs(rib)<2.5 then
      col=pick(gold,abs(rib)>1.65 and 1 or light-1.65*rib)
    elseif rib<4 and rib>0 then col=y>0 and "ink" or "sea" end
    if abs(band)<2.5 or abs(y-36-.002*x*x)<1.9 then
      local b=band<20 and band or y-36-.002*x*x
      col=pick(gold,abs(b)>1.6 and 1 or light+.65-1.8*b)
    end
    c:px(104+x,79+y,col)
  end
end

local function stud(x,y,r)
  c:circle(x,y,r+.5,"umber",true)
  c:circle(x,y,r-.5,"honey",true)
  c:circle(x-1,y-1,r-1.5,"sun",true)
  c:circle(x,y,r-2,"bronze",true)
  c:circle(x,y,r-3,"gilt",true)
  c:px(x-1,y-1,"sun")
end
stud(67,82,5)
stud(144,82,5)
stud(108,79,6)
stud(107,115,4)
stud(107,44,4)

local function collar(y,r,h)
  for x=-r,r do
    local u=x/r
    for j=0,h do
      local light=3.7-u+sin(.51*x)*.6
      if abs(u+.36)<.16 then light=light+1.45 end
      if j==0 or j==h or abs(x)==r then light=1
      elseif j==1 then light=light+1
      elseif j==h-1 then light=light-1.7 end
      c:px(104+x,y+j+round(u*u*1.6),pick(gold,light))
    end
  end
end
c:circle(104,8,6,"umber",true)
c:circle(103,7,5,"honey",true)
c:circle(104,8,3,nil,true)
c:line(100,5,103,3,"sun")
collar(13,13,6)
collar(19,8,6)
collar(24,12,4)
collar(28,21,6)
stud(104,31,3)
collar(124,16,5)
collar(129,9,5)
weed(87,29,55,33,39,69,40,112,3,1,.2)
weed(84,32,55,35,52,79,56,120,3,6,0)
weed(83,31,47,39,49,99,53,133,2,2,-.5)
c:outline("outline")
return s
