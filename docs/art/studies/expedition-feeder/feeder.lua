-- Hollow Sluice, side view. Two positions of a 48x64 brass gate control,
-- an orchard shutter and a pair of enamel route badges. Light from upper left.
local s=px.sprite{w=288,h=64,palette=require("palette")}
local c=s:layer("feeder")
local ink,deep,shade="outline","pants_d","leather_d"
local rust,brass,edge,lit="brass_d","brass","brass_l","linen_l"
local sea,blue,shine="rune_d","rune","rune_l"

local function bar(x,y,w,h)
  c:fill(x,y,w,h,ink)
  c:fill(x+1,y+1,w-2,h-2,rust)
  c:fill(x+1,y+1,w-3,h-3,brass)
  c:fill(x+1,y+1,w-3,1,edge)
  c:fill(x+3,y+1,3,1,lit)
end

local function badge(x,y,leaf)
  c:circle(x,y,10,ink,true)
  c:circle(x,y,9,brass,true)
  c:circle(x,y-1,8,edge,true)
  c:circle(x,y,8,deep,true)
  c:circle(x,y,7,sea,true)
  if leaf then
    c:poly({{x-4,y+3},{x-4,y},{x-2,y-3},{x+5,y-5},{x+4,y},{x+1,y+3}},edge)
    c:line(x-3,y-1,x+4,y-4,lit)
    c:line(x-5,y+5,x+2,y-2,deep)
    c:px(x+1,y+1,brass)
  else
    for _,v in ipairs({-2,2}) do
      c:path({{x-5,y+v+1},{x-2,y+v-1},{x+2,y+v+1},{x+5,y+v-1}},shine)
    end
  end
end

for i=0,1 do
  local x=24+i*48
  -- Iron spindle and bolted foot.
  c:fill(x-6,21,13,39,ink)
  c:fill(x-5,21,11,38,deep)
  c:fill(x-5,21,4,38,"iron")
  c:fill(x-4,21,1,38,"iron_l")
  c:fill(x+2,21,2,38,"iron_d")
  bar(x-9,52,19,7)
  bar(x-14,57,29,7)
  for _,u in ipairs({-10,10}) do c:px(x+u,60,shade) end
  bar(x-8,43,17,5)
  -- A telltale pin rises when the orchard wheel locks.
  local pin=i==1 and 2 or 10
  c:fill(x-3,pin,7,21,ink)
  c:fill(x-2,pin+1,5,20,sea)
  c:fill(x-1,pin+1,2,20,blue)
  c:fill(x-1,pin+2,1,8,shine)
  bar(x-5,pin,11,5)
  -- Six hand grips on a hollow cast rim. The handle moves with the wheel.
  local y=29
  for n=0,5 do
    local angle=(2*n+i)*math.pi/6
    local u=x+math.floor(17*math.cos(angle)+.5)
    local v=y+math.floor(17*math.sin(angle)+.5)
    for k=-1,1 do
      c:line(x+k,y,u+k,v,ink)
      c:line(x,y+k,u,v+k,ink)
    end
    c:line(x,y,u,v,brass)
    c:circle(u,v,3,ink,true)
    c:circle(u,v,2,n==0 and blue or brass,true)
    c:line(u-1,v-1,u,v-2,n==0 and shine or edge)
  end
  for k,key in ipairs({ink,rust,brass,edge,ink}) do
    c:circle(x,y,18-k,key)
  end
  c:line(x-6,y-14,x-2,y-15,lit)
  c:line(x-15,y-4,x-14,y-6,lit)
  badge(x,y,true)
end

-- Slide over the western channel. The raised slats echo the iris ribs.
for x=100,136,6 do
  c:fill(x,13,7,26,ink)
  c:fill(x+1,14,5,24,"iron_d")
  c:fill(x+1,14,2,21,"iron")
  c:fill(x+1,16,1,15,"iron_l")
end
bar(98,10,44,7)
bar(98,34,44,6)
for _,x in ipairs({101,138}) do
  c:fill(x,14,2,23,shade)
  c:fill(x,14,1,21,brass)
end
badge(120,25,true)
badge(168,16,true)
badge(168,48,false)
-- Brass sleeves on both handles of the basket. Three returned water flasks.
local function basket(x,y)
  c:fill(x-16,y-18,33,18,ink)
  c:fill(x-15,y-16,31,15,"leather_d")
  for i=-1,1 do
    local u,v=x+i*9,y-20-math.abs(i)*2
    c:fill(u-4,v,9,10,ink)
    c:fill(u-2,v-5,5,7,ink)
    c:fill(u-3,v+1,7,8,sea)
    c:fill(u-2,v+2,3,7,blue)
    c:fill(u-1,v-3,3,5,sea)
    c:fill(u-1,v-2,1,7,shine)
    c:fill(u-2,v-5,5,2,rust)
    c:fill(u-2,v-5,3,1,lit)
  end
  bar(x-18,y-16,37,5)
  for i=0,2 do
    local v=y-11+i*3
    c:fill(x-15,v,31,2,"leather_l")
    for j=-14,13,5 do c:fill(x+j+i%2,v,3,1,brass) end
  end
  for _,u in ipairs({x-14,x+10}) do
    c:fill(u,y-20,5,20,ink)
    c:fill(u+1,y-20,3,19,rust)
    c:fill(u+1,y-19,1,16,edge)
    c:fill(u+1,y-16,3,5,brass)
    c:fill(u+1,y-16,3,1,lit)
    c:px(u+2,y-14,shade)
  end
end
basket(216,64)

local function barrel(x,y)
  c:poly({{x-10,y-35},{x+10,y-35},{x+14,y-27},{x+14,y-10},{x+10,y-1},{x-10,y-1},{x-14,y-10},{x-14,y-27}},ink)
  for i=-3,3 do
    local w=math.abs(i)
    local u=x+i*4
    local key=({"leather_l","leather","leather_l","leather","brass_d","leather","leather_d"})[i+4]
    local h=w==3 and 7 or 1
    c:fill(u-1,y-35+h,3,34-2*h,key)
    c:fill(u-1,y-30+h,1,24-2*h,i<0 and "skin_d" or "leather_l")
  end
  bar(x-11,y-36,23,5)
  bar(x-14,y-28,29,5)
  bar(x-14,y-13,29,5)
  bar(x-11,y-5,23,5)
  for _,v in ipairs({y-26,y-11}) do
    for _,u in ipairs({x-10,x+10}) do c:px(u,v,shade) end
  end
  c:circle(x,y-18,6,deep,true)
  c:circle(x,y-18,5,sea,true)
  c:poly({{x,y-22},{x-3,y-17},{x-1,y-15},{x+1,y-15},{x+3,y-17}},blue)
  c:line(x-1,y-19,x-2,y-17,shine)
end
barrel(264,64)
return s
