-- Reedbank Trail, 48 x 80 at each willow bell's centre minus (24,20).
-- A drop pulls away from the luminous pendant. Its reflected glimmer
-- travels back along the filament and parts over the two petal veins.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"berry","#491792"}, {"violet","#AE49F4"}, {"dew","#EC8BFF"},
  {"pearl","#FFD4FF"}, {"white","#FFFEFA"}, {"rain","#FFE0FF8C"},
  {"aura","#AC52FF4F"}, {"mist","#8737FF26"}, {"veil","#F9ACFF36"},
}) do palette[#palette+1] = colour end

local s = px.sprite{w=48, h=80, frames=60, palette=palette}
s:tag("Falling",1,60)

-- Draw the necklace of liquid below the fixed pendant. Its centre sits
-- at y40, 42 or 44 depending on the length of the original filament.
local function gather(c,t)
  if t >= 6 and t <= 16 then
    local y = 31 + t-6
    c:line(24,y-2,24,y,"rain")
    c:px(24,y,"pearl")
  end
  if t >= 15 and t <= 31 then
    local tip = math.min(46, 42+t-15, 46-(t-30))
    c:line(24,42,24,tip,"rain")
  end
end

local function bead(light,c,t)
  if t < 18 or t > 41 then return end
  -- A slow stretch, a narrowing neck, then increasing fall distances.
  local fall = {52,54,57,61,66,71,75,77}
  local y = t < 22 and 46 or t < 26 and 47 or t < 30 and 48 or
            t < 32 and 49 or t < 34 and 50 or fall[t-33]
  if t >= 39 then
    -- Lose the dark heart first, then let its last two glints drift apart.
    if t == 39 then
      light:circle(24,y,3,"mist",true)
      c:circle(24,y,1,"rain",true)
      c:px(24,y,"pearl")
    end
    c:px(23,y-1,t == 39 and "white" or t == 40 and "rain" or "veil")
    c:px(25,y-1-(t-39)*2,t == 39 and "rain" or "veil")
    return
  end
  light:circle(24,y,t < 22 and 3 or 5,"mist",true)
  if t >= 22 and t < 38 then
    light:circle(24,y,3,"aura",true)
  end
  if t < 32 then c:line(24,46,24,y,"pearl") end
  if t == 32 then c:px(24,47,"rain") end
  if t < 20 then
    c:px(24,y,"rain")
  elseif t < 24 then
    c:circle(24,y,1,"pearl",true)
    c:px(24,y,"violet")
    c:px(23,y,"white")
  else
    c:grid(22,y-2,{
      "..p..",
      ".wwp.",
      "pwvbp",
      ".pdp.",
      "..p..",
    },{w="white",p="pearl",v="violet",b="berry",d="dew"})
  end
end

local function recoil(c,t)
  if t >= 32 and t <= 38 then
    local y = 42-2*(t-32)
    c:line(24,y,24,y+2,"rain")
    c:px(24,y,"white")
  end
  local vein = {{1,29},{3,28},{5,27},{6,26},{6,24},{5,22},
                {5,20},{5,18},{4,16},{3,14},{2,13}}
  for _,side in ipairs({-1,1}) do
    local i = t - (side == -1 and 38 or 39)
    for trail,colour in ipairs({"rain","white","rain","veil"}) do
      local p = vein[i+2-trail]
      if p then
        local x,y = 24+side*p[1],p[2]
        c:px(x,y,colour)
        if trail == 2 then
          c:px(x-side,y,"rain")
          c:px(x+side,y,"rain")
          c:px(x,y+1,"pearl")
        end
      end
    end
  end
end

for i=1,60 do
  local light = s:cel("glow",i)
  local c = s:cel("dew",i)
  s:duration(i,100)
  gather(c,i-1)
  bead(light,c,i-1)
  recoil(c,i-1)
end
return s
