-- body: the base character. Bare arms, linen undershirt, dark trousers, leather boots.
-- Facing right, about 48 px tall, 64x64 canvas. Game use: the layer every piece of gear sits on.
local sk = require("skeleton")
local s = sk.sprite()

-- Back arm: the far arm, darker because it is in the body's shadow.
sk.each(s, "arm_back", function(c, a)
  local sh, h = a.shoulder_b, a.hand_b
  sk.limb(c, sh[1], sh[2], h[1], h[2] - 1, 3, "skin_d")
  c:fill(h[1] - 1, h[2] - 1, 3, 3, "skin_d")
  c:outline("outline")
end)

-- Legs: trousers from hip to ankle, then a boot that points forward.
sk.each(s, "legs", function(c, a)
  for _, leg in ipairs({ { a.hip_b, a.foot_b, "pants_d" }, { a.hip_f, a.foot_f, "pants" } }) do
    local hip, foot, col = leg[1], leg[2], leg[3]
    sk.limb(c, hip[1], hip[2], foot[1], foot[2] - 3, 4, col)
    c:fill(foot[1] - 2, foot[2] - 3, 5, 3, "leather")
    c:fill(foot[1] + 2, foot[2] - 2, 2, 2, "leather")
    c:fill(foot[1] - 2, foot[2] - 1, 6, 1, "leather_d")
  end
  sk.shade(c, "pants", "pants_d", "pants_l")
  c:outline("outline")
end)

-- Torso: linen undershirt with a belt.
sk.each(s, "torso", function(c, a)
  local n, w = a.neck, a.waist
  c:poly({ {n[1] - 5, n[2] + 1}, {n[1] + 5, n[2] + 1}, {w[1] + 5, w[2]}, {w[1] - 4, w[2]} }, "linen")
  c:fill(n[1] - 1, n[2], 3, 1, "skin")
  sk.shade(c, "linen", "linen_d", "linen_l")
  c:fill(w[1] - 4, w[2] - 1, 10, 2, "leather_d")
  c:px(w[1] + 1, w[2] - 1, "brass")
  c:outline("outline")
end)

-- Head: a round head with two eyes, a nose bump on the right, and an ear on the left.
sk.each(s, "head", function(c, a)
  local hx, hy = a.head[1], a.head[2]
  c:ellipse(hx, hy, 8.5, 8, "skin", true)
  c:px(hx + 9.5, hy + 1, "skin")                    -- nose
  sk.shade(c, "skin", "skin_d", "skin_l")
  c:fill(hx - 7.5, hy, 2, 3, "skin_d")              -- ear
  local ex, ey = a.eye[1], a.eye[2]
  c:fill(ex, ey, 1, 2, "outline")
  c:fill(ex - 5, ey, 1, 2, "outline")
  c:px(ex - 1, ey + 5, "skin_d")                    -- mouth
  c:outline("outline")
end)

-- Hair: covers the top and back of the head, with a fringe over the forehead.
sk.each(s, "hair", function(c, a)
  local hx, hy = a.head[1], a.head[2]
  c:ellipse(hx - 0.5, hy - 2, 9, 7, "hair", true)
  -- Cut the face out: everything right of the fringe line and below the brow.
  c:map(function(x, y, col)
    if col and y >= hy - 2 and x >= hx - 5 then return false end
    if col and y >= hy - 4 and x >= hx + 1 then return false end
    return nil
  end)
  c:fill(hx - 9, hy - 2, 4, 6, "hair")             -- hair over the back of the neck
  sk.shade(c, "hair", "hair_d", "hair_l")
  c:outline("outline")
end)

-- Front arm: the near arm, in front of the body.
sk.each(s, "arm_front", function(c, a)
  local sh, h = a.shoulder_f, a.hand_f
  sk.limb(c, sh[1], sh[2], h[1], h[2] - 1, 3, "skin")
  c:fill(h[1] - 1, h[2] - 1, 3, 3, "skin")
  sk.shade(c, "skin", "skin_d", "skin_l")
  c:outline("outline")
end)

return s
