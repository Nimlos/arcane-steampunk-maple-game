-- Caelbridge dispatch, 568 x 140. Enamel conversation case with articulated
-- brass ferry fins. The game can repeat scanline 36 for a taller insert.
local s = px.sprite{ w = 568, h = 140, palette = require("palette") }
local c = s:layer("case")
local ink, blue, lip = "outline", "pants_d", "pants"
local dark, bronze, gold, glint = "leather", "brass_d", "brass", "brass_l"

local function band(x, y, depth, colour)
  c:fill(x, y, 568 - 2*x, depth, colour)
end
band(3, 9, 129, ink)
band(6, 12, 122, blue)
band(7, 13, 2, ink)
band(7, 132, 2, lip)
band(7, 110, 22, ink)
band(28, 109, 1, dark)
band(70, 109, 1, "hair_d")

-- Broken runs of polished brass, with short sleeves over the seams.
for _, right in ipairs({false, true}) do
  local function X(x) return right and 567-x or x end
  local function bar(x, y, w, h, col)
    c:fill(X(right and x+w-1 or x), y, w, h, col)
  end
  local function line(x1, y1, x2, y2, col)
    c:line(X(x1), y1, X(x2), y2, col)
  end
  for _, y in ipairs({10,134}) do
    bar(20, y, 264, 1, y == 10 and glint or gold)
    bar(20, y+1, 264, 1, y == 10 and gold or bronze)
    bar(20, y+2, 264, 1, dark)
    bar(45, y, 44, 1, gold)
    bar(92, y, 6, 1, gold)
    bar(119, y, 8, 3, ink)
    bar(121, y, 4, 2, bronze)
    bar(121, y, 2, 1, glint)
    bar(239, y, 45, 1, bronze)
  end
  bar(4, 25, 2, 97, right and bronze or gold)
  bar(4, 25, 1, 97, right and gold or glint)
  bar(6, 25, 1, 97, ink)
  bar(9, 27, 1, 79, lip)
  bar(9, 55, 1, 32, blue)
  bar(4, 58, 2, 29, right and dark or bronze)
  bar(4, 60, 1, 25, gold)
  bar(4, 61, 1, 5, glint)
  for _, y in ipairs({52,87}) do
    bar(3, y, 5, 6, ink)
    bar(4, y+1, 3, 4, bronze)
    bar(4, y+1, 3, 1, glint)
    bar(4, y+2, 2, 2, gold)
  end
  -- Inlaid rule passing behind the speaker's escutcheon.
  -- Tapered leaf tips lying flush along the outer rails.
  for _, y in ipairs({14, 132}) do
    local dy = y == 14 and 1 or -1
    bar(20, y, 24, 1, ink)
    bar(21, y+dy, 18, 1, bronze)
    bar(21, y+2*dy, 12, 1, gold)
    bar(23, y+dy, 8, 1, glint)
    bar(24, y+3*dy, 4, 1, dark)
    bar(41, y+dy, 2, 1, bronze)
  end
  line(19, 20, 43, 20, bronze)
  line(43, 20, 46, 23, bronze)
  line(46, 23, 140, 23, bronze)
  line(49, 20, 81, 20, gold)
  line(84, 20, 88, 20, bronze)
  line(91, 20, 92, 20, bronze)
  line(25, 24, 30, 29, lip)
  line(30, 29, 68, 29, lip)
  line(71, 29, 75, 29, lip)
  line(21, 109, 50, 109, gold)
  line(53, 109, 60, 109, bronze)
  line(9, 106, 12, 109, lip)
  line(12, 109, 20, 109, lip)
  for i = -3, 3 do
    local h = 3-math.abs(i)
    bar(25+i, 109-h, 1, 2*h+1, ink)
    if h > 0 then bar(25+i, 110-h, 1, 2*h-1, gold) end
  end
  bar(25, 109, 1, 1, dark)
end

-- Stepped shoulders and inset face. The lower edge casts onto the enamel.
local function plate(x, top, bottom, col)
  band(x+10, top, bottom-top+1, col)
  band(x+6, top+1, bottom-top-1, col)
  band(x+4, top+3, bottom-top-5, col)
  band(x+3, top+5, bottom-top-9, col)
  band(x, top+7, bottom-top-13, col)
end
plate(171, 4, 34, ink)
plate(172, 5, 33, dark)
plate(172, 5, 31, gold)
plate(173, 6, 30, bronze)
plate(174, 7, 29, ink)
plate(175, 8, 30, blue)
band(182, 5, 1, glint)
band(189, 6, 1, gold)
band(179, 8, 23, blue)
band(182, 31, 1, bronze)
band(203, 31, 1, gold)

-- Each blade is embossed. Sample the relief in screen space so the upper
-- left catches the light on the right-hand and lower castings as well.
local function casting(x, y, dx, dy, rows)
  local function height(u, v)
    local ch = rows[v] and rows[v]:sub(u, u)
    return u > 0 and tonumber(ch) or 0
  end
  for v = 1, #rows do
    for u = 1, #rows[v] do
      local level = height(u, v)
      if level > 0 then
        local light = math.min(height(u-dx,v), height(u,v-dy))
        local shade = math.min(height(u+dx,v), height(u,v+dy))
        local col = level == 1 and ink or level == 2 and dark or
          light < level and glint or shade < level and bronze or gold
        c:px(x+(u-1)*dx, y+(v-1)*dy, col)
      end
    end
  end
end

local corner = {
  "....1111111.............",
  "..11333333311111111111..",
  ".1333333333333333333331.",
  ".13333222223333444443331",
  "133332111112233333333331",
  "13332133333112233333331.",
  "1332133333331112222331..",
  "1332133333333111111241..",
  "133213333333333331111...",
  "13321333333333333331....",
  "133213333333333333331...",
  ".133213333323333333331..",
  ".1332113333323333333331.",
  ".1333211333332333333331.",
  ".1333211333333233333331.",
  ".134331133333332333331..",
  ".13433113333333323331...",
  ".1343321133333333331....",
  ".1343321.1333333331.....",
  ".1333321..13333331......",
  ".1333321...133331.......",
  ".133331.....1111........",
  "..1331..................",
  "...11...................",
}
local fins = {
  "11111111111111111111111........",
  "13333333333333333333333111.....",
  ".133333334433333333333333311...",
  "..133333443333333333333333331..",
  "...112222222222222222233333331.",
  ".....11111111111111112223333331",
  ".....13333333333333333333333331",
  "......1333333333333333333333331",
  ".......133333333333333333333331",
  "........11222222222222223333331",
  "..........11111111111223333331.",
  "..........1333333333333333331..",
  "...........13333333333333311...",
  "............13333333333311.....",
  ".............11111111111.......",
}

local function pin(x, y)
  c:circle(x, y, 6, ink, true)
  c:circle(x, y, 5, bronze, true)
  c:circle(x, y-1, 4, gold, true)
  c:path({{x-4,y-2},{x-2,y-4},{x+1,y-4}}, glint)
  c:circle(x, y, 3, ink, true)
  c:circle(x, y, 2, "rune_d", true)
  c:px(x-3,y-3,"linen_l")
  c:fill(x-1,y-1,3,2,"rune")
  c:px(x-1,y-1,"rune_l")
end
for _, dx in ipairs({1,-1}) do
  local x = dx == 1 and 1 or 566
  casting(x, 7, dx, 1, corner)
  casting(x, 137, dx, -1, corner)
  pin(x+8*dx, 15)
  pin(x+8*dx, 129)
  casting(x+145*dx, 13, dx, 1, fins)
  pin(x+168*dx, 19)
end
return s
