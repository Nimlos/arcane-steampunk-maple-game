-- Character 03. The selected equipment name is drawn separately.
local s = px.sprite{w=146, h=24, palette={
  {"shadow", "#17132b"}, {"plum", "#402941"}, {"enamel", "#15122a"},
  {"wing", "#271d3c"}, {"bronze", "#935744"}, {"brass", "#d89845"},
  {"gold", "#ffda87"}, {"glint", "#fff1d2"},
}}
local c = s:cel("plaque", 1)

-- Work from both tips towards the centre of the rail.
local function pair(x, y, colour)
  c:px(x, y, colour)
  c:px(145-x, y, colour)
end
for y = 1, 23 do
  local rise = math.abs(y-12)
  local tip = math.max(0, rise-1)
  for x = tip, 72 do
    local depth = math.min(x-tip, 11-rise)
    local colour = x < 17 and "wing" or "enamel"
    if depth == 0 then colour = "shadow"
    elseif depth == 1 then colour = y < 12 and "plum" or "bronze"
    elseif depth == 2 then colour = "brass"
    elseif depth == 3 then colour = "plum" end
    pair(x, y, colour)
  end
end

-- Catch light along the upper shoulders and lower centre.
for x = 12, 18 do pair(x, 3, "gold") end
for x = 69, 72 do pair(x, 21, "gold") end
for i = 0, 3 do pair(2+i, 11-i, "gold") end

-- Small faceted studs inset in the plum end caps.
local facets = {
  "...b...", "..bgb..", ".bgwgb.", "bgwggbs", ".bbbsb.", "..bsb..", "...s...",
}
local metal = {b="brass", g="gold", w="glint", s="bronze"}
for row, line in ipairs(facets) do
  for col = 1, #line do
    local colour = metal[line:sub(col,col)]
    if colour then pair(9+col, 8+row, colour) end
  end
end
return s
