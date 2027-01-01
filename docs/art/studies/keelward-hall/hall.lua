-- Bridge Company workshop in Keelward. A hot forge and an open hall
-- beneath two snow caps. Winter morning, side elevation, 224 × 176.
-- Visual target: keelward-v1
local lighting = require("arcane.lighting")
local palette = {table.unpack((require("palette")))}
local function ramp(name,shades)
  local colors = {}
  for i,hex in ipairs(shades) do
    colors[i] = name .. i
    palette[#palette+1] = {colors[i],"#" .. hex}
  end
  return colors
end
local oak = ramp("oak",{
  "241c32","382237","522d40","73404a","8d4e4a",
  "a9634b","c47d56","de965e","fcb475","ffdc9c",
})
local walnut = ramp("board",{
  "302039","422d41","563952","6f4957","81565d","956260","ae7868",
})
local slate = ramp("slate",{
  "211d37","2b274a","343760","474f7a","646b9c","848cc2","acb4de","d2dffa",
})
local gilt = ramp("gold",{
  "613042","914338","b85b37","ce6a35","e99842","ffba54","ffde8a","fffcdf",
})
local glow = ramp("fire",{
  "612f38","864034","b54a2b","da5c2a","f78030",
  "ff9e38","ffb935","ffda50","fff28e","ffffcf",
})
local ice = ramp("snow",{
  "6262a4","8885cb","a4b3ea","c4d6ff","e6f4ff","fffefa",
})
local radiance = ramp("halo",{"ff9c2c14","ff9d3425","ff9e3248"})
local flower = ramp("bloom",{"542538","a33d4b","ec5963","ff9c8b","ffcfb4","fff7e2"})
local s = px.sprite{w=224,h=176,palette=palette}
local c = s:layer("structures")
local abs, min, max = math.abs, math.min, math.max
local function round(x) return math.floor(x+.5) end
local function dot(x,y,k) c:px(x,y,k) end
local function box(x,y,w,h,k) c:fill(x,y,w,h,k) end
local function line(x,y,r,b,k) c:line(x,y,r,b,k) end
local function poly(k,...)
  local coords, points = {...},{}
  for i=1,#coords,2 do points[#points+1] = {coords[i],coords[i+1]} end
  c:poly(points,k)
end

local function stud(x,y,lit)
  box(x,y,2,2,oak[2])
  dot(x,y,lit and gilt[7] or gilt[5])
  dot(x+1,y,lit and gilt[4] or gilt[3])
end
local function plate(x,y,w,h)
  box(x,y,w,h,oak[1])
  box(x+1,y+1,w-2,h-2,oak[4])
  box(x+1,y+1,w-3,h-3,oak[6])
  line(x+1,y+1,x+w-2,y+1,gilt[5])
  line(x+1,y+1,x+1,y+h-3,gilt[6])
  line(x+2,y+1,x+3,y+1,gilt[8])
  line(x+1,y+h-2,x+w-3,y+h-2,oak[3])
  dot(x+1,y+h-2,gilt[4])
  stud(x+w//2-1,y+h//2-1,true)
end

-- Sawn boards, in the deep shadow under the eaves.
local function siding(x,r,peak)
  for u=x-r,x+r do
    local start = peak + abs(u-x)
    local board = (u-x+r)//6
    local grain = (u-x+r)%6
    local tone = ({4,3,4,5,4,3,4})[board%7+1]
    if grain==0 then tone=2 elseif grain==1 then tone=tone+1 end
    line(u,start,u,174,walnut[tone])
    line(u,start,u,start+16,walnut[max(1,tone-2)])
    if grain==4 then
      local y = start+21+board%5
      line(u,y,u,y+board%8,walnut[tone-1])
      line(u,144,u,150+board%13,walnut[tone+1])
    end
    dot(u,175,oak[1])
  end
end
local function timber(x,y,w)
  box(x,y,w,8,oak[1])
  box(x+1,y+1,w-2,5,oak[6])
  box(x+1,y+1,w-2,1,oak[8])
  box(x+1,y+5,w-2,1,oak[4])
  for n=x+4,x+w-7,16 do
    box(n,y+3,4,1,oak[7])
    box(n+1,y+1,2,1,oak[9])
    box(n+5,y+4,2,1,oak[5])
  end
  for _,u in ipairs({x+3,x+w-6}) do stud(u,y+2,true) end
end
local function brace(x,y,len,dir)
  for i=0,len do
    local u,v=x+i*dir,y-i
    line(u,v-3,u,v+5,oak[1])
    line(u,v-2,u,v+2,oak[dir==1 and 6 or 5])
    dot(u,v-2,oak[dir==1 and 8 or 7])
    dot(u,v+3,oak[3])
  end
end
local function post(x,y)
  box(x-4,y,9,176-y,oak[1])
  box(x-3,y+1,7,174-y,oak[4])
  box(x-3,y+1,4,174-y,oak[6])
  box(x-3,y+1,1,174-y,oak[8])
  box(x+3,y+1,1,174-y,oak[3])
  line(x-1,y+15,x-1,y+29,oak[5])
  line(x-2,y+31,x-2,y+35,oak[7])
  line(x+1,y+40,x+1,y+48,oak[5])
  line(x-3,y+11,x-3,y+17,oak[9])
  line(x-3,155,x-3,161,oak[9])
  plate(x-5,y,11,9)
  plate(x-5,160,11,9)
  box(x-5,168,11,8,slate[1])
  box(x-4,169,9,6,slate[3])
  line(x-4,169,x+3,169,slate[5])
  line(x-4,170,x-4,174,slate[4])
end

-- Snow lies thickest on the shoulders. Expose a line of blue slate where
-- the sun has reached the edge. A few icicles hang from the overhang.
local function icicle(x,y,h)
  line(x+1,y+2,x+1,y+h,slate[3])
  line(x,y,x,y+h-1,ice[2])
  line(x-1,y,x-1,y+3,ice[4])
  line(x,y,x,y+h-3,ice[5])
  dot(x,y+h,ice[5])
  dot(x-1,y+2,ice[6])
end
local function gable(x,r,peak)
  for u=x-r,x+r do
    local t = abs(u-x)
    local y = peak + t
    local lit = u<=x
    local drift = round(.8*math.sin(.4*u)+.4*math.sin(1.13*u))
    local deep = t>r-7 or (t>22 and t<31 and lit) or (t>38 and t<45 and not lit)
    local lower = y+(deep and 3 or 0)+drift
    local crown = y-(deep and 4 or 3)+round(math.sin(.55*u))
    line(u,y-1,u,y+12,slate[1])
    line(u,y+4,u,y+9,oak[lit and 6 or 5])
    dot(u,y+5,oak[lit and 8 or 7])
    if t<15 or t>32 and t<=38 then
      dot(u,y+5,oak[lit and 9 or 8])
      dot(u,y+6,oak[lit and 7 or 6])
    end
    dot(u,y+10,oak[3])
    if t%12<5 then dot(u,y+7,oak[lit and 7 or 6]) end
    if t%14==4 then dot(u,y+8,oak[3]) end
    line(u,y-1,u,y+2,slate[t%8==4 and 3 or 4])
    if t%8<3 then dot(u,y+2,slate[5]) end
    dot(u,crown-1,ice[2])
    line(u,crown,u,lower,ice[lit and 6 or 5])
    dot(u,lower,ice[lit and 4 or 3])
    dot(u,lower+1,ice[lit and 2 or 1])
    if not lit and t%10<7 then dot(u,crown,ice[6]) end
  end
  for _,d in ipairs({-r,r}) do
    local edge = x+d
    local sign = d<0 and -1 or 1
    line(edge,peak+r+4,edge,peak+r+12,slate[1])
    icicle(edge-sign*3,peak+r-3,8)
    icicle(edge-sign*7,peak+r-7,12)
    icicle(edge-sign*10,peak+r-11,6)
  end
  icicle(x+40,peak+40,10)
  icicle(x+43,peak+43,7)
  icicle(x-25,peak+25,8)
  icicle(x-28,peak+28,5)
  -- Bronze cap over the king post.
  plate(x-4,peak-3,9,14)
  c:circle(x,peak+1,5,oak[2],true)
  c:circle(x,peak+1,4,gilt[5],true)
  c:circle(x,peak+1,3,gilt[2],true)
  c:circle(x,peak+1,2,gilt[6],true)
  line(x-2,peak-2,x+1,peak-2,gilt[7])
  dot(x-1,peak,gilt[8])
  dot(x,peak+2,gilt[4])
  line(x-4,peak-4,x+2,peak-4,ice[6])
  line(x-3,peak-5,x+1,peak-5,ice[6])
end

-- Steam-bent oak ribs frame both openings.
local function rib(x,y,r,h)
  for v=0,h do
    for u=-r,r do
      local dist = math.sqrt((u/r)^2+(v/h)^2)
      if dist<=1.02 and dist>=.765 then
        local angle = math.atan(u/r,v/h)
        local k = round(5*angle/math.pi)
        local tone = u<0 and 6 or 5
        if dist>1 or dist<.8 then tone=1
        elseif dist>.95 then tone=tone+2
        elseif dist<.855 then tone=3
        elseif abs(5*angle/math.pi-k)>.45 then tone=3
        elseif k%2==1 then tone=tone+1 end
        dot(x+u,y-v,oak[tone])
      end
    end
  end
  for i=-2,2 do
    local angle = i*math.pi/5
    stud(x+round(.91*r*math.sin(angle))-1,y-round(.91*h*math.cos(angle))-1,i<1)
  end
end

-- The forge flue, with two straps around the firebrick and a clear lip
-- under the plume. Its opening is at x=49, y=35.
box(40,35,19,57,slate[1])
for j=0,8 do
  local y = 41+j*5
  box(41,y,17,4,walnut[5+j%2])
  box(41,y,2,4,oak[7+j%2])
  line(41,y,52,y,oak[7])
  line(43,y+1,47,y+1,walnut[7])
  box(54,y,4,4,walnut[3])
  box(j%2==0 and 52 or 45,y,1,4,walnut[2])
end
for _,y in ipairs({35,56}) do
  box(38,y,23,6,oak[1])
  box(39,y+1,21,3,oak[6])
  line(39,y+1,59,y+1,gilt[6])
  line(40,y+2,43,y+2,gilt[8])
  box(54,y+1,5,3,oak[4])
  stud(48,y+2,true)
  stud(56,y+2,false)
end
box(37,34,8,2,ice[6])
box(38,33,4,1,ice[6])
box(55,34,6,2,ice[5])

-- Warm firebrick behind the open west bay. The iron hood catches the
-- morning light on one edge and the coals cast red below.
local function smithy()
  for y=89,174 do
    for x=33,112 do
      if y>=113 or ((x-73)/40)^2+((y-114)/27)^2<=1 then
        local tone = 4+((x//7)%3==0 and 1 or 0)
        if x%7==0 then tone=2 elseif x%7==1 then tone=tone+1 end
        if y>144 or y<98 then tone=tone-1 end
        if x>98 or x<36 then tone=tone-1 end
        dot(x,y,oak[max(tone,1)])
      end
    end
  end
  for x=37,91,9 do
    line(x,107+x%5,x,113+x%5,walnut[3])
    line(x+1,116+x%3,x+1,120+x%5,oak[6])
  end
  -- Brick throat behind the warm iron.
  box(34,107,30,44,oak[2])
  for y=112,140,5 do
    for x=35,55,10 do
      box(x,y,9,4,oak[(x+y)%3+3])
      line(x,y,x+8,y,oak[6])
      dot(x+1,y+1,oak[7])
    end
  end
  box(38,114,23,23,glow[1])
  for x=39,59 do
    for y=115,136 do
      local light = 5-(x-49)^2/42-(y-132)^2/80
      dot(x,y,glow[max(1,round(light))])
    end
  end
  -- A split flame and a few sparks above a dark iron lip.
  poly(glow[6],40,132,41,128,43,125,45,129,46,124,50,117,
       49,123,52,126,56,120,55,127,58,130,58,132)
  poly(glow[8],42,132,44,130,46,131,48,122,50,127,53,130,55,127,57,132)
  poly(glow[10],45,132,47,129,48,127,50,130,53,129,55,132)
  dot(42,122,glow[8])
  dot(43,120,glow[6])
  dot(53,118,glow[7])
  line(38,132,60,132,gilt[5])
  for x=38,59,3 do
    line(x,132,x+1,131,glow[7+(x%5)//2])
    line(x,133,x+2,133,glow[2+x%5])
  end
  box(35,134,29,2,oak[1])
  line(35,134,63,134,slate[3])
  line(39,136,55,136,oak[1])
  poly(slate[1],32,111,42,100,43,90,56,89,57,97,67,109,67,115,31,115)
  poly(slate[3],34,110,44,98,44,91,55,91,55,98,65,110)
  poly(slate[4],35,110,45,98,51,98,54,110)
  line(35,110,44,99,slate[6])
  line(46,102,40,110,slate[5])
  line(56,102,59,110,oak[6])
  box(32,111,35,3,oak[5])
  line(32,111,66,111,gilt[5])
  line(36,114,64,114,gilt[3])
  line(42,114,59,114,glow[6])
  stud(38,112,true)
  stud(63,112,false)
end

-- Enamel practice shields with the steamer's split fan.
local function shield(x,y)
  for v=0,19 do
    local w = v<8 and 8 or round(8-8*((v-8)/11)^2)
    for u=-w,w do
      local dist = w-abs(u)
      local k = slate[4]
      if u<0 then k=slate[5] elseif u>1 then k=slate[3] end
      if dist==0 or v==0 then k=slate[1]
      elseif dist==1 or v==1 then k=(u<0 or v<2) and gilt[6] or gilt[4]
      elseif dist==2 or v==2 then k=oak[3] end
      dot(x+u,y+v,k)
    end
  end
  line(x,y+5,x,y+14,gilt[6])
  for _,dir in ipairs({-1,1}) do
    line(x,y+13,x+dir*2,y+9,gilt[5])
    line(x+dir*2,y+9,x+dir*4,y+8,gilt[6])
    dot(x+dir*4,y+9,gilt[5])
    dot(x+dir*6,y+3,gilt[7])
  end
  line(x-1,y+7,x+1,y+7,gilt[6])
  dot(x,y+5,gilt[8])
  dot(x-4,y+8,gilt[8])
  dot(x-5,y+1,gilt[8])
end

-- Two steel hammers and a pair of forge tongs hang by the shields.
local function toolrail()
  box(62,102,49,6,oak[2])
  box(64,103,43,2,oak[6])
  line(63,103,108,103,oak[7])
  for _,x in ipairs({69,78}) do
    local y = x==69 and 105 or 111
    line(x,104,x,y+22,oak[2])
    line(x+1,104,x+1,y+21,oak[8])
    line(x+2,104,x+2,y+22,oak[3])
    box(x-3,y+1,9,6,oak[1])
    box(x-2,y+2,7,4,slate[4])
    line(x-2,y+2,x+4,y+2,slate[6])
    line(x-2,y+2,x-2,y+4,slate[7])
    box(x,y+3,2,2,slate[2])
  end
  box(87,108,5,3,oak[2])
  line(88,109,91,109,oak[7])
  line(87,110,92,129,slate[2])
  line(92,110,87,129,slate[2])
  line(87,112,89,119,slate[6])
  line(92,111,90,119,slate[5])
  line(90,120,92,128,slate[4])
  line(89,120,87,128,slate[4])
  stud(89,119,true)
  shield(100,111)
  shield(81,91)
end

-- Oiled spar on its two trestles. Two leather wraps mark where to brace
-- it. The band nearest the coals reflects almost white.
local function practiceBeam()
  for _,x in ipairs({51,94}) do
    for _,dir in ipairs({-1,1}) do
      poly(oak[1],x,146,x+dir*6,146,x+dir*12,175,x+dir*4,175)
      poly(oak[6],x+dir,149,x+dir*5,149,x+dir*10,174,x+dir*5,174)
      line(x+dir*3-2,149,x+dir*7-2,173,oak[8])
      line(x+dir*3+2,149,x+dir*7+2,173,oak[4])
      box(x+dir*9-4,171,9,5,slate[1])
      box(x+dir*9-3,172,7,3,slate[3])
      line(x+dir*9-3,172,x+dir*9+2,172,slate[5])
    end
    plate(x-8,157,17,6)
    plate(x-7,150,15,7)
  end
  -- Rounded top and broad strokes of exposed sapwood.
  for i,tone in ipairs({1,7,9,8,7,7,6,6,6,5,5,4,4,3,2,1}) do
    local v=i+135
    local cut=i==1 or i==16
    local a=cut and 2 or 0
    line(36+a,v,110-a,v,oak[tone])
  end
  for _,mark in ipairs({{44,139,8,10},{47,140,11,8},{64,139,15,9},{86,139,6,10},
    {43,143,12,7},{60,143,6,5},{65,142,8,8},{70,143,21,7},
    {67,147,10,5},{76,146,11,6},{85,147,15,5},{98,141,7,7}}) do
    box(mark[1],mark[2],mark[3],1,oak[mark[4]])
  end
  for _,x in ipairs({35,48,90,104}) do
    box(x,136,8,16,oak[1])
    for i,tone in ipairs({2,5,8,6,5,4,4,3,3,2,2,1,1,3,1,1}) do
      box(x+1,i+135,6,1,gilt[tone])
    end
    line(x+1,136,x+6,136,x==35 and gilt[4] or gilt[2])
    line(x+1,139,x+1,147,gilt[6])
    line(x+2,139,x+2,144,gilt[5])
    stud(x+3,141,true)
    stud(x+3,147,false)
  end
  for _,x in ipairs({59,80}) do
    box(x,136,7,16,oak[2])
    for i=0,2 do
      line(x+1+2*i,137,x+1+2*i,149,oak[4])
      line(x+1+2*i,137,x+1+2*i,140,oak[6])
      dot(x+1+2*i,138,oak[8])
    end
  end
end
local function foundation(x,w)
  box(x,147,w,29,slate[1])
  for j=0,3 do
    local y = 148+7*j
    local first = x
    while first<x+w do
      local len = min(x+w-first,first==x and j%2==1 and 9 or 15)
      local t = 3+(first+j)%2
      box(first,y,len-1,6,slate[t])
      line(first,y,first+len-2,y,slate[t+1])
      line(first,y+5,first+len-2,y+5,slate[t-1])
      first=first+len
    end
  end
end

-- Long lower bay on the west.
siding(73,47,54)
smithy()
toolrail()
rib(73,114,43,32)
timber(48,80,51)
c:circle(73,74,6,oak[1],true)
c:circle(73,74,5,gilt[4],true)
c:circle(73,74,4,slate[2],true)
for _,i in ipairs({-2,0,2}) do line(70,74+i,76,74+i,slate[5]) end
line(71,70,73,70,gilt[7])
post(29,109)
post(115,100)
foundation(34,77)
practiceBeam()
gable(73,54,54)

-- Warm lancets behind the vestibule and a divided fanlight over the door.
-- The panes brighten towards the workroom, leaving the crown in shadow.
local function fanlight(x,y,r,h)
  for u=-r,r do
    local rise = round(math.sqrt(1-(u/r)^2)*h)
    for v=0,rise do
      local light = 9.0 - (v/h)^2*5.8 - (u/r)^2*4.4
      local edge = rise-v
      if edge<6 then light=light-.7 end
      if edge<3 then light=light-2 end
      if u+v>=0 and u+v<4 or u+v>=-13 and u+v<-10 then light=light+1 end
      if u<0 then light=light-.5 end
      dot(x+u,y-v,glow[max(1,min(9,round(light)))])
    end
  end
  for _,dir in ipairs({-1,1}) do
    local function riblet(dx,dy,ex,ey)
      line(x+dir*dx+1,y-dy,x+dir*ex+1,y-ey,gilt[3])
      line(x+dir*dx,y-dy,x+dir*ex,y-ey,oak[2])
    end
    riblet(1,0,9,14)
    riblet(9,14,12,16)
    riblet(9,14,9,20)
    riblet(9,0,9,14)
    riblet(10,6,16,11)
    riblet(16,11,17,14)
    riblet(17,0,17,14)
    riblet(17,6,22,10)
    stud(x+dir*9,y-8,true)
    dot(x+dir*13,y-6,glow[10])
  end
  box(x-22,y-8,45,2,oak[3])
  line(x-22,y-7,x+21,y-7,gilt[3])
  box(x-1,y-h,3,h+1,oak[2])
  line(x,y-h+2,x,y,gilt[4])
  box(x-22,y-1,45,2,oak[3])
  box(x-18,y,34,1,gilt[4])
end

local function vestibule()
  -- Inside the hall, a lit rear window. Low silhouettes of the bench,
  -- a mallet at rest and a rack of rolled plans break the wash of light.
  box(139,112,47,63,oak[2])
  box(143,115,39,58,oak[4])
  for x=145,179 do
    for y=118,170 do
      local tone = 6.5 - (x-164)^2/145 - (y-140)^2/150
      dot(x,y,glow[max(1,round(tone))])
    end
  end
  box(146,122,33,23,glow[2])
  for x=148,176 do
    local start = 123+round((x-162)^2/53)
    for y=start,145 do
      local light = round(9-(x-162)^2/70-(y-137)^2/67)
      if (x+y)%23<4 then light=light+1 end
      dot(x,y,glow[min(10,light)])
    end
  end
  for x=154,170,8 do
    box(x,123,2,23,glow[3])
    line(x+1,125,x+1,143,glow[5])
    line(x,125,x+7,131,glow[4])
    line(x,125,x-7,131,glow[4])
  end
  for _,y in ipairs({131,141,145}) do
    line(147,y,177,y,glow[3])
    line(147,y+1,177,y+1,glow[5])
  end
  box(145,150,35,17,glow[2])
  for y=153,164,5 do
    line(148,y,178,y,glow[3])
    line(153,y,169,y,glow[4])
  end
  for x=145,179 do
    local tone = 7-round((x-162)^2/60)
    line(x,167,x,171,glow[tone])
  end
  line(152,165,175,165,glow[5])
  line(155,168,169,168,glow[9])
  box(145,149,35,3,oak[3])
  line(145,149,179,149,glow[7])
  box(146,145,9,4,oak[4])
  line(146,145,154,145,gilt[5])
  line(157,146,164,146,glow[4])
  box(158,147,4,2,glow[3])
  box(172,141,6,8,oak[3])
  for x=171,177,3 do
    line(x,137,x+1,142,oak[4])
    dot(x,137,gilt[6])
  end
  line(173,141,177,141,gilt[4])
  line(165,141,169,149,oak[2])
  line(163,141,168,139,oak[2])
  line(163,140,168,138,oak[3])
  -- The open leaves sit along the jambs. Doorway clearance is 35 × 56.
  for _,dir in ipairs({-1,1}) do
    local x=162+dir*18
    box(x-1,116,3,57,oak[4])
    line(x-dir,122,x-dir,172,gilt[4])
    line(x,124,x,147,oak[6])
    for y=124,162,19 do
      line(x-1,y,x+1,y,oak[2])
      dot(x-dir,y,gilt[6])
    end
    for i=0,9 do
      line(x-i*dir,113,x-i*dir,125-i,oak[2])
      dot(x-i*dir,125-i,oak[7])
    end
  end
  -- Turned door posts, picked out by the light from the workbench.
  for _,x in ipairs({141,184}) do
    local left = x<162
    local edge = left and x+1 or x-1
    box(x-2,113,5,63,oak[2])
    box(x-1,114,3,60,oak[4])
    line(edge,114,edge,173,oak[7])
    line(edge,129,edge,142,gilt[5])
    line(x,125,x,151,oak[5])
    for _,y in ipairs({117,155}) do
      box(x-2,y,5,4,oak[2])
      line(x-2,y,x+2,y,oak[7])
      line(x-2,y+2,x+2,y+2,oak[5])
      dot(edge,y,gilt[7])
    end
    line(x-1,121,x+1,121,oak[6])
    line(x-1,153,x+1,153,oak[6])
    box(x-2,165,5,11,oak[2])
    box(x-1,166,3,9,oak[5])
    line(x-1,166,x+1,166,oak[7])
  end
  line(145,170,179,170,glow[4])
  line(155,171,173,171,gilt[6])
  for y=172,175 do
    line(142,y,182,y,oak[5])
    line(146,y,178,y,gilt[4])
    line(151,y,173,y,gilt[5])
    line(158,y,170,y,gilt[6])
  end
  line(147,174,177,174,oak[6])
  line(154,174,168,174,gilt[5])
  line(154,172,171,172,gilt[7])
  line(164,175,177,175,gilt[7])
end

-- Frosted copper street lamps hang from the bent braces. The cut glass
-- is hottest in the centre and colours the edges of the oak behind it.
local function lamp(x,y)
  c:grid(x-5,y-7,{
    "....hhh....",
    "....hgh....",
    "....hbh....",
    "...rhahr...",
    "..rgambhr..",
    ".raamaaghr.",
    "hmgagagagbh",
    "rhbgggggbhr",
    ".bmaggggbr.",
    ".bmywyygbr.",
    ".bmywwygbr.",
    ".bmywwygbr.",
    ".bmywyagbr.",
    ".bgmyyagrh.",
    "..bagagbr..",
    "..rbagbrh..",
    ".hgmabbbrh.",
    "..rrgbrrh..",
    "....bbr....",
    "....hgr....",
  },{h=oak[2],r=gilt[2],b=gilt[3],g=glow[6],a=glow[5],m=glow[8],y=glow[9],w=glow[10]})
end

-- Snow caught along the edges of the packing cases. A small winter
-- posy sits on each side of the door in reach of the heat.
local function case(x,y,w,h)
  box(x,y,w,h,oak[1])
  box(x+1,y+1,w-2,h-2,oak[4])
  for i=x+2,x+w-5,4 do
    line(i,y+2,i,y+h-3,oak[5])
    line(i+1,y+2,i+1,y+h-3,oak[3])
  end
  for i=-2,2 do
    line(x+3,y+h-5+i,x+w-4,y+4+i,oak[6-i])
  end
  for _,u in ipairs({x+1,x+w-3}) do
    box(u,y+2,2,h-4,oak[7])
    line(u,y+3,u,y+h-4,oak[8])
  end
  for _,v in ipairs({y+1,y+h-4}) do
    box(x+1,v,w-2,3,oak[5])
    line(x+1,v,x+w-2,v,oak[8])
    stud(x+2,v,true)
    stud(x+w-4,v,false)
  end
  line(x,y,x+w-3,y,ice[4])
  line(x+1,y-1,x+6,y-1,ice[6])
  line(x+w-9,y-1,x+w-3,y-1,ice[5])
  dot(x+3,y+1,ice[4])
end
local function posy(x,y)
  c:grid(x-6,y-13,{
    "....do..p....",
    "...dpmo.wpp..",
    "....odopmwd..",
    "..ppodo.ppgg.",
    ".pmwdog.wggg.",
    ".oppg.oo.ggl.",
    ".goodpmpggl..",
    "..gggdooggg..",
    "..romaaaggr..",
    "..raaaaaggr..",
    "...rammggr...",
    "...raooggr...",
    "...rgagggr...",
    "..roaaaaggr..",
  },{d=flower[1],o=flower[2],p=flower[3],m=flower[5],w=flower[6],
     l="rune_d",g=slate[2],r=oak[1],a=gilt[5]})
end

-- A much taller, windowed entrance under the eastern ridge.
siding(164,47,42)
brace(154,72,8,1)
brace(174,72,8,-1)
box(160,43,9,38,oak[2])
box(161,50,5,26,oak[6])
line(161,51,161,75,oak[8])
c:grid(162,57,{
  "..d..",".dod.","doaod","dabad","doaod",".dod.","..d..",
},{d=oak[4],o=oak[8],a=gilt[5],b=gilt[7]})
timber(136,70,57)
stud(162,72,true)
fanlight(164,105,29,27)
rib(164,105,30,28)
plate(160,75,9,10)
vestibule()
for _,x in ipairs({119,135,191,209}) do
  post(x,103)
end
for _,x in ipairs({124,196}) do
  local w = x<150 and 7 or 9
  box(x,124,w,33,oak[2])
  box(x+1,125,w-2,30,glow[2])
  box(x+1,129,w-2,21,glow[4])
  box(x+1,134,w-3,12,glow[6])
  box(x+1,140,w-3,5,glow[7])
  line(x,137,x+w-1,137,oak[4])
  line(x,146,x+w-1,146,oak[3])
  line(x+3,126,x+3,154,oak[5])
  line(x,156,x+w-1,156,oak[8])
end
brace(123,128,16,1)
brace(205,128,16,-1)
timber(119,105,91)
for _,x in ipairs({119,135,191,209}) do plate(x-5,104,11,9) end
gable(164,55,42)
case(117,159,23,17)
case(197,156,21,20)
posy(126,158)
posy(211,155)

-- The lanterns return light to the carved posts. Keep their panes crisp.
local reflection = s:layer("lamplight")
for _,x in ipairs({134,191}) do
  lighting.glow(reflection,{{x,124}},{{14,radiance[1]},{10,radiance[2]},{7,radiance[3]}})
end
lighting.glow(reflection,{{49,127}},{{16,radiance[1]},{10,radiance[2]}})
lighting.glow(reflection,{{163,133}},{{21,radiance[1]}})
c = s:layer("lanterns")
lamp(134,122)
lamp(191,122)
return s
