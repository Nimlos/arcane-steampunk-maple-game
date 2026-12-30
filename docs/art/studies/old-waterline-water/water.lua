-- Old Waterline. Sunset over a still lake at (0,154), fixed behind the bank.
local motion = require("arcane.motion")
local palette = {table.unpack((require("palette")))}
local function ramp(name, tones)
  for i, tone in ipairs(tones) do palette[#palette+1] = {name..i,"#"..tone} end
  return function(i)
    return name..math.max(1, math.min(#tones, math.floor(i+.5)))
  end
end
local lake = ramp("lake",{
  "163c50","1c4859","215768","256371","2a707d","307b89","358291",
  "3b879d","4288a7","4d89af","5989b5","658bb9","738fbf","8397c3","9ea3c7"
})
local pool = ramp("pool",{
  "153b4c","184555","1a515f","205e68","246b72","297679","328480",
  "41908a","589f8c","71b49a","8acdad","abe7bf"
})
local peach = ramp("peach",{
  "748db1","9898b6","ba9eae","e6a698","ffbd8b","ffda94","fff1b7"
})
local s = px.sprite{w=640,h=206,palette=palette}
local sin = math.sin
-- Same seeded placement as the Glasswater surface study.
local function hash(a,b)
  local n=(a*374761393+b*668265263+1447)&0xffffffff
  n=((n ~ (n >> 13))*1274126177)&0xffffffff
  return (n ~ (n >> 16))%997
end

-- Broken planes of reflected sky. The bank casts a deep shadow over the shallows.
local base = s:cel("water",1)
local function tone(y)
  if y<151 then return lake, 13-0.085*y end
  return pool, 1+math.min(5,(y-151)*.22)
end
for y=0,205 do
  local color, level = tone(y)
  local near = y>=151
  local x = -(hash(y,17)%15)-1
  while x<640 do
    local h = hash(x,y)
    local w = near and 4+h%14 or 5+h%23
    local plane = .55*sin(x*.047+y*.48)+.45*sin(y*.85-x*.024)+.34*sin(x*.09+y*1.93)
    local light = near and 1.7*plane or plane+.75*sin(x*.014+y*.13)
    base:fill(x,y,w,1,color(level+light+h%9*.15-.6))
    x=x+w
  end
end

-- Warm cloud wash and its smaller reflection to the left.
for i=1,130 do
  local x,y = 465+hash(i,6)%196-98, hash(i,11)%42
  local light = 3.5-math.abs(x-465)/60-y/27
  if light>.55 then
    base:fill(x,y,5+hash(i,38)%36,1,peach(light))
  end
end

-- Duplicate before painting the crests so each frame starts on still water.
local count=12
for i=2,count do s:dup_frame(1) end
s:duration(250)
s:tag("Loop",1,count)
for frame=1,count do
  local c=s:cel("water",frame)
  local t=motion.phase(frame,count)
  -- Groups of connected facets break up as they travel across the shallows.
  for i=1,390 do
    local h=hash(i,29)
    local y=i<=200 and h%100 or 154+h%52
    local color,level=tone(y)
    local near=y>=154
    local phase=t+h/997
    local x=hash(i,31)%640+motion.bob(phase,near and 2 or 1)
    local w=4+hash(i,32)%(near and 16 or 24)
    local lit=level+(near and 3 or 2)+motion.bob(phase+.25,1)
    c:fill(x,y,w,1,color(lit-1))
    c:fill(x+w//3,y+1,w//2+2,1,color(lit))
    if h%3==0 then
      c:fill(x+w+3,y+1,2+h%6,1,color(lit))
      c:fill(x+w//2,y+3,w//3,1,color(lit-1))
    end
  end
  -- The brightest light skips along x465. Open longer gaps toward the viewer.
  local function reflection(cx,seed,y,spread,bright)
    local h=hash(seed,51)
    local phase=t+hash(seed,23)/997
    local x=cx+h%spread-spread//2+motion.bob(phase,2)
    local w=4+(h//13)%12+motion.bob(phase+.25,2)
    local col=bright+motion.bob(phase+.25,1)
    c:fill(x-w,y,w*2,1,peach(col-2))
    c:fill(x-w//2,y,w,1,peach(col))
    c:fill(x+w//2+2,y,2+h%4,1,peach(col-1))
    if h%3~=0 then c:fill(x-3,y+1,w//2,1,peach(col-1)) end
  end
  for i=0,24 do
    local y=i+i*i//12
    reflection(465,i,y,21+i,6)
    if i<17 then
      reflection(465,200+i,y+2,49,5)
      reflection(465,60+i,y+1,98,4)
      reflection(383,90+i,y+6,30,3)
    end
  end
  for i=0,11 do
    local y=155+4*i+hash(i,44)%3
    reflection(465,130+i,y,42,6)
    if i%3~=0 then reflection(465,240+i,y+2,31,5) end
    if i%2==0 then reflection(383,160+i,y,24,5) end
  end
end
return s
