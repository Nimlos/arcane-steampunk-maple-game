-- Fern pools, 14 x 80. Clear canopy dew catches the sun above the high cup.
-- Adapted from the bead and filament in caelbridge-dew/falling.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"sky", "#72CCFF"}, {"heart", "#3379B8C0"}, {"rim", "#C6F7FF"},
  {"flash", "#FFFFFB"}, {"thread", "#DEF8FF91"}, {"haze", "#8BDCFF36"},
}) do palette[#palette+1] = colour end

local s = px.sprite{w=14, h=80, frames=1, palette=palette}
-- Bottom of the bead. Contact on frame one, then the thread grows again.
local bottom = {79, 1, 3, 5, 7, 8, 10, 14, 20, 29, 42, 59}
for i, y in ipairs(bottom) do
  if i > 1 then s:dup_frame(1) end
  s:duration(i,200)
  local c = s:cel("dew",i):clear()
  if i >= 2 and i <= 4 then
    c:line(7,0,7,y,"thread")
    if i == 4 then c:line(6,y-1,8,y-1,"sky") end
    c:px(7,y-1,"flash")
    c:px(7,y,"rim")
  else
    -- Pinch off the thread. A much fainter streak follows the free drop.
    if i >= 5 and i <= 7 then
      c:line(7,0,7,y-6,"thread")
    else
      local trail = i == 1 and 16 or i
      c:line(7,y-trail,7,y-7,"haze")
      c:px(7,y-trail-2,"thread")
      if i <= 9 then c:line(7,0,7,9-i,"thread") end
    end
    c:grid(5,y-6,{
      "..t..",
      "..r..",
      ".trt.",
      ".wss.",
      "twhsr",
      ".rsw.",
      "..r..",
    },{t="thread",r="rim",s="sky",w="flash",h="heart"})
    if i == 6 or i == 7 or i == 8 then
      local glint = i == 7 and "rim" or "thread"
      c:px(5,y-3,glint)
      c:px(6,y-2,"flash")
      c:px(6,y-4,glint)
      if i == 7 then
        c:px(4,y-3,"thread")
        c:px(6,y-5,"thread")
      end
    end
  end
end
return s
