-- Glasswater Yard: one static brass pipe bridge with integrated end shoes.
-- 384x32, side elevation, healthy brass; top-left anchor (528,256) world.
local s = px.sprite{w=384, h=32, palette=require("palette")}
local materials = require("arcane.materials")
local metal = {"outline", "leather_d", "brass_d", "brass", "brass_l", "linen_l"}
local c = s:cel("bridge", 1)

local function support(x)
  -- Cast saddle and short foot; all geometry stays in its 32px end zone.
  c:poly({{x+2,15},{x+29,15},{x+29,19},{x+20,25},
          {x+20,29},{x+24,29},{x+24,31},{x+4,31},
          {x+4,29},{x+7,29},{x+7,20},{x+2,19}}, "outline")
  c:fill(x+4,16,24,2,"brass_d")
  c:line(x+5,16,x+26,16,"brass_l")
  c:poly({{x+9,19},{x+25,19},{x+18,24},{x+18,29},{x+9,29}},"brass_d")
  c:fill(x+9,19,3,10,"brass")
  c:line(x+9,20,x+9,28,"brass_l")
  c:line(x+14,21,x+22,19,"leather_d")
  c:fill(x+6,30,17,1,"brass")
  c:fill(x+7,29,12,1,"brass_l")
  materials.rivet(c,x+14,18,metal,false)
end
support(0)
support(352)

-- Continuous opaque span. Tight upper reflections and broad lower shadows
-- describe the cylinder without texture noise or pillow shading.
local bands = {"brass_l", "linen_l", "brass_l", "brass", "brass",
               "brass", "brass_d", "brass_d", "leather", "leather_d",
               "leather_d", "leather_d", "outline", "outline", "leather_d", "outline"}
for y=0,15 do c:fill(0,y,384,1,bands[y+1]) end
-- Interrupt the white reflection, leaving the walking lip perfectly level.
for _, x in ipairs({0,64,128,192,256,320}) do
  c:fill(x+38,1,26,1,"brass_l")
  c:fill(x+8,3,23,1,"brass_l")
end

local function collar(x)
  -- Narrow rings begin below row zero, never above the walking surface.
  c:fill(x,2,7,14,"outline")
  c:fill(x+1,2,5,11,"brass_d")
  c:fill(x+1,3,2,7,"brass_l")
  c:fill(x+2,2,3,2,"linen_l")
  c:fill(x+3,4,2,6,"brass")
  c:fill(x+1,10,4,2,"brass_d")
  c:fill(x+1,12,4,2,"leather_d")
  c:px(x+1,14,"brass_d")
  c:line(x+5,4,x+5,12,"leather_d")
end
for _, x in ipairs({2,62,126,190,254,318,375}) do collar(x) end
s:tag("Static",1,1)
s:duration(1,1000)
return s
