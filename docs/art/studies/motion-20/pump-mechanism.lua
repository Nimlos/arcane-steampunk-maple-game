-- Glasswater open brass pump; 144x160 transparent, healthy machinery.
-- Origin (128,66), wheel (81,54), ground row 159; separate riser excluded.
local s = px.sprite{w=144,h=160,palette=require("palette")}
local materials = require("arcane.materials")
local gold={"outline","brass_d","brass","brass_l","brass_l","linen_l"}
local N=40
local function round(v) return math.floor(v+0.5) end
local function bar(c,x,y,w,h)
  c:fill(x,y,w,h,"outline")
  c:fill(x+1,y+1,w-2,h-2,"brass_d")
  c:fill(x+2,y+1,math.max(1,w-4),h-2,"brass")
  c:line(x+1,y+1,x+1,y+h-2,"brass_l")
end
local function collar(c,x,y,w)
  c:fill(x,y,w,7,"outline")
  materials.molding(c,x+1,y,w-2,gold)
end
local function bearing(c,x,y,r)
  c:circle(x,y,r,"outline",true)
  c:circle(x,y,r-1,"leather_d",true)
  c:circle(x-1,y-1,r-2,"brass_l",true)
  c:circle(x,y,r-2,"brass",true)
  c:circle(x,y,r-3,"outline",true)
  c:circle(x,y,r-4,"rune_d",true)
  c:line(x-1,y-1,x,y-1,"linen_l")
end

-- Sweep the bevels separately so the highlight stays on the sunward edge
-- even when the rod crosses the vertical.
local function beam(c,x,y,u,v,r,mid,light,shade)
  local dx,dy=u-x,v-y
  local len=math.sqrt(dx*dx+dy*dy)
  local sign=dx>dy and -1 or 1
  for j=math.min(y,v)-r,math.max(y,v)+r do
    for i=math.min(x,u)-r,math.max(x,u)+r do
      local along=((i-x)*dx+(j-y)*dy)/len
      local across=sign*((j-y)*dx-(i-x)*dy)/len
      if along>=0 and along<=len and math.abs(across)<r+0.5 then
        local col=mid
        if math.abs(across)>=r-0.5 then col="outline"
        elseif across>r-1.5 then col=light
        elseif across<1.5-r then col=shade end
        c:px(i,j,col)
      end
    end
  end
end

local function pier(c,x)
  c:fill(x-5,8,11,147,"outline")
  c:fill(x-4,9,9,144,"pants_d")
  c:fill(x-4,19,7,125,"iron_d")
  c:fill(x-4,23,2,115,"iron")
  c:fill(x-1,21,2,119,"pants_d")
  c:fill(x+2,24,1,112,"rune_d")
  for _,y in ipairs({27,95,124}) do
    c:fill(x-4,y,1,6,"iron_l")
    c:fill(x-3,y+5,2,4,"rune_d")
    c:fill(x+1,y+8,2,2,"iron")
  end
  for _,y in ipairs({11,137}) do
    collar(c,x-6,y,13)
    c:fill(x-5,y+5,11,1,"brass_d")
    c:fill(x-4,y+1,2,2,"brass_l")
    c:fill(x+3,y+1,2,2,"brass_d")
  end
  c:fill(x-6,144,13,9,"outline")
  c:fill(x-5,144,11,7,"iron_d")
  c:fill(x-4,144,2,7,"iron")
  materials.rivet(c,x-1,146,gold,false)
  collar(c,x-8,152,17)
  c:fill(x-8,158,17,2,"outline")
end

-- Cast corner brackets, cut back in quarter circles.
local function bracket(c,x,y,side,r)
  for i=0,r do
    local h=r-round(math.sqrt(r*r-(r-i)^2))
    local xx=x+i*side
    c:fill(xx,y,1,h+5,"outline")
    c:fill(xx,y+1,1,h+2,"iron_d")
    c:px(xx,y+h+3,"brass_d")
    c:px(xx,y+h+2,"brass")
  end
  materials.rivet(c,x+2*side,y+3,gold,false)
end

