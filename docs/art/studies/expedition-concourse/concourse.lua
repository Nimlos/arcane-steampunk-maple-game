-- Central Station, west platform. Side elevation fixed at 640x360.
-- A full-size reinterpretation of Meridian's canopy and platform, lit
-- by the last sun. Reserve the pier at x352 for the separate trunk.
local curves=require("arcane.curves")
local palette={table.unpack((require("palette")))}
-- Study-local sunset on amber glass, enamel, brass and warm ashlar.
local ramps={
  pane={"BC654C","D87C51","E98B56","FCA656","FFBD60","FFCF72","FFDF8B","FFF1AD","FFFCD9"},
  steel={"19182F","252339","302947","474263","69607E","917186","B7867C"},
  stone={"44374F","564964","75607A","92728A","B4868F","CD9793","E9AD97","FFD8A5","FFF2BE"},
  violet={"381750","68298E","9D41E3","D06AFF","F4ABFF","FFE1FF"},
  road={"B77A96","DC8D96","F59897","FFA38B","FFBB91","FFD79F","FFE4AE","FFF4C7","FFFBDE"},
}
for _,k in ipairs({'pane','steel','stone','violet','road'}) do
  local ramp=ramps[k]
  for i,rgb in ipairs(ramp) do palette[#palette+1]={k..i,"#"..rgb} end
end
for _,p in ipairs({
  {"ink","#251935"},{"edge","#4A2636"},{"bronze","#813F2B"},{"copper","#B66330"},
  {"honey","#EA923D"},{"gold","#FFC45A"},{"cream","#FFE493"},{"sun","#FFFFDE"},
  {"navy","#243460"},{"blue","#4766A4"},{"sash","#543573"},{"fold","#3B285B"},
  {"ivy","#42503C"},{"olive","#747432"},{"leaf","#BBBD47"},{"bloom","#FFB9C9"},
  {"haze","#FFAA4620"},{"aura","#FFBB5C47"},{"glint","#FFF9D158"},
  {"mist","#E866FC30"},{"rose","#B4769A"},{"vista","#D78196"},
}) do palette[#palette+1]=p end
local s=px.sprite{w=640,h=360,palette=palette}
local c=s:layer("vault")
local sin,cos,pi=math.sin,math.cos,math.pi
local function int(x) return math.floor(x+.5) end
local function line(x,y,u,v,col)
  c:line(int(x),int(y),int(u),int(v),col)
end
local function disk(x,y,r,col)
  c:circle(int(x),int(y),r,col,true)
end
local function arc(x,y,rx,ry,lo,hi,col)
  local n=math.ceil(math.max(rx,ry)*math.abs(hi-lo))
  local a,b=x+rx*cos(lo),y+ry*sin(lo)
  for i=1,n do
    local t=lo+(hi-lo)*i/n
    local u,v=x+rx*cos(t),y+ry*sin(t)
    line(a,b,u,v,col)
    a,b=u,v
  end
end
local function bez(x,y,a,b,d,e,u,v,col)
  c:path(curves.cubic({x,y},{a,b},{d,e},{u,v}),col)
end
local function bead(x,y,r)
  disk(x,y,r+1,"edge")
  disk(x,y,r,"honey")
  disk(x,y,r-1,"gold")
  c:px(x,y-r,"sun")
end
local function trim(x,y,w,ramp)
  for i,v in ipairs(ramp) do c:fill(x,y+i-1,w,1,v) end
end
local function post(x,y,h,ramp)
  for i,v in ipairs(ramp) do c:fill(x+i-1,y,1,h,v) end
end
local narrow={"edge","gold","copper","edge"}
local wide={"edge","honey","cream","gold","copper","bronze","edge"}
local function collar(x,y,r)
  trim(x-r,y,r*2+1,narrow)
  c:fill(x-1,y+1,2,2,"cream")
end

local function hash(x,y)
  local v=(x*374761393+y*668265263+1447)&0xffffffff
  v=((v ~ (v >> 13))*1274126177)&0xffffffff
  return (v ~ (v >> 16))%65521
end
local steel={"ink","steel6","steel4","steel3","steel4","steel2","steel1"}
local function pick(k,n) return k..math.max(1,math.min(#ramps[k],int(n))) end
-- Spread the tips of the ginkgo blades around one stem.
local function fan(x,y,r)
  for i=-r,r do
    local h=int(r*(1.12-.38*math.abs(i)/r))+(i%3==0 and 1 or 0)
    line(x,y,x+i,y-h,i%3==1 and "copper" or "honey")
    c:px(x+i,y-h,"gold")
  end
  line(x,y,x,y-r,"gold")
end
local function spray(x,y,r)
  for _,d in ipairs({-1,1}) do
    for i=1,3 do
      local u=x+d*int(i*.25*r)
      local v=y-int(r*(1-i*.13))
      bez(x,y,x,y-int(.4*r),u-d*3,v,u,v,"copper")
      bez(x+d,y,x+d,y-int(.4*r),u-d*2,v,u,v-1,"gold")
      fan(u,v,int(.12*r))
    end
  end
  line(x,y,x,y-r,"honey")
  fan(x,y-r,int(.17*r))
end
local function pennant(x,y,r,h)
  post(x-r,y,h,{"bronze","gold"})
  c:fill(x-r+2,y,2*r-2,h,"fold")
  c:fill(x-r+4,y,2*r-7,h,"sash")
  c:fill(x+r-1,y,2,h,"honey")
  c:poly({{x-r,y+h},{x+r,y+h},{x,y+h+r}},"gold")
  c:poly({{x-r+2,y+h-1},{x+r-2,y+h-1},{x,y+h+r-4}},"fold")
  local v=y+h//2
  line(x,v,x,y+h,"gold")
  fan(x,v,int(.66*r))
  for _,d in ipairs({-1,1}) do
    local u=x+d*(r//2)
    bez(x,y+h-3,x,y+h-7,u,y+h-11,u,y+h-11,"honey")
    c:px(u,y+h-11,"cream")
    bead(x+d*(r+3),y-2,1)
  end
  trim(x-r-3,y-3,2*r+7,{"edge","gold","bronze"})
end

-- Two barrel vaults meet the main glazed span at iron valleys.
local function vault(x)
  if x<70 then return 43+51*(x/70)^1.55 end
  if x>493 then return 39+55*((640-x)/147)^1.7 end
  local t=(x-70)/423
  return 94-35*(4*t*(1-t))^.77+5*sin(2*pi*t)^2
end
local function girder(x)
  local z=math.abs(x-298)/230
  return math.min(vault(x)-3,25+65*z^2.9)
end
for x=0,639 do
  local b=int(vault(x))
  for y=0,b do
    local n=hash(x,y)
    local wave=sin(x*.07-y*.12)+.5*sin((x+y)*.19)
    local flame=math.max(0,1-math.abs(x-68-y*.4)/67)
    local tone=4+.65*wave+flame*3+1.6*math.cos((x-250)*.018+y*.12)
    if n%23==1 then tone=tone+1.8 end
    if (x+y//2)%19<=2 then tone=tone+1.1 end
    if n%39==3 then tone=tone-.8 end
    c:px(x,y,pick("pane",tone))
  end
end
-- Irregular flecks of sunset scatter along a few panes.
for i=0,120 do
  local x=hash(i,29)%638
  local y=hash(i,61)%int(vault(x)-10)
  line(x,y,x+i%4,y+i%5,i%4==0 and "glint" or "pane7")
  if i%7==1 then c:px(x+2,y,"pane9") end
end
-- Rolled glazing bars. Follow each reflected band around both vaults.
for _,p in ipairs({{0,70,6},{70,493,29},{493,640,10}}) do
  local a,b,n=table.unpack(p)
  for i=0,n do
    local u=a+int((b-a)*i/n)
    local d=int((2*i/n-1)*(n>12 and 26 or 20))
    local y=int(vault(u))
    for j=-1,i%7==0 and 2 or 0 do
      bez(u-d+j,-4,u-d//2+j,9,u+j,y//2,u+j,y,j==-1 and "edge" or "steel3")
    end
  end
end
for x=0,639 do
  local y=int(vault(x))
  for _,v in ipairs({.13,.37,.62,.86}) do
    trim(x,int(v*y),1,{"bronze","steel2"})
  end
  trim(x,y-7,1,{"steel2","steel4","steel2","steel3","steel5","steel2","steel1"})
  if x%13==2 then c:px(x,y-3,"gold") end
  if x>=70 and x<=493 then
    local h=int(girder(x))
    trim(x,h-5,1,{"steel2","steel5","steel3","steel2","steel3","steel4","steel3","steel2","steel1"})
    if x%18==2 then c:px(x,h,"honey") end
  end
end
for _,p in ipairs({{24,55,61},{178,34,152},{298,62,297},{417,35,442},{519,60,479}}) do
  local u,y,a=table.unpack(p)
  for j,col in ipairs(steel) do
    local d=j-4
    bez(u+d,y,u+d,21,a+d,3,a+d,-7,col)
  end
  collar(u,y-1,5)
end
-- Spandrels meet over tall riveted piers, with gilt botanical tracery.
for _,p in ipairs({{24,54},{70,92},{190,61},{412,64},{493,89},{519,57},{633,40}}) do
  local x,y=table.unpack(p)
  post(x-3,y,272-y,steel)
  if x==190 or x==412 then
    local t=int(girder(x))
    c:poly({{x-47,t+11},{x,t-3},{x+47,t+5},{x,y+36}},"steel3")
    for j=-3,3 do
      line(x+j*9,t+5,x+j*4,y-5,j%2==0 and "steel2" or "steel4")
    end
    for _,d in ipairs({-1,1}) do
      for j=0,4 do
        bez(x+d*j,y+36,x+d*6,y+4,x+d*22,t+10+j,x+d*52,t+3+j,steel[j+1])
      end
      -- A second open arch hangs below the solid brace.
      local u=x+d*(x==190 and d==-1 and 61 or 65)
      local v=int(vault(u))-2
      for j=0,2 do
        bez(x,y+58+j,x+d*7,y+20+j,x+d*32,v+3+j,u,v+j,steel[j+1])
      end
      for i=1,5 do
        local q=x+d*(5+i*7)
        local m=y+41-int(i*13.9-i*i*1.38)
        line(q,m+3,q,m-2,"copper")
        fan(q,m-1,3)
      end
    end
    spray(x,y+18,31)
    for _,v in ipairs({y+31,118,133,146,224,233,260,266}) do collar(x,v,5) end
    for v=158,217,14 do c:px(x,v,"honey") end
    post(x-5,238,24,{"steel2","steel6","steel4","steel2","steel3","steel4","steel3","steel2","steel4","steel3","ink"})
  else
    for _,v in ipairs({y+3,y+22,y+54,179,241,266}) do collar(x,v,5) end
  end
end
for _,p in ipairs({{24,70,111},{70,190,126},{412,493,106},{493,519,117},{519,633,89}}) do
  local a,b,y=table.unpack(p)
  local r=(b-a)//2
  for j=0,4 do
    arc(a+r,y,r,int(.7*r)+j,pi,2*pi,steel[j+1])
  end
end
pennant(173,143,7,33)
pennant(428,143,7,33)

-- Chains, enamelled caps and ribbed milk glass lamps.
local light=s:layer("lamplight")
c=s:layer("lamps")
local function lamp(x,y,top,r)
  disk(x,y,r+2,"edge")
  disk(x,y,r+1,"honey")
  disk(x,y,r,"cream")
  disk(x-1,y,r-2,"sun")
  light:circle(x,y,r*3,"haze",true)
  light:circle(x,y,r*2,"aura",true)
  line(x,top,x,y-r,"ink")
  for v=top,y-r-4,5 do bead(x,v,1) end
  for _,d in ipairs({-1,1}) do
    bez(x+d*2,y+r,x+d*(r-1),y+1,x+d*(r-2),y-r,x+d*4,y-r,"bronze")
  end
  line(x,y-r,x,y+r,"gold")
  c:poly({{x-r-2,y-r+2},{x,y-r-6},{x+r+2,y-r+2}},"edge")
  line(x-r,y-r+1,x,y-r-5,"honey")
  collar(x,y-r,r+2)
  collar(x,y+r-1,r-2)
  bead(x,y+r+4,1)
end
lamp(127,98,70,7)
lamp(298,93,53,8)
lamp(442,139,92,6)
for _,x in ipairs({171,189,402,419,523,617}) do
  local y=int(girder(x))+5
  c:px(x,y,"cream")
end

-- Railing top passes behind the suspended case. The handrail has no
-- finial or full-height support in the hover zone.
c=s:layer("platform")
trim(190,237,304,{"honey","steel2","steel4","steel1"})
trim(190,263,304,{"steel2","steel4","steel3","stone5","stone3","stone2","stone2","stone1","steel3"})
for x=190,483,12 do
  if x<320 or x>383 then
    line(x,240,x,263,"steel2")
    for _,d in ipairs({-1,1}) do
      bez(x,249,x,243,x+d*3,242,x+d*6,241,"steel3")
      line(x,258,x+d*5,263,"steel3")
    end
    if x%24==10 then fan(x,248,3) end
  else
    -- Low grille beneath the case. No tall picket behind the trunk.
    arc(x,263,6,6,pi,2*pi,"steel4")
  end
end
for _,x in ipairs({202,226,257,300,390,446,481}) do
  post(x-2,235,31,{"steel1","steel5","steel3","steel2","ink"})
  bead(x,233,2)
  collar(x,237,3)
  collar(x,261,3)
end

-- Reflective slabs above a darker arcade of fluted supporting columns.
c:fill(0,272,640,88,"steel2")
for j=0,2 do
  local y=272+4*j
  for x=-11*j,639,23 do
    local n=hash(x,y)
    local sun=math.max(0,3-math.abs(576-x)/27)
    local k=5-j+n%3+sun
    c:fill(x,y,22,4,pick("stone",k))
    c:fill(x,y,22,1,pick("stone",k+1))
    c:fill(x+2+n%9,y+1,3+n%6,1,pick("stone",k+.9))
  end
end
trim(0,272,640,{"cream"})
trim(0,284,640,{"stone6","stone3","stone2","stone2","stone2","stone1","steel2","honey","bronze","edge","steel1","steel2"})
for x=0,639,19 do
  line(x,284,x,289,"steel2")
  line(x+1,284,x+1,287,"stone4")
  line(x+1,291,x+6,291,"cream")
  c:px(x+7,287,"stone3")
end
for x=-35,660,86 do
  c:fill(x-40,334,81,26,"steel3")
  c:ellipse(x,335,40,37,"steel3",true)
  for j=0,28 do
    local h=hash(x,j)
    local u,v=x-26+h%49,322+(h//128)%36
    if v>=334 or math.abs(u-x)<14 then
      c:fill(u,v,1+h%7,1+h%4,h%4==0 and "steel4" or "steel2")
    end
  end
  for j=0,10 do
    arc(x,335,40-j,37-j,pi,2*pi,({"honey","steel1","steel4","steel3","steel2","steel2","steel2","steel2","steel2","steel1","steel4"})[j+1])
  end
  for j=0,12 do
    local t=pi*j/12
    line(x+32*cos(t),335-29*sin(t),x+37*cos(t),335-34*sin(t),"steel1")
  end
  arc(x,341,29,25,pi,2*pi,"steel1")
  arc(x,341,22,18,pi,2*pi,"steel1")
  for i=0,7 do
    local t=i*pi/7
    line(x+22*cos(t),341-18*sin(t),x+29*cos(t),341-25*sin(t),"steel1")
  end
  for _,d in ipairs({-1,1}) do
    post(x+29*d-1,334,26,{"steel1","steel4","steel2"})
    post(x+40*d-2,334,26,{"steel1","steel4","steel3","steel2","steel1"})
  end
  local u=x+43
  post(u-3,319,41,steel)
  spray(u,320,18)
  collar(u,320,4)
  collar(u,329,5)
end
-- The brass lift stack is fed from above through transparent joints.
c=s:layer("lift")
local pipe={"edge","honey","cream","copper","bronze","edge","ink"}
local fluid={"edge","violet3","violet6","violet2","violet1","violet2","violet3","ink"}
post(455,122,145,fluid)
for j,col in ipairs(pipe) do
  bez(458+j-4,125,458+j-4,110,453,109+j-4,442,109+j-4,col)
end
trim(414,105,30,fluid)
post(439,56,57,pipe)
collar(442,62,5)
post(436,105,11,wide)
for y=132,228,27 do collar(458,y,5) end
for j,col in ipairs(pipe) do
  arc(490,111,12+j,12+j,pi,1.51*pi,col)
end
post(471,110,156,pipe)
trim(489,92,18,pipe)
for _,y in ipairs({109,118,125,167,175}) do collar(474,y,5) end
local function vessel(x,y,r,h,glass)
  disk(x,y,r+1,"ink")
  disk(x,y,r,"steel3")
  c:fill(x-r-1,y,2*r+3,h,"ink")
  for i=-r+1,r-1 do
    local k=math.abs(i+int(.38*r))
    local z=math.max(1,4-k*.4)
    local col=glass and pick("violet",z) or pick("steel",z+1)
    if i==-r+3 or i==r-2 then col=glass and "violet5" or "steel6" end
    line(x+i,y,x+i,y+h,col)
  end
  if glass then
    c:ellipse(x,y+3,r-1,2,"violet4",true)
    line(x-r+2,y+2,x+1,y+2,"violet6")
    for j=1,16 do
      c:px(x-r+2+j*13%(2*r-4),y+5+j*7%(h-6),j%3==0 and "sun" or "violet5")
    end
    line(x-r+2,y+7,x-r+2,y+18,"violet6")
  end
  collar(x,y-3,r+2)
  collar(x,y+h-2,r+2)
  arc(x,y-1,r-2,r-2,pi*1.04,pi*1.45,"gold")
end
vessel(475,140,9,23,true)
vessel(477,198,13,72,false)
light:circle(475,151,18,"mist",true)
light:circle(475,151,13,"mist",true)
line(472,203,472,266,"violet2")
line(473,203,473,266,"violet3")
for j=0,9 do c:px(471+j%4,207+j*6,"violet5") end
for j,col in ipairs(pipe) do
  local h=j-4
  bez(458+h,202,458+h,183,460,181+h,473,181+h,col)
end
collar(458,196,5)
collar(458,215,5)
collar(477,226,14)
collar(477,242,14)
post(451,236,36,pipe)
post(447,254,15,wide)
c:fill(448,267,17,5,"steel3")
collar(456,267,9)
local function wheel(x,y)
  disk(x,y,13,"edge")
  disk(x,y,12,"gold")
  disk(x,y,11,"bronze")
  disk(x,y,9,"violet1")
  for j=0,7 do
    local t=j*pi/4
    line(x,y,x+10*cos(t),y+10*sin(t),"honey")
  end
  bead(x,y,3)
end
wheel(452,235)

-- Stone gate to Founders' Plaza. The distant street and soft reflections
-- are framed by the opening, with no object in its central 48x64 passage.
c=s:layer("arch")
local function masonry(x,y,w,h,level)
  local k=pick("stone",level)
  c:fill(x,y,w,h,pick("stone",level-1.6))
  c:fill(x+1,y,w-1,h-1,k)
  line(x+1,y,x+w-2,y,pick("stone",level+.7))
  line(x+1,y,x+1,y+h-3,pick("stone",level+.9))
  local n=hash(x,y)
  line(x+n%4+3,y+3,x+n%4+6,y+3,pick("stone",level+.4))
end
for j=0,23 do
  local y=80+j*8
  local a=math.max(500,538-j*6)
  for x=a,639,17 do
    local light=2+2*j/23+math.max(0,2.1-math.abs(576-x)/38)
    masonry(x,y,17,8,light+hash(x,y)%3*.51)
  end
end
for y=120,271 do
  local half=y<158 and int(math.sqrt(38^2-(158-y)^2)) or 38
  local shade=y<240 and 3+(y-120)/36 or 6+(y-240)/11
  line(576-half,y,576+half,y,pick("road",shade))
end
-- High sunlit banks of cloud and cypresses beyond the station.
for j=0,43 do
  local x=541+j*17%69
  local y=150+j*11%41
  line(x,y,math.min(611,x+2+j%9),y,pick("road",5+j%3))
end
-- Distant houses, a bridge and a stepped line of road bricks. The
-- shapes fade towards the lamp-lit portion of the passage at y208.
for _,p in ipairs({{548,181,8},{558,191,9},{565,187,6},{573,194,5},{581,186,7},{592,181,10},{605,173,9}}) do
  local x,y,w=table.unpack(p)
  c:fill(x-w//2,y,w,212-y,"vista")
  c:poly({{x-w//2-1,y},{x,y-w},{x+w//2+1,y}},"rose")
  line(x,y-w-4,x,y-w+2,"rose")
  for i=y+2,203,5 do
    c:fill(x-1,i,2,2,"road6")
    if w>=8 then c:fill(x+2,i,1,2,"road5") end
  end
end
trim(541,203,71,{"road7","rose","vista","road5","road5","road5","road5","road5","road5"})
for x=548,604,14 do
  arc(x,211,6,6,pi,2*pi,"rose")
  arc(x,211,5,5,pi,2*pi,"road7")
end
for _,d in ipairs({-1,1}) do
  for i=0,4 do
    local x=576+d*(26+i*2)
    local y=195-i*7+i%2*13
    c:ellipse(x,y+18,3,18,"olive",true)
    c:ellipse(x-1,y+17,2,16,"leaf",true)
  end
  for i=0,2 do
    local x=576+d*(27+i*4)
    local y=222-i*9
    line(x,y,x,245,"stone2")
    line(x+1,y+2,x+1,245,"honey")
    line(x-1,244,x+2,244,"stone2")
    disk(x,y,3,"stone2")
    disk(x,y,2,"honey")
    c:px(x,y,"sun")
  end
end
for y=242,270,5 do
  local dx=(y%2)*7
  line(541,y,612,y,"road7")
  for x=545+dx,610,13 do
    line(x,y+1,x,y+4,"road7")
    line(x+1,y+1,x+6,y+1,"road9")
  end
end
for i=0,33 do
  local x=540+i*29%64
  local y=246+i*17%25
  line(x,y,x+2+i%8,y,i%3==0 and "sun" or "road6")
end
local mould={"sun","cream","honey","stone6","stone5","stone4","stone3","stone2","stone6",
             "stone7","stone5","stone5","stone5","stone4","stone3","stone6","stone7","stone2"}
for j,col in ipairs(mould) do
  local r=j+35
  arc(576,158,r,r,pi,2*pi,col)
  for _,d in ipairs({-1,1}) do line(576+d*r,158,576+d*r,271,col) end
end
for j=0,22 do
  local t=pi*j/22
  line(576+45*cos(t),158-45*sin(t),576+50*cos(t),158-50*sin(t),"stone3")
end
for _,x in ipairs({508,532,620,640}) do
  local y=(x==508 or x==640) and 81 or 154
  c:fill(x-8,y,17,272-y,"stone4")
  post(x-7,y,272-y,{"stone7","stone8","stone6","stone7","stone6","stone6","stone6",
                     "stone5","stone5","stone5","stone5","stone5","stone4","stone4","stone3"})
  for v=y+24,257,17 do line(x-7,v,x+6,v,"stone5") end
  for _,v in ipairs({y,y+8,y+13,261}) do
    trim(x-9,v,19,{"stone3","stone8","stone6","stone5","stone3"})
  end
end
for _,x in ipairs({521,631}) do lamp(x,177,163,5) end
local function flowers(x,y,r)
  for i=1,r*3 do
    local dx=hash(i,x)%(r*2)-r
    local h=y-hash(i,y)%r
    line(x+dx,y,x+dx,h,i%2==0 and "ivy" or "olive")
    if i%4==0 then line(x+dx,y,x+dx+2,y+4,"leaf") end
    line(x+dx,h,x+dx+2,h-2,"leaf")
    if i%2==1 then
      disk(x+dx,h,2,i%3==0 and "violet5" or "violet3")
      c:px(x+dx-1,h,"bloom")
      c:px(x+dx,h-1,"violet6")
    end
  end
end
for _,x in ipairs({521,631}) do
  masonry(x-7,252,15,20,5)
  disk(x,241,8,"bronze")
  disk(x-2,242,5,"honey")
  post(x-3,246,7,wide)
  collar(x,250,6)
  collar(x,239,10)
  flowers(x,238,11)
end
for _,d in ipairs({-1,1}) do
  for j=0,4 do
    local x=576+d*(27+j*7)
    local y=85+j*j*2
    bez(x,y,x+d*8,y+5,x-3,y+10,x+1,y+18,"ivy")
    flowers(x,y+1,7)
  end
end
for _,d in ipairs({-1,1}) do
  local x=576+d*16
  line(x,60,x,97,"edge")
  line(x+1,60,x+1,97,"honey")
  for j=64,97,11 do bead(x,j,1) end
end
spray(576,61,13)
pennant(576,62,13,48)
-- Shipping boxes by the steward's desk.
c=s:layer("luggage")
local function crate(x,y,w,h)
  c:fill(x,y,w,h,"leather_d")
  c:fill(x+2,y+2,w-4,h-4,"leather")
  for i=4,w-2,5 do line(x+i,y+2,x+i,y+h-3,"hair") end
  for i=0,2 do
    line(x+1,y+1+i,x+w-2,y+h-4+i,({"leather_d","leather_l","leather"})[i+1])
  end
  line(x,y,x+w-1,y,"skin")
  line(x+1,y+1,x+1,y+h-2,"leather_l")
  for _,u in ipairs({x+1,x+w-3}) do
    c:fill(u,y+1,2,2,"brass")
    c:px(u,y+1,"cream")
    c:px(u,y+h-2,"brass")
  end
end
crate(201,254,26,18)
crate(227,259,16,13)
c:rect(209,243,9,6,"ink")
c:fill(204,246,19,9,"ink")
c:fill(205,247,17,7,"leather")
line(205,249,221,249,"hair")
line(205,247,221,247,"skin")
for _,u in ipairs({208,217}) do line(u,246,u,253,"brass") end
c:px(213,249,"gold")

return s
