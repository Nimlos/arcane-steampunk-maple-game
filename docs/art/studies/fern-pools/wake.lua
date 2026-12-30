-- Fern Pools, 86 x 13. Sunlit ripples curl around a half-submerged stone.
local p = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"foam","#FAFFFF"}, {"gleam","#D6FBFFDC"},
  {"sky","#A0EEFF9C"}, {"trace","#77D6F669"},
}) do p[#p+1] = colour end
local s = px.sprite{w=86,h=13,frames=1,palette=p}

-- Spans run from the left tip around the front towards the right.
-- Leave the far arcs open behind the stone.
local front = {
  {-100,-91,2}, {-86,-81,1}, {-80,-70,2}, {-60,-47,3},
  {-40,-33,2}, {-21,-9,1}, {-8,8,2}, {18,26,3},
  {42,47,2}, {48,63,3}, {75,79,2}, {90,100,3},
}
local back = {
  {-100,-94,1}, {-93,-82,2}, {-76,-71,3}, {-66,-58,2},
  {64,78,3}, {86,91,2}, {94,100,3},
}
local sway = {0,1,2,2,2,1,0,-1,-2,-2,-2,-1}
local shades = {"foam","gleam","sky","trace"}
local function arc(c,spans,side,r,h,t,echo)
  for i,span in ipairs(spans) do
    local left,right,tone = table.unpack(span)
    local drift = sway[(t+i*3)%12+1]
    local first = left == -100 and -r or math.max(-r,math.ceil(r*left/100)+drift)
    local last = right == 100 and r or math.min(r,math.floor(r*right/100)+drift)
    if drift == -2 then tone = tone+1 end
    for x=first,last do
      local y = math.floor(h*math.sqrt(1-(x/r)^2)+.5)
      local dx = echo and -x or x
      if dx<40 and (side>0 or math.abs(dx)>17) then
        c:px(43+dx,6+side*y,shades[tone])
      end
    end
  end
end
for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("wake",f):clear()
  local r=40
  local inner=24+math.floor(sway[(f+3)%12+1]/2)
  arc(c,back,-1,r,5,f,false)
  arc(c,front,1,r,5,f,false)
  arc(c,back,-1,inner,3,f+5,true)
  arc(c,front,1,inner,3,f+5,true)
end
return s
