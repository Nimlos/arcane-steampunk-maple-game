-- Fern Pools, 74 x 13. Two crests spreading from the spill or a raindrop.
local p = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"crest","#FAFFFF"}, {"sky","#A0EEFF"}, {"thin","#D6FBFFB0"},
  {"blue","#77D6F69C"}, {"wan","#CDF6FF6F"}, {"last","#A0EEFF39"},
}) do p[#p+1] = colour end
local s = px.sprite{w=74,h=13,frames=1,palette=p}

-- Glints stay together as the broken arcs lengthen. The far bank and
-- near lip reflect different parts of the canopy. Spans are % of radius.
local far = {
  {-100,-91,2}, {-90,-66,1}, {-50,-40,1}, {-38,-17,2},
  {9,20,2}, {36,58,1}, {59,68,2}, {85,94,2}, {97,100,1},
}
local near = {
  {-100,-96,1}, {-95,-82,2}, {-74,-70,1}, {-62,-44,1},
  {-43,-34,2}, {-23,11,1}, {19,25,1}, {42,63,2}, {64,76,1}, {90,100,2},
}
local light = {{"crest","sky"},{"thin","blue"},{"wan","last"}}
local function arc(c,spans,side,r,h,fade,flip)
  for _,span in ipairs(spans) do
    local left,right,tone = table.unpack(span)
    for dx=math.ceil(r*left/100),math.floor(r*right/100) do
      local dy=math.floor(h*math.sqrt(1-(dx/r)^2)+.5)
      c:px(37+flip*dx,6+side*dy,light[fade][tone])
    end
  end
end

local function wave(c,r,h,fade,flip)
  arc(c,far,-1,r,h,fade,flip)
  arc(c,near,1,r,h,fade,flip)
end

local outer = {{20,3,1},{26,4,1},{31,5,1},{34,5,2},{36,6,3}}
local echo = {{10,2,1},{16,3,1},{22,4,1},{27,4,2},{31,5,3}}
for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("ripples",f):clear()
  local a,b=outer[f],echo[f-2]
  if a then wave(c,a[1],a[2],a[3],1) end
  if b then wave(c,b[1],b[2],b[3],-1) end
end
return s
