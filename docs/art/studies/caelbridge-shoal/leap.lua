-- Glasswater Landing, placed at (376,184) between hull and pier.
-- One silver fish breaches the current. Surface is local row 46.
local palette = require("palette")
for _, tone in ipairs({
  {"copper", "#eb7637"}, {"fin", "#ffba62"},
  {"pearl", "#fff4d9"}, {"silver", "#b2dae6"},
  {"shoal", "#397392"}, {"foam", "#e4ffff"},
  {"wash", "#94f4ffae"}, {"wake", "#80eaff72"}, {"trace", "#94eaff36"},
}) do palette[#palette+1] = tone end
local s = px.sprite{w=88, h=52, frames=60, palette=palette}
local key = {
  o="copper", f="fin", p="pearl", s="silver", d="shoal", e="outline",
}

-- The forked tail trails the turn of the head, then whips over on entry.
local rise = {
  ".....sp",
  "....pes",
  "...ppsp",
  ".ffpssp",
  "..dssp.",
  "..dso..",
  "..sd...",
  ".fd....",
  "fo.o...",
  "..oo...",
}
local climb = {
  ".......ss",
  "....f.ppes",
  "....ofpssp",
  "....dsssp.",
  "...ssdop..",
  "f.sdd.o...",
  ".fo.......",
  "oo.o......",
  "...o......",
}
local lift = {
  ".....ff....",
  "......opps.",
  "f...dpsssep",
  ".fossssssp.",
  ".oddddoop..",
  "o..........",
}
local crest = {
  "....ff.....",
  "f....opps..",
  ".foddpsssp.",
  "..ossssssep",
  ".oodddoopp.",
  "o....oo....",
}
local turn = {
  "f...ff....",
  ".fo..ops..",
  ".odssppss.",
  "o..ddsssse",
  "....doopps",
  ".....o....",
}
local dive = {
  "o..f.....",
  ".oo......",
  "o.ss.ff..",
  "...dsso..",
  "...dssps.",
  "....dsssp",
  "....oopes",
  "....o..p.",
}
local plunge = {
  "..f....",
  "o.o....",
  ".os....",
  "..ds.f.",
  "..dsso.",
  "...dssp",
  "...ossp",
  "...opes",
  ".....p.",
}
-- Zero-based frames 6 to 15. Registration follows the centre of mass.
local arc = {
  {46,42,rise}, {49,37,rise}, {50,33,climb}, {52,32,lift},
  {55,31,crest}, {59,32,turn}, {63,33,dive}, {67,37,plunge}, {70,42,plunge},
  {73,43,{"...f","o.o.",".os."}},
}

local surface = 46
local function ripple(c,x,t)
  if t < 0 or t > 13 then return end
  local radius = math.min(t+2,13)
  local depth = math.min(3,1+t//4)
  local tint = t < 3 and "foam" or t < 7 and "wash" or t < 11 and "wake" or "trace"
  -- Break the reflections at the sides as the ring disperses.
  for dx=-radius,radius do
    local dy = math.floor(depth*math.sqrt(1-(dx/radius)^2)+.5)
    if t < 10 or dy > t-11 then
      c:px(x+dx,surface+dy,tint)
      if t < 12 then c:px(x+dx,surface-dy,tint) end
    end
  end
end

local function splash(c,x,t,height)
  if t < 0 or t > 6 then return end
  if t <= 2 then
    c:fill(x-3,surface+1,7,1,"rune")
    c:fill(x-3,surface,7,1,"foam")
    c:line(x-1,surface,x-2-t,surface-1-t,"foam")
    c:line(x+1,surface,x+2+t,surface-t,"rune_l")
  end
  -- Two drops fly clear of the foam.
  for _,side in ipairs({-1,1}) do
    local u = t/6
    local y = surface-math.floor(4*u*(1-u)*(height+side)+.5)
    local dx = side*(2+t)
    c:px(x+dx,y,"foam")
    c:px(x+dx,y+1,"rune")
  end
end

for i=1,60 do
  local f = i-1
  local c = s:cel("Leap",i)
  local pose = arc[f-5]
  if pose then
    c:grid(pose[1],pose[2],pose[3],key)
    c:outline("outline")
    c:fill(0,surface,88,52-surface,nil)
  end
  ripple(c,49,f-4)
  ripple(c,73,f-14)
  splash(c,49,f-6,5)
  splash(c,73,f-14,8)
  s:duration(i,100)
end
s:tag("Leap",1,60)
return s
