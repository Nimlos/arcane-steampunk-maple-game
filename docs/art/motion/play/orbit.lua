-- Settings 01. A fine ring of light and eight turning glints.
-- One 64 x 72 cell per radius. Gold carries the lane tint, ivory the hot points.
local s = px.sprite{w=64, h=72, palette={
  {"haze", "#FFDA871A"}, {"glow", "#FFDA8738"}, {"edge", "#FFDA8780"},
  {"thread", "#FFDA87BC"}, {"gold", "#FFDA87"}, {"hot", "#FFF1D2"}
}}

-- A quarter turn places each long glint over the next long glint
-- at wrap. Slow the rotation as the ring reaches full extension.
local bearing={-.23,-.08,.08,.24,.40,.56,24/33,.91,1.08,1.21,1.30,math.pi/2-.23}
for i=0,11 do
  local c = s:cel("orbit", i+1)
  local start = math.max(0, math.floor(600*(i-.5)/11+.5))
  local stop = math.min(600, math.floor(600*(i+.5)/11+.5))
  s:duration(i+1, stop-start)
  local rx, ry = 15+i, 20+i

  -- Step down the coverage on either side of the fine filament.
  for y=-ry-3,ry+3 do
    for x=-rx-3,rx+3 do
      local d = math.abs(math.sqrt((x/rx)^2+(y/ry)^2)-1)*rx
      local col = d<.42 and "gold" or d<.7 and "thread" or d<1 and "edge"
               or d<1.6 and "glow" or d<2.6 and "haze"
      if col then c:px(32+x,36+y,col) end
    end
  end

  -- Alternate close and lifted stars to leave clear space around the points.
  for k=0,7 do
    local angle = k*math.pi/4 + bearing[i+1]
    local lift = 2 + k%2
    local x = 32 + math.floor((rx+lift)*math.cos(angle)+.5)
    local y = 36 + math.floor((ry+lift)*math.sin(angle)+.5)
    -- Shorten the cross arms in two beats after the palm opens.
    -- The ivory centres and the weight of the ring stay constant.
    local shrink=i>=10 or (i==9 and k%2==1)
    local metal=shrink and "thread" or "gold"
    for _,step in ipairs({-1,1}) do
      c:px(x+step,y,metal)
      c:px(x,y+step,metal)
      if not shrink then c:px(x,y+2*step,"gold") end
      if k%2==1 and not shrink then c:px(x+2*step,y,"thread") end
    end
    c:px(x,y,"hot")
  end
end
s:tag("grow",1,12)
return s
