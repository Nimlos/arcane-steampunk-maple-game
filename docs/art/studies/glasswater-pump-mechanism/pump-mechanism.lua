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
  c:circle(x,y,r-1,"brass_d",true)
  c:circle(x-1,y-1,r-2,"brass_l",true)
  c:circle(x,y,r-3,"rune_d",true)
  c:px(x-1,y-1,"linen_l")
end
local function beam(c,x,y,u,v,r,mid,light)
  for j=-r,r do
    for i=-r,r do
      if i*i+j*j<=r*r then c:line(x+i,y+j,u+i,v+j,"outline") end
    end
  end
  for j=-r+1,r-1 do
    for i=-r+1,r-1 do
      if i*i+j*j<=(r-1)^2 then c:line(x+i,y+j,u+i,v+j,mid) end
    end
  end
  c:line(x-1,y-1,u-1,v-1,light)
end
local function draw(f)
  local a=(f-1)*2*math.pi/N
  local kx=81+29*math.cos(a)
  local ky=54+29*math.sin(a)
  local py=ky+math.sqrt(59^2-(kx-60)^2)
  local x,y,p=round(kx),round(ky),round(py)
  local c=s:cel("stationary-frame",f)
  -- Narrow structural columns, behind the open wheel; no tube on x25.
  bar(c,120,8,10,145)
  bar(c,39,8,8,145)
  bar(c,36,1,100,8)
  c:line(38,2,132,2,"linen_l")
  for xx=43,129,12 do materials.rivet(c,xx,5,gold,true) end
  for _,xx in ipairs({38,119}) do
    collar(c,xx,10,13)
    collar(c,xx,145,13)
    bar(c,xx-3,152,19,8)
    c:line(xx-2,154,xx+14,154,"brass_l")
  end
  -- Fixed axle pedestal and piston slide, distinct from the moving rod.
  beam(c,124,111,81,54,4,"brass_d","brass")
  bar(c,51,72,4,79)
  bar(c,66,72,4,79)
  bar(c,55,142,11,11)
  collar(c,49,149,23)
  bar(c,47,156,27,4)
  local w=s:cel("flywheel",f)
  for spoke=0,5 do
    local t=a+spoke*math.pi/3
    beam(w,81,54,round(81+38*math.cos(t)),round(54+38*math.sin(t)),2,"brass","brass_l")
  end
  -- Annular rim: open interior, fixed screen-space upper-left illumination.
  for yy=11,97 do for xx=38,124 do
    local dx,dy=xx-81,yy-54
    local d=math.sqrt(dx*dx+dy*dy)
    if d<=43 and d>=36 then
      local lit=(-dx-dy)/61
      local col="brass"
      if d>42 or d<37 then col="outline"
      elseif lit>0.22 then col="brass_l"
      elseif lit< -0.3 then col="brass_d" end
      if d>39 and d<40.3 and lit>0.35 then col="linen_l" end
      w:px(xx,yy,col)
    end
  end end
  bearing(w,81,54,9)
  w:circle(81,54,3,"brass",true)
  w:px(80,53,"linen_l")
  local rod=s:cel("piston-and-rod",f)
  bar(rod,58,p,5,math.max(1,148-p))
  bar(rod,53,p-3,15,8)
  beam(rod,x,y,60,p,3,"rune_d","rune")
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
