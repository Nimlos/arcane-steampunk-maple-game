-- Central Station, west windows. Warm light falls from the left across
-- the aqueducts. The clock stands above the gardens, beyond the koi lane.
local p={table.unpack((require("palette")))}
local colours={
  pearl="ffffcf", gilt="ffdf98", melon="ffc592", peach="feb09a", petal="ffa6ad",
  rose="d884ab", grape="9a73aa", iris="78649e", dusk="66558b", port="514978",
  belfry="514580", roof="574788", pane="9f7cc1", duskpink="bf85ad", tracery="f0a895",
  shade="78619c", brick="bb7899", sunset="f99989", face="ffcc9e", glass="ffeab1",
  hedge="58538b", shoot="947991", newleaf="de978f", vapour="ffddd0",
  lilac="c597bc", foam="eeb6c5", lilac2="ac87b6", vapour2="ffefc7"
}
for k,v in pairs(colours) do p[#p+1]={k,"#"..v} end
local function mix(a,b,t)
  local function at(i) return math.floor(a[i]+(b[i]-a[i])*t+.5) end
  return {at(1),at(2),at(3)}
end
for j=0,64 do
  local a=mix({164,103,179},{255,161,154},math.min(1,j/49))
  if j>49 then a=mix(a,{242,180,185},(j-49)/15) end
  for i=0,15 do
    local b=mix(a,{255,226,140},i/15)
    p[#p+1]={"light"..(16*j+i),string.format("#%02x%02x%02x",table.unpack(b))}
  end
end
local s=px.sprite{w=640,h=360,palette=p}
local c=s:cel("valley",1)
local round=function(x) return math.floor(x+.5) end
local function hash(x,y)
  local n=(x*23884129+y*88431237+45)&0xffffffff
  n=((n ~ (n>>13))*1274126177)&0xffffffff
  return (n ~ (n>>16))%65521
end
local function rect(x,y,w,h,k) c:fill(x,y,w,h,k) end
local function oval(x,y,w,h,k) c:ellipse(x,y,w,h,k,true) end
local function h(x,y,w,k) rect(x,y,w,1,k) end
local function v(x,y,n,k) rect(x,y,1,n,k) end
for y=0,359 do
  local j=math.min(64,y//3)
  h(0,y,640,"light"..(16*j))
  for x=0,264 do
    local d=math.sqrt((x-107)^2+(y-122)^2)
    local i=round(15*math.max(0,1-d/153)^3)
    if i>0 then c:px(x,y,"light"..(16*j+i)) end
  end
end
oval(107,122,10,10,"pearl")
-- Blown cloud streamers, gold between the foothills and the sun.
for _,a in ipairs({{84,107,61},{132,119,51},{56,136,68},{145,139,61},
  {210,110,43},{280,96,59},{318,115,48},{388,126,37},{459,88,83},
  {578,144,75},{558,122,42},{199,149,102},{330,144,68},{60,87,41}}) do
  for i=-a[3],a[3],2 do
    local x=a[1]+i
    local q=hash(x,a[2])
    local y=a[2]-i//7+round(math.sin(x*.15))+q%2
    local height=round((1-(i/a[3])^2)*(2+q%3+math.sin(x*.5)+math.cos(x*.17)))
    local col=x<190 and "melon" or "peach"
    if height>1 and (math.abs(x-107)>13 or y<111 or y>134) then
      rect(x,y-height,3,height,col)
      if q%5<2 then h(x-1,y-height,4,x<190 and "gilt" or "melon") end
      if q%7<2 then h(x-1,y+1,4,col) end
    elseif q%3==0 then h(x,y,4,col) end
  end
end
h(83,124,39,"gilt"); h(102,128,26,"gilt"); h(91,130,21,"melon")
for i,col in ipairs({"lilac","grape","iris"}) do
  for x=0,639 do
    local u=x+32*i
    local y=round(142+i*9+math.sin(u*.031)*4+math.abs(math.sin(u*.068))*8+math.sin(u*.24)+hash(x,i)%3)
    rect(x,y,1,282-y,col)
    if hash(x,i)%7<3 then c:line(x,y,x-5,y+4,i==1 and "foam" or i==2 and "lilac" or "grape") end
  end
end
-- Narrow arched spans seen through three separate cuts in the valley.
local function arches(x,y,n,w)
  for i=1,n do
    local a=x+(i-1)*w
    rect(a,y,3,44,"dusk")
    v(a,y+4,33,"grape")
    for j=0,w-1 do
      local r=w/2
      local d=round(r-math.sqrt(r*r-(j-r)^2))
      v(a+j,y,4+d,"shade"); c:px(a+j,y+3+d,"dusk")
    end
    h(a,y,w,"tracery"); h(a,y+2,w,"grape")
    rect(a-1,y-2,4,3,"grape"); h(a-1,y-2,3,"melon")
  end
end
arches(72,178,9,21); arches(237,192,9,19); arches(366,158,13,13)
local function house(x,y,w,t,k)
  local q=hash(x,y)
  rect(x,y,w,t,"shade")
  rect(x,y,w//2,t,k)
  v(x,y,t,"tracery")
  for i=1,w-2,3 do
    for j=2,t-2,5 do
      v(x+i,y+j,2,hash(i,j+q)%3==0 and "glass" or i>w//2 and "dusk" or "iris")
    end
  end
  rect(x-1,y-2,w+2,2,"roof"); h(x-1,y,w+1,"tracery")
  if q%2==1 then
    v(x+2,y-5,3,"shade"); c:px(x+2,y-5,"gilt")
    h(x,y-2,w//2,"rose")
  end
end
local function spire(x,y,r,t)
  rect(x-r,y,r*2+1,t,"dusk"); rect(x-r,y,r,t,"brick")
  v(x-r,y,t,"face"); v(x+1,y+2,t-2,"roof")
  for j=2,t-2,7 do v(x-1,y+j,3,"gilt") end
  c:poly({{x-r,y},{x,y-3*r},{x+r,y}},"roof")
  c:line(x-r,y,x,y-3*r,"tracery")
  h(x-r-1,y,r*2+3,"tracery"); v(x,y-3*r-3,3,"melon")
end
for _,a in ipairs({{110,178,100},{229,192,78},{313,159,108},{400,192,130}}) do
  for i=0,a[3],10 do
    local x=a[1]+i; local t=3+hash(x,9)%8
    if hash(x,12)%4==0 then spire(x,a[2]-t,2,t)
    else house(x,a[2]-t,9,t,"duskpink") end
  end
end
-- Clock, lantern and paired flying buttresses.
spire(356,99,4,31)
for d=-1,1,2 do
  spire(356+11*d,114,2,76); spire(356+23*d,141,3,49)
  spire(356+34*d,150,2,42)
  for j=0,2 do
    local x=356+(15+5*j)*d
    rect(x-2,145-j*2,5,44,"belfry")
    v(x-2,145-j*2,32,"tracery"); v(x,151,15,"brick")
    h(x-2,146-j*2,5,"melon")
  end
end
rect(346,110,21,76,"belfry")
for i=-9,9,3 do spire(356+i,105+math.abs(i),1,9) end
for x=346,366,18 do
  rect(x,113,3,68,"shade"); v(x,113,66,"face")
  h(x-1,135,5,"melon")
end
for i=0,3 do
  local t=140+i*2
  rect(350+i,t,13-2*i,182-t,({"brick","dusk","tracery","roof"})[i+1])
end
for x=354,358,2 do v(x,151,26,"gilt") end
h(353,158,7,"shade"); h(353,169,7,"shade")
for j,k in ipairs({"roof","tracery","dusk","gilt","glass"}) do oval(356,125,11-j,11-j,k) end
for i=1,12 do
  local a=i*math.pi/6
  c:px(356+round(6*math.cos(a)),125+round(6*math.sin(a)),"brick")
end
c:line(353,123,356,125,"roof"); c:line(356,125,360,121,"roof")
v(356,125,2,"roof")
local function garden(x,y,r)
  for i=-r,r,2 do
    local q=hash(x+i,y)
    local b=y-round((1-(i/r)^2)*5)-q%4
    oval(x+i,b,3,4,"hedge")
    h(x+i-2,b-3,3,"shoot")
    if q%3==0 then h(x+i-2,b-4,2,"newleaf") end
  end
end
for tier=1,3 do
  for x=0,637,10 do
    local y=round(188+tier*17+10*math.cos((x-199)*.026)-22*math.exp(-((x-360)^2)/1800))
    rect(x,y,10,285-y,"grape")
    local q=hash(x,tier)
    if q%4==0 then house(x,y-6-q%6,10,9+q%6,"duskpink")
    else garden(x,y+1,7) end
  end
end
-- The glasshouse catches the last horizontal band of sunshine.
for x=285,384,13 do
  local y=213-(x-285)//3
  house(x,y,13,19,"brick"); h(x,y-1,14,"gilt")
  garden(x+4,y+19,7)
end
house(374,184,39,26,"brick")
for x=375,410,5 do
  rect(x,189,4,15,"roof"); v(x+1,191,10,"glass"); v(x+2,190,11,"gilt")
end
for j=-18,18 do
  local y=184-round(16*math.sqrt(1-(j/18)^2))
  v(393+j,y,185-y,j<0 and "glass" or "lilac")
  c:px(393+j,y,"melon")
  for i=172,184,5 do if i>=y then c:px(393+j,i,"roof") end end
end
for j=-18,18,6 do c:line(393+j//2,170,393+j,184,"shade") end
h(373,184,41,"face"); h(387,168,12,"gilt"); v(393,162,6,"melon")
for x=366,441,14 do garden(x,212+hash(x,7)%6,8) end
-- Pale mist in the ravine, then steam curling around the carriage steps.
for y=224,279 do
  for x=0,639 do
    local n=hash(x//5,y//2)%4+round(2*math.cos(x*.07))
    if y>234+n then c:px(x,y,y>245+n and "lilac" or "lilac2") end
  end
end
for _,a in ipairs({{67,129,15},{88,143,11},{105,155,8},{109,209,14},
  {128,223,13},{108,239,14},{145,245,12},{123,258,16},{160,259,10},{177,266,7}}) do
  for i=0,27 do
    local n=hash(a[1],i)
    local r=2+n%a[3]
    local x=a[1]+round(math.cos(i*2.4)*r)
    local y=a[2]+round(math.sin(i*2.4)*r*.75)
    local w=round(a[3]*.35)+n%3
    oval(x,y,w+1,w,"foam")
    oval(x-1,y-1,w,w-1,"vapour")
    h(x-2,y-w,w,"vapour2")
  end
end
s:duration(1,1000); s:tag("Evening",1,1)
return s
