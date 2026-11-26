-- hat: a leather top hat with a brass band and a glowing rune stone. Rigid gear: drawn once
-- relative to the head_top anchor, so it moves with the head and keeps its shape.
local sk = require("skeleton")
local s = sk.sprite()

local function draw(c, x, y)
  c:fill(x - 6, y - 6, 13, 11, "leather")          -- crown
  c:fill(x - 10, y + 4, 21, 2, "leather")          -- brim
  sk.shade(c, "leather", "leather_d", "leather_l")
  c:fill(x - 6, y + 1, 13, 2, "brass")             -- band
  c:fill(x - 6, y + 2, 13, 1, "brass_d")
  c:fill(x + 2, y, 3, 3, "rune_d")                 -- rune stone in a brass setting
  c:px(x + 3, y + 1, "rune_l")
  c:px(x + 2, y, "rune")
  c:outline("outline")
end

sk.each(s, "hat", function(c, a) draw(c, a.head_top[1], a.head_top[2]) end)

return s
