-- Fern pools, 34 x 47 at (332,163). Three beads under the broad cup.
-- Smaller versions of rain.lua's clear dew, adapted from caelbridge-dew/falling.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"sky", "#72CCFF"}, {"heart", "#3379B8C0"}, {"rim", "#C6F7FF"},
  {"flash", "#FFFFFB"}, {"thread", "#DEF8FF91"}, {"haze", "#8BDCFF36"},
}) do palette[#palette+1] = colour end

local s = px.sprite{w=34, h=47, frames=1, palette=palette}
local bend = require("arcane.fern_pools").bend
local fall = {9, 12, 17, 25, 36}

local function drip(c,x,lip,frame,phase)
  local age = (frame-1+phase)%12
  local root = lip+bend[frame]
  if age < 3 then
    c:line(x,root,x,root+age,"thread")
    c:px(x,root+age+1,age == 2 and "flash" or "rim")
    return
  end
  -- Follow the leaf through the stretch, then hold its height at release.
  local y = root+age+1
  if age < 7 then
    c:line(x,root,x,y-3,"thread")
  else
    y = lip+bend[(frame-1-(age-7))%12+1]+fall[age-6]
    c:line(x,y-age+3,x,y-4,"haze")
    if age < 9 then c:line(x,root,x,root+8-age,"thread") end
  end
  c:grid(x-1,y-3,{
    ".t.",
    ".r.",
    "whs",
    ".r.",
  },{t="thread",r="rim",s="sky",w="flash",h="heart"})
  if age == 6 or age == 9 then c:px(x-1,y-2,"rim") end
end

for i=1,12 do
  if i > 1 then s:dup_frame(1) end
  s:duration(i,200)
  local c = s:cel("dew",i):clear()
  drip(c,3,8,i,2)
  drip(c,11,5,i,10)
  drip(c,30,2,i,6)
end
return s
