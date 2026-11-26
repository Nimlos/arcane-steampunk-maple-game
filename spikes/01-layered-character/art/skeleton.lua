-- skeleton.lua: the shared body that every character part lines up with.
--
-- Every part script (body, hat, top, weapon) calls skeleton.sprite() to get a sprite with the
-- same canvas, palette, frames, durations, and tags. Parts draw relative to the anchors of each
-- frame, never to absolute pixels, so a hat sits on the head in every frame.
--
-- Canvas 64x64. The character is about 48 px tall, faces right, and stands on y = 60.
-- Light comes from the top left.

local M = {}

M.W, M.H = 64, 64

-- The master palette. Every part uses it, so colors match across parts.
M.palette = {
  {"outline",   "#1b1420"},
  {"skin_d",    "#b0715a"}, {"skin",    "#e0a782"}, {"skin_l",    "#f4cba3"},
  {"hair_d",    "#3b2330"}, {"hair",    "#6b3a3a"}, {"hair_l",    "#9a5b44"},
  {"pants_d",   "#2c2b3f"}, {"pants",   "#45445e"}, {"pants_l",   "#646381"},
  {"linen_d",   "#9c8b74"}, {"linen",   "#cbb99a"}, {"linen_l",   "#e8dcc0"},
  {"leather_d", "#4a2c22"}, {"leather", "#7a4a32"}, {"leather_l", "#a36d48"},
  {"brass_d",   "#7a5a24"}, {"brass",   "#b88a3a"}, {"brass_l",   "#e6c56a"},
  {"iron_d",    "#3c4250"}, {"iron",    "#6b7384"}, {"iron_l",    "#a7afbd"},
  {"coat_d",    "#3d2a4f"}, {"coat",    "#5e3f73"}, {"coat_l",    "#86609a"},
  {"rune_d",    "#2a6b7a"}, {"rune",    "#3fc1c9"}, {"rune_l",    "#b5fff4"},
}

-- Draw order of every layer of every part, bottom to top.
M.order = {
  "arm_back", "top_sleeve_back",
  "legs", "torso", "top_torso",
  "head", "hair", "hat",
  "weapon", "arm_front", "top_sleeve_front",
}

-- Poses. dy moves the upper body. Feet and hands are absolute points.
-- Stand: a 1 px breathing bob. Walk: contact, passing, contact, passing.
M.frames = {
  { dy = 0,  ff = {35, 59}, bf = {29, 59}, fh = {37, 42}, bh = {27, 42}, ms = 500 },
  { dy = 1,  ff = {35, 59}, bf = {29, 59}, fh = {37, 43}, bh = {27, 43}, ms = 500 },
  { dy = 0,  ff = {39, 59}, bf = {25, 59}, fh = {33, 42}, bh = {31, 41}, ms = 150 },
  { dy = -1, ff = {33, 58}, bf = {31, 59}, fh = {36, 41}, bh = {28, 41}, ms = 150 },
  { dy = 0,  ff = {27, 59}, bf = {37, 59}, fh = {40, 41}, bh = {24, 41}, ms = 150 },
  { dy = -1, ff = {33, 59}, bf = {31, 58}, fh = {38, 41}, bh = {26, 41}, ms = 150 },
}

M.tags = { {"stand", 1, 2}, {"walk", 3, 6} }

-- Named points for frame f. Gear draws relative to these.
function M.anchors(f)
  local p = M.frames[f]
  local dy = p.dy
  return {
    head_top    = {32, 12 + dy},
    head        = {32.5, 21 + dy},  -- head center
    eye         = {36, 21 + dy},
    neck        = {32, 29 + dy},
    shoulder_f  = {35, 32 + dy},
    shoulder_b  = {29, 32 + dy},
    waist       = {32, 43 + dy},
    hip_f       = {33, 44 + dy},
    hip_b       = {30, 44 + dy},
    hand_f      = p.fh,
    hand_b      = p.bh,
    foot_f      = p.ff,
    foot_b      = p.bf,
    feet        = {32, 60},
  }
end

-- A sprite with the shared canvas, palette, frames, durations, and tags.
function M.sprite()
  local s = px.sprite{ w = M.W, h = M.H, palette = M.palette }
  for f = 1, #M.frames do
    s:cel("_frame", f)
    s:duration(f, M.frames[f].ms)
  end
  for _, t in ipairs(M.tags) do s:tag(t[1], t[2], t[3]) end
  return s
end

-- Call fn(canvas, anchors, f) for layer `name` in every frame.
function M.each(s, name, fn)
  for f = 1, #M.frames do fn(s:cel(name, f), M.anchors(f), f) end
end

-- Thick limb from (x0, y0) to (x1, y1), w px wide.
function M.limb(c, x0, y0, x1, y1, w, color)
  local h = (w - 1) / 2
  for t = 0, w - 1 do
    c:line(x0 - h + t, y0, x1 - h + t, y1, color)
  end
end

-- Directional shading for light from the top left. Pixels of `base` near the bottom right
-- edge of their shape turn `dark`. Pixels on the top left edge turn `light`.
-- depth: how far the shadow reaches into the shape (default 1).
function M.shade(c, base, dark, light, depth)
  depth = depth or 1
  local mask = {}
  for y = 0, c.h - 1 do
    for x = 0, c.w - 1 do
      if c:get(x, y) == base then mask[y * c.w + x] = true end
    end
  end
  local function inside(x, y) return mask[y * c.w + x] == true end
  c:map(function(x, y, col)
    if not inside(x, y) then return col end
    if dark and not inside(x + depth, y + math.max(depth - 1, 0)) then return dark end
    if dark and not inside(x, y + 1) then return dark end
    if light and not inside(x - 1, y - 1) then return light end
    return col
  end)
end

return M
