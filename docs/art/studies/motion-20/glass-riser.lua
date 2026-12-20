-- Glasswater glass riser only. Healthy liquid mana, side elevation.
-- 144x160 transparent registration canvas; origin (128,66), parallax 1.
-- Tube axis x25. Bottom registration anchor (25,160) -> (153,226).
local s = px.sprite{w=144,h=160,palette=require("palette")}
local materials = require("arcane.materials")
local gold = {"outline","leather_d","brass_d","brass","brass_l","linen_l"}

local function glass(c)
  -- The open middle is transparent; the scene remains visible through it.
  c:line(17,15,17,133,"outline")
  c:line(18,15,18,133,"rune_d")
  c:line(19,15,19,133,"iron_l")
  c:line(31,15,31,133,"rune_d")
  c:line(32,15,32,133,"outline")
  for _, y in ipairs({19,58,98}) do
    c:line(20,y,20,y+19,"rune_l")
    c:line(20,y+23,20,y+27,"iron_l")
    c:line(30,y+2,30,y+28,"iron")
    c:line(21,y+1,23,y+1,"linen_l")
  end
end

local function fittings(c)
  for _, y in ipairs({14,53,93,133}) do
    c:fill(13,y-4,24,8,"outline")
    materials.molding(c,14,y-3,22,gold)
    c:fill(15,y+3,20,1,"brass_d")
    c:line(15,y-2,15,y,"brass_l")
    c:line(33,y-2,33,y+1,"leather_d")
    materials.rivet(c,17,y-1,gold,true)
    materials.rivet(c,31,y-1,gold,false)
    c:fill(23,y+2,6,1,"brass")
  end
end

-- One pitch per revolution. The train surges up on compression.
-- Offset the glint within the liquid on half steps of the slow recovery.
local travel={
  0,1.5,3,4.5,6,8,10,12,14,15.5,
  17,18.5,20,21,22,23,24,25,26,27,
  27.5,28,28.5,29,29.5,30,30.5,31,31.5,32,
  32.5,33,33.5,34,34.5,35,36,37,38,39
}
local function drop(c,y,f,half)
  -- A pointed neck draws out ahead of the belly. Round the shoulders
  -- on release and let the highlight ease back down the curve.
  local pull=({1,1,2,2,3,3,3,3,3,3,2,2,1,1,1})[f] or 0
  local settle=f>=19 and f<=34
  local neck=(f==18 or f==35) and -1 or settle and -2 or pull
  local w=settle and 1 or 0
  c:poly({{25,y-9-neck},{26,y-6-neck},{26,y-3},
          {28,y-w},{29,y+2},{28,y+5-w},{26,y+7-w},{24,y+7-w},
          {22,y+5-w},{21,y+2},{22,y-w},{24,y-3},{24,y-6-neck}},"outline")
  c:poly({{25,y-6-neck},{25,y-3},{28,y+1},{28,y+3-w},
          {26,y+6-w},{24,y+6-w},{22,y+3-w},{22,y+1},{25,y-3}},"coat_d")
  c:poly({{25,y-3},{25,y-1},{27,y+2},{26,y+4-w},
          {24,y+4-w},{22,y+2},{23,y}},"coat")
  local g=y+1-(pull>=2 and 1 or 0)+(half and 1 or 0)
  c:line(23,g,24,g-1,"linen_l")
  c:line(23,g+1,24,g+2,"coat_l")
  c:px(25,y-3-math.max(0,pull-1),"coat_l")
  c:px(26,y+4-w,"coat_l")
end

local function draw(frame)
  local liquid = s:cel("liquid",frame)
  -- Periodic train crosses the collars continuously. Extra offscreen drops
  -- enter/leave behind the opaque terminal fittings, never jump in a window.
  local offset=travel[frame]
  local rise=math.ceil(offset)
  for k=-1,4 do drop(liquid,30+40*k-rise,frame,rise>offset) end
  liquid:map(function(x,y,col)
    if y<14 or y>133 then return false end
    return col
  end)
  glass(s:cel("glass",frame))
  fittings(s:cel("collars",frame))
end
for f=1,40 do
  if f>1 then s:dup_frame(1) end
  s:cel("liquid",f):clear()
  draw(f)
  s:duration(f,50)
end
s:tag("Rise",1,40)
return s
