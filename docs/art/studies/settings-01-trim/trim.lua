-- Settings 01 cabinet. Static 256 × 128 brass fittings, UI palette B.
local s = px.sprite{w=256, h=128, palette={
  {"shade","#835739"}, {"light","#F1AE4E"}, {"gold","#FFDA87"},
  {"text","#FFF1D2"}, {"muted","#CCBEDF"},
}}
s:tag("Static",1,1)
s:duration(1,1000)
local c = s:layer("Fittings")
local shadow, brass, gold, ivory = "shade", "light", "gold", "text"

-- One quadrant from the tangent on the top to the tangent at the side.
-- Share the cut of the die but place the highlights in screen space.
local outer = {{11,0},{8,0},{7,1},{6,1},{5,2},{4,2},{2,4},{2,5},{1,6},{1,7},{0,8},{0,11}}
local inner = {{11,3},{9,3},{8,4},{7,4},{4,7},{4,8},{3,9},{3,11}}
local function corner(x, right, bottom)
  local function arc(points, color)
    local path = {}
    for _,p in ipairs(points) do
      path[#path+1] = {x + (right and 11-p[1] or p[1]), bottom and 11-p[2] or p[2]}
    end
    c:path(path, color, false)
  end
  arc(outer, brass)
  arc(inner, shadow)
end
corner(0,false,false)
corner(16,true,false)
corner(32,false,true)
corner(48,true,true)
c:line(2,4,4,2,gold)
c:px(3,3,ivory)
c:line(20,1,21,1,gold)
c:line(33,4,33,5,gold)
c:line(55,9,57,7,shadow)
for _,y in ipairs({0,3}) do
  c:fill(64,y,8,1,y==0 and brass or shadow)
  c:fill(80,y,8,1,y==0 and shadow or brass)
  c:fill(96+y,0,1,8,y==0 and brass or shadow)
  c:fill(112+y,0,1,8,y==0 and shadow or brass)
end

-- Stars, a faceted stop, a separator and two repeating rules.
local ink = {b=shadow, a=brass, g=gold, i=ivory}
c:grid(0,32,{
  "...a...", "...g...", "..ggg..", "aggigga", "..gga..", "...g...", "...a...",
},ink)
c:grid(16,32,{
  "...g...", "..igg..", ".igggg.", "gggggga", ".gggga.", "..gga..", "...a...",
},ink)
c:grid(32,32,{
  "...g...", "...g...", "..gig..", "ggiiggg", "..ggg..", "...g...", "...g...",
},ink)
c:fill(48,32,1,15,"muted")
c:fill(64,32,8,1,shadow)
c:fill(80,32,8,1,gold)
-- Blank keycaps with a recessed lower lip. Crop the centre to fit the legend.
c:path({{99,32},{98,32},{96,34},{96,44},{98,46},{99,46}},brass,false)
c:line(98,32,96,34,gold)
c:fill(98,47,2,1,shadow)
c:fill(112,32,8,1,brass)
c:fill(112,46,8,1,brass)
c:fill(112,47,8,1,shadow)
c:path({{128,32},{129,32},{131,34},{131,44},{129,46},{128,46}},brass,false)
c:line(128,47,129,47,shadow)
c:line(129,47,131,45,shadow)
-- Small choice arrows, independent of the text face.
c:path({{147,32},{144,35},{147,38}},gold,false)
c:path({{160,32},{163,35},{160,38}},gold,false)

-- Cut ends on the shoulders face out. Leave the mounting plate hollow.
for _,x in ipairs({0,32}) do
  local function rail(points,color)
    local path = {}
    for _,p in ipairs(points) do
      path[#path+1] = {x + (x==0 and p[1] or 25-p[1]), 64+p[2]}
    end
    c:path(path,color,false)
  end
  rail({{4,1},{23,1},{24,2},{24,13},{23,14},{4,14},{1,8},{1,7},{4,1}},shadow)
  rail({{5,0},{23,0},{25,2},{25,13},{23,15},{5,15},{3,13},{0,8},{0,7},{3,2},{5,0}},brass)
  rail({{4,6},{3,7},{3,8},{4,9}},brass)
end
c:line(3,66,5,64,gold)
c:line(6,64,10,64,gold)
c:line(32,66,34,64,gold)
c:line(35,64,39,64,gold)
c:px(3,71,gold)
c:px(53,70,gold)

-- Scrollwork winds back into the rails. Each curl gets a distinct lit brow.
for _,x in ipairs({0,48}) do
  local left = x==0
  local function cut(u,v,bottom,color)
    c:px(x + (left and u or 19-u),96 + (bottom and 31-v or v),color)
  end
  for _,bottom in ipairs({false,true}) do
    for u=6,19 do cut(u,0,bottom,brass) end
    for v=8,15 do cut(0,v,bottom,left and brass or shadow) end
    local curl = {
      "..aaa..", ".a...a.", ".a.aaab", "..bab.b", ".....a.",
      "...aa.a", "..a....aaabb", ".a..ab", "...a.b", "...bb",
    }
    for v,row in ipairs(curl) do
      for u=1,#row do
        local color = ink[row:sub(u,u)]
        if color then cut(u-1,v-1,bottom,color) end
      end
    end
    cut(left and 1 or 5,bottom and 2 or 1,bottom,gold)
    if not bottom then cut(left and 2 or 4,0,bottom,gold) end
    cut(left and 2 or 6,bottom and 6 or 5,bottom,gold)
    cut(left and 3 or 5,8,bottom,gold)
    if not bottom then
      for u=8,12 do cut(u,0,bottom,gold) end
    end
  end
end
c:fill(32,96,8,1,brass)
c:fill(32,127,8,1,brass)
return s
