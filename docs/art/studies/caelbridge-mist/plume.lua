-- Hollow Sluice. Transparent 112 x 56 spray over each spillway.
-- The curtain meets the pool at (56,47). Keep the mana beads visible.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({{"mist","#86DAFF"}, {"aqua","#9AE8FA"}, {"sun","#F3FEFF"}}) do
  for i=1,30 do
    palette[#palette+1] = {colour[1]..i, colour[2]..string.format("%02x", 8*i)}
  end
end
local s = px.sprite{w=112,h=56,frames=40,palette=palette}
local function round(v) return math.floor(v+.5) end

-- Water flung out along the pool rolls up and back towards the curtain.
-- The underside stays cool. A thin upper lip catches the morning light.
local function billow(c, t, side, spread, rise, size)
  if t >= 1 then return end
  local opacity = math.min(1,6*t)*(1-t*t)^2
  local r = size*(.36+t)
  local x = 56+side*(12+spread*t*(2-t))
  local y = 46-rise*t
  local function puff(u,v,rx,ry,colour,weight)
    local a = round(opacity*weight)
    if a>0 then c:ellipse(round(u),round(v),round(rx),round(ry),colour..a,true) end
  end
  -- A wake of fine spray trails each puff until it lifts clear.
  for i=5,1,-1 do
    local u = i/6
    puff(x-side*u*(r+4),y+u*(46-y)*(1-t),r,r*.68,"mist",4-3*u)
  end
  puff(x-side*r*.35,y+.3*r,1.7*r,.8*r,"mist",4)
  puff(x+side*r,y+.45*r,.8*r,.5*r,"mist",5)
  local function roll(first,last,width,dx,dy,colour,weight)
    for i=first,last do
      local u = i/36
      local theta = math.pi*(.32-u*(1.4+t))
      local radius = r*(1-.79*u)
      local w = width*r*(1-u*.68)
      puff(x+dx+side*radius*math.cos(theta),y+dy+.8*radius*math.sin(theta),
           w,w*.8,colour,weight)
    end
  end
  roll(0,34,.68,0,0,"mist",7)
  roll(2,36,.38,-1,-1,"aqua",10)
  roll(13,22,.12,-1,-1,"sun",12)
end

-- A few fine beads travel further than the foam in the falls layer.
local function glint(c,t,side,reach,height)
  if t>=1 then return end
  local x = round(56+side*(14+reach*t))
  local y = round(47-4*height*t*(1-t))
  local light = math.min(1, 5*t, 5*(1-t))
  if light>0 then
    c:px(x,y,"sun"..round(18*light))
    if t<.35 or t>.65 then c:px(x,y+1,"aqua"..round(9*light)) end
  end
end

for f=0,39 do
  local mist = s:cel("mist",f+1)
  local spray = s:cel("spray",f+1)
  for _,side in ipairs({-1,1}) do
    local beat = f+(side==1 and 13 or 0)
    billow(mist,beat%40/30,side,25,32,8)
    billow(mist,(beat+22)%40/26,side,19,23,6)
    billow(mist,(beat+13)%40/18,side,28,12,5)
    glint(spray,beat%20/11,side,27,13)
    glint(spray,(beat+18)%20/8,side,19,8)
    glint(spray,(beat+9)%40/13,side,32,18)
  end
  s:duration(f+1,100)
end
s:tag("Plume",1,40)
return s
