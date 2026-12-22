-- Bellfruit Orchard. Side elevation at world origin. Grass roots follow the
-- floor and five one-way tops in data/routes/caelbridge/orchard.json.
local s = px.sprite{w=1280,h=360,palette=require("palette")}
local c = s:layer("terrain")
local curve = require("arcane.curves").cubic
local function hash(x,y)
  local n=(x*374761393+y*668265263+1447)&0xffffffff
  n=((n ~ (n >> 13))*1274126177)&0xffffffff
  return (n ~ (n >> 16))%997
end
local ink,gold,sun,lit="outline","brass","brass_l","linen_l"
local ochre,brown,peat="brass_d","leather","leather_d"
local teal,dusk="rune_d","pants_d"
local violet,orchid,deep="coat","coat_l","coat_d"

-- Fans of bent blades, taller stalks with paired flowers and clumps of stars.
local function star(x,y)
  c:grid(x-2,y-2,{"..c..","..p..","clglp","..p..","..v.."},
    {c=lit,p="skin_l",l=lit,g=gold,v=orchid})
end
local function tuft(x,y,h)
  for i=-5,5 do
    local n=hash(x+i,y)
    local u=x+2*i
    local rise=math.max(2,h*(7-math.abs(i))//9-n%3)
    local a,b=u+i,y-rise
    local blade=curve({u,y},{u,y-rise//2},{a,b-3},{a+i,b},16)
    c:path(blade,dusk)
    for j,p in ipairs(blade) do
      c:px(p[1]-1,p[2],j<10 and teal or gold)
      if j>11 then c:px(p[1]-1,p[2]-1,j>14 and lit or sun) end
    end
  end
  if h>=11 then
    local offset=hash(x,y)%4-2
    for i=-1,1 do
      local u=x+i*5+offset
      local b=y-h+math.abs(i)*3-hash(u,y)%5
      local t=u+i*3+offset
      local stem=curve({u,y},{u,y-9},{t,b+6},{t,b-1},22)
      c:path(stem,dusk)
      for _,p in ipairs(stem) do c:px(p[1]-1,p[2],gold) end
      if hash(u,3)%4==0 then
        star(t,b)
        c:line(t-1,b+3,t-3,b+1,sun)
      else
        local n=math.min(4,(y-b-1)//3)
        for j=0,n-1 do
          local v=b+j*3
          local w=t+(j%2==0 and 1 or -1)
          c:line(w-1,v,w+1,v,deep)
          c:line(w-1,v-1,w+1,v-1,j==1 and "skin" or orchid)
          c:px(w-1,v-1,lit)
          c:px(w,v-2,j==0 and lit or "skin_l")
        end
        c:px(t,b-3,lit)
      end
    end
  end
  if h>8 then star(x-10,y-3) end
  if hash(x,13)%3==0 then star(x+10,y-5) end
  star(x+6,y-2)
end

-- Irregular chipped blocks. The exposed lip and facets catch sky light.
local function stone(x,y,w,h,top,face)
  local l,r=x-w//2,x+w//2
  local a=x-w//4
  local b=x+w//4
  c:poly({{l,y+h//2},{a,y+1},{b,y},{r,y+h//3},
          {r-2,y+h-2},{a+1,y+h},{l+1,y+h-2}},dusk)
  c:poly({{l,y+h//2},{a,y+1},{b,y},{r-3,y+h//3},{x,y+h-2},{l,y+h-2}},face)
  c:poly({{l,y+h//2},{a,y+1},{b,y},{x-1,y+h//3}},top)
  c:line(l,y+h//2,a,y+1,top)
  if h>=9 then
    c:line(a,y+1,x,y,"linen_d")
    c:path({{x+2,y+h//3},{x-1,y+h//2},{x-1,y+h//2+2},{x-4,y+h-1}},dusk)
    c:line(l+3,y+h//2,l+5,y+h//2-1,top)
  end
end
local function lichen(x,y,r)
  for j=1,2*r do
    local u=x+hash(x,j)%(2*r)-r
    local v=y+hash(j,y)%4+math.abs(u-x)//3
    c:line(u,v,u+1,v+2,peat)
    c:line(u,v,u+1,v+1,ochre)
    c:px(u,v,j%4==0 and sun or gold)
  end
end

-- Taper the roots across the face. The narrow dark-violet channels in the
-- bark gather at the lowest point of each shelf.
local function root(a,b,e,d,r,flow)
  local points=curve(a,b,e,d,44)
  for pass=1,3 do
    for j,p in ipairs(points) do
      local u,v=p[1],p[2]
      local thick=(r*(55-j))//54
      if pass==1 then
        c:circle(u,v+1,thick+1,ink,true)
      elseif pass==2 then
        c:circle(u,v,thick,flow and deep or peat,true)
      else
        local color=flow and orchid or brown
        c:px(u,v-thick//2,color)
        if thick>=1 then c:px(u,v-thick,flow and violet or "leather_l") end
        if (j>27 and flow) or j%20<7 then
          c:px(u,v-thick//2,flow and lit or "skin_d")
        end
      end
    end
  end
end
local function bead(x,y)
  c:grid(x-3,y,{"..uvu..","..ulu..","...v...","..uvv..",".uluvv.",".ulluV.",".uvuVV.","..uVu..","...u..."},
    {V=deep,v=violet,u=orchid,l=lit})
end

-- Moss curtain beneath the bright edge. Keep the two end pixels clean.
local function rim(l,r,y,length)
  for x=l+3,r-4 do
    local n=hash(x,y)
    if n%11==0 then
      local h=length*(4+n%7)//10
      c:line(x,y+3,x,y+h,peat)
      for j=4,h-1,3 do
        local dir=j%2==0 and 1 or -1
        c:line(x,y+j,x+dir,y+j+2,j<h//2 and ochre or teal)
        c:px(x-1,y+j,j<h//2 and gold or ochre)
      end
    end
  end
  for x=l,r-1 do
    local n=hash(x,y+2)
    local drip=hash(x//4,y+2)%5
    local v=3+drip+n%3
    c:line(x,y+1,x,y+v+1,ink)
    c:line(x,y+1,x,y+v,ochre)
    c:line(x,y+1,x,y+v//2,gold)
    c:line(x,y+1,x,y+1+n%2,sun)
    if n%5==1 then c:px(x,y+v-1,gold) end
    if n%3==1 and x>l then c:line(x,y+1,x-1,y+3,sun) end
    if x>l+7 and x<r-8 and n%6==1 then
      c:line(x,y-1,x+1,y-2-n%2,gold)
      c:px(x+1,y-2-n%2,sun)
    end
  end
  for x=l,r-1 do
    c:px(x,y,hash(x//4,y)%4==0 and sun or lit)
  end
end

-- A low wall of wet rock and exposed orchard roots above the lake.
local function bank()
  c:fill(0,256,1280,42,dusk)
  for row=1,4 do
    local x=0
    while x<1300 do
      local n=hash(x,row)
      local y=252+row*9+n%5
      stone(x,y,9+n%14,8+n%8,row==1 and "leather_l" or "pants_l",
        row==1 and "leather_d" or (n%4==0 and deep or "iron_d"))
      if n%7==0 then lichen(x,y-2,6+n%4) end
      x=x+6+n%12
    end
  end
  for _,x in ipairs({7,117,251,333,466,605,685,802,937,1080,1203}) do
    local dir=hash(x,3)%2==0 and 1 or -1
    local offset=dir*(9+hash(13,x)%13)
    local ax,ay=x+offset,270+hash(x,2)%7
    local tx,ty=x+dir*(23+hash(x,0)%23),285+hash(x,1)%12
    root({x,258},{x+dir*6,277},{ax,ay},{tx,ty},3)
    root({tx-dir*10,ty-7},{tx,ty-3},{tx+dir*8,ty-7},{tx+dir*13,ty-4},2)
    root({x+dir*9,272},{x+dir*12,279},{x-dir*10,284},{x-dir*12,298},2)
    if x%3~=2 then
      root({x-offset,261},{x-dir*16,275},{x-dir*27,273},{x-dir*31,286},2)
    end
    local u,v=x-offset//2,273+hash(x,5)%14
    root({x,261},{x+dir*7,275},{u+dir*4,v-8},{u,v},2,true)
    bead(u,v)
  end
  for _,x in ipairs({66,149,221,384,534,698,850,993,1141,1267}) do
    local w,h=23+hash(x,1)%17,10+hash(x,2)%12
    local side=hash(x,5)%2==0 and 1 or -1
    local v=298-h
    stone(x,v,w,h+1,"pants_l","pants")
    if w>=29 then
      stone(x-side*w//2,v+6,w//2,h-3,"iron","iron_d")
      lichen(x-side*w//2,v+5,6)
    end
    stone(x+side*w//2,289,16+hash(x,3)%8,11,"pants_l","iron_d")
    lichen(x+side*2,v-2,w//4)
    for j=1,7 do
      local u=x+hash(x,j)%21-10
      local y=v+3+hash(j,x)%7
      c:line(u,y,u+1,y-1,j%2==1 and "linen_d" or "pants_l")
    end
  end
  for _,x in ipairs({35,186,302,425,570,751,889,1035,1110,1186}) do
    tuft(x,298,11+hash(x,0)%9)
  end
  c:fill(0,298,1280,62,nil)
  for x=0,1279 do
    local n=hash(x//7,9)
    c:px(x,297,n%4==0 and "rune_l" or (n%4==2 and "rune" or teal))
  end
  for _,p in ipairs({{15,15},{132,9},{202,20},{245,7},{341,8},
      {401,6},{556,6},{667,7},{743,5},{831,19},{892,9},
      {944,6},{1040,8},{1085,14},{1138,9},{1202,7},{1268,11}}) do
    tuft(p[1],256,p[2])
  end
  rim(0,1280,256,17)
end

local function shelf(l,r,y,depth,drip,tufts)
  local mid=(l+r)//2
  local low=y+depth
  local function base(x)
    local t=math.abs(mid-x)/(mid-l)
    return y+depth-math.floor((depth-10)*t*t)
  end
  for x=l+1,r-2 do
    local v=base(x)-hash(x//5,y)%4
    c:line(x,y+1,x,v,ink)
    c:line(x,y+1,x,v-3,deep)
  end
  for x=l+8,r-8,8 do
    local n=hash(x,depth)
    local v=base(x)
    stone(x,v-10,11+n%4,8+n%3,"leather_l",n%3==1 and "pants" or "leather_d")
    if n%5==0 then lichen(x,v-9,4) end
  end
  -- Soil between the exposed veins picks up flecks of reflected gold.
  for u=l+10,r-10,3 do
    local h=base(u)-y-11
    if h>2 then
      local n=hash(u,y)
      local v=y+6+n%h
      c:line(u,v,u+2,v-1,n%3==0 and "hair" or "leather_d")
      c:px(u,v-1,n%8==0 and sun or "leather_l")
    end
  end
  for _,side in ipairs({-1,1}) do
    local a=mid+side*((r-l)//2-9)
    root({a,y+5},{a-side*15,y+14},{mid+side*22,low-15},{mid,low-2},3)
    local b=mid+side*(17+hash(a,y)%8)
    local rise=hash(a,2)%(depth//2)
    root({a-side*12,y+4},{a-side*17,y+8+rise},{b,low-15},{mid,low-3},2,true)
    if depth>20 and (side<0 or depth>=30) then
      local tip=base(b)+hash(b,9)%5
      root({b+side*8,y+7},{b+side*4,y+11},{b,tip-4},{b,tip},1)
      c:line(b,tip,b,tip+3,violet)
      c:circle(b,tip+4,1,orchid,true)
      c:px(b,tip+3,lit)
    end
    local split=side*(8+hash(a,y)%8)
    root({mid+split,y+3},{mid+side*6,y+12},{mid+split//3,low-11},{mid,low-2},2,true)
  end
  for v=low-4,low+drip do
    local u=mid+math.floor(0.5+math.sin((v-low+4)*math.pi/(drip+4))*drip/3)
    c:line(u-1,v,u+1,v,violet)
    c:px(u-1,v,orchid)
    c:px(u,v,lit)
  end
  bead(mid,low+drip)
  for _,p in ipairs(tufts) do tuft(l+p[1],y,p[2]) end
  rim(l,r,y,depth-2)
end
bank()
shelf(224,352,208,20,1,{{30,13},{71,6},{98,16}})
shelf(384,512,160,29,6,{{31,9},{71,18},{96,8}})
shelf(544,736,128,34,8,{{38,21},{92,9},{136,14},{164,8}})
shelf(768,896,160,27,6,{{79,10},{100,16}})
shelf(928,1056,208,20,1,{{40,17},{88,9}})
return s
