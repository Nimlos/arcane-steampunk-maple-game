-- Character attribute preview. Focus and uncommitted edits are independent.
local w, h = 264, 24
local s = px.sprite{w=w, h=h, palette={
  {"indigo", "#19142e"}, {"edge", "#423048"}, {"shade", "#101029"},
  {"plum", "#48283e"}, {"gold", "#ffda87"}, {"wine", "#311d32"},
  {"mint", "#88ebc5"},
}}

local function row(frame, name, focused, edited)
  local c = s:cel("plate", frame)
  local fill = focused and "plum" or "indigo"
  local rim = focused and "gold" or "edge"
  local shade = focused and "wine" or "shade"
  local cuts = {4, 2, 1, 1}
  for y = 0, h-1 do
    local depth = math.min(y, h-1-y)
    local inset = cuts[depth+1] or 0
    local inner = math.max(inset+1, cuts[depth] or 0)
    for x = inset, w-1-inset do
      local colour = fill
      if depth == 0 or math.min(x, w-1-x) < inner then
        colour = rim
      elseif y == h-2 then
        colour = shade
      end
      c:px(x, y, colour)
    end
  end
  -- Inlaid strip inside the left rim, clear of the insignia.
  if edited then
    for y = 6, 17 do
      c:px(3, y, "mint")
      if y > 6 and y < 17 then c:px(2, y, "mint") end
    end
  end
  s:tag(name, frame, frame)
end

row(1, "ordinary", false, false)
row(2, "focused", true, false)
row(3, "edited", false, true)
row(4, "edited-focused", true, true)
return s
