-- Supper Bend. The next tile to the right plays five frames ahead.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"storm", "#08294857"}, {"vapour", "#7bb3de16"}, {"mist", "#8bc9f635"},
  {"rain", "#9acff25b"}, {"steel", "#b3deff87"}, {"bead", "#cbecffa0"},
  {"glint", "#e0f7ffcf"}
}) do palette[#palette+1] = colour end
local w,h = 160,256
local s = px.sprite{w=w,h=h,palette=palette}
for f=1,12 do
  s:cel("river gloom",f):fill(0,0,w,h,"storm")
  s:duration(f,100)
end

-- Seed each trajectory once. The leading edge falls out of view before
-- the next cycle, even on the slowest, furthest threads.
local seed = 5921
local function pick(n)
  seed = seed * 48271 % 2147483647
  return seed % n
end
local ramp = {"vapour","mist","rain","steel","bead","glint"}
local function shower(count, speed, length, light, drops)
  for i=1,count do
    local x0 = pick(w)
    local rise = 4 + pick(3)
    local step = speed + pick(6)
    local phase = pick(12)
    local offset = pick(step)
    local size = length + pick(length)
    local value = light + pick(2)
    local function wind(y)
      return x0 - math.floor(y/rise)
    end
    for f=1,12 do
      local c = s:cel("rain",f)
      -- Include the rain blown across the join from the neighbouring tile.
      for tile=0,1 do
        local age = (phase + f-1 + tile*5) % 12
        local y = age*step + offset
        local x = tile*w
        for k=0,size-1 do
          local j = y-k
          local shade = value - math.floor(k*value/size)
          c:px(x+wind(j),j,ramp[shade])
        end
        if drops and y<h then
          c:px(x+wind(y),y,"glint")
        elseif drops and y<h+step then
          local at = x+wind(h-1)
          c:line(at-1,h-1,at+1,h-1,"steel")
          c:px(at,h-2,"bead")
        elseif drops and y<h+2*step then
          local at = x+wind(h-1)
          c:px(at-3,h-3,"steel")
          c:px(at+2,h-2,"rain")
          c:px(at-1,h-1,"mist")
        end
      end
    end
  end
end
shower(95,24,8,1,false)
shower(52,30,14,2,false)
shower(36,38,24,3,false)
shower(14,32,3,3,true)
s:tag("Loop",1,12)
return s
