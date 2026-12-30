-- Kilnback, N14 Basalt shore. A basking lizard with hinged basalt scutes.
-- 104 × 84 side study. Ground (52,72). Advance 4 px/pose in both gaits.
-- Plate Roll hits at 700 ms. Travel, steam and grit belong to the host.
local palette = require("palette")
for _,sw in ipairs({
  {"coal","#242036"},{"basalt","#35344e"},{"slate","#4c5269"},
  {"facet","#777d8e"},{"edge","#c2b9ae"},{"wine","#69283a"},
  {"red","#c03829"},{"ember","#f86425"},{"apricot","#ffad41"},
  {"gold","#ffda61"},{"sun","#fff7c0"},{"deep","#134054"},
  {"kelp","#146571"},{"tide","#1b9897"},{"foam","#48d3ba"},{"salt","#b4ffce"}
}) do palette[#palette+1]=sw end
local s=px.sprite{w=104,h=84,palette=palette}
local ink="outline"
local function round(x) return math.floor(x+.5) end
local c,ox,oy,cos,sin
local function origin(x,y,angle)
  ox,oy=x,y
  cos,sin=math.cos(angle or 0),math.sin(angle or 0)
end
local function points(...)
  local a,out={...},{}
  for i=1,#a,2 do
    local x,y=a[i],a[i+1]
    out[#out+1]={round(ox+x*cos-y*sin),round(oy+x*sin+y*cos)}
  end
  return out
end
local function p(col,...) c:poly(points(...),col) end
local function l(col,...) c:path(points(...),col) end
local function e(col,x,y,w,h)
  local q=points(x,y)[1]
  c:ellipse(q[1],q[2],w,h,col,true)
end

-- Each scute has a broad broken crown, a cold blue cleavage face and
-- one molten seam. Lifting exposes a fan of hot membrane at its root.
local function plate(x,y,angle,h,w,heat)
  origin(x,y,angle)
  local t=-h
  p(ink,-w,1, -w-1,t+5, -w+3,t, w-2,t+1, w+1,t+6, w,0, 0,4)
  p("coal",-w+1,0, -w,t+5, -w+3,t+1, w-2,t+2, w,t+6, w-1,-1, 0,3)
  p("basalt",-w,t+5,-w+3,t+1,w-2,t+2,2,-5,-w+3,-2)
  p("slate",-w,t+5,-w+3,t+1,0,t+2,-w+3,t+6,-w+2,-5)
  p("facet",-w,t+5,-w+3,t+1,w-2,t+2,0,t+4,-w+3,t+4)
  l("edge",-w,t+5,-w+3,t+1,0,t+1)
  l("slate",w-2,t+2,w,t+6,w-1,t+8)
  if h>=15 then
    p("coal",w-1,t+6,w-2,t+11,0,-6,2,t+9)
    l("slate",-w+3,t+7,-w+6,t+5,-1,t+5)
    l("facet",-w+4,t+6,-w+3,t+7)
    l("basalt",2,-4,4,-6)
    if h>=21 then
      l(ink,w-3,t+2,w-5,t+6,w-4,t+8,w-8,t+12)
      l("slate",w-2,t+2,w-4,t+6)
      l("red",-w+2,-9,-w+6,-11,-w+6,-13)
      l("ember",-w+2,-9,-w+4,-10)
    end
  end
  local a=math.min(-3,t+7)
  p("wine",-w+1,a,-w+4,a+3,-w+3,-5,2,-3,w-1,-6,w-1,0,0,3,-w+2,0)
  l("ember",-w+1,a,-w+3,a+3,-w+2,-4,-1,0,3,-1,w-1,-5)
  l("apricot",-w+2,-4,-1,0,2,-1)
  if heat>0 then
    p("ember",-w+1,-4-heat,-1,-heat,w,-6-heat,w+1,-1,1,3,-w,0)
    l("gold",-w+1,-3-heat,0,-heat,w,-5-heat)
    l("sun",0,-heat,3,-2-heat)
  end
end

local function head(x,y,tilt,shut)
  origin(x,y,tilt)
  -- A blunt gecko muzzle. Two swept cheek spurs shelter the ear.
  p(ink,-9,-5,-5,-10,2,-11,8,-9,12,-4,18,-2,20,1,19,6,13,10,3,11,-8,8,-13,4)
  p("kelp",-10,-4,-4,-9,3,-10,8,-8,12,-3,18,-1,19,2,16,6,3,9,-10,6)
  p("tide",-3,-9,3,-10,8,-8,12,-3,17,-1,19,1,11,0,5,-4)
  p("deep",-10,-3,2,-4,12,2,18,2,16,6,1,10,-10,6)
  p("red",-9,3,4,5,18,3,18,6,12,9,3,10,-6,8)
  p("apricot",-5,5,6,5,18,3,17,6,10,8,2,8)
  l("sun",4,6,12,6,17,4)
  l(ink,-4,2,2,5,11,5,18,3,19,2)
  l(ink,14,0,16,0,15,1)
  l("foam",11,-3,16,-1)
  l("salt",12,-3,14,-2)
  p(ink,-5,-9,-16,-11,-12,-4,-8,-2,-16,-2,-10,5,-3,6,2,1)
  p("red",-5,-8,-14,-10,-10,-4,-1,0,-13,-1,-9,4,-4,5,1,1)
  p("ember",-13,-9,-6,-8,-3,-5,-8,-5)
  l("apricot",-13,-9,-8,-8,-5,-6)
  p("ember",-12,0,-5,1,-3,3,-8,3)
  l("gold",-12,-1,-9,0,-6,0)
  p("coal",-8,-4,-3,-6,1,-3,0,2,-6,3)
  l("tide",-7,-3,-4,-5,-2,-5)
  l("foam",-7,0,-5,-1)
  l("foam",-5,1,-4,1)
  e(ink,3,-2,6,6)
  if shut then
    e("kelp",3,-2,5,5)
    l(ink,-1,-3,3,-1,8,-3)
    l("foam",0,-1,3,0,6,-1)
  else
    e("ember",3,-2,5,5)
    e("gold",3,-1,4,4)
    e(ink,4,-2,2,4)
    e("sun",2,-4,1,1)
    l("sun",5,0,5,1)
  end
  p("basalt",-8,-7,-5,-11,1,-12,7,-10,11,-5,7,-6,2,-7,-3,-7)
  p("slate",-8,-7,-5,-11,1,-12,6,-10,-2,-9)
  l("facet",-7,-9,-5,-11,1,-12)
  l("edge",-5,-11,-2,-12)
  l("foam",-4,-6,0,-8,6,-7,9,-5)
  l("salt",-3,-7,0,-8,2,-8)
end

local function leg(x,y,foot,bottom,front,near)
  origin(x,y)
  local f,b=foot-x,bottom-y
  local k=round(f*.35)+(front and -5 or 5)
  local mid=round(b*.52)
  local a,m,h="coal","deep","kelp"
  if near then a,m,h="deep","kelp","tide" end
  p(ink,k-5,mid+1,-6,-2,0,-5,5,-3,k+5,mid,f+3,b-4,f-3,b)
  p(a,k-4,mid,-5,-2,0,-4,4,-2,k+4,mid,f+2,b-3,f-2,b-1)
  e(ink,k,mid,6,5)
  e(m,k,mid,5,4)
  p(m,-5,-1,-2,-4,4,-2,k+4,mid,k-4,mid)
  p(h,-4,-2,-1,-4,1,-2,k-1,mid-2,k-4,mid)
  p(a,k-3,mid+3,k+4,mid,k+4,mid+1,f+3,b-2,f-2,b-1)
  l(h,k-3,mid+2,f-2,b-1)
  p(ink,f-4,b-2,f,b-5,f+6,b-4,f+10,b,f-4,b)
  p(h,f-3,b-2,f,b-4,f+5,b-3,f+9,b,f-3,b)
  for i=0,6,3 do
    l(a,f+i-1,b-2,f+i+1,b)
    if near then l("foam",f+i,b-2,f+i+2,b) end
  end
  if near then
    l("foam",-4,-2,-2,-4,1,-4)
    l("salt",-3,-3,-2,-4)
    l("foam",k-4,mid-1,k-2,mid-2)
    l("apricot",k+1,mid-2,k+2,mid-1)
    l("kelp",-2,-1,-1,0,1,-1)
    l("foam",0,1,1,1)
    l("salt",f-2,b-2,f,b-3,f+2,b-3)
  end
end

local function draw(k)
  local x,y=k.x or 0,k.y or 0
  local tuck=k.tuck or 0
  local heat=k.heat or 0
  local function foot(front,near)
    local f=front and 66 or 33
    local shift=near and (front and -2 or -8) or 8
    local lift=0
    if k.step then
      local phase=(k.step-1+(front==near and 0 or 4))%8+1
      -- Four planted poses. The rear ankle trails before clearing the floor.
      shift=({6,2,-2,-6,-8,-4,2,7})[phase]+(near and -2 or 3)
      lift=({0,0,0,0,2,5,6,3})[phase]
    end
    local spread=(front and 1 or -1)*((k.splay or 0)-tuck)
    leg(f+x+(near and 0 or 4),52+y,f+shift+spread,70-lift,front,near)
  end
  foot(false,false)
  foot(true,false)
  origin(x,y)
  local tx=math.max(4,4-x)+tuck
  local ty=44+(k.tail or 0)
  local tip=tx+5
  p("coal",40,42,23,48,15,49,tip,ty+3,tx,ty,tx+2,ty+8,15,59,25,62,43,60)
  p("red",tx+2,ty+7,17,56,29,57,38,53,35,60,24,61,15,58)
  p("ember",tx+1,ty+4,tip+3,ty+8,20,55,33,54,24,59,17,58)
  l("gold",15,56,21,57,25,56)
  p("slate",tx,ty,tip+1,ty+3,16,52,tip+1,ty+6)
  l("facet",tx,ty,tip,ty+3)
  p("wine",20,53,30,39,48,33,66,36,77,46,74,57,60,64,43,64,27,60)
  p("red",25,49,46,39,71,41,73,53,59,61,41,62,30,56)
  p("ember",30,48,50,45,73,44,74,52,60,58,43,59)
  p("apricot",36,49,70,45,57,56,47,56)
  l("gold",44,52,50,54,57,53)
  for i=43,58,5 do l("wine",i,58,i+2,62) end
  p("coal",17,50,30,40,52,31,66,35,76,45,64,53,56,49,50,52,43,48,35,53,27,50,22,54)
  local fan=k.fan or 0
  for i,v in ipairs({
    {20,50,-.9,9,4},{28,48,-.78,15,6},{37,45,-.58,21,8},
    {48,43,-.36,26,9},{59,42,-.07,29,9},{68,44,.22,22,7}
  }) do
    local bx,by,angle,h,w=table.unpack(v)
    plate(bx+x+round((4-i)*tuck*.22),by+y,angle+fan*(i-3)-(k.fold or 0)*i/6,h+round(heat*1.25)-(k.sink or 0),w,heat)
  end
  foot(false,true)
  foot(true,true)
  head(79+x+(k.neck or 0),44+y+(k.nod or 0),k.tilt or 0,k.shut)
  c:outline(ink)
end

-- Two passing poses show a face-on view while the tail still swings
-- around behind. The opposite side becomes the near side at mid-turn.
local function pivot()
  for side=-1,1,2 do
    leg(52+side*12,52,47+side*21,68,false,false)
  end
  origin(52,47)
  e("coal",0,0,22,17)
  e("ember",0,4,19,14)
  e("apricot",0,6,14,10)
  plate(48,39,-.55,20,7,0)
  plate(57,39,.33,24,8,0)
  plate(52,39,-.12,26,8,0)
  for side=-1,1,2 do
    leg(52+side*12,52,48+side*13,70,true,true)
  end
  origin(54,44)
  e("coal",0,0,18,13)
  e("kelp",0,1,17,11)
  for side=-1,1,2 do
    p("red",15*side,-6,23*side,-10,17*side,0,21*side,0,14*side,6)
    l("gold",15*side,-6,21*side,-9)
    local x=side*10
    e(ink,x,-3,6,7)
    e("ember",x,-3,5,5)
    e("gold",x,-2,4,4)
    e(ink,x+1,-3,2,4)
    e("sun",x,-5,1,1)
    l("foam",x-5,-6,x-2,-9,x+2,-9,x+5,-6)
  end
  e("red",0,9,12,5)
  e("apricot",0,8,12,4)
  e("deep",0,4,14,5)
  e("tide",0,3,11,4)
  l("foam",-7,1,-3,-1,4,-1)
  l(ink,-6,2,-4,3)
  l(ink,5,3,7,2)
  l(ink,-12,6,-5,8,7,8,12,6)
  c:outline(ink)
end

-- The muzzle follows the chest under the belly. A coiled tail and tucked
-- paw mark the spin even after the bright seams have gone around once.
local function roll(angle,heat)
  local function at(x,y)
    origin(52,39,angle)
    local q=points(x,y)[1]
    return q[1],q[2]
  end
  origin(52,39)
  e("coal",0,0,27,27)
  e("red",0,0,24,24)
  e("apricot",0,0,20,20)
  for i=0,9 do
    local a=angle+i*math.pi/5
    local h=i<=2 or i>=7
    plate(52+13*math.sin(a),39-13*math.cos(a),a,h and 17 or 15,8,heat)
  end
  origin(52,39,angle)
  e("wine",0,0,16,16)
  e("ember",0,0,14,14)
  p("coal",-19,-2,-13,1,-12,8,-2,12,9,10,5,16,-7,18,-16,11)
  l("slate",-18,-1,-15,7,-8,14,2,15)
  l("apricot",-14,4,-12,9,-5,12,5,11)
  local x,y=at(6,-2)
  head(x,y,angle+1.12,true)
  origin(52,39,angle)
  p(ink,-13,-10,-6,-11,0,-6,1,3,-7,6,-13,2)
  p("kelp",-12,-9,-7,-10,-1,-5,0,2,-7,5,-12,1)
  for i=0,2 do
    l("foam",-9+i*3,-1,-8+i*3,3-i)
    l("salt",-8+i*3,2-i,-8+i*3,3-i)
  end
  -- Seat the lowest scute at the same ground row regardless of angle.
  for row=80,0,-1 do
    for col=15,89 do
      if c:get(col,row) then
        c:shift(0,70-row)
        c:outline(ink)
        return
      end
    end
  end
end

local function gait(chase)
  local keys={}
  for i=1,8 do
    local drop=({0,2,1,-1,0,2,1,-1})[i]
    keys[i]={step=i,y=drop+(chase and 2 or 0),nod=-round(drop/2),
      tail=({0,-4,-6,-4,1,5,7,5})[i]-(chase and 4 or 0),
      fold=chase and .31 or .07,tilt=chase and .19 or .03,neck=chase and 1 or 0}
  end
  return keys
end
local clips={
  {"idle",150,{
    {},{tail=-1,nod=-1},{y=-1,tail=-3,tilt=-.06},{y=-2,tail=-4,tilt=-.08},
    {y=-2,tail=-2,tilt=-.04},{y=-1,tail=1},{tail=3,shut=true,nod=1},{tail=2},
  }},
  {"patrol",100,gait(false)},
  {"turn",100,{
    {},{y=2,tuck=6,neck=-10,tilt=.12,tail=-6,fold=.16},{pivot=true},
    {pivot=true},{y=2,tuck=6,neck=-10,tilt=.12,tail=-6,fold=.16},{},
  }},
  {"pursuit",50,gait(true)},
  {"hurt",50,{
    {x=-3,y=-1,shut=true,tilt=-.12,tail=4},
    {x=-6,y=-4,shut=true,tilt=-.29,fold=.16,tail=7},
    {x=-5,y=-2,shut=true,tilt=-.15,tail=-3},
    {x=-2,y=2,tail=-6,nod=2},{tail=-2},
  }},
  {"defeat",100,{
    {x=-2,y=-2,tilt=-.12},{x=-4,y=-3,tilt=-.29,tail=4},
    {x=-4,y=1,tilt=.13,fold=.12,tail=-4},
    {x=-2,y=5,tilt=.35,nod=3,tail=-8,splay=3,fold=.31},
    {y=6,nod=8,tilt=.13,splay=7,fold=.64,sink=2,tail=-3},
    {y=5,nod=7,tilt=.08,splay=7,fold=.55,sink=2,tail=5},
    {y=6,nod=9,splay=8,fold=.72,sink=3,tail=9},
    {y=6,nod=9,splay=8,fold=.72,sink=3,tail=12},
  }},
  {"attack",100,{
    {y=1,tail=-2,tilt=.08},{y=3,heat=1,fan=.05,tail=-7,tilt=.14},
    {x=-2,y=4,heat=3,fan=.12,tail=-9,tilt=.19,splay=2},
    {x=-3,y=4,heat=4,fan=.19,tail=-10,tilt=.23,splay=3},
    {x=-3,y=5,heat=5,fan=.2,tail=-11,tilt=.25,splay=3},
    {y=2,heat=4,fan=.13,neck=-11,nod=6,tilt=.84,shut=true,tail=10,tuck=7},
    {roll=0,heat=3},{roll=1.86,heat=4},{roll=4.2,heat=2},{roll=5.84,heat=1},
    {y=4,nod=4,neck=-8,tilt=.5,fold=.2,shut=true,tail=7,tuck=4},
    {y=2,nod=2,tail=-3,tilt=.06},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,keys=table.unpack(clip)
  for _,dir in ipairs({"right","left"}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      c=s:cel("Kilnback",frame)
      if name=="defeat" then k.shut=true end
      if k.roll then roll(k.roll,k.heat)
      elseif k.pivot then pivot()
      else draw(k) end
      if (dir=="left") ~= (name=="turn" and i>3) then
        c:map(function(x,y) return c:get(103-x,y) or false end)
      end
      s:duration(frame,ms)
    end
    s:tag(name.."_"..dir,first,frame)
  end
end
return s
