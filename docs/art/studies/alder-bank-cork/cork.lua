-- Alder Bank • 48 × 52, good. A striped float in the overhead river.
-- The crest covers the immersed foot. The eye and paint roll lean left together.
local palette = {table.unpack((require("palette")))}
local function ramp(name, hexes)
  local shades = {}
  for i, hex in ipairs(hexes) do
    shades[i] = name .. i
    palette[#palette+1] = {shades[i], "#" .. hex}
  end
  return shades
end
local oak = ramp("cork", {"482731","693325","904523","ad5920","cb7220",
                          "e68e26","f9aa3b","ffc568","ffdf92","fff3c4"})
local paint = ramp("stripe", {"745141","9b7550","b7996b","d6bb87","efdaa5",
                              "fff0c8","fffbe6"})
local wet = ramp("wet", {"41333a","54413b","74523f","957043","bd9351","d6b869"})
local s = px.sprite{w=48, h=52, palette=palette}
local c = s:layer("Cork")
local function shade(r, n)
  return r[math.min(#r, math.max(1, math.floor(n+.5)))]
end

-- Sun on the crown, reflections where the underside meets the water.
-- The band turns up to the right, wrapping behind the sides of the ball.
local function light(x,y)
  local u,v = (x-23.5)/23, (y-35)/23
  local z = math.sqrt(math.max(0, 1-u*u-v*v))
  return 3.4 + 4.7*(.58*z - .43*u - .69*v)
end
for x=1,46 do
  local dx = x-23.5
  local stripe = math.floor(25.5 - .27*dx + .009*dx*dx)
  local endRow = math.floor(50.6 - .008*dx*dx)
  for y=12,endRow do
    local dist = dx*dx + (y-35)^2
    if dist <= 23^2 then
      local n = light(x,y)
      local d = y-stripe
      local colour = shade(oak,n)
      if d == -1 or d == 10 then
        colour = shade(oak,n-3)
      elseif d >= 0 and d < 10 then
        colour = shade(paint,n-.8+(d==0 and 1 or 0))
      elseif y >= endRow-2 then
        colour = shade(wet,n + (y==endRow and 1 or 0))
      end
      if dist>22^2 then colour = shade(oak,n-3.5) end
      c:px(x,y,colour)
    end
  end
end

-- Cut pores with dark upper walls and a small lip catching the light below.
local function pore(x,y,rows)
  local n = light(x,y)
  c:grid(x,y,rows,{d=shade(oak,n-4),m=shade(oak,n-2),l=shade(oak,n+1)})
end
pore(6,23, {".m","md","dm","l"})
pore(9,27, {"dm","l"})
pore(9,22, {"mm","l."})
pore(12,25, {"m","l"})
pore(14,20, {"mm.",".dd","..l"})
pore(20,18, {"m","l"})
pore(18,23, {".dd","mdm","ll."})
pore(23,21, {"dm","ml"})
pore(28,16, {"mdm",".ll"})
pore(31,19, {"dm","mdm",".ll"})
pore(38,20, {"ddm",".ml"})
pore(7,44, {"dm","l."})
pore(15,39, {".d","md","lm"})
pore(21,37, {"mm",".d",".l"})
pore(26,41, {"md","dl"})
pore(18,44, {".dm","mdl","ll."})
pore(22,46, {"mm","dl"})
pore(30,36, {"ddm","mdl",".l."})
pore(37,34, {"m.","dm","dd",".l"})
pore(39,41, {"md","ll"})
pore(42,36, {"d","l"})
c:path({{25,14},{25,16},{27,18},{27,22},{28,23}},oak[5])
c:path({{31,34},{32,38},{34,40},{34,43},{35,45}},oak[2])
c:path({{10,18},{13,16},{16,15}},oak[9])
c:grid(6,18,{
  ".....llsss",
  "....hssll.",
  "...hsl..hl",
  "..hsl.....",
  ".lh.......",
  "lh........",
},{l=oak[9],h=oak[8],s=oak[10]})
c:line(4,26,4,28,oak[9])
c:grid(19,15,{"...bb","bbt..","..tbb"}, {b=oak[5],t=oak[6]})
c:path({{7,43},{10,42},{12,42},{14,41}},oak[3])
c:path({{24,35},{26,38},{26,40}},oak[4])
c:path({{5,45},{9,47},{13,47},{15,48}}, wet[6])
c:line(16,49,20,49,wet[5])
c:line(35,47,37,47,wet[3])

-- Broken paint over the same grain.
local materials = require("arcane.materials")
materials.enamel_patch(c, 9,34,3, oak[6],paint[5])
materials.enamel_patch(c, 23,29,4, oak[5],paint[4])
materials.enamel_patch(c, 34,24,3, oak[4],paint[3])
c:grid(14,29,{"bb.","..t"}, {b=paint[4],t=oak[6]})
c:grid(17,31,{"..b","bbb","ll."}, {b=paint[5],l=paint[7]})
c:grid(21,27,{"tb..",".b..","...b"}, {b=paint[4],t=oak[6]})
c:grid(31,28,{".b.","tb.","..b"}, {b=paint[4],t=oak[6]})
c:grid(39,29,{"..b",".tt","bt."}, {b=paint[2],t=paint[3]})

-- Brass screw eye. Leave sky in the opening, even against dark branches.
local eye = s:layer("Brass")
eye:grid(10,1,{
  "....kkkkk...",
  "..kkhsssgkk.",
  ".kshgttthgk.",
  ".khbkkkkbtgk",
  "ksbk....kgtk",
  "kgk......kbk",
  "ktk......kbk",
  "kbak....kgak",
  ".ktbkkkkthak",
  ".kbagggshbk.",
  "..kkabbbak..",
  "....kkkgakkk..",
  "......kthsshgk",
  "....kkshgabbbk",
  "....kgbbakk...",
  "....kkk.......",
},{k="leather_d",a="brass_d",b="leather",t="brass",g="brass_l",h=oak[9],s=oak[10]})
return s
