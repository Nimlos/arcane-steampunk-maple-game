-- Reedbank Trail, transparent 128 x 64 field over the lilies at (322,138).
-- The damselfly holds in the air, drops to the flower and banks back upstream.
local palette = require("palette")
palette[#palette+1] = {"glass", "#caf5ff99"}
palette[#palette+1] = {"pearl", "#fffbe5"}
local s = px.sprite{w=128, h=64, frames=48, palette=palette}

-- Thorax x, y, projected length of the abdomen (signed), tip drop.
-- The abdomen trails each change in height. Foreshorten it through the turns.
local flight = {
  {23,30,9,1}, {24,31,9,1}, {25,31,9,0}, {26,31,9,0},
  {29,29,9,1}, {36,25,9,2}, {47,21,9,2}, {60,19,9,1},
  {72,20,9,0}, {80,24,9,-2}, {84,29,9,-2}, {85,33,9,-1},
  {85,35,9,0}, {84,36,9,1}, {83,36,9,2}, {82,35,9,2},
  {82,34,9,2}, {82,34,6,2}, {81,35,0,0}, {80,36,-6,2},
  {78,36,-9,1}, {76,37,-9,0}, {74,38,-9,0}, {73,38,-9,1},
  {72,38,-9,2}, {72,37,-9,2}, {73,36,-9,2}, {73,36,-9,1},
  {71,36,-9,1}, {66,34,-9,2}, {56,33,-9,2}, {43,32,-9,1},
  {30,33,-9,0}, {21,36,-9,-1}, {16,39,-9,-1}, {14,40,-9,0},
  {14,39,-9,1}, {15,38,-9,2}, {16,38,-9,2}, {16,38,-6,2},
  {16,37,0,0}, {17,35,6,2}, {19,33,9,2}, {21,31,9,2},
  {22,30,9,2}, {22,29,9,2}, {22,29,9,1}, {22,30,9,1},
}

-- The two pairs beat slightly out of phase. Only the leading edges catch
-- full light, leaving the colour of the lake visible through the membranes.
local wings = {
  {{-4,-6}, {2,-7}},
  {{-7,-3}, {4,-4}},
  {{-6, 4}, {6, 2}},
}
local function wing(c,x,y,dx,dy)
  local tx,ty = x+dx,y+dy
  local sx = dx > 0 and 1 or -1
  c:line(x,y,tx,ty,"glass")
  c:line(x+dx//2,y+dy//2,tx,ty,"rune_l")
  if math.abs(dy) > math.abs(dx) then
    c:line(tx-sx,ty,tx-sx,ty+2,"glass")
  else
    c:line(tx,ty+1,tx-2*sx,ty+1,"glass")
  end
  c:px(tx,ty,"pearl")
end

local function draw(c,p,beat)
  local x,y,length,drop = table.unpack(p)
  local dir = length < 0 and -1 or 1
  if length == 0 then
    for _,side in ipairs({-1,1}) do
      wing(c,x,y,side*7,beat[1][2])
      wing(c,x,y,side*5,beat[2][2])
    end
    c:grid(x-2,y-1,{"ooooo","lotLo","ootoo",".o.o."},
      {o="outline",l="rune_l",t="rune",L="rune_d"})
    return
  end
  if beat ~= wings[3] then
    for _,tip in ipairs(beat) do
      wing(c,x,y-1,dir*tip[1],tip[2])
    end
  end
  for j=2,math.abs(length) do
    local u = x-dir*j
    local v = y+math.floor(drop*j/math.abs(length)+0.5)
    c:px(u,v-1,"rune_d")
    c:px(u,v,j == math.abs(length)-1 and "rune_l" or "rune")
    c:px(u,v+1,"outline")
  end
  c:px(x-length-dir,y+drop,"outline")
  -- Rounded thorax, tucked legs and a sun fleck on the compound eye.
  c:fill(x-1,y-1,3,3,"outline")
  c:fill(x-1,y,3,1,"rune")
  c:px(x-1,y-1,"rune_l")
  c:px(x-dir,y+2,"outline")
  c:px(x+dir,y+2,"outline")
  local eye = x+3*dir
  c:fill(eye-1,y-1,3,2,"outline")
  c:px(eye,y-2,"outline")
  c:px(eye,y-1,"pearl")
  c:px(eye,y,"rune_d")
  c:px(eye,y+1,"outline")
  if beat == wings[3] then
    for _,tip in ipairs(beat) do
      wing(c,x,y,dir*tip[1],tip[2])
    end
  end
end

for i,p in ipairs(flight) do
  draw(s:cel("Hover",i),p,wings[(i-1)%3+1])
  s:duration(i,100)
end
s:tag("Hover",1,48)
return s
