-- Heavy Strike study, side-on and facing right. Ten 48 × 32 cels.
-- Two halves close on the fist. A confirmed uppercut cracks them apart.
-- Use the violet and gold study colours of the Traveller and Heavy Aether.
local palette = require("palette")
for _, colour in ipairs({
  {"iris", "#433197"}, {"violet", "#743ae2"}, {"orchid", "#b369ff"},
  {"ice", "#ffd2ff"}, {"gold", "#ffae45"}, {"ivory", "#fff7cc"},
}) do
  palette[#palette+1] = colour
end
local s = px.sprite{w=48, h=32, palette=palette}
local c

-- Draw around (24,16), first the knuckles and then the actual hit.
local function shape(colour, ...)
  local xy, points = {...}, {}
  for i=1,#xy,2 do
    points[#points+1] = {24+xy[i], 16+xy[i+1]}
  end
  c:poly(points, colour)
end

local function line(colour, x, y, u, v)
  c:line(24+x, 16+y, 24+u, 16+v, colour)
end

-- The two brass catches slide inward as the forearm drops. Leave the
-- centre open for the hand and keep the high catch below the jaw.
for i, radius in ipairs({12, 10, 8, 6, 5}) do
  c = s:cel("pressure", i)
  local h = ({7, 7, 6, 5, 4})[i]
  for _, side in ipairs({-1, 1}) do
    local x, y = radius*side, h*side
    shape("iris", -3*side,y+side, x-3*side,y+side, x+side,2*side, x,-side,
          x-4*side,3*side, x-5*side,y-side)
    shape("violet", -2*side,y, x-3*side,y, x,2*side, x-2*side,2*side,
          x-5*side,y-side)
    line(i < 3 and "orchid" or "ice", 0,y-side, x-4*side,y-side)
    line("gold", x-3*side,y-side, x,2*side)
    shape("brass_d", x-side,2*side, x+side,2*side, x+side,-4*side)
    shape("gold", x-2*side,side, x,2*side, x+side,-3*side)
    line("ivory", x-side,side, x,-2*side)
    if i > 2 then
      line("ivory", x-3*side,y-2*side, x-side,side)
    end
  end
end

-- The hand jumps twelve pixels forward in the last preparation pose.
-- Sweep light from the last wrist position into the front of the cuff.
c = s:cel("pressure", 6)
shape("iris", -19,1, -8,3, 0,3, 5,-2, 4,2, 1,5, -6,5)
shape("violet", -15,2, 0,3, 4,0, 1,4, -5,4)
line("ice", -10,3, 0,3)
line("ivory", 0,3, 4,-1)
shape("gold", -11,-1, 0,-5, 5,-2, 1,-3)
line("ivory", -3,-3, 1,-4)
line("ivory", 4,-2, 5,0)

-- A single upward break across the stock hit flash. The short lower
-- lip stays above the floor even on a 16 px ordinary Dewclaw.
c = s:cel("pressure", 7)
shape("iris", -20,1, -11,2, -4,1, -8,4, -11,5, -15,4)
shape("violet", -18,2, -10,2, -5,1, -10,4, -14,3)
shape("ice", -14,2, -9,2, -3,1, -8,3)
line("ivory", -10,3, -2,0)
shape("iris", 0,-1, 9,-11, 9,-6, 14,-8, 10,-2, 6,-1, 9,-4, 3,-2)
shape("violet", 1,-2, 8,-10, 8,-5, 13,-7, 9,-2, 11,-5, 5,-3)
shape("ice", 1,-1, 7,-9, 6,-5)
line("ivory", 2,-2, 8,-10)
shape("gold", -10,-5, -4,-4, 1,-1, -6,-2)
line("ivory", -8,-4, -3,-2)
line("gold", 8,2, 12,-1)

c = s:cel("pressure", 8)
shape("iris", -17,1, -9,4, -4,4, 1,2, -2,5, -11,6)
shape("violet", -14,3, -5,4, -3,5, -9,5)
line("ice", -12,3, -6,4)
shape("iris", 3,2, 8,-4, 10,-11, 11,-6, 15,-9, 10,-2)
shape("violet", 5,0, 9,-5, 10,-10, 10,-4, 13,-7, 10,-3)
line("ivory", 7,-2, 10,-8)
line("gold", -10,-6, -6,-4)
line("ivory", -9,-6, -7,-5)
line("gold", 8,2, 13,-1)

c = s:cel("pressure", 9)
shape("violet", -15,1, -9,4, -6,4, -10,5)
line("ice", -14,2, -11,3)
shape("violet", 8,-2, 11,-11, 12,-6)
line("ice", 10,-6, 11,-9)
line("gold", -12,-8, -9,-7)
line("gold", 11,0, 15,-4)
line("ivory", 13,-2, 14,-3)

c = s:cel("pressure", 10)
line("orchid", -15,-1, -12,1)
line("ice", -15,-1, -14,0)
line("orchid", 11,-7, 12,-11)
line("ice", 12,-11, 12,-10)
line("gold", 13,-4, 15,-7)

-- Rounded study playback. The game samples at 60 Hz in heavy.go.
for i, ms in ipairs({33, 17, 17, 33, 17, 16, 50, 33, 50, 34}) do
  s:duration(i, ms)
end
s:tag("Charge", 1, 6)
s:tag("Break", 7, 10)
return s
