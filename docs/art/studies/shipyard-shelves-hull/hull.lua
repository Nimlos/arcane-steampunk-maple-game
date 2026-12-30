-- Shipyard Shelves, unfinished ferry. Canvas begins at (7,36).
local s=px.sprite{w=350,h=148,palette=require("palette")}
local c=s:cel("hull",1)
local floor,sin,abs=math.floor,math.sin,math.abs
local function round(x) return floor(x+.5) end
local function dot(x,y,k) c:px(round(x),round(y),k) end
local function line(x,y,u,v,k) c:line(round(x),round(y),round(u),round(v),k) end
local ink,deep,cool="outline","hair_d","pants_d"
local oak,bark,wood="leather_d","leather","leather_l"
local ox,red,rust="hair","hair_l","skin_d"
local sun,light,flash="skin","skin_l","linen_l"

-- Sweep a section along a cubic. Each section runs from its lit lip
-- to its shadow edge, perpendicular to the spine.
local function sweep(a,w,b,paint)
  local function at(t,i)
    local u=1-t
    return u^3*a[i]+3*t*u*u*a[i+2]+3*t*t*u*a[i+4]+t^3*a[i+6]
  end
  local n=0
  for i=1,5,2 do n=n+abs(a[i+2]-a[i])+abs(a[i+3]-a[i+1]) end
  for i=0,n*3 do
    local t=i/(n*3)
    local x,y=at(t,1),at(t,2)
    local dx,dy=at(t+.001,1)-x,at(t+.001,2)-y
    local length=math.sqrt(dx*dx+dy*dy)
    local r=w+(b-w)*t
    for j=-round(r*2),round(r*2) do
      local v=j*.5
      dot(x+dy*v/length,y-dx*v/length,paint(r-v,r+v,x,y,t))
    end
  end
end
local function bolt(x,y,bright)
  line(x,y-1,x,y+1,ox)
  line(x-1,y,x+1,y,oak)
  dot(x,y,bright and light or rust)
  dot(x-1,y-1,bright and flash or light)
end

-- Open frames, first cut short to clear the stem. The last ones
-- ease upright under the high sternpost.
local ribs={
  {63,24,49,26,41,46,49,68,2,4},
  {95,25,76,29,69,55,83,85,2,5},
  {135,19,104,22,92,60,122,99,2,7},
  {157,39,133,44,130,76,153,107,2,6},
  {193,41,163,43,163,83,185,112,2,6},
  {213,50,189,55,191,91,211,116,2,5},
  {233,58,214,65,215,95,234,119,1.5,4.5},
  {252,63,235,70,236,99,256,121,1.5,4},
  {269,71,255,78,257,100,276,120,1.5,4},
  {285,74,273,81,276,101,292,117,1.5,3.5},
  {298,78,290,86,294,100,306,113,1.5,3},
  {307,83,306,90,310,101,319,106,1.5,3},
  {316,78,317,86,322,95,328,99,1.5,2.5},
  {330,69,330,75,334,84,337,88,1.5,2}
}
for i,a in ipairs(ribs) do
  sweep(a,a[9],a[10],function(l,r,x,y,t)
    if l<.6 or r<.6 or t<.012 then return ink end
    if l<1.6 or t<.038 then return t<.4 and flash or light end
    if r<2.1 or t>.90 then return oak end
    if r<3 or abs(l-3.1-sin(t*11)*.4)<.36 then return bark end
    if t<.21 or t>.55 and t<.78 then return l<3 and light or sun end
    return l<2.4 and sun or wood
  end)
end

-- Two curves describe each strake. Copper laps the upper one.
local rail={
  {19,21,30,72,81,88,145,101,5,5},
  {145,101,182,109,227,115,262,119,5,4},
  {262,119,309,123,347,104,346,50,4,1.5}
}
local keel={
  {16,23,10,102,43,128,139,138,3,3},
  {139,138,178,142,234,145,263,143,3,2.5},
  {263,143,324,140,347,104,346,50,2.5,1.5}
}
local function blend(a,b,t)
  local p={}
  for i=1,8 do p[i]=a[i]*(1-t)+b[i]*t end
  return p
