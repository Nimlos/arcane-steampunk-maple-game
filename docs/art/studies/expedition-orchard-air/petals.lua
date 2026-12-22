-- Windborne blossom and pollen behind the picking shelves. Reuse this
-- narrow lane at several offsets so petals pass at different heights.
local s=px.sprite{w=104,h=184,palette=require("palette")}
local pi=math.pi
local function snap(x) return math.floor(x+.5) end
for i=0,47 do
  local c=s:cel("blossom",i+1)
  for n=1,3 do
    local t=((i+19*n)%48)/48
    local sway=4*pi*t+n
    local x=9+22*n+snap(12*math.sin(sway)+4*math.cos(3*sway)+20*(t-.5))
    local y=4+snap(174*t+3*math.sin(2*sway))
    local flip=math.sin(sway*2)
    if t>.02 and t<.97 then
      c:px(x,y,"skin_l")
      if t>.07 and t<.93 then
        local edge=flip>0 and -1 or 1
        c:px(x+edge,y,"linen_l")
        if math.abs(flip)>.45 then
          c:px(x+edge,y-1,"linen_l")
          c:px(x,y+1,"skin")
        end
      end
    end
  end
  for n=1,9 do
    local t=(i+17*n)%48
    local x=5+(n*71)%85+snap(4*math.sin(t*pi/24))
    local y=14+(n*31)%150-snap(7*math.cos(t*pi/24))
    if t<26 then
      c:px(x,y,t<8 and "linen" or "brass_l")
      if n%2==0 and t>=12 and t<16 then
        c:line(x-1,y,x+1,y,"brass_l")
        c:line(x,y-1,x,y+1,"linen_l")
      end
    end
  end
  s:duration(i+1,100)
end
s:tag("Blossom",1,48)
return s
