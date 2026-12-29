-- Palm Wave study. Right-facing 80 × 52 cels with the feet at (2,50).
-- Gather a small coil between the hands. Unfold it all the way to the
-- floor in a single beat, then let daylight through the same curves.
local palette = require("palette")
-- First Crossing's Palm Wave ramp, with translucent edges for the wisps.
for _,p in ipairs({
  {"violet","#6132ba"}, {"lilac","#ac71ff"}, {"bloom","#e9aeff"},
  {"gold","#ffb54d"}, {"cream","#ffe5a2"}, {"light","#fffaff"},
  {"air","#ac71ff38"}, {"mist","#ac71ff80"}, {"haze","#e9aeff9c"},
  {"ember","#ffe5a29c"}, {"ash","#ffe5a24a"}
}) do palette[#palette+1] = p end
local s = px.sprite{w=80, h=52, palette=palette}

-- Local (0,0) is the upper left corner of the sweep.
local c
local function line(col,x,y,u,v)
  c:line(2+x,2+y,2+u,2+v,col)
end
local function spark(x,y,r)
  line("gold",x-r-1,y,x+r+1,y)
  line("cream",x,y-r-1,x,y+r+1)
  line("light",x,y,x,y)
end

-- Seven poses match the cupped hands of the combat strip.
local gather = {
  {7,21,8}, {8,15,7}, {7,15,6}, {6,16,5}, {6,17,4}, {10,17,3}, {15,17,5}
}
for i,pose in ipairs(gather) do
  c = s:cel("pressure",i)
  s:duration(i,({33,17,17,16,17,17,16})[i])
  local x,y,r = table.unpack(pose)
  for _,d in ipairs({-1,1}) do
    local q = d*r
    line("lilac",x+1,y+q,x+3,y+q-d)
    line("bloom",x+3,y+q-d,x+4,y+q-3*d)
    line("gold",x-1,y+q,x-3,y+q+d)
    if i>=3 then line("violet",x+2,y+2*d,x+3,y) end
  end
  spark(x,y,i<3 and 0 or i<6 and 1 or 2)
end

-- Both ridges break up where the pressure is highest, at the forward
-- bend. Keep the lip of each surviving fragment on the original curve.
local profiles = {
  -- Last painted column on each row, from crown to floor.
  {37,41,45,48,51,54,56,58,60,62,63,64,65,66,67,68,
   69,69,70,70,71,71,72,72,73,73,73,74,74,74,74,74,
   75,75,75,75,75,75,75,75,74,73,71,68,64,59,52,43},
  {31,34,37,40,42,44,46,48,49,50,51,52,53,54,55,56,
   56,57,57,58,58,59,59,59,60,60,60,60,60,60,60,60,
   59,58,56,53,49,43,35}
}

-- Rows left in the crest as it unravels. The lower curl clears the
-- Dewclaw's height immediately after contact.
local outer = {
  {{0,47}}, {{1,29},{43,47}}, {{2,12},{17,24},{44,46}},
  {{4,9},{18,20},{45,46}}, {{5,7}}, {{6,6}}
}
local inner = {
  {{0,38}}, {{0,19},{23,38}}, {{3,13},{33,37}},
  {{6,10},{35,36}}, {{7,8}}, {}
}
local function ridge(index,top,ranges,phase)
  local xs = profiles[index]
  local hot = ({"light","light","bloom","haze","mist","air"})[phase]
  for _,range in ipairs(ranges) do
    for j=range[1],range[2] do
      local x = xs[j+1]
      local y = top+j
      local inside = math.min(j,#xs-1-j,range[2]-j+1,j-range[1]+1)
      local w = math.max(0,math.min(8-index*2-phase,inside))
      local gap = math.abs((xs[j] or x)-x)
      local lo = math.min(x-w,x-gap+1)
      if w>0 then
        line("air",lo-4,y,x,y)
        line(phase<3 and "violet" or "mist",lo,y,x,y)
        if w>=2 then line("lilac",lo+1,y,x-1,y) end
        if w>=4 then line("bloom",lo+2,y,x-1,y) end
      end
      local u = w>1 and x-1 or x
      local a = math.max(0,gap-1)
      if j>0 and xs[j]>x then
        line(hot,u,y,x+a,y)
      else
        line(hot,u-a,y,u,y)
      end
    end
  end
end

-- Sweep up the floor in a low eddy and carry two ribbons of light
-- away from the open palm. Shorten both ends on each successive cel.
local function stroke(col,points,trim)
  for i=1+trim,#points-1-trim do
    local a,b = points[i],points[i+1]
    line(col,a[1],a[2],b[1],b[2])
  end
end

local floor = {{0,37},{5,39},{11,41},{19,43},{27,45},{34,46},{43,47},{50,47},{55,46}}
local curl = {{23,19},{26,23},{31,27},{37,30},{44,32},{52,33},{60,33},{68,32},{72,31}}
local gust = {{24,16},{28,15},{34,14},{41,14},{48,15},{54,17},{60,20},{64,23},{67,26}}

-- Age zero shows the whole sweep on a hit or miss. Confirmed flashes
-- belong to the targets and are drawn on top by the host.
for i,ms in ipairs({17,17,33,33,34,33}) do
  c = s:cel("pressure",7+i)
  s:duration(7+i,ms)
  if i<=2 then
    c:poly({{25,20},{36,17},{46,17},{58,20},{69,26},{72,33},
            {62,35},{52,35},{40,32},{32,28}},i==1 and "mist" or "air")
  end
  ridge(2,5,inner[i],i)
  ridge(1,0,outer[i],i)
  if i==1 then
    -- Fold a second lip under the crest at ground level on contact.
    line("violet",71,43,72,43)
    line("lilac",68,44,73,44)
    line("bloom",64,45,74,45)
    line("light",69,45,73,45)
    line("cream",71,46,75,46)
    line("gold",69,47,73,47)
    line("ember",63,47,68,47)
  end
  if i<=2 then
    stroke("air",{{22,18},{31,25},{37,28},{44,30},{52,31},{61,31},{70,30}},i-1)
    stroke("violet",{{23,20},{26,24},{31,28},{37,31},{44,33},{52,34},{60,34},{66,33}},i-1)
    stroke("lilac",{{23,18},{26,22},{31,26},{37,29},{44,31},{52,32},{60,32},{68,31}},i-1)
    stroke("gold",{{24,17},{34,15},{41,15},{48,16},{54,18},{60,21}},i-1)
    stroke("cream",{{13,37},{23,41},{32,43},{40,43}},0)
    stroke("bloom",{{24,16},{28,20},{34,23},{42,25},{54,26},{64,26}},i-1)
    line("gold",25,17,37,20)
    line("cream",26,17,33,18)
    line("bloom",28,16,34,11)
    line("light",27,16,31,13)
  end
  if i<=4 then
    stroke(({"light","light","bloom","haze"})[i],curl,i-1)
    stroke(({"cream","cream","gold","ember"})[i],gust,i-1)
    stroke(({"bloom","bloom","lilac","mist"})[i],floor,i-1)
  end
  if i<=2 then
    spark(25,17,4-i)
    spark(51,5,2-i)
    spark(52,33,2-i)
    line("light",24,17,28,17)
  else
    local col = ({"cream","gold","ember","ash"})[i-2]
    line(col,51,5,57-i,5)
    line(col,50,33,56-i,33)
  end
end
s:tag("Gather",1,7)
s:tag("Release",8,13)
return s
