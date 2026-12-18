-- Character 03. Native equipment frame with the same corner cuts at both sizes.
local n = 38
local s = px.sprite{w=n, h=n, palette={
  {"brass", "#b67e46"}, {"shadow", "#17132b"}, {"lip", "#402941"},
  {"violet", "#19142e"}, {"gold", "#ffda87"}, {"glint", "#ffe192"},
  {"bronze", "#6c4732"}, {"plum", "#49304b"},
}}

local function draw(frame, name, rim, bevel, lip, fill)
  local c = s:cel("frame", frame)
  -- Each row gives the horizontal inset from the nearest outer edge.
  local function plate(inset, cuts, colour)
    for y = inset, n-1-inset do
      local x0 = cuts[math.min(y, n-1-y)-inset+1] or inset
      for x = x0, n-1-x0 do c:px(x, y, colour) end
    end
  end
  plate(0, {4,2,1,1}, rim)
  plate(1, {4,3,2}, bevel)
  plate(2, {4,3}, lip)
  plate(3, {4}, fill)
  s:tag(name, frame, frame)
end

draw(1, "ordinary", "brass", "shadow", "lip", "violet")
draw(2, "focused", "glint", "gold", "bronze", "plum")
return s
