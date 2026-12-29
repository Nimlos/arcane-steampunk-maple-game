-- Brass Disc. A 16 px flywheel on a 20 × 20 cel, side-on. The two
-- counterweights spin around a violet glass bead. Its jaws open on the
-- return trip and the two bright lugs become a pair of crescent hooks.
local palette = require("palette")
local s = px.sprite{w=20, h=20, palette=palette}
local spoke = {{5,0},{5,2},{4,4},{2,5},{0,5},{-2,5},{-4,4},{-5,2}}

local function wheel(c, phase, returning)
  -- The rim and its top-left light stay still while the rotor spins.
  c:circle(9.5, 9.5, 7, "brass_d", true)
  c:circle(9.5, 8.5, 6, "brass", true)
  c:circle(9.5, 9.5, 5, "outline", true)
  c:line(7,4,11,4,"brass_l")
  c:line(5,6,6,5,"brass_l")
  c:line(4,7,4,10,"brass_l")
  c:line(12,5,13,5,"linen_l")
  c:line(12,14,14,12,"brass")
  c:circle(9.5,9.5,4,"coat_d",true)
  local x,y = table.unpack(spoke[phase+1])
  for _,dir in ipairs({1,-1}) do
    local u,v = 9+dir*x,9+dir*y
    local metal = dir == 1 and "linen_l" or "brass_l"
    c:line(10,10,u+1,v+1,"brass")
    c:line(9,9,u,v,"brass_l")
    c:line(9,10,u,v+1,"brass")
    c:fill(u,v,2,2,metal)
    if returning then
      local r = spoke[(phase+2)%8+1]
      local sign = phase >= 6 and -dir or dir
      c:line(u,v+1,9+sign*r[1],10+sign*r[2],"rune_d")
      c:line(u,v,9+sign*r[1],9+sign*r[2],"rune")
      c:line(u+1,v,10+sign*r[1],9+sign*r[2],"rune")
      c:fill(u,v,2,2,"rune_l")
    end
  end
  c:circle(9.5,9.5,2,"outline",true)
  c:fill(9,9,2,2,returning and "rune" or "coat_l")
  c:px(9,9,returning and "rune_l" or "linen_l")
  c:outline("outline")
end

for i=0,15 do
  local f = i == 0 and 1 or s:dup_frame(1)
  local c = s:cel("disc",f)
  c:clear()
  wheel(c, i%8, i>=8)
  s:duration(f,33)
end
s:tag("Outbound",1,8)
s:tag("Returning",9,16)
-- Two broken strands peel off the rim. They sit at real past positions
-- so a diving throw never leaves a horizontal line in empty space.
for i=0,3 do
  local f = s:dup_frame(1)
  local c = s:cel("disc",f)
  c:clear()
  local edge = i<2 and "brass_l" or "rune"
  local tip = i<2 and "linen_l" or "rune_l"
  if i%2 == 0 then
    c:line(5,5,12,5,edge)
    c:line(10,5,13,5,tip)
    c:line(9,14,14,14,edge)
    c:px(12,13,tip)
  else
    c:line(8,6,11,6,edge)
    c:line(12,12,14,12,tip)
    c:px(6,7,tip)
  end
  s:duration(f,17)
end
s:tag("BrassWake",17,18)
s:tag("GlassWake",19,20)
return s
