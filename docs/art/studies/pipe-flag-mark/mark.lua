-- Wind Score. The brass post covers the first two columns of the hoist.
local p = {table.unpack((require("palette")))}
local silk = {}
for i, hex in ipairs({
  "611c33", "912234", "b62a30", "d5362c", "ed452d",
  "fc5d39", "ff8150", "ffb16b"
}) do
  silk[i] = "silk"..i
  p[#p+1] = {silk[i], "#"..hex}
end
local s = px.sprite{w=90, h=32, frames=12, palette=p}
local sin, cos, pi = math.sin, math.cos, math.pi
local function round(x) return math.floor(x+.5) end

for f=0,11 do
  local c = s:cel("pennant", f+1)
  local phase = pi*f/6
  -- As the free end curls, less of the cloth lies in the picture plane.
  local length = round(86 + 2*cos(phase-.5))
  for x=0,length do
    local t = math.max(0, (x-2)/(length-2))
    local wave = 2*pi*t - phase
    local curl = sin(2*wave + 1.5*t)
    local centre = 14.5 - 1.65*sin(2*pi*t)
      - (6.5*t + 1*t*t + 1.15*sin(pi*t))*sin(wave) + 1.85*t*t*curl
    local breadth = 1 + (1-t)*(7 + 25*sin(pi*t)*math.exp(-1.6*t))
    local top = round(centre - (breadth-1)/2)
    local bottom = round(centre + (breadth-1)/2)

    -- Two gathered folds open out from the post. A sheen travels over
    -- their ridges while the lower fold turns away from the light.
    local roll = cos(wave - .55)
    local crease = .43 + .12*sin(wave) + .09*sin(3*pi*t)
    for y=top,bottom do
      local v = (y-top)/math.max(1,bottom-top)
      local light = 5.9 - 1.8*v + 1.1*roll
      if v < crease and t<.48 then light = light - 1.1 end
      if math.abs(v-crease)<.085 and t<.45 then light = light - 1.7 end
      if v>crease and v<crease+.17 and t<.55 then light = light + 1.3 end
      if y==top+1 and breadth>5 then light = light + 1.5 end
      if y==bottom-1 then light = light - 1 end
      if x<=2 then light = y<14 and 5 or 2 end
      local color = silk[math.max(2,math.min(8,round(light)))]
      if y==top then color = silk[3] end
      if y==bottom then color = silk[1] end
      c:px(x,y,color)
    end
  end
  s:duration(f+1,200)
end
s:tag("Loop",1,12)
return s
