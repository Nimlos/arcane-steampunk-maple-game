-- Paper Fleet. Side view, four bright folded boats crossing the reed pool.
-- The scene moves all four right together. The wake travels back to the left.
local p = {table.unpack((require("palette")))}
local function ramp(name, hex)
  local r = {}
  for i, colour in ipairs(hex) do
    r[i] = name .. i
    p[#p+1] = {r[i], "#" .. colour}
  end
  return r
end
local blue = ramp("blue", {"153466","1f4b8c","2566ae","3189da","55adf5","91d7ff","e5faff"})
local white = ramp("paper", {"826474","ac8f87","c9ada1","e4ccba","f8e6d5","fff3e0","fffef6"})
local yellow = ramp("gold", {"893b29","b35218","dc7812","ff9e14","ffc530","ffdf64","fff7ce"})
local red = ramp("scarlet", {"6f1838","9f152d","ce1c2a","f53832","ff6045","ff9571","ffedce"})
local water = ramp("foam", {"285263","4d8c99","87c9cb","ceefea","fffefa"})
local s = px.sprite{w=450, h=54, frames=12, palette=p}
local function round(n) return math.floor(n+.5) end

-- All creases turn about the middle of the keel. The valley between
-- the two outer flaps exposes the darker underside of the sheet.
local function boat(c, x, y, pitch, r)
  local function at(u,v)
    return {x+round(u-v*pitch), y+round(v+u*pitch)}
  end
  local function face(n, ...) c:poly({...}, r[n]) end
  local function fold(n, ...) c:path({...}, r[n]) end
  local stern, bow, peak = at(-38,-22), at(38,-24), at(0,-32)
  local aft, fore, cross = at(-23,0), at(23,0), at(0,-8)
  face(2, stern, at(0,-15), bow, fore, aft)
  fold(6, stern, at(0,-15), bow)

  face(5, peak, at(-18,-12), cross)
  face(6, peak, at(-12,-19), at(0,-14))
  face(4, peak, cross, at(17,-13))
  face(5, peak, at(12,-18), at(6,-16))
  fold(1, at(-17,-13), peak, at(16,-14))
  fold(7, at(-13,-17), at(0,-31), at(0,-10))
  fold(2, peak, at(1,-9))

  face(3, aft, cross, fore)
  face(2, cross, at(0,0), fore)
  fold(1, cross, at(0,0))
  face(4, stern, aft, cross)
  face(5, stern, at(-22,-7), cross)
  face(3, at(-28,-7), aft, at(-11,-4))
  face(4, cross, fore, bow)
  face(3, cross, fore, at(14,-12))
  face(5, at(14,-12), fore, bow)
  fold(6, at(-35,-20), at(-20,-8))
  fold(6, at(15,-13), at(23,-2))
  fold(1, aft, cross, fore)
  fold(3, at(-36,-20), cross, at(36,-22))
  fold(7, stern, cross, bow)
  fold(6, at(-36,-20), at(-30,-12))
  fold(6, at(36,-22), at(31,-13))
end

local function wake(back, spray, x, y, t, r)
  local function stripe(c, u, v, w, colour)
    c:fill(x+u, y+v, w, 1, colour)
  end
  -- Interrupted reflections widen and break into ripples below the keel.
  stripe(back, -29, 1, 58, water[1])
  for j=2,9 do
    local offset = round(3*math.sin(1.7*j+t))
    local width = 25-j
    for i=-width,width do
      local wave = math.sin(.29*i+t+1.6*j) + .24*math.cos(.61*i+t-j)
      if wave > .135*j-.92 then
        local tone = wave > 1 and 5 or (i<0 and 3 or 4)
        back:px(x+i+offset, y+j, r[tone])
      end
    end
  end
  -- Two staggered crests peel away from the stern.
  for u=-51,-17 do
    local a = (u+51)/34
    local ridge = math.sin(a*math.pi)^2
    local v = round(ridge*(3+1.6*math.sin(.34*u+2*t)))
    stripe(back, u, 1, 1, water[3])
    for j=0,v do
      stripe(back, u, -j, 1, water[j>=v-1 and 5 or 4])
    end
  end
  for i=0,3 do
    local dx = round(2*math.cos(t+i))
    stripe(spray, -45+i*6+dx, 3-i%2, 4+i, water[4+i%2])
    stripe(spray, 9+i*5+dx, 2+i%2, 6, water[4+i%2])
  end
  stripe(spray, -27, 0, 10, water[5])
  stripe(spray, 19, 0, 9, water[5])
  for i=0,2 do
    local a = (t/(2*math.pi)+i/3)%1
    stripe(spray, -21-round(18*a), -1-round((5+i)*4*a*(1-a)), 2, water[5])
  end
end

local fleet = {{55,41,0,blue},{165,40,4,white},{274,40,8,yellow},{387,39,2,red}}
for frame=1,12 do
  local back = s:cel("wake", frame)
  local hull = s:cel("paper", frame)
  local spray = s:cel("spray", frame)
  for _, b in ipairs(fleet) do
    local t = (frame-1+b[3])*math.pi/6
    local x = b[1]+round(2*math.sin(t))
    local y = b[2]+round(1.4*math.cos(t))
    boat(hull, x, y, -.045*math.sin(t), b[4])
    wake(back, spray, x, y, t, b[4])
  end
  hull:outline("outline")
  s:duration(frame,200)
end
s:tag("Loop",1,12)
return s
