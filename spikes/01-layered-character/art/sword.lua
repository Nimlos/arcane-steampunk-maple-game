-- sword: an iron blade with a rune channel and a brass guard. Rigid gear: drawn once relative
-- to the hand_f anchor. The front arm layer sits on top, so the hand wraps the grip.
local sk = require("skeleton")
local s = sk.sprite()

local function draw(c, x, y)
  c:line(x - 2, y - 3, x, y, "leather")            -- grip
  c:px(x - 3, y - 4, "brass")                      -- pommel
  c:line(x - 1, y + 3, x + 3, y - 1, "brass")      -- guard
  for t = 0, 11 do                                 -- blade, 2 px wide, down and forward
    c:px(x + 2 + t, y + 2 + t, "iron")
    c:px(x + 3 + t, y + 2 + t, "iron_l")
  end
  for t = 2, 9, 3 do c:px(x + 2 + t, y + 2 + t, "rune") end
  c:outline("outline")
end

sk.each(s, "weapon", function(c, a) draw(c, a.hand_f[1], a.hand_f[2]) end)

return s
