-- Reedbank Trail, 128 x 112 over the living arch at (1032,119).
-- The central bell swells with light. Two veins carry it up under the turf.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({{"bud", "#d888fa"}, {"pearl", "#fff2fd"}}) do
  for i = 1, 24 do
    palette[#palette+1] = {colour[1]..i, colour[2]..string.format("%02x", i * 10)}
  end
end
local s = px.sprite{w=128, h=112, frames=40, palette=palette}
s:tag("Vein", 1, 40)

-- Local x runs by ascending step from the bell, one row at a time.
-- Leave gaps where the vine and the reflected lake light cross the seam.
local stem = {
  44,44,44,44,45,45,45,
  false,false,false,false,{47,48},48,{48,49},50,51,{53,54},{54,55},
  {56,57},{57,58}
}
local root = {
  55,56,57,58,59,60,{60,61},61,62,{62,63},63,{63,64},64,65,66,66
}
local spur = {
  54,55,false,59,{59,61},{61,63},64,{65,66},{67,68},{68,69},{69,70},
  {71,72},{72,73},73,{73,74},74,75,75,76,76,76,77,77,77,{77,78},78,
  false,78,78,79,79,79,79,79,80,80
}

local function round(x) return math.floor(x + .5) end
local function light(name, strength)
  return name..math.max(1, round(strength))
end

for i = 1, 40 do
  local t = i - 1
  local halo = s:cel("spill", i)
  local edge = s:cel("edge", i)
  local core = s:cel("veins", i)
  local motes = s:cel("pollen", i)
  s:duration(i, 100)

  local bloom = (.5 + .5 * math.cos((t - 5) * math.pi / 20))^3
  for r = 21, 9, -2 do
    halo:ellipse(47, 76, r, r-2, light("bud", (23-r)*.6*bloom), true)
  end
  -- Pick up the cup from below and then trace its two folded petals.
  edge:ellipse(47, 76, 4, 4, light("pearl", 12*bloom), true)
  for d = -1, 1, 2 do
    local rim = {4,5,5,5,4,4,3,2,1}
    for k, x in ipairs(rim) do
      local sheen = (.5 + .5 * math.cos((t - 4 - k/2) * math.pi / 20))^6
      core:px(47+d*x, 77-k, light("pearl", 20*sheen))
    end
  end

  local function rise(rows, bottom, start, speed)
    for k, run in ipairs(rows) do
      local dt = (t - start - (k-1)/speed + 20) % 40 - 20
      local power = math.max(0, 1 - math.abs(dt)/(dt < 0 and 4 or 8))
      if run and power > .04 then
        local x, u = run, run
        if type(run) == "table" then x, u = table.unpack(run) end
        local y = bottom - k + 1
        halo:line(x-5, y, u+5, y, light("bud", 5*power))
        edge:line(x-2, y, u+2, y, light("bud", 15*power))
        core:line(x, y, u, y, light("pearl", 24*power))
      end
    end
  end
  rise(stem, 63, 11, 2)
  rise(root, 43, 21, 2)
  rise(spur, 65, 12, 2)

  local function mote(start, x, y, drift, lift)
    local age = (t - start) % 40 / 15
    if age >= 1 then return end
    local strength = math.sin(math.pi * age)
    if strength < .1 then return end
    local a = x + round(drift * age + 2 * strength)
    local b = y - round(lift * age)
    motes:circle(a, b, 2, light("bud", 5*strength), true)
    motes:px(a, b, light("pearl", 21*strength))
  end
  mote(3, 35, 75, -6, 14)
  mote(7, 57, 78, 8, 15)
  mote(15, 65, 58, 9, 10)
  mote(21, 53, 44, -7, 13)
  mote(25, 77, 42, 8, 10)
end
return s
