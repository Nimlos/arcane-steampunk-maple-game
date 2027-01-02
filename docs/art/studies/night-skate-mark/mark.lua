-- Night Skate. Fixed sky, far snow and the first stretch of glass.
local palette = {table.unpack((require("palette")))}
local function ramp(prefix,hex)
  local names = {}
  for h in hex:gmatch("%x+") do
    local name=prefix..(#names+1)
    names[#names+1]=name
    palette[#palette+1]={name,"#"..h}
  end
  return names
end
local sky=ramp("night",[[061741 071f50 08255d 082b69 083373 0a397c 0e4287
  114c92 14569b 1561a4 196daa 1d7bb1 2589b6 3199bb 49acbf 69c5c6]])
local light=ramp("curtain",[[083461 07436a 075075 035e7b 026e81 037d85
  048d89 08a08b 0fba8e 23ce91 3ae594 59f399 82ffa8 b4ffc1 ddffdc]])
local snow=ramp("snow",[[163c78 1c498a 255897 3168a7 417cba 5392cc 6cacde
  8bc6eb a5d8fa c6e5ff d9f1ff effbff]])
local ice=ramp("ice",[[07346d 064382 095296 0c62ab 1072b9 1686c4 1b9cc9
  1eb6c4 32c9c4 56dabd 87f1ce]])
local s=px.sprite{w=640,h=360,palette=palette}
local c=s:layer("winter sky")
local sin,abs,floor=math.sin, math.abs, math.floor
local function round(x) return floor(x+.5) end
local function col(r,t) return r[math.max(1,math.min(#r,round(t)))] end
local seed=1911
local function random()
  seed=(seed*48271)%2147483647
  return seed/2147483647
end
-- Each fold traces the hem in screen space. A return stroke lays a
-- dimmer sheet behind the near fold. Keep the peaks of its fine rays.
local glow={}
for x=0,639 do glow[x]={} end
local function curtain(nodes)
  for i=1,#nodes-1 do
    local a,b,d,e=nodes[math.max(1,i-1)],nodes[i],nodes[i+1],nodes[math.min(#nodes,i+2)]
    local steps=2*math.max(abs(d[1]-b[1]),abs(d[2]-b[2]))
    for k=0,steps-1 do
      local t=k/steps
      local function bend(j)
        local m=(d[j]-a[j])*.5
        local n=(e[j]-b[j])*.5
        return b[j]+t*(m+t*(3*(d[j]-b[j])-2*m-n+t*(m+n+2*(b[j]-d[j]))))
      end
      local x,y,p,h=round(bend(1)),bend(2),bend(3),bend(4)
      if glow[x] then
        local ray=sin(x*.36)+.58*sin(x*1.14)+.46*sin(x*2.7)+sin(x*.103)
        local height=h*(1+.09*ray+.14*sin(x*.047))
        for j=math.max(0,round(y-1.6*height)),math.min(201,round(y)+5) do
          local v=y-j
          local level=p*(1+.054*ray)
          if v<-.45 then level=level*.33*(1+v/6)
          else level=level*(1-v/(1.6*height))^1.8 end
          glow[x][j]=math.max(glow[x][j] or 0,level)
        end
      end
    end
  end
end
-- x, hem, intensity and falloff
curtain({{-20,27,0,45},{88,58,2,39},{156,88,4,50},{227,102,5,21},{253,114,8,30},{302,148,0,20}})
curtain({{410,48,0,23},{486,82,4,55},{555,100,10,35},{566,116,8,42},{616,135,8,50},{665,151,1,39}})
curtain({{205,-20,4,47},{309,37,12,71},{338,68,11,45},{391,96,10,34},{442,106,12,48},
         {463,122,10,41},{504,145,10,32},{568,169,4,27},{593,180,1,24},{629,194,0,26}})
curtain({{27,-22,2,68},{72,9,7,67},{138,35,13,71},{119,45,6,36},{185,63,14,65},
         {173,72,8,56},{262,83,12,53},{324,104,14,59},{305,114,9,50},
         {365,135,11,42},{436,144,12,47},{493,162,7,28},{595,187,2,23},{644,202,0,12}})
for x=0,639 do
  for y=0,219 do
    local haze=sin(.022*x+y*.035)+.65*sin(.069*x-y*.047)+.35*sin(.119*x+.19*y)
    local night=1.6+13.8*(y/200)^1.85+.45*haze
    local g=glow[x][y] or 0
    local ink=col(sky,night)
    if g>.2 then
      local value=g+.3*haze
      if value>night*.43-.1 then ink=col(light,value+night*.32)
      else ink=col(sky,night+.6*g) end
    end
    c:px(x,y,ink)
  end
end
for i=1,840 do
  local x,y=floor(random()*640),floor(random()*146)
  if (glow[x][y] or 0)<4 and random()>y/184 then
    c:px(x,y,col(snow,3+8*random()^2))
  end
end
for _,star in ipairs({{17,30},{67,44},{143,106},{431,24},{493,51},{574,9},{602,68},{366,17}}) do
  local x,y=table.unpack(star)
  for j=-2,2 do
    c:px(x+j,y,col(snow,12-4*abs(j)))
    c:px(x,y+j,col(snow,12-3*abs(j)))
  end
end

-- Wind pushes the cloud banks into long tails towards the lake.
local function bank(puffs,base)
  for x=0,639 do
    local rim=base
    for _,p in ipairs(puffs) do
      local u=(x-p[1])/p[3]
      if abs(u)<1 then rim=math.min(rim,p[2]-p[4]*math.sqrt(1-u*u)) end
    end
    if rim<base then
      rim=rim+1.2*sin(x*.31)+.75*sin(x*.96)+.4*sin(x*2)
      for y=round(rim),base do
        local v=(y-rim)/(base-rim+1)
        local b=sin(.11*x+.06*y)+sin(.45*y+sin(x*.14)*2)+.6*sin(.46*x+.59*y)
        local tone=3.7+.033*(y-120)+.32*b+1.9*math.max(0,1-v*4)
        if y-rim<1.6 and b>-.7 then tone=tone+1 end
        c:px(x,y,col(snow,tone))
      end
    end
  end
end
bank({{-5,138,39,45},{32,153,44,31},{69,146,26,34},{95,161,45,24},{119,157,18,14},
      {149,173,35,12},{189,176,29,19},{229,185,62,11},{293,192,49,6}},197)
bank({{419,196,48,7},{465,194,41,12},{479,184,19,10},{523,194,57,9},
      {569,190,49,9},{622,186,55,11},{652,175,31,16}},204)

-- Draw one side of each peak in shadow. Broken diagonal snowfields
-- branch down the lit flank. Values converge in the pale basin haze.
local function ridge(points,tone,depth,contrast)
  for i=1,#points-1 do
    local a,b=points[i],points[i+1]
    local slope=(b[2]-a[2])/(b[1]-a[1])
    for x=a[1],b[1]-1 do
      local y0=a[2]+(x-a[1])*slope+.69*sin(.4*x)+.42*sin(x*1.27)+.6*sin(.23*x)
      for y=round(y0),219 do
        local d=y-y0
        local u=x+d*(slope>0 and -1 or .79)
        local divide=math.sin(y*.75)+.54*math.sin(y*1.53)
        local lit=slope<0 and b[1]-x>-.52*d+divide or slope>0 and x-a[1]<.52*d+divide
        local grain=sin(u*.52)+.6*sin(u*1.17)+.36*sin(2.4*u)+.36*sin(x*1.44+y*.73)
        local face=(lit and .79 or -.82)+.5*grain+.34*sin(u*.18)
        if d<1 and slope<0 then face=1.5 end
        if d>4 and sin(u*.32+y*.57)>.7 then face=face-.7 end
        local fade=math.max(0,1-d/depth)
        c:px(x,y,col(snow,tone+contrast*face*fade+1.4*(1-fade)))
      end
    end
  end
end
ridge({{0,184},{35,178},{92,191},{140,192},{176,182},{191,185},{230,171},{253,178},{281,171},
       {312,181},{356,191},{400,192},{453,184},{467,187},{489,185},{534,195},{606,189},{640,179}},7.2,21,3.4)
ridge({{0,192},{44,186},{78,193},{98,191},{115,194},{133,189},{168,196},{201,203},
       {236,197},{267,194},{304,201},{356,187},{387,193},{416,195},{463,204},
       {512,197},{555,192},{578,194},{604,187},{640,194}},4,16,1.4)
ridge({{0,202},{53,205},{85,199},{107,205},{139,202},{177,210},{230,208},{284,205},{308,201},
       {328,204},{379,199},{454,211},{506,203},{533,206},{581,199},{640,202}},6,12,1.2)
ridge({{0,214},{65,208},{139,215},{199,212},{237,216},{292,211},{364,217},
       {432,212},{475,213},{517,209},{552,214},{615,207},{640,210}},5,8,1)

-- Compressed, fragmented reflection of the hem. Keep the horizon
-- thinner and dimmer than the separate skatable lip at y256.
for y=220,359 do
  local t=y-220
  local shear=round(4*sin(y*1.7)+2*sin(y*.49))
  for x=0,639 do
    local u=x+shear
    local g=(glow[u] or {})[round(166-t*.84)] or 0
    local level=3.1+.44*sin(u*.037+t*.03)+.25*sin(y*1.42)+.48*g
    if t<10 then level=level+(10-t)*.24 end
    c:px(x,y,t==0 and snow[8] or col(ice,level))
  end
end
for j=1,520 do
  local x,y=floor(random()*640),220+floor(random()^2*140)
  local length=1+floor(25*random()^2)
  local ink=col(ice,2+random()*3.7+(y<228 and 1 or 0))
  for k=x,math.min(639,x+length) do c:px(k,y,ink) end
end
return s
