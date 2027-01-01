-- Keelward · winter seawall, a 320 × 104 side elevation at player scale.
-- Visual target: keelward-v1. Oak knees, pink slate and two glacial spillways.
-- The snow at y=0 carries the walk. The HUD can cover y=50 down.
local palette = {table.unpack((require("palette")))}
local function ramp(name, shades)
  local colors = {}
  for i, hex in ipairs(shades) do
    colors[i] = name .. i
    palette[#palette+1] = {colors[i], "#" .. hex}
  end
  return colors
end
local slate = ramp("slate", {
  "191d38","282742","343454","414166","535277","666186",
  "7f7496","9f88a1","ba9eaa","ddbbb7","ffdfc5",
})
local oak = ramp("oak", {
  "292036","41283b","624050","785456","995e50","ab7054","ca8c5e","e4a565",
})
local metal = ramp("metal", {
  "623344","914338","c77546","e99842","ffba54","ffde8a","fffcdf",
})
local frost = ramp("frost", {
  "535589","767db3","a0afe1","cad9ff","e7f2ff","fffefa",
})
local sea = ramp("sea", {
  "102040","143158","12466c","0c6288","057fab","0d94bd",
  "1fabcd","42c8e2","8adef1","afeafa","d1f6fc","f4ffff",
})
local W,H = 320,104
local s = px.sprite{w=W, h=H, palette=palette}
local c = s:cel("terrain",1)
local min,max,abs,sin,pi = math.min,math.max,math.abs,math.sin,math.pi
local function round(x) return math.floor(x+.5) end
local function dash(x,y,n,k) c:fill(x,y,n,1,k) end
local function rows(x,y,w,tones)
  for i,k in ipairs(tones) do dash(x,y+i-1,w,k) end
end
local function noise(x,y)
  local i = (x*47197+y*17839+373)&0xffff
  return ((i ~ (i >> 7))*15259)&0xffff
end

-- Irregular courses. The first stone of each course straddles the join.
-- Each has a short broken vein on the bevel and a blue, wet lower edge.
local function stone(x,y,w,h,t)
  local n = noise(x%W,y)
  local r = x+w-1
  c:fill(x,y,w,h,slate[t])
  c:fill(x,y,1,h-1,slate[t+1])
  dash(x+1,y,w-2,slate[t+1])
  dash(x+1,y,2+n%3,slate[t+2])
  c:fill(r,y+1,1,h-1,slate[t-1])
  dash(r-w//2,y+h-1,w//2+1,slate[t-1])
  if n%4~=1 then
    c:px(r,y,slate[2])
    c:px(r-1,y+1,slate[t-1])
  end
  if n%3==0 then
    c:line(x+1,y+h-2,x+3,y+h-4,slate[t-1])
    c:px(x+2,y+h-2,slate[t+1])
  end
  if n%5<3 then dash(x+3+n%2,y+2,1+n%4,slate[t+1]) end
  if n%4<2 then c:px(x+1,y+1,slate[t+2]) end
  if n%5==1 then dash(r-3,y+1,3,slate[t-1]) end
  if n%2==0 then c:px(x,y+h-1,slate[2]) end
end
c:fill(0,0,W,H,slate[2])
for j,y in ipairs({10,16,22,27,33,39}) do
  local h = j==3 and 4 or 5
  local start = ({-6,-1,-8,-3,-9,-5})[j]
  local x = start
  while x<W+start do
    local n = noise(x,y)
    local step = min(9+n%7,W+start-x)
    if W+start-x-step<8 then step = W+start-x end
    local t = ({3,4,5,5,5,4})[j] + (n//33)%3
    stone(x,y,step-1,h,t)
    if x==start then stone(x+W,y,step-1,h,t) end
    x = x+step
  end
end

-- Radial joints surround a deep throat. The keystone drops below the
-- ring on the centreline.
local function arch(cx,r)
  local cy = 32
  local joints = 5
  local colors = {7,8,7,8,9,8,7,8,7,7,6}
  for y=12,cy-1 do
    for i=-r-1,r+1 do
      local dx,dy = i/r,(cy-y)/19
      local d = math.sqrt(dx*dx+dy*dy)
      local angle = math.atan(dx,dy)*(joints*2+1)/pi
      local k = round(angle)
      local delta = angle-k
      local key = k==0
      local inner = key and .60 or .67
      local edge = key and 1.05 or 1
      local t = colors[6+k]
      if d>edge+.044 then t=nil
      elseif d>edge or d<inner or (.5-abs(delta))*d<.075 then t=1
      elseif delta>.36 or d<inner+.05 then t=2
      elseif d<inner+.12 then t=t-2
      elseif delta<-.29 or d>edge-.08 then t=t+2
      elseif noise(i//3,y//2)%4==1 then t=t-1 end
      if t then c:px(cx+i,y,slate[t]) end
    end
  end
  c:fill(cx-r,cy,r*2+1,12,sea[1])
  for _,dir in ipairs({-1,1}) do
    local x = cx+dir*(r-3)
    c:fill(x-5,cy-1,11,13,slate[2])
    stone(x-4,cy,9,6,dir<0 and 8 or 7)
    stone(x-4,cy+7,9,5,dir<0 and 6 or 5)
    dash(x-4,cy,9,slate[10])
  end
  c:ellipse(cx,29,11,6,sea[2],true)
  c:ellipse(cx,29,10,4,sea[3],true)
end
arch(121,22)
arch(278,24)

-- One pair of raking shores and one branching frame. Cast their shadow
-- onto the masonry first, preserving the joints under the timber.
local function shade(x,y,w)
  for i=x,x+w-1 do
    local tone = c:get(i,y)
    local level = tone:match("^slate(%d+)$")
    if level then c:px(i,y,slate[max(2,level-2)]) end
  end
end
local function pin(x,y,bright)
  c:fill(x-1,y-1,3,3,oak[2])
  c:fill(x-1,y-1,2,2,bright and metal[4] or oak[6])
  c:px(x-1,y-1,bright and metal[7] or metal[6])
  c:px(x,y,metal[3])
end
local function brace(x,top,foot)
  for y=10,foot do
    local u = round(x+(top-x)*(foot-y)/(foot-10))
    local light = top>x and y>14
    shade(u-6,y,16)
    dash(u-5,y,11,oak[1])
    dash(u-4,y,8,oak[3])
    dash(u-4,y,6,light and oak[6] or oak[5])
    c:px(u-4,y,light and oak[8] or oak[7])
    c:px(u+2,y,light and oak[5] or oak[4])
    if (y+x)%13<8 then c:px(u-2,y,light and oak[7] or oak[6]) end
    if y>17 and (y+x)%18<5 then c:px(u,y,oak[4]) end
  end
  pin(round((x+top)*.5),round((foot+10)*.5),false)
end
brace(13,46,43)
brace(48,80,40)
brace(193,162,39)
brace(193,227,39)

-- The horizontal stringer runs through both ends of the tile.
rows(0,7,W,{oak[1],oak[6],oak[4],oak[3],oak[1]})
for x=0,W-1 do
  if (x+4)%40==0 then c:fill(x,8,1,3,oak[1])
  elseif (x+4)%40==1 then c:fill(x,8,1,2,oak[7])
  elseif noise(x//6,9)%5==0 then c:px(x,9,oak[5]) end
end
local posts = {13,48,81,161,193,236}
for i,x in ipairs(posts) do
  for y=11,43 do
    shade(x+5,y,4)
    dash(x-5,y,11,oak[1])
    dash(x-4,y,9,oak[3])
    dash(x-4,y,7,oak[4])
    dash(x-4,y,4,oak[6])
    c:px(x-4,y,oak[7])
    if (y+x)%17<10 then c:px(x+1,y,oak[6]) end
    if (y+x)%23<7 then c:px(x-2,y,oak[4]) end
    if (y+x)%11<6 then c:px(x+3,y,oak[4]) end
    if (y+x)%19<6 then c:px(x-3,y,oak[7]) end
  end
  local knot = 21+noise(x,5)%9
  c:line(x,knot,x-1,knot+2,oak[3])
  c:line(x,knot+2,x+1,knot+4,oak[6])
  c:px(x-1,knot-1,oak[7])
  c:px(x-1,knot+3,oak[5])
  local low = i==2 or i==5
  c:fill(x-6,7,13,low and 5 or 12,oak[1])
  rows(x-5,8,11,{metal[5],metal[3],metal[2]})
  dash(x-4,8,4,metal[7])
  if not low then
    c:fill(x-4,11,9,4,oak[4])
    rows(x-5,14,11,{metal[6],metal[3],metal[2],oak[2]})
    dash(x-4,14,3,metal[7])
    dash(x-4,15,2,metal[5])
    for _,u in ipairs({x-4,x+3}) do
      c:px(u,9,oak[2])
      c:fill(u,11,1,3,metal[3])
      c:px(u,15,oak[2])
    end
    pin(x,12,true)
  end
  pin(x,low and 34 or 39,true)
end

-- Frost along the lower edge of the stringer. The thick drops nearest
-- the eaves show the blue shadow through one side of the ice.
local function icicles(x,lengths)
  for j,h in ipairs(lengths) do
    local u = x+j-1
    c:fill(u,8,1,h,frost[3])
    if h>2 then c:fill(u,9,1,h-2,frost[5]) end
    if h>6 then c:fill(u+1,9,1,h-3,frost[2]) end
    c:px(u,8,frost[5])
    if h>=6 then c:px(u,7,frost[4]) end
  end
end
icicles(24,{1,2,4,8,2,1,3,12,4,1,2,7,2,3,5,1,2,1})
icicles(168,{1,3,6,2,1,4,1})
icicles(206,{1,1,2,9,5,3,2,13,5,2,11,3,2,6,1,1,4,1})
icicles(305,{1,3,4,1,6,1,2,3})

-- Paving and the chipped front of the coping.
rows(0,0,W,{frost[6],slate[11],slate[10],slate[9],slate[7],slate[6],slate[5]})
for x=-8,W-1,16 do
  local n = noise(x%W,2)
  dash(x+2,1,5+n%7,frost[5])
  dash(x+5,2,4+n%3,slate[11])
  dash(x+1,4,10+n%4,slate[7+n%2])
  dash(x+1,3,3+n%6,slate[10])
  c:fill(x,3,1,4,slate[3])
  c:px(x+1,4,slate[10])
  c:px(x+15,6,slate[4])
  c:px(x-1,2,slate[8])
  c:px(x+2,5,slate[8])
end
for _,patch in ipairs({{18,30},{65,11},{106,20},{158,22},{201,28},{253,9},{294,22}}) do
  local x,w = table.unpack(patch)
  for u=0,w-1 do
    local h = min(u+1,w-u,3+noise(u//3,x)%3)
    c:fill(x+u,0,1,h,frost[5])
    c:px(x+u,0,frost[6])
    c:px(x+u,h,frost[3])
    if h<3 then c:px(x+u,h,frost[4]) end
    if h>=4 and noise(u,x)%8==0 then c:fill(x+u,h,1,3,frost[4]) end
  end
end

-- Long, dark reflections of the wall cut across the blue-green swell.
-- Wrap the ripples themselves and keep the travelling highlights inboard.
for y=44,H-1 do
  for x=0,W-1 do
    local a = 2*pi*x/W
    local chop = .67*sin(13*a+y*.94)+.63*sin(7*a-y*1.4)+.48*sin(33*a+.4*y)
    local t = 4+min(2,(y-44)*.04)+chop+(noise(x//4,y)%5-2)*.24
    c:px(x,y,sea[round(t)])
  end
end
for x=0,W-1 do
  local crest = noise(x//4,44)%4
  c:px(x,44,sea[6+crest])
  if crest==3 then c:px(x,43,sea[10]) end
end
local function waves(frame)
  local phase = frame*pi/4
  for y=45,H-1 do
    for i=0,15 do
      local n = noise(i,y)
      local x = 20*i+n%11+4
      local width = 2+(n//11)%6
      local dx = x+width>=W-3 and 0 or round(1.7*sin(phase+2*i+y*.8))
      if n%6==0 then
        dash(x-1,y,width+2,sea[6])
        dash(x+dx,y,width-1,sea[8])
      elseif n%3==0 then
        dash(x+dx,y,width,sea[4])
      end
    end
  end
end

-- Broken lights below the brass feet and the falls. The reflection fans
-- out as the waves grow nearer. Each crest keeps its own length and hue.
local gold = {sea[6],sea[7],sea[8],slate[9],metal[5],metal[6],metal[7]}
local function glitter(x,frame,isIce)
  for y=45,H-1 do
    local n = noise(x,y)
    local depth = y-45
    local u = x+round((1+depth*.04)*sin(frame*pi/4+y*.8+x))+(n%5)-2
    local width = (isIce and 5 or 2)+(n//7)%5
    local strength = n%7 - depth//18
    if depth==2 then strength=5 end
    if strength>=0 then
      local color = isIce and sea[6+strength] or gold[1+strength]
      dash(u-width//2,y,width,color)
      if n%4==0 then dash(u+width//2+2,y,2,sea[9]) end
    end
  end
end

-- Small crests gathering where the wall meets the tide.
local function wash(x,y,w,frame)
  for u=-w,w do
    local h = round((1-abs(u)/w)*2.5+.45*sin(u+x+frame*pi/4))
    if h>0 then
      c:fill(x+u,y-h,1,h,frost[4])
      c:px(x+u,y-h,frost[6])
    end
    c:px(x+u,y,sea[9+noise(x+u,y)%3])
  end
end

-- The two outlets catch different amounts of light. Draw a dark throat,
-- a short rolling lip, then streaks continuing down through the curtain.
local function spill(x,r,frame)
  local phase = frame*pi/4
  for u=-r,r do
    local t = (u+r)%6
    local lip = 26+round(.6*sin(u*1.4+phase)+.6*sin(.7*u+2)+.55*abs(u)/r)
    local body = ({4,6,9,7,6,5})[t+1]
    if abs(u)==r then body=4 end
    c:fill(x+u,lip-2,1,3,sea[4])
    c:px(x+u,lip-1,sea[6])
    for y=lip,44 do
      local d = y-lip
      local pulse = (y-3*frame+noise(u//2,11))%24
      local t0 = body
      if pulse<5 then t0=t0+2 end
      if d<=2 then t0=8+round(1.3*sin(u+phase))
      elseif d<=4 then t0=t0+1 end
      if y>=40 then t0=t0+1 end
      c:px(x+u,y,sea[min(12,t0)])
    end
    local curl = 1+round(1+sin(2*u+phase))
    c:fill(x+u,lip+2,1,curl,sea[t==5 and 10 or 12])
  end
  for _,dir in ipairs({-1,1}) do
    local edge = x+dir*r
    local run = 4+round(2*sin(phase+dir))
    c:fill(edge+dir,29,1,run,sea[8])
    c:fill(edge,28,1,run+1,sea[11])
    c:fill(edge+dir,31+run,1,2,sea[10])
  end
  -- A few strands hold together, the rest tear into bright threads.
  for u=2-r,r-1,4 do
    local p = (frame+(u//4)*3+x)%8
    local y = 28+round(1.2*p+.15*p*p)
    local rx = x+u+round(.7*sin(.9*u+phase))
    local base = 32+round(1.6*sin(phase+u))
    c:line(x+u,29,rx,base,sea[11])
    c:fill(rx,base+1,1,42-base,sea[8])
    c:fill(rx,y,1,min(3+p//2,45-y),sea[12])
    c:fill(rx+1,y,1,min(1+p//2,45-y),sea[10])
    c:fill(rx,40,1,4,sea[10])
  end
  wash(x,45,r+12,frame)
  for i=-r+1,r-1,3 do
    local t = (frame+i+x)%8
    c:ellipse(x+i,44,3,1.3+.8*sin(t*pi/4),sea[12],true)
  end
  dash(x-r,45,2*r+1,sea[11])
  dash(x-r+4,46,2*r-5,sea[10])
  for _,dir in ipairs({-1,1}) do
    for j=0,3 do
      local t = (frame+j*3+dir)%8
      local u = x+dir*(r-1+t+j*2)
      local y = 44-round((.31-j*.055)*t*(8-t))
      c:px(u,y,sea[t>1 and 12 or 10])
      if j==0 or j==2 then c:px(u,y+1,sea[10]) end
    end
    dash(x+dir*(r+2)-2,43,4,sea[11])
    dash(x+dir*(r+4)-3,46,5,sea[11])
  end
end

-- Copy the wall and the swell before adding the moving water.
for i=2,8 do s:dup_frame(1) end
for frame=0,7 do
  c = s:cel("terrain",frame+1)
  waves(frame)
  for _,x in ipairs(posts) do
    glitter(x,frame,false)
    wash(x,44,6,frame)
  end
  wash(36,44,9,frame+1)
  wash(203,44,8,frame+3)
  wash(209,44,6,frame+5)
  glitter(121,frame,true)
  glitter(278,frame+3,true)
  spill(121,10,frame)
  spill(278,11,frame+3)
end
s:duration(125)
s:tag("Quay",1,8)
return s
