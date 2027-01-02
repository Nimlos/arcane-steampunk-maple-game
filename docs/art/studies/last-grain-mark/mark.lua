-- Last Grain, the final trickle.
local p={table.unpack((require("palette")))}
for _,c in ipairs({
  {"ink","#3b2330"},{"soot","#582e29"},{"oxide","#844328"},
  {"tea","#aa622e"},{"amber","#d08b37"},{"gilt","#f6b951"},
  {"leaf","#ffdc84"},{"sun","#fff3b5"},{"spark","#fffde3"},
  {"ochre","#b67845"},{"dune","#d59b52"},{"oat","#efbb64"},
  {"wheat","#ffda80"},{"lemon","#ffea9d"},
  {"edge","#315368"},{"pool","#5a97a9"},{"blue","#92c8d3"},
  {"ice","#c2e6e5"},{"frost","#fffcef"},
  {"water","#4da8b337"},{"tide","#3e708290"},{"dusk","#303b5080"},
  {"film","#afeaf248"},{"sky","#d4f4f8ac"},{"air","#f7f8e6e0"}
}) do p[#p+1]=c end
local s=px.sprite{w=268,h=256,palette=p}
local abs,sin,round=math.abs,math.sin,function(n) return math.floor(n+.5) end
local function shade(r,t)
  return r[math.max(1,math.min(#r,round(t)))]
end
local function speck(x,y)
  return (x*857+y*247+x*y*107+x*x*37+y*y*73)%997/997
end
local metal={"ink","soot","oxide","tea","amber","gilt","leaf","sun","spark"}
local sand={"ochre","dune","oat","wheat","lemon","sun","spark"}

-- Width and tangent of each bulb, measured from the pinch.
local top={{0,5,0},{9,16,2.25},{29,50,1.05},{56,68,.33},{79,71,0},{104,67,-.32}}
local base={{0,5,0},{11,19,2},{30,49,1.12},{64,73,.38},{92,78,0},{118,76,-.22}}
local function radius(y)
  local profile=y<120 and top or base
  local h=abs(y-120)
  for i=2,#profile do
    local a,b=profile[i-1],profile[i]
    if h<=b[1] then
      local span=b[1]-a[1]
      local u=(h-a[1])/span
      return a[2]+(b[2]-a[2])*u*u*(3-2*u)+span*u*(1-u)*((1-u)*a[3]-u*b[3])
    end
  end
end

local hollow=s:layer("canyon reflection")
local grains=s:layer("last measure")
local glass=s:layer("blown edges")
for y=18,236 do
  local r=radius(y)
  local scale=math.sqrt(1+((radius(y+1)-radius(y-1))/2)^2)
  for x=134-round(r),134+round(r) do
    local u=x-134
    local d=(r-abs(u))/scale
    local f=abs(u)/r
    local n=speck(x,y)
    hollow:px(x,y,y<31 and "dusk" or f>.9 and "tide" or f>.75 and "film" or "water")
    if d>2.65 then
      local depth=y-161-abs(u)*.673-sin(u*.22)*.48
      if y>=108 and y<120 then
        local v=y-108+.6*sin(u*.4)+n
        if v>0 then grains:px(x,y,shade(sand,5.6-.08*u+n*2-v*.15)) end
      elseif depth>-.55 then
        local ridge=u+.29*(y-161)+1.4*sin(y*.27)
        local t=3.1-u*.015-.009*depth
        if ridge<0 then t=t+1.15 elseif ridge<6 then t=t+.5 end
        if depth<2 then t=t+1.45 elseif depth<6 then t=t+.6 end
        if d<6 or y>229 then t=t-.65 end
        if n>.915 then t=t+1.7 elseif n<.09 then t=t-.7 end
        grains:px(x,y,shade(sand,t+.25*sin(depth*.63+u*.06)))
      end
    end
    local col
    if d<.55 then col="edge"
    elseif d<1.6 then col=(u<0 or y<122) and "frost" or "ice"
    elseif d<2.6 then col=u<0 and "blue" or "pool"
    elseif d<4.2 then col="sky"
    elseif d<5.4 then col="tide"
    elseif f>.67 and f<.77 and r>25 then
      col="film"
      if (u<0 and y<56) or (u>0 and y>68 and y<120) or
        (u<0 and y>120 and y<178) or (u>0 and y>120 and y<174) then
        col="sky"
        if y>27 and y<47 or y>82 and y<94 or y>147 and y<165 and u<0 then col="frost" end
      end
    elseif f>.83 and f<.853 and r>42 and (u<0 and y>54 or u>0 and y<76) then col="sky"
    end
    if col then glass:px(x,y,col) end
  end
end
for y=120,160 do
  if y%7~=0 and y%11~=3 then grains:px(134,y,"oat") end
end
for _,v in ipairs({{-12,105},{4,106},{7,104},{-7,107},{-4,103},{13,107},{-2,105},
    {-3,157},{2,159},{5,160},{-6,161},{-52,51},{-50,53},{46,46},{-45,169}}) do
  glass:px(134+v[1],v[2],"air")
end

-- Pierced spandrels echo the paired curves of the glass.
local arch=s:layer("pierced brackets")
for _,dir in ipairs({-1,1}) do
  for _,endY in ipairs({10,247}) do
    local dy=endY==10 and 1 or -1
    for i=0,38 do
      for j=0,54 do
        local r=math.sqrt((i-48)^2+(j-56)^2)
        local a=math.sqrt((i-18)^2+(j-15)^2)
        local b=math.sqrt((i-31)^2+(j-10)^2)
        local e=math.sqrt((i-11)^2+(j-29)^2)
        local d=math.min(r-44,a-7,b-4,e-4,38-i,j)
        if d>=0 then
          local t=d<1 and 1 or d<2 and 5 or r<49 and 4 or 3
          if r>48 and r<49.5 then t=6 end
          arch:px(134+dir*(94+i),endY+dy*j,shade(metal,t))
        end
      end
    end
  end
end

local m=s:layer("antique brass")
local function stud(x,y)
  m:circle(x,y,2,"soot",true)
  m:circle(x,y,1,"amber",true)
  m:px(x-1,y-1,"sun")
  m:px(x,y-1,"leaf")
end
-- Turned metal with the reflected window on its left.
local function turned(x,y,w,h,band)
  for j=0,h-1 do
    for i=-w,w do
      local u=i/w
      local t=4.2-1.6*u+.32*sin((y+j)*.31)+.26*sin(i*.27)
      if abs(u+.31)<.13 then t=t+2.55
      elseif abs(u+.31)<.32 then t=t+1.05
      elseif u>.72 then t=t+1.5
      elseif u>.32 then t=t-.7 end
      if w>40 then t=t+.46*sin(i*.19)+.31*sin(i*.48) end
      if speck(x+i,y+j)<.027 then t=t-1 end
      if band then
        if j==1 then t=t+1.8 elseif j==h-2 then t=t-1.3 end
      elseif j<4 then t=t-1.7 end
      if abs(i)==w or j==0 or j==h-1 then t=1 end
      m:px(x+i,y+j,shade(metal,t))
    end
  end
end
for _,y in ipairs({1,231}) do
  turned(134,y+2,79,20,false)
  turned(134,y,82,6,true)
  turned(134,y+17,82,7,true)
  for i=-3,3 do
    local x=134+i*21
    m:circle(x,y+12,6,"oxide",true)
    m:circle(x,y+11,6,"leaf",false)
    m:circle(x,y+12,5,"soot",true)
    m:circle(x+1,y+13,4,"tea",true)
    m:line(x-6,y+17,x+7,y+17,"ink")
    stud(x+10,y+10)
  end
  local h=y+11
  for j=-11,12 do
    for i=-20,20 do
      local d=(abs(i)/20)^.69+(abs(j)/13)^.69
      if d<=1.05 then
        local t=d>.98 and 1 or d>.87 and 7 or d>.76 and 5 or 3
        m:px(134+i,h+j,shade(metal,t-(i+j)*.09))
      end
    end
  end
  m:poly({{134,h-9},{140,h-1},{134,h+10},{128,h-1}},"soot")
  m:poly({{134,h-7},{134,h+6},{129,h-1}},"leaf")
  m:poly({{134,h-7},{139,h-1},{134,h+6}},"amber")
  m:poly({{134,h-7},{134,h-1},{129,h-1}},"spark")
  m:line(134,h-5,134,h+5,"gilt")
end
for _,x in ipairs({42,226}) do
  turned(x,8,9,239,false)
  turned(x,80,7,93,false)
  for _,v in ipairs({{5,12,8},{28,12,9},{79,13,10},{89,9,7},{96,9,5},
        {158,9,5},{164,12,9},{217,11,6},{223,13,9},{231,15,9},{239,13,15},{249,16,6}}) do
    local y,w,h=table.unpack(v)
    turned(x,y,w,h,true)
    if h==9 or h==10 then
      for i=-1,1 do stud(x+i*(w-4),y+4) end
    end
  end
  m:line(x-3,42,x-3,55,"sun")
  m:line(x-2,105,x-2,122,"sun")
  m:line(x-3,181,x-3,198,"sun")
end
m:line(26,255,242,255,"ink")
return s
