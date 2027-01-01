-- Blue Nave, Light shaft. One ray from the gap high above the ice.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"seam", "#08b4d7ae"}, {"lip", "#62eeeac8"}, {"end", "#43e4f871"},
  {"pearl", "#fffde6c8"}, {"shine", "#ffffefc4"}, {"mote", "#fffce7c4"}
}) do palette[#palette+1] = colour end

-- Tint the faintest scattered light blue and keep the narrow core warm.
for i = 1, 60 do
  local tint = i < 9 and "#cff4ff" or i < 25 and "#f3faff" or "#fff6e3"
  palette[#palette+1] = {"milk"..i, tint..string.format("%02x", i*4)}
end
local s = px.sprite{w=180, h=256, palette=palette}
local shaft = s:layer("sunlight")
local function haze(d, width)
  return math.exp(-(d/width)^2)
end
for y = 0, 255 do
  local height = 255-y
  local source = haze(y, 106)
  local scatter = haze(height, 18)
  local centre = 90 + math.floor(height/4 + .5)
  for x = 1, 178 do
    local d = x-centre
    -- Light diffuses into the ice behind the fine parallel strands.
    local glow = 34*haze(d, 19) + 40*haze(d+4, 9)
    local bands = 42*haze(d, 1.65) + 15*haze(d+10, 2.5) + 12*haze(d-5, 2)
    local light = (glow + bands)*(.96 + 1.0*source)
    local foot = 58*scatter*haze(d, 23) + 98*haze(height, 4)*haze(d, 9)
    local level = math.min(60, math.floor((light+foot)/4 + .5))
    if level > 0 then shaft:px(x, y, "milk"..level) end
  end
end

-- A few suspended ice grains catch the light at different depths.
local dust = s:layer("crystal dust")
for _,p in ipairs({
  {139,26}, {151,48}, {141,53}, {121,91}, {128,113}, {130,137},
  {106,145}, {110,181}, {92,206}, {107,217}, {81,233}, {99,246}
}) do dust:px(p[1],p[2],"mote") end

-- Splinter of turquoise along the last two rows. The hot centre breaks the line.
local ice = s:layer("reflected light")
ice:line(13,254,36,254,"end")
ice:line(37,254,57,254,"seam")
ice:line(53,255,86,255,"seam")
ice:line(62,254,83,254,"lip")
ice:line(96,255,117,255,"lip")
ice:line(108,255,126,255,"seam")
ice:line(121,254,145,254,"seam")
ice:line(146,254,162,254,"end")
ice:line(77,253,106,253,"shine")
ice:line(84,254,99,254,"pearl")
ice:line(87,255,95,255,"pearl")
return s
