-- Silver Saddles. A fixed 640 x 180 side view of the sunlit cape waters.
local palette = {table.unpack((require("palette")))}
local function ramp(name, tones)
  for i,t in ipairs(tones) do palette[#palette+1]={name..i,"#"..t} end
  return function(i)
    return name..math.max(1,math.min(#tones,math.floor(i+.5)))
  end
end
local offshore = ramp("blue",{
  "1764a2","1676ad","1586b5","1495bb","19a4c0","23b3c9","37c0d2",
  "52ced9","76dce2","9fe9ed","c5f8f5","fffdea"
})
local shoal = ramp("reef",{
  "1764a2","1676ad","1586b5","1196b8","11a5b8","14b3b8","1dbfbc",
  "34c9bf","4ed5c6","71e1cf","95ecdc","bcf8eb"
})
local s = px.sprite{w=640,h=180,palette=palette}
local c = s:layer("sea")
local seed = 1933
local function roll(n)
  seed = (seed*48271)%2147483647
  return seed%n
end
local sin = math.sin
local function water(x,y)
  local level = 2.4 + math.max(0,5-y*.061) + math.max(0,1.1-y*.048)
  if y>92 then level=level+(y-92)*.076 end
  local band = .54*sin(x*.016+y*.14)+.49*sin(x*.035-y*.21)+.36*sin(x*.05+y*.47)
  return y<92 and offshore or shoal, level+band
end
-- Stepped sheets of colour, with longer open sweeps near the viewer.
for y=0,179 do
  local x=-roll(16)
  while x<640 do
    local tone,v=water(x,y)
    local w=5+roll(12+y//9)
    c:fill(x,y,w,1,tone(v+roll(9)*.1-.4))
    x=x+w
  end
end

-- Little ridges with a pale lip and a shadow on the leeward side.
for i=1,610 do
  local x,y=roll(680)-30,roll(178)
  local tone,v=water(x,y)
  local w=5+roll(12+y//6)
  local a=w//3
  local lip=tone(v+1+roll(3)*.65)
  c:fill(x,y,w,1,lip)
  c:fill(x+a,y+1,w-a,1,tone(v-.9))
  if roll(3)>0 then
    c:fill(x+w-2,y-1,a+3,1,lip)
    c:fill(x+w+a+3,y-1,2+roll(4),1,lip)
  end
  if y>70 then c:fill(x+a+4,y+2,a,1,tone(v-.6)) end
end

-- Broken flashes of the sky on the tops of the swells.
local function flash(x,y,w,light)
  c:fill(x-3,y,w+7,1,offshore(light-3))
  c:fill(x,y,w,1,offshore(light))
  c:fill(x+w+2,y,1+roll(3),1,offshore(light-1))
  if w>7 then c:fill(x+w//2,y-1,w//3,1,offshore(light-2)) end
end
for i=1,99 do
  local x,y=roll(640),roll(147)
  flash(x,y,2+roll(11),8+roll(4))
end
-- Sun path opens toward the foreground, leaving room for moving glints.
for i=0,27 do
  local y=2+i+i*i//6
  local r=15+y//2
  local x=554+roll(2*r)-r
  flash(x,y,3+roll(10),11+roll(2))
  flash(x-6-roll(19),y+1,1+roll(4),10+roll(3))
end
return s
