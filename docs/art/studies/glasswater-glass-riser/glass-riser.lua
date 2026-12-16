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

local function drop(c,y)
  -- Narrow neck and broad low belly give rising liquid weight.
  c:poly({{25,y-9},{26,y-6},{26,y-3},{28,y},{29,y+3},
          {28,y+6},{26,y+7},{23,y+6},{22,y+4},{22,y+1},
          {24,y-3},{24,y-6}},"outline")
  c:poly({{25,y-6},{25,y-2},{27,y+1},{28,y+3},
          {27,y+5},{25,y+6},{23,y+4},{23,y+1},{25,y-3}},"coat_d")
  c:poly({{25,y-3},{25,y},{27,y+2},{26,y+4},
          {24,y+4},{23,y+2}},"coat")
  c:line(24,y,24,y+3,"coat_l")
  c:px(24,y,"linen_l")
  c:px(25,y+4,"coat_l")
end

local function draw(frame,phase)
  local liquid = s:cel("liquid",frame)
  -- Periodic train crosses the collars continuously. Extra offscreen drops
  -- enter/leave behind the opaque terminal fittings, never jump in a window.
  for k=-1,4 do drop(liquid,30+40*k-phase) end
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
  draw(f,f-1)
  s:duration(f,50)
end
s:tag("Rise",1,40)
return s
