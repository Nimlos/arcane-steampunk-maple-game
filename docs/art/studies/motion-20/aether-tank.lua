-- Glasswater storage vessel. Place at (16,66), aligned to the riser outlet.
local s=px.sprite{w=144,h=160,palette=require("palette")}
local m=require("arcane.materials")
local gold={"outline","leather_d","brass_d","brass","brass_l","linen_l"}
local function round(x) return math.floor(x+0.5) end
local function band(c,x,y,r)
  c:fill(x-r,y,2*r+1,8,"outline")
  m.molding(c,x-r+1,y+1,2*r-1,gold)
  c:fill(x-r+2,y+5,2*r-3,1,"brass_d")
  c:fill(x-round(r*.6),y+2,round(r*.25),3,"brass")
  c:fill(x-round(r*.55),y+1,2,3,"brass_l")
  for _,u in ipairs({x-r+3,x+r-4}) do m.rivet(c,u,y+2,gold,u<x) end
end

-- Sweep the same glass section through a quarter turn.
-- The crest leaves the riser as the piston reaches bottom. One long
-- reflection tapers into two shorter ones, then turns down the elbow.
local front={119,125,131,137,3,12,22,32,42,52,63,74,85,96,105,112}
local function inlet(c,f)
  local section={"outline","rune_d","rune_l","iron_l","coat_d","coat",
                 "coat","coat_d","coat_d","iron","rune_d","outline"}
  for y=8,37 do
    for x=55,125 do
      local a,b=math.max(0,77-x),math.max(0,30-y)
      local d=round(math.sqrt(a*a+b*b))
      local col=section[23-d]
      if col then
        local t=125-math.max(77,x)+16*math.atan(a,b)+math.max(0,y-30)
        local k=front[f+1]-t
        if d==20 and t%26>18 then col="iron_l" end
        if k>=0 and k<=32 then
          if d==18 and (k<15 or k>18 and k<24 or k>27) then col="coat_l" end
          if d==17 and k<12 then col="coat_l" end
          if d==17 and k>1 and k<7 then col="linen_l" end
          if d==16 and k<9 then col="coat" end
        end
        c:px(x,y,col)
      end
    end
  end
  for _,x in ipairs({80,118}) do
    c:fill(x,6,7,16,"outline")
    c:fill(x+1,7,5,14,"brass_d")
    c:fill(x+1,8,4,8,"brass")
    c:fill(x+1,9,4,2,"brass_l")
    c:line(x+1,7,x+1,17,"brass_l")
    m.rivet(c,x+2,13,gold,true)
  end
end

local function shell(c)
  for _,x in ipairs({41,81}) do
    c:fill(x-6,130,13,28,"outline")
    c:fill(x-5,133,10,20,"pants_d")
    c:fill(x-5,133,4,20,"iron_d")
    c:fill(x-4,143,1,10,"iron")
    band(c,x,152,9)
  end
  c:fill(33,58,57,79,"outline")
  c:fill(34,59,54,76,"iron_d")
  -- Keep the air above the liquid transparent.
  c:map(function(x,y,col)
    if y>=67 and y<=90 and (math.max(0,math.abs(x-61)-10)^2+math.max(0,78-y)^2)<=121 then
      return false
    end
    return col
  end)
  for _,x in ipairs({35,83}) do
    c:fill(x,66,2,61,"iron")
    c:fill(x+2,66,2,61,"pants_d")
    c:fill(x,67,1,13,"iron_l")
    c:fill(x+4,65,1,62,"brass_d")
  end
  -- Rolled iron ends, with radial brass ribs.
  for _,side in ipairs({-1,1}) do
    local h=side<0 and 21 or 12
    local base=side<0 and 61 or 133
    for j=0,h do
      local y=base+side*j
      local w=round(28*math.sqrt(1-(j/h)^2))
      for x=-w,w do
        local u=x/math.max(w,1)
        local col=u<-.8 and "iron_d" or u<-.35 and "iron" or u<.3 and "iron_d" or "pants_d"
        if side>0 then col=u<-.35 and "iron_d" or "pants_d" end
        if side<0 and u<-.38 and u>-.75 and j>9 then col="iron_l" end
        if math.abs(x)==w or j==h then col="outline" end
        c:px(61+x,y,col)
      end
      if w>5 then
        for _,k in ipairs({-.73,.04,.73}) do
          local x=61+round(k*w)
          c:fill(x-2,y,5,1,"outline")
          c:fill(x-1,y,3,1,"brass_d")
          c:px(x-1,y,side<0 and "brass_l" or "brass")
          c:px(x,y,"brass")
        end
      end
    end
  end
  band(c,61,35,11)
  band(c,61,59,32)
  band(c,61,126,32)