local function rim(w)
  for yy=11,97 do for xx=38,124 do
    local dx,dy=xx-81,yy-54
    local d=math.sqrt(dx*dx+dy*dy)
    if d<=43 and d>=35 then
      local sun=(-dx-dy)/61
      local gleam=math.abs(dx-2*dy)
      local col="brass"
      if d>41.8 or d<36 then col="outline"
      elseif d>40.6 then col=sun>0 and "linen_l" or "leather_d"
      elseif d>39.6 then col=sun>0 and "brass_l" or "brass"
      elseif d>38.4 then col=sun>0 and "brass_d" or "leather_d"
      elseif d<37.2 then col=sun>0 and "leather_d" or "brass_l"
      elseif sun>0.35 then col="brass_l"
      elseif sun< -0.5 then col="brass_d" end
      if d>37.2 and d<40.6 and (gleam<5 or math.abs(gleam-84)<3) then
        col=d>39.6 and "linen_l" or "brass_l"
      end
      w:px(xx,yy,col)
    end
  end end
end

local function draw(f)
  -- Lose angular speed as the head bears down on the column.
  -- Redistribute it during the return. The two half-sines meet at
  -- dead centres with equal angular velocity, including across 40 -> 1.
  local j=(f-1-35)%N
  local span=j<16.5 and 16.5 or 23.5
  local load=j<16.5 and j or 40-j
  local lead=span*.145/math.pi*math.sin(math.pi*load/span)
  local phase=f-1+(j<16.5 and lead or -lead)
  local a=phase*2*math.pi/N
  local kx=81+29*math.cos(a)
  local ky=54+29*math.sin(a)
  local py=ky+math.sqrt(59^2-(kx-60)^2)
  local x,y,p=round(kx),round(ky),round(py)
  local c=s:cel("stationary-frame",f)
  bracket(c,46,6,1,22)
  bracket(c,120,6,-1,22)
  bracket(c,69,95,1,26)
  bracket(c,120,95,-1,25)
  collar(c,90,95,10)
  beam(c,124,111,81,54,4,"iron_d","iron","pants_d")
  pier(c,43)
  pier(c,125)
  bearing(c,124,111,5)
  bar(c,36,1,100,9)
  c:fill(37,2,98,1,"brass_l")
  c:fill(38,2,26,1,"linen_l")
  c:fill(37,7,98,2,"leather_d")
  c:fill(51,4,66,3,"brass_d")
  for xx=54,114,10 do
    c:line(xx-2,4,xx,6,"brass")
    c:line(xx,6,xx+2,4,"brass_l")
    c:line(xx+4,5,xx+6,5,"leather_d")
  end
  for _,xx in ipairs({43,125}) do
    c:fill(xx-5,3,2,4,"brass_l")
    c:fill(xx+4,3,2,4,"brass_d")
    materials.rivet(c,xx,5,gold,true)
  end
  bar(c,51,72,4,79)
  bar(c,66,72,4,79)
  for _,rail in ipairs({51,66}) do
    c:fill(rail+2,74,1,72,"brass_d")
    collar(c,rail-1,98,6)
    c:fill(rail+1,106,1,6,"linen_l")
  end
  bar(c,55,142,11,11)
  c:fill(56,144,9,5,"leather_d")
  collar(c,49,149,23)
  bar(c,47,156,27,4)
  c:fill(48,157,25,1,"brass_d")
  local w=s:cel("flywheel",f)
  for spoke=0,5 do
    local t=a+spoke*math.pi/3
    beam(w,81,54,round(81+38*math.cos(t)),round(54+38*math.sin(t)),2,"brass","brass_l","leather_d")
  end
  rim(w)
  for spoke=0,5 do
    local t=a+spoke*math.pi/3
    materials.rivet(w,round(80.5+39*math.cos(t)),round(53.5+39*math.sin(t)),gold,true)
  end
  bearing(w,81,54,11)
  w:circle(81,54,6,"brass_d",true)
  w:circle(80,53,5,"brass_l",true)
  w:circle(81,54,4,"leather_d",true)
  w:circle(81,54,3,"rune_d",true)
  w:circle(80,53,1,"rune",true)
  w:px(79,52,"linen_l")
  local rod=s:cel("piston-and-rod",f)
  bar(rod,58,p,5,math.max(1,148-p))
  rod:fill(59,p,1,148-p,"iron_l")
  rod:fill(60,p,1,148-p,"iron")
  bar(rod,53,p-3,15,8)
  rod:fill(54,p-2,13,1,"brass_l")
  rod:fill(54,p+2,13,2,"brass_d")
  beam(rod,x,y,60,p,3,"rune_d","rune","pants_d")
  bearing(rod,x,y,5)
  bearing(rod,60,p,4)
  local cap=s:cel("front-gland",f)
  collar(cap,53,146,15)
  materials.rivet(cap,50,157,gold,true)
  materials.rivet(cap,69,157,gold,false)
  s:duration(f,50)
end
for f=1,N do draw(f) end
s:tag("Pump",1,N)
return s
