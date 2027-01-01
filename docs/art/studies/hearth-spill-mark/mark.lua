-- Firelight across the snow. The door sill meets (120, 0).
local palette = {table.unpack((require("palette")))}
for i, hex in ipairs({
  "#ff8c721c", "#ff947438", "#ff9d695a", "#ffab627c",
  "#ffb552a2", "#ffca62ca", "#ffde7fea", "#ffe99aff", "#fff4baff"
}) do
  palette[#palette+1] = {"spill"..i, hex}
end
local s = px.sprite{w=160, h=18, palette=palette}
local c = s:layer("snow light")
-- Each bank catches a different length of light, widening down and left.
-- Left tip, crest, right tip and peak intensity, from the sill out.
local banks = {
  {94,120,143,8}, {86,118,146,9}, {79,114,151,9},
  {64,109,149,8}, {62,108,155,8}, {47,102,159,8},
  {31,92,151,7}, {39,95,156,7}, {22,86,149,6},
  {11,81,153,6}, {19,74,144,5}, {0,70,139,4},
  {13,79,147,4}, {8,61,125,3}, {28,72,131,3},
  {21,48,119,2}, {39,60,106,1.3}, {57,70,93,.7}
}
local dither = {{0,8,2,10},{12,4,14,6},{3,11,1,9},{15,7,13,5}}
for i, bank in ipairs(banks) do
  local lo, peak, hi, power = table.unpack(bank)
  local y = i-1
  for x=lo,hi do
    local slope = (x-peak)/(x<peak and (peak-lo) or (hi-peak))
    local drift = .38*math.sin(x*.31+i*2)+.32*math.sin(x*.16-i*3)
    local level = power*(1-slope*slope) + drift*(1-math.abs(slope))
    local tone = math.floor(level + dither[y%4+1][x%4+1]/16)
    if tone>0 then c:px(x,y,"spill"..math.min(9,tone)) end
  end
end
-- Narrow facets on the windward ridges interrupt the broad pool.
for _, ridge in ipairs({
  {2,95,101,8}, {3,118,131,7}, {4,77,87,7}, {5,132,142,4},
  {6,55,64,5}, {6,96,112,8}, {7,83,90,6}, {7,125,134,6},
  {8,26,38,3}, {9,50,67,7}, {9,71,75,7}, {9,101,116,4},
  {10,120,127,5}, {11,16,24,3}, {11,85,98,6}, {12,47,58,5},
  {13,72,81,2}, {14,28,37,2}, {14,83,98,4}, {15,50,60,3}
}) do
  local y,a,b,tone = table.unpack(ridge)
  for x=a,b do c:px(x,y,"spill"..tone) end
end
return s
