-- Two static scale stages for creature review. Centre camera X320.
-- Layer over the Glasswater water plane. Contact line y256. No actors.
local s = px.sprite{w=640,h=306,palette=require("palette")}
local function noise(a,b) return ((a*73856093 ~ b*19349663) % 4093) end
local function bank(c,x,y,width,h)
  c:fill(x,y,width,h,"pants_d")
  for i=x,x+width-1,16 do
    local depth=6+noise(i,y)%8
    c:fill(i+1,y+4,15,math.min(h-6,depth),"pants")
    c:line(i+2,y+4,i+12,y+4,"pants_l")
    if h>20 then
      c:fill(i+1,y+21,15,h-23,"coat_d")
      c:line(i+2,y+21,i+13,y+21,"iron_d")
    end
  end
  for i=x,x+width-1 do
    local n=noise(i//3,y)
    c:fill(i,y+1,1,1+n%4,"brass_d")
    c:fill(i,y+1,1,1+noise(i,5)%2,"brass")
    if h<20 and n%5==1 then c:fill(i,y+h,1,n%9,"coat_d") end
  end
  c:line(x,y,x+width-1,y,"brass_l")
end
local function leaves(c,x,y,w)
  for n=1,w do
    local a,b=x+noise(n,x)%61-30,y+noise(n,y)%27-13
    local col=({"brass_d","leather","brass","brass_l"})[n%4+1]
    c:line(a,b,a+4,b-3,col)
    c:line(a+1,b,a+4,b-2,col)
  end
end
local function orchard(c)
  -- A fork of branches at the right side of the crown.
  c:poly({{365,138},{398,105},{389,60},{307,22},{202,12},{160,-2},
          {268,-2},{374,18},{433,49},{496,13},{501,-2},{645,-2},
          {641,27},{543,45},{479,83},{450,144}},"outline")
  c:poly({{372,133},{404,106},{396,55},{318,19},{229,7},{175,-2},
          {282,-2},{418,37},{459,41},{526,0},{640,0},{640,15},
          {520,44},{457,83},{440,138}},"hair")
  c:poly({{379,132},{424,103},{422,61},{468,48},{556,27},{458,78},{448,129}},"hair_d")
  for n=0,4 do
    c:path({{395+n*5,130},{419+n*4,95},{418+n*5,65},{397+n*12,43},{314+n*13,15}},n==1 and "coat_l" or "leather_l")
  end
  -- Taper the underside into hanging rootlets beside the top ledge.
  c:poly({{365,122},{408,105},{453,112},{443,142},{420,146},{402,159},{373,151}},"hair_d")
  for i=0,15 do
    local x=372+i*5
    local bottom=152+noise(i,5)%29
    local bend=math.floor((410-x)/4)
    c:path({{x,119},{x+1,140},{x+bend,bottom-10},{x+bend-2,bottom}},i%4==0 and "coat_l" or "leather")
    if i%4==0 then c:circle(x+bend-2,bottom+3,2,"coat_l",true) end
  end
  for x=2,640,12 do
    local y=28+noise(x,1)%19+math.floor(22*math.cos(x/103))
    c:ellipse(x,y-38,42,38,"brass_d",true)
    leaves(c,x,y-10,52)
    if x%36==2 then
      local bottom=y+14+noise(x,4)%25
      c:line(x,y-6,x,bottom,"hair")
      c:ellipse(x,bottom,4,6,"leather_d",true)
      c:ellipse(x,bottom-1,3,5,"brass",true)
      c:ellipse(x-1,bottom-2,2,3,"brass_l",true)
      c:px(x-2,bottom-3,"linen_l")
      c:line(x-4,bottom+4,x+4,bottom+4,"brass_l")
    end
  end
  -- Upper picking route, cropped at the two camera edges.
  for _,p in ipairs({{-96,208,128},{64,160,128},{224,128,192},{448,160,128},{608,208,128}}) do
    bank(c,p[1],p[2],p[3],16)
  end
  for _,x in ipairs({486,505}) do c:fill(x,109,3,51,"leather"); c:fill(x,109,1,51,"brass") end
  for y=114,155,8 do c:fill(488,y,17,2,"leather_l") end
  -- Fallen bellfruit are separate props in the encounter study.
end
local function sluice(c)
  -- The arch echoes the ram's horn. Keep the two falls outside its patrol.
  local cx,cy=368,144
  for y=0,227 do
    for x=199,537 do
      local dx,dy=x-cx,y-cy
      local d=math.sqrt(dx*dx+dy*dy)
      local t=math.atan(dy,dx)
      local a=math.floor((t+math.pi)*48/math.pi)
      if d>=126 and d<165 and (a<13 or a>19 or d<133) then
        local col="iron_d"
        if d<128 or d>163 then col="brass_l"
        elseif d<131 or d>161 then col="brass_d"
        elseif d>134 and d<158 then
          col=({"iron","iron_d","pants_l","iron"})[a//4%4+1]
          if a%4==0 and math.floor(d)%7<5 then col="brass" end
          if math.abs(d-146)<1 then col="brass_d" end
        end
        c:px(x,y,col)
      end
    end
  end
  for _,side in ipairs({-1,1}) do
    local x=cx+side*146
    for j=0,20 do
      local x1=x-side*(20+j)
      c:line(x1,213,x1,228+noise(j,side)%10,"iron_d")
      c:line(x1,225,x1,229+noise(j,side)%8,"rune_d")
    end
    c:fill(x-26,130,52,109,"iron_d")
    c:fill(x-17,131,34,106,"rune_d")
    c:fill(x-29,122,58,14,"pants_d")
    c:fill(x-26,125,52,3,"brass")
    for j=-16,16 do
      local n=noise(j,4)
      c:fill(x+j,133,1,81+n%16,({"rune_d","rune","rune","rune_l"})[n%4+1])
      c:fill(x+j,136+n%51,1,n%31,"rune_l")
    end
    for i=1,28 do
      local xx=x-31+noise(i,side)%62
      c:circle(xx,221-noise(i,x)%8,2+i%4,"rune",true)
      c:px(xx,210-noise(i,2)%16,"rune_l")
    end
    for i=1,20 do leaves(c,x-4+i,80+noise(i,x)%42,10) end
    for i=1,7 do
      local xx=x+side*(35+noise(i,side)%20)
      local yy=142+noise(i,x)%83
      c:circle(xx,yy,2,"coat",true)
      c:px(xx-1,yy-1,"linen_l")
    end
  end
  bank(c,-64,208,96,16)
  bank(c,64,160,96,16)
end

for i,stage in ipairs({orchard,sluice}) do
  local c=s:cel("surrounds",i)
  stage(c)
  bank(c,0,256,640,50)
  for x=0,639,5 do
    local y=264+noise(x,1)%12
    c:path({{x,258},{x+3,y-4},{x,y}},"leather_d")
    if noise(x,3)%3==1 then
      for j=0,2 do
        c:line(x+1,y-6+3*j,x+4,y-8+3*j,j==0 and "brass" or "brass_d")
      end
    end
  end
  s:duration(i,1000)
  s:tag(i==1 and "Orchard" or "Sluice",i,i)
end
return s
