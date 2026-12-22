-- Broken feeder channel. The flooded piers move more slowly than the iris.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"under","#526b91"},{"joint","#657da0"},{"slate","#8294ae"},{"face","#98a9ba"},
  {"pearl","#b9bdbb"},{"lit","#ffe0a6"},{"foam","#9adee2"},{"pool","#38588068"},
  {"pine","#387e91"},{"bluegreen","#58a29d"},{"moss","#94c898"},{"lime","#d1e290"},
  {"bud","#f7eeaa"},{"lilac","#e4b7f4"},{"shade","#8591c6"},{"gleam","#ffe9b58e"}
}) do p[#p+1]=v end
local s=px.sprite{w=896,h=208,palette=p}
local c=s:cel("aqueduct",1)
local round=function(x) return math.floor(x+.5) end
local function rand(x,y)
  local n=(x*23884129+y*88431237+45)&0xffffffff
  n=((n ~ (n>>13))*1274126177)&0xffffffff
  return (n ~ (n>>16))%65521
end

local function moss(x,y,w,drop)
  for a=x,x+w-1 do
    local h=rand(a,y)
    local b=y-round(1.6*math.sin(a*.33))-h%3
    c:line(a,b,a,y+2,"pine")
    c:line(a,b,a,b+1,h%4==0 and "lime" or "moss")
    if h%5==1 then c:px(a-1,b-1,"bud") end
    if h%7<2 then
      local length=2+h%drop
      for i=0,length do
        local u=a+round(math.sin(i*.4))
        c:px(u,y+i,"bluegreen")
        if i%3==0 then c:px(u-1,y+i,"moss") end
      end
    end
  end
end

local function stone(x,y,w,h)
  c:fill(x,y,w,h,"joint")
  c:fill(x,y,w-2,h-1,rand(x,y)%3==0 and "face" or "slate")
  c:fill(x,y,2,h-1,"pearl")
  c:fill(x,y,1,h-1,"lit")
  c:fill(x+2,y,rand(x,y)%3+1,1,"face")
end

local function pier(x,y,base)
  for b=y,base-4,6 do stone(x-6,b,13,6) end
  for _,b in ipairs({y+3,base-9}) do
    stone(x-8,b,17,5)
    c:fill(x-8,b,16,1,"pearl")
    c:fill(x-6,b+5,13,2,"under")
  end
  c:fill(x-2,y+11,1,base-y-21,"pearl")
  c:fill(x+2,y+11,2,base-y-21,"joint")
end

-- Construct each semicircle from the same spring line as its two piers.
local function span(x,y,r,crack)
  local function at(a,d)
    return {x-round(math.cos(a*math.pi/12)*d),y-round(math.sin(a*math.pi/12)*d)}
  end
  for i=0,11 do
    if not crack or i<3 or i>9 then
      local a,b=at(i,r),at(i+1,r)
      local d,e=at(i,r+7),at(i+1,r+7)
      c:poly({a,b,e,d},i%3==1 and "face" or "slate")
      c:path({a,b},"under")
      c:path({a,d},"joint")
      c:path({d,e},"pearl")
      if crack then moss(d[1],d[2],4,9) end
    end
  end
  if not crack then
    for a=x-r-6,x+r,9 do stone(a,y-r-10,9,5) end
    moss(x-r-6,y-r-10,2*r+12,14)
  end
end

local function islet(x,y,w)
  for i=1,w*2 do
    local h=rand(i+x,y)
    local u=x+h%(2*w)-w
    local b=y+rand(u,i)%12
    c:fill(u,b,h%8+1,1,b==y and "foam" or h%11==1 and "gleam" or "pool")
  end
  c:ellipse(x,y-2,w,3,"pine",true)
  for a=x-w,x+w,2 do
    local h=rand(a,y)
    local top=y-2-round((1-((x-a)/w)^2)*(3+h%6))
    c:fill(a,top,2,y-top,"pine")
    c:fill(a,top,2,2,h%4==0 and "lime" or "moss")
    c:line(a+1,top+1,a+2,top-2,"bluegreen")
    if h%6==1 then
      c:line(a,top,a-1,top-5,"shade")
      c:line(a-1,top-5,a-1,top-3,"lilac")
      c:px(a-1,top-6,"bud")
    end
    if h%4==2 then c:fill(a,y,5,1,"foam") end
  end
end

local function ridge(x,y,w,h)
  for a=x,x+w-1,12 do
    local b=y-h+rand(a//12,y)%26
    for z=b,y-5,8 do
      c:fill(a,z,12,8,"joint")
      c:fill(a,z,12,7,rand(a,z)%4==1 and "face" or "slate")
      c:fill(a+rand(z,a)%4,z,1,7,"joint")
      c:fill(a+4,z,4,1,"pearl")
    end
    moss(a,b,13,22)
  end
  for j=0,w,5 do
    local a=x+j
    local top=y-8-rand(a,y)%21-round(13*math.cos(j*.17))
    for k=0,9 do
      local u,b=a+k-5,top+rand(a,k)%6
      c:line(u,y,u,b,"pine")
      c:line(u,b,u,b+rand(u,k)%8,"bluegreen")
      c:line(u,b,u+2,b-2,"moss")
      if k%3==1 then c:px(u+2,b-3,"lime") end
    end
  end
  islet(x+w//2,y,w//2+8)
end

-- The broken end frames the sun. The central 200 pixels stay open to the lake.
for _,x in ipairs({24,82,140,198,256,314,372}) do
  local y=91-(x//130)*10
  pier(x,y,147)
  if x<372 then span(x+29,y,23,x==140) end
  islet(x,150,20)
end
ridge(-10,164,92,112)
ridge(66,157,49,59)
ridge(289,157,60,44)
ridge(338,146,36,96)
for _,x in ipairs({642,708,774,840,906}) do
  pier(x,88,157)
  if x<906 then span(x+33,88,27,x==774) end
  islet(x,159,23)
end
ridge(616,148,87,68)
ridge(777,165,52,47)
ridge(822,172,78,105)
for _,v in ipairs({{392,115,19},{465,127,11},{549,120,14},{421,142,24},
                   {565,154,21},{487,166,19},{168,175,20},{760,182,32}}) do
  islet(table.unpack(v))
end
s:tag("Aqueduct",1,1)
s:duration(1,1000)
return s
