-- coat: a violet engineer's coat with brass buttons and cuffs. Fitted gear: drawn per frame
-- from the body's anchors, so the sleeves follow the arms and the tails follow the waist.
local sk = require("skeleton")
local s = sk.sprite()

local function sleeve(c, sh, h, col, dark)
  sk.limb(c, sh[1], sh[2] - 1, h[1], h[2] - 3, 4, col)
  c:fill(h[1] - 2, h[2] - 3, 4, 1, dark)           -- brass cuff
end

sk.each(s, "top_sleeve_back", function(c, a)
  sleeve(c, a.shoulder_b, a.hand_b, "coat_d", "brass_d")
  c:outline("outline")
end)

sk.each(s, "top_torso", function(c, a)
  local n, w = a.neck, a.waist
  -- Body of the coat, flaring into tails below the waist.
  c:poly({ {n[1] - 6, n[2] + 1}, {n[1] + 6, n[2] + 1},
           {w[1] + 6, w[2] + 6}, {w[1] - 6, w[2] + 6} }, "coat")
  sk.shade(c, "coat", "coat_d", "coat_l")
  -- Front opening with the undershirt showing, collar, belt, and buttons.
  c:fill(n[1] + 3, n[2] + 2, 2, 12, "linen")
  c:fill(n[1] - 4, n[2] + 1, 9, 2, "coat_l")
  c:fill(w[1] - 6, w[2] - 1, 13, 2, "leather_d")
  c:px(w[1] + 2, w[2] - 1, "brass_l")
  for i = 0, 2 do c:px(n[1] + 2, n[2] + 4 + i * 3, "brass") end
  c:fill(w[1] + 3, w[2] + 1, 1, 5, "coat_d")       -- split between the tails
  c:outline("outline")
end)

sk.each(s, "top_sleeve_front", function(c, a)
  sleeve(c, a.shoulder_f, a.hand_f, "coat", "brass")
  sk.shade(c, "coat", "coat_d", "coat_l")
  c:outline("outline")
end)

return s
