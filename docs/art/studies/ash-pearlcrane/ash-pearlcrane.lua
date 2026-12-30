-- Ash Pearlcrane • N14 Slag wharf. Side view 112×96, anchor (56,82).
-- The orange jib pays out an iron ball on a sliding catch.
-- A stack of furnace plates behind the cab keeps the grab level.
local palette=require("palette")
for _,swatch in ipairs({
  {"wine","#502538"},{"copper","#a04b27"},{"honey","#e28b30"},
  {"gold","#ffce61"},{"sun","#fff6bd"},{"white","#ffffef"},
  {"deep","#1d2537"},{"oxide","#942e20"},{"enamel","#f35617"},
  {"flare","#ff9f35"},{"steel","#42526c"},{"glaze","#819db3"},
  {"mana","#350c60"},{"violet","#7528bc"},{"lilac","#e28cff"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=112,h=96,palette=palette}
local function round(x) return math.floor(x+.5) end
local ink="outline"

local function draw(c,f,k)
  local function X(x) return 56+f*round(x) end
  local function pts(...)
    local t,p={...},{}
    for i=1,#t,2 do p[#p+1]={X(t[i]),round(t[i+1])} end
    return p
  end
  local function p(col,...) c:poly(pts(...),col) end
  local function l(col,...) c:path(pts(...),col) end
  local function e(col,x,y,w,h) c:ellipse(X(x),round(y),w,h,col,true) end
  local function stud(x,y,r)
    e(ink,x,y,r,r)
    e("copper",x,y,r-1,r-1)
    e("gold",x-1,y-1,r-2,r-2)
    l("sun",x-1,y-1,x,y-1)
  end
  local function shaft(x,y,u,v)
    for i=-2,2 do l("wine",x+i,y,u+i,v) end
    l("oxide",x+1,y,u+1,v)
    l("flare",x,y,u,v)
    l("sun",x-1,y,u-1,v)
  end
  local function chain(x,y,u,v)
    l("wine",x,y,u,v)
    for i=0,5 do
      local a,b=x+(u-x)*i/6,y+(v-y)*i/6
      l("gold",a-1,b,a,b+1)
    end
  end
  local x,y=k.lean or 0,54+k[1]
  local bank=k.bank or 1
  local function leg(side,foot,h)
    local near=side==1
    local u,v=foot,80-h
    local a,b=round((x+side*6+u)*.5)-5,round((y+8+v)*.5)-h*.5
    shaft(x+side*6,y+5,a,b)
    shaft(a,b,u,v-2)
    stud(a,b,3)
    p(ink,u-5,v,u-5,v-3,u-2,v-7,u+2,v-7,u+4,v-4,u+8,v-2,u+8,v)
    p(near and "honey" or "copper",u-4,v-1,u-2,v-6,u+1,v-6,u+3,v-3,u+7,v-2,u+7,v-1)
    l(near and "sun" or "honey",u-2,v-5,u,v-5,u+2,v-3,u+5,v-2)
    l("wine",u+2,v-1,u+3,v-2)
    l("deep",u-4,v,u+7,v)
  end
  leg(-1,k.back or -10,k.bh or 0)
  leg(1,k.front or 9,k.fh or 0)

  local a,b=x+(k.tilt or 0),y-29+(k.fold or 0)
  local rise=k[2]
  local span=round(math.sqrt(27^2-rise^2)*bank)
  local tx,ty=a-span,b+rise
  local ux,uy=a+span,b-rise
  local wx,wy=tx+(k.drag or 0),ty+15
  -- Paired lifting chains and slotted iron ballast.
  for _,side in ipairs({-1,1}) do
    chain(tx,ty,wx+side*7,wy-7)
  end
  p(ink,wx-10,wy-8,wx+10,wy-8,wx+8,wy+8,wx+4,wy+11,wx-5,wy+11,wx-8,wy+8)
  for m=0,2 do
    local z=wy-7+5*m
    p("steel",wx-9,z,wx+9,z,wx+8,z+3,wx-8,z+3)
    l("glaze",wx-8,z,wx+1,z)
    l("sun",wx-7,z,wx-5,z)
    l("enamel",wx-5,z+4,wx+3,z+4)
    l("gold",wx-4,z+4,wx-1,z+4)
  end
  for _,i in ipairs({-6,5}) do
    p("oxide",wx+i-1,wy-8,wx+i+2,wy-8,wx+i+1,wy+8,wx+i,wy+8)
    l("flare",wx+i,wy-8,wx+i,wy+3)
  end
  stud(wx,wy+8,3)

  shaft(x-8,y-5,a-3,b)
  shaft(x+5,y-7,a+2,b)
  -- Curved gilded beam, pearl finial and pinned fulcrum.
  for _,side in ipairs({-1,1}) do
    local j,t=a+side*span,b-side*rise
    local m,n=a+side*span*.58,b-side*rise*.58-4
    for i=-2,2 do l("wine",a,b+i,m,n+i,j,t+i) end
    l("copper",a,b+1,m,n+1,j,t+1)
    l("honey",a,b,m,n,j,t)
    l("gold",a,b-1,m,n-1,j,t-1)
    l("sun",m-side*3,n,m,n-1,m+side*2,n-1)
    stud(j,t,3)
  end
  p("honey",a-4,b-6,a,b-13,a+4,b-6,a,b)
  e("oxide",a,b-10,3,4)
  e("flare",a-1,b-11,2,2)
  l("white",a-1,b-12,a,b-12)
  stud(a,b,7)
  e("oxide",a,b,4,4)
  e("enamel",a-1,b-1,3,3)
  e("sun",a-2,b-2,1,1)
  l("gold",a,b-2,a+1,b,a,b+2,a-1,b,a,b-2)

  -- Bell housing and liquid gauge.
  e(ink,x,y+1,17,13)
  e("deep",x,y+1,16,12)
  e("oxide",x-1,y,15,11)
  e("enamel",x-2,y-2,14,9)
  e("flare",x-4,y-4,11,7)
  l("sun",x-15,y-3,x-11,y-8,x-7,y-9)
  l("wine",x-13,y+8,x-8,y+11,x+7,y+11,x+13,y+8)
  l("honey",x-13,y+7,x-8,y+10,x+7,y+10,x+13,y+7)
  l("gold",x-13,y+7,x-8,y+10,x-5,y+10)
  local g=x-5
  stud(g,y+1,9)
  e("deep",g,y+1,7,7)
  e("rune_d",g,y,6,5)
  e("mana",g,y+2,6,5)
  e("violet",g-1,y+2,5,3)
  local wave=math.max(-2,math.min(2,round(rise*.4)))
  l("lilac",g-5,y+wave,g-2,y+1,g+2,y+1,g+5,y-1-wave)
  l("rune_l",g-5,y-1,g-3,y-3,g-1,y-3)
  l("white",g-4,y-2,g-3,y-3)
  l("lilac",g+2,y+4,g+3,y+3)
  stud(x+10,y+4,3)
  -- Hooded face beneath the beam. The brass beak points along the lane.
  local h,d=x+round(4*bank)+(k.nod or 0),y-16+(k.dip or 0)
  -- Pressed safety hood with a rolled brim.
  e(ink,h,d,12,10)
  e("oxide",h,d,11,9)
  e("enamel",h-1,d-1,10,8)
  e("flare",h-2,d-3,9,6)
  l("sun",h-10,d-3,h-6,d-7,h-2,d-8,h+2,d-8)
  e("copper",h+3,d+1,10,8)
  e("gold",h+3,d,10,7)
  e(ink,h+4,d+1,9,7)
  e("deep",h+3,d-1,7,4)
  p(ink,h-9,d-5,h-6,d-10,h+3,d-12,h+9,d-10,h+12,d-6,h+16,d-5,h+16,d-3,h-9,d-3)
  p("enamel",h-8,d-5,h-5,d-9,h+3,d-11,h+8,d-9,h+11,d-5)
  p("flare",h-7,d-5,h-5,d-9,h+3,d-10,h+5,d-6)
  l("sun",h-6,d-7,h-4,d-9,h+1,d-10)
  l("gold",h-8,d-5,h+14,d-5)
  l("honey",h-8,d-4,h+15,d-4)
  stud(h-8,d+2,4)
  for _,i in ipairs({0,8}) do
    local j=h+i
    if k.shut then l("honey",j-2,d+2,j+1,d+1)
    else
      e("honey",j,d+1,2,3)
      e("gold",j,d,2,3)
      e("white",j-1,d-1,1,1)
      if k.glare then
        for q=-4,-2 do l("deep",j-2,d+q,j+2,d+q+2) end
      end
    end
  end
  p("copper",h+3,d+4,h+7,d+3,h+12,d+5,h+5,d+7)
  l("gold",h+3,d+4,h+6,d+3,h+11,d+5)

  -- Extension arm and suspended scoop. Weight hangs free until the
  -- guide locks against it. The catch retracts after launch.
  local u,v=k.pan or ux,k.rim or uy+34
  local j,t=ux+(u-ux)*.4,uy+(v-uy)*.25
  shaft(ux,uy+2,j,t)
  chain(j,t+2,u-11,v)
  chain(j,t+2,u+10,v)
  local q,r=u+(k.roll or 0),v-(k.drop or 14)
  local latch=(k.free or k.roll) and t+5 or r-6
  local pin=(k.free or k.roll) and j or q
  if latch>t then shaft(j,t,pin,latch) end
  stud(j,t,3)
  stud(pin,latch,3)
  if not k.free then
    e(ink,q,r,8,8)
    e("deep",q,r,7,7)
    e("steel",q-1,r-1,6,6)
    e("glaze",q-2,r-3,4,3)
    l("rune_l",q-5,r-3,q-3,r-5,q,r-5)
    l("white",q-4,r-4,q-3,r-5)
    l("enamel",q+1,r+6,q+4,r+5,q+6,r+2)
  end
  p(ink,u-13,v-6,u-9,v-6,u-7,v-2,u+15,v-2,u+8,v+8,u-8,v+8,u-12,v+4)
  p("oxide",u-12,v-5,u-10,v-5,u-8,v,u+12,v,u+7,v+7,u-7,v+7,u-11,v+4)
  p("enamel",u-11,v,u+10,v,u+5,v+5,u-7,v+5,u-11,v+2)
  p("flare",u-10,v,u-2,v,u-5,v+5,u-8,v+4)
  for _,i in ipairs({1,6}) do l("wine",u+i,v+5,u+i+3,v+1) end
  l("steel",u-12,v-5,u-10,v,u+14,v-1)
  l("sun",u-12,v-5,u-10,v-1,u-1,v-1)
  l("gold",u-1,v-1,u+14,v-2)
  l("honey",u-8,v+6,u+6,v+6)
  stud(u-6,v+3,3)
  c:outline(ink)
end

-- First two values are body compression and balance rise in px.
-- Planted foot travels back four px per pose as the host walks forward.
local function gait(fast)
  local steps={}
  for i=1,8 do
    local j=(i-1)%4+1
    local plant=12-4*j
    local lift=({-8,-10,-2,6})[j]
    local h=({0,3,6,4})[j]+(fast and j>1 and 2 or 0)
    local near=i<=4
    local sign=near and 1 or -1
    local swing=sign*({2,3,1,-1})[j]
    steps[i]={
      ({1,2,0,-1})[j]*(fast and 2 or 1),swing,
      front=near and plant or lift,fh=near and 0 or h,
      back=near and lift or plant,bh=near and h or 0,
      lean=fast and 3 or 0,nod=fast and 1 or 0,glare=fast,
      drag=-swing,pan=27-swing+(fast and 1 or 0),
      dip=({-1,0,1,0})[j],tilt=fast and 2 or 0
    }
  end
  return steps
end
local rest={0,0}
local clips={
  {"idle",150,{
    rest,{-1,1,pan=28},{-1,2,drag=-1,pan=29,nod=1},{0,1,pan=29,nod=1},
    {1,0,pan=28,shut=true,dip=1},{1,-2,pan=26,drag=1,dip=1},
    {0,-2,pan=25,drag=1},{0,-1,pan=26}
  }},
  {"patrol",100,gait(false)},
  {"turn",100,{
    rest,{1,-2,bank=.8,pan=24,front=6,fh=3,nod=-2},
    {2,-5,bank=.4,pan=14,front=5,nod=-4,shut=true},
    {2,-5,bank=.4,pan=14,back=-5,nod=-4,shut=true},
    {-1,-1,bank=.8,pan=23,back=-8,bh=3,nod=-2},rest
  }},
  {"pursuit",50,gait(true)},
  {"hurt",50,{
    {1,1,lean=-3,tilt=-2,pan=28,shut=true},
    {3,7,lean=-6,tilt=-4,pan=26,drag=5,nod=-4,shut=true},
    {2,5,lean=-5,tilt=-3,pan=22,drag=2,nod=-2,shut=true},
    {-1,-2,lean=-2,pan=21,drag=-3},{0,-3,pan=25}
  }},
  -- The piston collapses, both boots splay, the pan rings against the ground.
  {"defeat",100,{
    {-1,3,lean=-3,pan=27,drag=4},
    {1,6,lean=-4,tilt=-3,pan=24,shut=true},
    {6,1,tilt=-4,fold=4,pan=23,dip=2,shut=true,front=12,back=-13},
    {12,-7,fold=6,tilt=-6,pan=27,rim=70,dip=4,shut=true,front=16,back=-17},
    {10,-2,fold=5,tilt=-8,pan=30,rim=64,dip=3,shut=true,front=16,back=-17},
    {12,-8,fold=9,tilt=-8,pan=31,rim=70,dip=5,shut=true,front=16,back=-17},
    {12,-9,fold=9,tilt=-8,pan=29,rim=69,dip=6,shut=true,front=16,back=-17},
    {12,-10,fold=9,tilt=-8,pan=28,rim=70,dip=6,shut=true,front=16,back=-17}
  }},
  -- Counterweight Cast. Lock the scoop, feed and release the weight.
  -- Host takes the ball at 700 ms, +42 ahead and 18 above the floor.
  {"attack",100,{
    rest,{1,3,lean=-1,pan=27,rim=57,drag=1,drop=16},
    {2,-2,lean=-2,pan=27,rim=63,drag=2,nod=-2,glare=true,drop=17},
    {3,-7,lean=-3,pan=26,rim=69,drag=3,nod=-3,glare=true,drop=14},
    {4,-10,lean=-3,pan=26,rim=71,drag=2,nod=-3,glare=true,drop=9},
    {4,-10,lean=-3,pan=26,rim=71,drag=-1,nod=-3,glare=true,drop=8},
    {3,-9,lean=1,tilt=2,pan=29,rim=71,drag=-5,glare=true,roll=5,drop=8},
    {2,-8,lean=4,tilt=4,pan=33,rim=71,drag=-7,nod=2,glare=true,free=true},
    {3,-5,lean=1,tilt=1,pan=34,rim=66,drag=-3,nod=2,shut=true,free=true},
    {1,1,lean=-1,pan=31,rim=56,drag=2,free=true},
    {-1,3,pan=28,rim=54,drag=3,drop=18},
    {0,2,pan=26,rim=56,drag=1,drop=16}
  }}
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      local face=name=="turn" and i>3 and -dir or dir
      draw(s:cel("grab",frame),face,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