end

local function sight(c,f)
  local age=(f-13)%16
  -- Capillary rise at the glass is constant. A local trough develops
  -- under the jet and a pair of small crests travel out to the sides.
  local function ripple(x)
    local dist=math.abs(x)
    local h=0
    if age<3 and dist<4 then h=({1,2,1})[age+1] end
    if age<=5 then
      local side=dist-(4+age*3)
      if math.abs(side)<=2 then h=h-(age<=2 and math.abs(side)<=1 and 2 or 1)
      elseif side< -2 and side>=-5 then h=h+1 end
    end
    return h
  end
  for y=67,125 do
    local dy=math.max(0,78-y,y-114)
    local r=10+round(math.sqrt(121-dy*dy))
    for x=-r,r do
      local level=85+round(-2*(x/20)^4)+ripple(x)
      local depth=y-level
      local col
      if depth<0 then
        local width=2+(y<70 and 1 or 0)+(depth>=-2 and (depth+3) or 0)
        local surge=({[12]=71,[13]=80,[14]=88})[f]
        local rush=surge and math.abs(y-surge)<8
        if rush then width=width+1 end
        if math.abs(x)<=width then
          col=x==-1 and "coat_l" or math.abs(x)==width and "outline" or "coat_d"
          if rush and x==-2 and math.abs(y-surge)<5 then col="linen_l" end
          if rush and x==1 then col="coat" end
        end
      elseif depth==0 then
        local crest=age<=5 and math.abs(math.abs(x)-(4+age*3))<=2
        col=crest and "iron_l" or "coat_l"
        if crest and age<=2 and (x+4+age*3==0 or x==3+age*3) then col="linen_l" end
      elseif depth==1 then col="coat_d"
      elseif age<4 and depth<5+age and math.abs(x)<4-depth*.4 then col="coat_d"
      elseif depth<5 then col="coat"
      elseif x< -16 or x>12-math.floor((y-90)/13) or y>119-(x+3)^2/36 then col="coat_d"
      elseif x<=-11 and x>=-14 and y<108+(x+13)*2 then col="coat_l"
      else col="coat" end
      if math.abs(x)==r then col="outline"
      elseif x==1-r then col="rune_d"
      elseif x==r-1 then col="iron"
      elseif x==r-2 then col="rune_d"
      elseif x==3-r and y<102 then col="iron_l"
      elseif x==4-r and (y<87 or y>90 and y<98) then col="rune_l"
      elseif x==5-r and y<80 then col="linen_l"
      elseif x==4-r and y>108 and y<119 then col="coat_l"
      elseif x==r-4 and y>72 and y<81 then col="iron_l" end
      if col then c:px(61+x,y,col) end
    end
  end
  for i,x in ipairs({53,63,69,74}) do
    local age=(f+i*5)%16
    local y=119-age*2
    local u=x+round(math.sin(age*.5+i))
    if age>4 and age<15 then
      c:circle(u,y,i%2+1,"coat_d",true)
      c:px(u,y-1,"coat_l")
      c:px(u-1,y,i%2==1 and "iron_l" or "coat_l")
    else c:px(u,y,"coat_l") end
  end
  for _,x in ipairs({36,85}) do
    for _,y in ipairs({68,122}) do m.rivet(c,x,y,gold,x<60) end
  end
  for i=0,3 do c:fill(76,92+i*7,i%2+2,1,"brass_l") end
end

for f=0,15 do
  if f>0 then s:dup_frame(1) end
  local c=s:cel("structures",f+1)
  c:clear()
  inlet(c,f)
  shell(c)
  sight(c,f)
  s:duration(f+1,125)
end
s:tag("Tank",1,16)
return s
