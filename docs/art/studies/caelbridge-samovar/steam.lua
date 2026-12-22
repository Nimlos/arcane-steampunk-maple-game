-- Samovar aboard the koi. Place over the service layer at (91,171).
-- Keep its existing wisp visible under both breaths of steam.
local palette = {table.unpack((require("palette")))}
for i = 1, 10 do
  palette[#palette + 1] = {"mist"..i, string.format("#fff9dc%02x", i * 22)}
end
local s = px.sprite{w=48, h=64, frames=40, palette=palette}
s:tag("Kettle", 1, 40)

-- One point per rising step. Follow the painted S from the lid, then
-- turn under the luggage rack and disperse up its left side.
local stem = {
  {22,50},{23,49},{24,48},{25,47},{25,46},{24,45},{23,44},
  {22,43},{22,42},{21,41},{20,40},{20,39},{21,38},{22,37},{23,36}
}
local curls = {
  {{25,35},{25,34},{23,33},{21,33},{19,33},{17,34},{15,33},
   {13,32},{12,31},{12,29},{13,28},{14,27},{16,27},{17,28}},
  {{23,35},{22,34},{20,34},{18,35},{16,35},{15,34},{14,33},
   {14,32},{15,31},{16,30},{16,29},{15,28},{14,27},{12,26}}
}

local function breath(c, age, curl, length)
  local tail = age - length
  for i = math.max(1, tail + 1), math.min(age, #stem + #curl - 1) do
    local a = stem[i] or curl[i - #stem]
    local b = stem[i + 1] or curl[i + 1 - #stem]
    local density = math.min(i - tail, age + 1 - i)
    local fade = math.min(1, (31 - i) / 8)
    local alpha = math.min(10, math.floor(density * 2.5 * fade + 0.5))
    if alpha > 1 then
      if i > #stem then
        c:line(a[1], a[2]+1, b[1], b[2]+1, "mist"..(alpha // 2))
      end
      c:line(a[1]-1, a[2], b[1]-1, b[2], "mist"..(alpha // 2))
    end
    if alpha > 0 then
      c:line(a[1], a[2], b[1], b[2], "mist"..alpha)
    end
  end
end

for i = 1, 40 do
  local c = s:cel("vapour", i)
  breath(c, i - 1, curls[1], 10)
  breath(c, (i - 18) % 40, curls[2], 7)
  s:duration(i, 100)
end
return s
