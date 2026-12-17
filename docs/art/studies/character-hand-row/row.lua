-- Shared hand comparison plate. Icon focus is drawn separately.
local w, h = 382, 50
local s = px.sprite{w=w, h=h, palette={
  {"violet", "#211832"}, {"edge", "#423048"}, {"shade", "#17132b"},
  {"plum", "#48283e"}, {"copper", "#935744"}, {"wine", "#311d32"},
  {"lip", "#65364a"}, {"brass", "#b67e46"},
}}

local function row(frame, name, rim, fill, shade)
  local c = s:cel("plate", frame)
  local cuts = {6, 4, 3, 2, 1, 1}
  for y = 0, h-1 do
    local depth = math.min(y, h-1-y)
    local inset = cuts[depth+1] or 0
    local edge = cuts[depth] or 0
    for x = inset, w-1-inset do
      local side = math.min(x, w-1-x)
      local colour = fill
      if depth == 0 or side < math.max(edge, inset+1) then
        colour = rim
        -- Short copper caps catch the light only on the selected row.
        if frame == 2 and depth < 13 and side < 20 then colour = "brass" end
      elseif y == h-2 then
        colour = shade
      elseif frame == 2 and y == 1 then
        colour = "lip"
      end
      c:px(x, y, colour)
    end
  end
  s:tag(name, frame, frame)
end

row(1, "ordinary", "edge", "violet", "shade")
row(2, "selected", "copper", "plum", "wine")
return s