end
for j,a in ipairs(rail) do
  local b=keel[j]
  for k=0,120 do
    local t=k/120
    local p=blend(a,b,t)
    local q=(4*t)%1
    sweep(p,.45,.45,function(l,r,x,y)
      local seam=(x+floor(4*t)*26+t*32)%77
      local grain=sin(x*.11+t*16)+sin(x*.04-t*71)
      if q<.09 or seam<1.2 then return ink end
      if t>.7 or x<28 then return q<.21 and oak or cool end
      if q<.2 then return t<.45 and wood or bark end
      if q>.79 or t<.19 then return deep end
      return grain>1.3 and bark or oak
    end)
  end
  sweep(b,b[9],b[10],function(l,r)
    if r<1 or l<.8 then return ink end
    if l<1.7 then return wood end
    return r<2 and deep or bark
  end)
end
local function strap(l,r,x,y)
  if l<.8 or r<.8 then return ink end
  if l<1.8 then return wood end
  return r<2.3 and deep or bark
end
for _,a in ipairs({
  {44,62,43,74,41,84,37,96}, {72,78,70,91,66,106,61,116},
  {106,91,105,104,101,121,96,129}, {148,100,147,111,144,128,140,137},
  {188,109,188,119,186,133,182,141}, {225,114,224,124,224,133,221,143},
  {258,119,258,128,256,136,253,142}, {288,118,289,125,287,135,283,140},
  {315,111,315,118,311,125,309,131}
}) do
  sweep(a,4,2.5,strap)
  bolt(a[1]-1,a[2]+9,false)
end

-- Swept copper crest and folded seams.
local function crest(l,r,x,y,t)
  if l<.65 or r<.7 then return ink end
  if l<1.7 then return light end
  if r<2 or t<.2 then return ox end
  if l<3 or x>39 then return sun end
  return x>24 and rust or red
end
sweep({3,24,10,11,30,2,55,3},1,1,crest)
sweep({15,22,19,13,39,3,54,3},10,1,crest)
sweep({25,41,22,16,34,5,54,3},8,1,crest)
for _,a in ipairs({{12,18,16,12,24,7,30,5},{19,18,23,10,28,6,36,4},
                  {25,26,25,15,32,7,41,4},{30,32,28,17,36,6,46,4}}) do
  sweep(a,1,.65,function(l) return l<1 and ox or sun end)
end
local function copper(l,r,x,y,t)
  local shine=abs(x-94-.36*y+32)<9 or abs(x-243)<6 or abs(x-22)<4
  if l<.7 or r<.7 then return ink end
  if l<1.7 then return shine and flash or light end
  if r<1.8 then return shine and light or sun end
  if r<2.9 then return ox end
  if shine then return l<3 and light or sun end
  if l<2.8 then return sun end
  return (x>60 and x<123 or x>225 and x<260) and rust or red
end
-- Folded copper shoes over the five tall frames.
for _,p in ipairs({{121,95},{151,100},{182,106},{209,110},{232,113}}) do
  local x,y=p[1],p[2]
  sweep({x-3,y-5,x-2,y-3,x,y-1,x+1,y+1},5,6,function(l,r,u,v,t)
    if t<.1 or l<.6 or r<.6 then return oak end
    if t<.27 or l<1.6 then return light end
    if r<2.1 then return ox end
    return l<4 and sun or rust
  end)
end
for _,a in ipairs(rail) do sweep(a,a[9],a[10],copper) end
sweep({3,29,2,14,16,11,20,24},1.6,5,copper)
sweep({3,28,3,38,13,34,8,29},1.8,1,copper)
for _,p in ipairs({{10,17},{21,27},{29,46},{41,60},{53,70},{67,78},{82,85},
  {97,90},{113,94},{130,98},{146,101},{163,105},{180,108},{197,111},
  {214,113},{230,115},{246,117},{263,119},{280,119},{296,117},{310,113},
  {323,106},{334,96},{341,83}}) do bolt(p[1],p[2],true) end
return s
