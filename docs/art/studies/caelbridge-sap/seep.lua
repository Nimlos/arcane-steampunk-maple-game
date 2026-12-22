-- Bellfruit Orchard. 32 x 40 over either fallen fruit at local (8,25).
-- A little violet sap climbs the common split, then curls off the rind.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({{"shade","#401751"}, {"mist","#c775f2"}, {"edge","#ff86eb"}}) do
  for i = 1, 24 do
    palette[#palette+1] = {colour[1]..i, colour[2]..string.format("%02x", i*10)}
  end
end
local s = px.sprite{w=32, h=40, frames=40, palette=palette}
s:tag("Sap", 1, 40)

local function round(x) return math.floor(x + .5) end
local function dot(c, x, y, colour, power)
  if power >= .5 then c:px(round(x), round(y), colour..round(power)) end
end

-- Travel up through the fork. The short spur wets the right lip.
local fork = {{15,36,0},{15,35,1},{16,35,2},{17,35,3},
              {14,34,2},{15,34,3},{15,33,4},{16,32,5},{17,31,6}}

for t = 0, 39 do
  local shade = s:cel("shadow", t+1)
  local plume = s:cel("vapour", t+1)
  local sap = s:cel("sap", t+1)
  local sparks = s:cel("motes", t+1)
  s:duration(t+1, 100)

  local function beat(start, lag)
    local dt = (t-start-lag+20)%40-20
    return math.max(0, 1-math.abs(dt)/(dt < 0 and 5 or 9))
  end
  for _, p in ipairs(fork) do
    local x,y,lag = table.unpack(p)
    local wet = math.max(beat(1,lag), .74*beat(24,lag))
    dot(plume,x,y,"mist",6+16*wet)
    dot(sap,x,y,"edge",22*wet*wet)
  end

  -- A dark fold beneath a thin lit edge. As each wisp leaves the stem
  -- the leading end rolls back and the tail narrows away behind it.
  local function wisp(start, hand, height, strength)
    local age = (t-start)%40
    if age > 30 then return end
    for j = 0, 104 do
      local u = j/104
      local a = math.min(1, (age+1-u*20.8)/4, (u*20.8+12-age)/6)
      local power = strength*a*math.min(1, (31-age)/10)
      if power > 0 then
        local bend = u*math.pi*3.1 - age*.12
        local turn = math.max(0, (u-.7)/.3)*math.pi*1.6
        local x = 16 + hand*(u*5 + 4*math.sin(bend)*u + 2*math.sin(turn))
        local y = 31 - height*math.min(.7,u) - 2*(1-math.cos(turn)) - age*u*.2
        dot(shade,x+1,y+1,"shade",13*power)
        dot(shade,x,y+1,"shade",18*power)
        dot(plume,x-1,y,"mist",8*power)
        dot(plume,x,y,"mist",20*power)
      end
    end
  end
  wisp(6,-1,24,1)
  wisp(29,1,18,.75)

  local function mote(start, x, drift, lift)
    local u = (t-start)%40 / 17
    if u >= 1 then return end
    local p = math.sin(math.pi*u)
    local dx = x + drift*u + 1.5*math.sin(2*math.pi*u)
    local dy = 29 - lift*u
    dot(shade,dx,dy+1,"shade",19*p)
    dot(sparks,dx,dy,"edge",23*p)
  end
  mote(5,13,-8,17)
  mote(12,17,7,22)
  mote(27,17,10,14)
  mote(33,14,-4,20)
end
return s
