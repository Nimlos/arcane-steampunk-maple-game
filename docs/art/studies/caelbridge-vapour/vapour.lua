-- Central Station, 112 x 112 at (69,160). Steam catches the sunset
-- as it spills past the carriage steps and lifts out of the platform mist.
local palette = {table.unpack((require("palette")))}
local colours = {rose="#eeb6c5", peach="#ffddd0", gold="#ffefc7", sun="#ffffde"}
for _, name in ipairs({"rose","peach","gold","sun"}) do
  for i=1,32 do
    palette[#palette+1] = {name..i, colours[name]..string.format("%02x", i*7)}
  end
end
local s = px.sprite{w=112, h=112, frames=48, palette=palette}
local sin, cos, pi = math.sin, math.cos, math.pi
local function round(x) return math.floor(x+.5) end

for f=0,47 do
  local c = s:cel("vapour", f+1)
  -- Each eddy starts in a billow of the painted mist. Its outer edge
  -- unwinds into a long tail while the inner lip rolls back on itself.
  local function curl(start, life, x, y, drift, rise, size, hand, strength)
    local t = (f-start)%48 / life
    if t>=1 then return end
    local light = strength * math.min(1, t*5) * (1-t*t)^2
    local r = size*(.38+1.1*t)
    x = x + drift*t + hand*2*sin(2*pi*t)
    y = y - rise*t
    local function brush(u,v,w,name,weight)
      local a = round(light*weight)
      if a<1 then return end
      c:circle(round(u),round(v),round(w),name..a,true)
    end
    local function ribbon(width, dx, dy, colour, opacity, first, last)
      for j=first,last do
        local q = j/100
        local a = (.44-q*(1.15+.09*size+.65*t))*pi + hand*(size-10)*.18
        local radius = r*(1-.83*q)
        local tail = math.max(0,-q)
        local u = x + hand*radius*cos(a) - tail*drift
        local v = y + .84*radius*sin(a) + tail*rise*math.min(1,t*3)
        local taper = math.min(1,1+q*3,1.3-q*1.2)
        brush(u+dx,v+dy,width*r*taper,colour,opacity*taper)
      end
    end
    brush(x-hand*r*.22,y+r*.24,.87*r,"rose",6)
    brush(x+hand*r*.92,y+r*.48,.6*r,"peach",9)
    brush(x+hand*r*.77,y+r*.31,.53*r,"gold",10)
    ribbon(.53,1,1,"rose",10,-32,92)
    ribbon(.39,0,0,"peach",17,-32,96)
    ribbon(.23,-1,-1,"gold",24,-29,100)
    ribbon(.07,-1,-2,"sun",32,16,46)
  end

  -- A quick release along the steps, followed by a much smaller breath.
  curl(-4,26,49,100,21,54,10,1,1)
  curl(1,24,52,101,12,41,7,-1,.86)
  curl(24,22,47,100,17,45,8,1,.65)
  -- Higher rolls emerge from the two scalloped edges of the standing cloud.
  curl(-3,32,55,65,21,53,13,1,.77)
  curl(4,24,60,63,9,37,6,-1,.66)
  curl(-5,25,85,94,12,39,7,-1,.58)
  curl(29,27,61,62,12,42,11,-1,.46)
  s:duration(f+1,100)
end
s:tag("Vapour",1,48)
return s
