-- Hollow Sluice gate wheel, 48x64 side view. Lock once from the first
-- expedition-feeder cell to the second. The leaf badge stays on the axle.
local s = px.sprite{w=48, h=64, frames=12, palette=require("palette")}
s:tag("Lock", 1, 12)

local ink, deep, shade = "outline", "pants_d", "leather_d"
local rust, brass, edge, lit = "brass_d", "brass", "brass_l", "linen_l"
local sea, blue, shine = "rune_d", "rune", "rune_l"

local function bar(c, x, y, w, h)
  c:fill(x,y,w,h,ink)
  c:fill(x+1,y+1,w-2,h-2,rust)
  c:fill(x+1,y+1,w-3,h-3,brass)
  c:fill(x+1,y+1,w-3,1,edge)
  c:fill(x+3,y+1,3,1,lit)
end

local function badge(c, x, y)
  c:circle(x,y,10,ink,true)
  c:circle(x,y,9,brass,true)
  c:circle(x,y-1,8,edge,true)
  c:circle(x,y,8,deep,true)
  c:circle(x,y,7,sea,true)
  c:poly({{x-4,y+3},{x-4,y},{x-2,y-3},{x+5,y-5},{x+4,y},{x+1,y+3}},edge)
  c:line(x-3,y-1,x+4,y-4,lit)
  c:line(x-5,y+5,x+2,y-2,deep)
  c:px(x+1,y+1,brass)
end

-- Degrees clockwise and top row of the latch pin. Take up the slack,
-- carry just past the stop and settle as the pin springs into place.
local turn = {0, 2, 5, 10, 16, 23, 29, 33, 31, 30, 30, 30}
local rise = {10,10,10,10, 10, 10, 10,  9,  5,  1,  2,  2}
local x, y = 24, 29
for frame, degrees in ipairs(turn) do
  local c = s:cel("wheel", frame)
  s:duration(frame, 100)
  c:fill(x-6,21,13,39,ink)
  c:fill(x-5,21,11,38,deep)
  c:fill(x-5,21,4,38,"iron")
  c:fill(x-4,21,1,38,"iron_l")
  c:fill(x+2,21,2,38,"iron_d")
  bar(c,x-9,52,19,7)
  bar(c,x-14,57,29,7)
  for _,u in ipairs({-10,10}) do c:px(x+u,60,shade) end
  bar(c,x-8,43,17,5)

  local pin = rise[frame]
  c:fill(x-3,pin,7,21,ink)
  c:fill(x-2,pin+1,5,20,sea)
  c:fill(x-1,pin+1,2,20,blue)
  c:fill(x-1,pin+2,1,8,shine)
  bar(c,x-5,pin,11,5)
  if frame == 9 then
    c:line(x-4,pin+2,x-3,pin+1,lit)
  elseif frame == 10 then
    c:line(x-4,pin+3,x-2,pin+1,edge)
    c:line(x-3,pin+3,x-1,pin+1,lit)
    c:line(x-2,pin+3,x,pin+1,lit)
  elseif frame == 11 then
    c:line(x,pin+3,x+2,pin+1,edge)
    c:line(x+1,pin+3,x+3,pin+1,lit)
  end

  -- Use the feeder's angle units to keep half-pixel rounding at the stops.
  for n=0,5 do
    local angle = (2*n+degrees/30)*math.pi/6
    local u = x+math.floor(17*math.cos(angle)+.5)
    local v = y+math.floor(17*math.sin(angle)+.5)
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
  badge(c,x,y)
end
return s
