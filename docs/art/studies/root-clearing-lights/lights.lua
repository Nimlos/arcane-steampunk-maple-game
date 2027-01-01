-- Root Clearing, 32 x 42. A pair of amber seed pods hangs from one knot.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"russet", "#9d4924"}, {"husk", "#d66c1c"}, {"amber", "#fc9821"},
  {"gold", "#ffc538"}, {"lemon", "#ffe674"}, {"heart", "#fffbc7"},
  {"air", "#ff941913"}, {"veil", "#ff9f1e2b"}, {"light", "#ffb72a50"}
}) do palette[#palette+1] = colour end

local s = px.sprite{w=32, h=42, palette=palette}
s:layer("spill")
s:layer("pods")
for i=2,12 do s:dup_frame(1) end

-- Curled ribs expose a pale heart through the left side of the husk.
local husk = {
  ".....a.....",
  "....hga....",
  "....agl....",
  "...aglag...",
  "..aglgagh..",
  ".hglglaagb.",
  ".alglglgah.",
  "aglgwglgaab",
  "algawglgagh",
  "algawglgagh",
  "glgawglgagh",
  "glgawglgagb",
  "alggwglgaab",
  ".alglglgah.",
  ".aglgllgab.",
  "..aglggab..",
  "...aglah...",
  "....agl....",
  ".....g.....",
  ".....h....."
}
local key = {b="russet", h="husk", a="amber", g="gold", l="lemon", w="heart"}

local function pod(c, glow, x, y, side)
  glow:ellipse(x,y+9,6.4,12,"air",true)
  glow:ellipse(x,y+9,6.2,10,"veil",true)
  glow:ellipse(x,y+9,5.5,9,"light",true)

  -- The fork bends outwards, then turns vertical under the weight.
  local branch = 16 + side
  c:line(16,0,branch,3,"leather_l")
  c:line(branch,4,x,12,"brass")
  c:line(x,13,x,y,"brass_l")
  c:grid(x-5,y,husk,key)
end

-- The second stem trails the first. The shells meet on poses 2 and 3.
local left  = {10,11,12,12,11,10, 9, 8, 8, 8, 9, 9}
local right = {22,22,23,24,24,24,23,22,21,20,20,21}
for f=1,12 do
  local c, glow = s:cel("pods",f), s:cel("spill",f)
  pod(c,glow,left[f],left[f]==8 and 16 or 17,-1)
  pod(c,glow,right[f],right[f]==24 and 15 or 16,1)
end
s:duration(200)
s:tag("Loop",1,12)
return s
