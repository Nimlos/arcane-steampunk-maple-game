-- Pumice Sandroll, Cinder beaches. Side study 100x82, foot anchor (50,70).
-- The animal braces for Stone Sling. The host supplies the outgoing pebble.
local palette = require("palette")
for _,swatch in ipairs({
  {"coal","#24203d"},{"slate","#313961"},{"blue","#49638b"},
  {"pearl","#8db7cd"},{"silver","#d0eef0"},{"milk","#fff9d6"},
  {"bark","#592838"},{"clay","#933d32"},{"fox","#be4833"},
  {"honey","#f5773f"},{"wheat","#ffbd6c"},{"sand","#ffe5a0"},
  {"blush","#fc8871"},{"bronze","#a9693b"},{"dusk","#64506b"},
  {"rock","#82788a"},{"ash","#b3a5a1"},{"bone","#edd7b8"},
  {"pumice","#ffefd3"},{"glare","#fffef4"},{"ember","#f53526"}
}) do palette[#palette+1]=swatch end
local s = px.sprite{w=100,h=82,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,dir,k)
  local x,y=44+(k.x or 0),48+(k.y or 0)
  local width=k.width or 1
  local function at(u,v)
    local function points(...)
      local a,t={...},{}
      for i=1,#a,2 do
        t[#t+1]={50+dir*round(u-50+a[i]),round(v+a[i+1])}
      end
      return t
    end
    return function(col,...) c:poly(points(...),col) end,
           function(col,...) c:path(points(...),col) end
  end
  local function foot(side,far)
    local base=x+side*14*width+(far and 5 or -3)
    local phase=(k.phase or 0)+((side<0)~=far and 4 or 0)
    local step=k.gait and k.gait[phase%8+1] or {side*(k.spread or 0),0}
    local dx=step[1]
    local h=68-step[2]-y
    local p,l=at(base,y)
    local joint=side*3+dx/2
    p("coal",-6,1,6,0,joint+5,9,dx+3,h-5,dx+5,h-2,dx+4,h,dx-4,h,dx-4,h-4,joint-5,9)
    p(far and "bark" or "clay",-5,2,5,2,joint+4,9,dx+1,h-5,dx-3,h-3,joint-4,9)
    if not far then
      p("fox",-4,5,3,6,joint+2,9,dx-2,h-5,joint-3,10)
      l("honey",joint-3,9,joint-1,10,joint,10)
    end
    for i=2,0,-1 do
      local a=dx+i*3-3
      p("coal",a-1,h-4,a+2,h-5,a+5,h-1,a+5,h,a,h)
      p(far and "dusk" or "pearl",a,h-3,a+1,h-4,a+3,h-3,a+4,h,a+1,h-1)
      if not far then l("milk",a,h-3,a+2,h-3,a+3,h-2) end
    end
  end
  local function shell()
    local p,l=at(x,y)
    local function band(col,...)
      local a={...}
      for i=1,#a,2 do
        a[i]=a[i]*width
        a[i+1]=a[i+1]*(k.height or 1)
      end
      p(col,table.unpack(a))
    end
    band("coal",-27,3,-26,-9,-22,-16,-15,-22,-5,-25,7,-24,16,-20,
         23,-12,26,-2,24,5,12,9,-7,11,-22,8)
    -- Chalcedony-grey seams between the porous cream scutes.
    for j=3,-3,-1 do
      local a=7*j
      local t=-25+1.23*j*j
      local b=9-.45*j*j
      local u,v=a*.86,a*1.08
      band("outline",u-4,t+2,u+1,t,u+6,t+1,v+6,-4,a+4,b-1,a,b+2,a-4,b,v-5,-5)
      band("rock",u-3,t+2,u+1,t,u+5,t+1,v+5,-4,a+3,b-1,a,b+1,a-3,b,v-4,-5)
      band("ash",u-3,t+3,u+1,t,u+4,t+1,v+4,-5,a+1,b-5,a-3,b-1,v-4,-7)
      band("bone",u-3,t+3,u+1,t,u+4,t+1,v+3,-6,a-2,b-5,v-4,-7)
      band("pumice",u-2,t+3,u+1,t,u+4,t+1,u+4,t+6,v-2,-7,v-3,-8)
      band("glare",u-2,t+2,u+2,t,u+3,t+2,u,t+3,u-2,t+6)
      local h=t+6+2*(j%3)
      local m=(u+v)/2
      band("glare",m-2,h,m+2,h,m+2,h+2,m,h+3,m-2,h+2)
      band("rock",m-2,h,m,h-2,m+2,h-1,m+1,h+1,m-1,h+2)
      band("dusk",m-1,h,m,h-1,m+1,h-1,m,h+1)
      band("rock",m+2,h+4,m+3,h+4,m+3,h+5,m+2,h+5)
      band("rock",v-2,-5,v,-6,v,-4,v-1,-3)
      band("slate",a-2,b-4,a+1,b-6,a+2,b-3,a,b-2)
      band("honey",a-1,b-4,a,b-5,a+1,b-4,a,b-3)
      band("sand",a-1,b-4,a,b-5,a,b-4)
    end
  end
  local function head()
    local p,l=at(x+(k.neck or 25),y+(k.nod or 0))
    local ear=k.ear or 0
    p("coal",0,-6,3,-16,6,-17,8,-14,6,-5)
    l("blue",3,-12,5,-15,6,-13,5,-10)
    p("bark",-11,-6,-5,-11,5,-10,10,-4,14,1,21,5,18,9,11,11,5,14,-4,14,-11,9)
    p("fox",-10,-6,-5,-10,5,-9,10,-3,14,2,19,5,16,8,7,9,1,12,-7,9)
    p("honey",-8,-4,-1,-10,6,-8,10,-2,13,2,19,5,15,6,10,4,0,6,-5,2)
    p("wheat",-8,5,-4,6,-5,3,2,5,8,4,13,4,18,6,16,9,10,10,6,12,-3,11,-1,9)
    p("milk",-6,6,0,7,6,5,11,4,16,6,11,6,5,9,-1,8)
    p("coal",-7,-7,-5,-11,1,-12,6,-10,10,-6,11,-3,6,-5,0,-5,-5,-2)
    p("blue",-5,-8,-2,-11,4,-10,8,-7,3,-8,-3,-5)
    l("silver",-4,-9,0,-11,3,-10)
    l("wheat",2,-4,5,-5,8,-4)
    p("bark",-7,0,-13+ear,-11,-13+ear,-15,-10+ear,-17,-6+ear,-16,-1,-10,-1,-4)
    p("honey",-8,-3,-12+ear,-12,-11+ear,-15,-7+ear,-15,-2,-9,-3,-5)
    p("clay",-7,-4,-10+ear,-12,-9+ear,-14,-6+ear,-12,-3,-6)
    l("blush",-7,-6,-8+ear,-11,-6+ear,-9)
    l("sand",-12+ear,-12,-11+ear,-15,-8+ear,-16)
    l("blush",-2,3,1,3)
    l("clay",10,8,12,9,16,8)
    p("coal",16,4,20,3,22,4,21,7,18,8,16,6)
    l("pearl",17,5,19,4,20,4)
    if k.shut then
      l("outline",2,1,5,2,8,0)
    else
      p("outline",2,0,3,-2,6,-3,8,-1,8,2,6,4,3,3)
      l("bronze",4,3,6,3,7,2)
      l("milk",4,0,4,-1,5,-1)
      l("silver",6,2,6,2)
    end
  end
  local p,l=at(x,y)
  if not k.front then
    -- A flexible ringed tail. Two control points carry the bend up
    -- the spine as the sling unfolds. The cup turns separately.
    local tip=k.tail or 0
    local h=k.sling or {13,32+tip, 6,60, 8,45+tip, 0}
    local tx,ty,bx,by,cx,cy,angle=table.unpack(h)
    local function knot(i)
      local f=i/20
      local g=1-f
      return (x-17)*g^3+3*bx*f*g*g+3*cx*f*f*g+tx*f^3,
             (y+4)*g^3+3*by*f*g*g+3*cy*f*f*g+ty*f^3
    end
    for i=0,20 do
      local u,v=knot(i)
      local q=at(u,v)
      q("coal",-4,-1,-3,-4,2,-4,4,-2,4,2,2,4,-3,4,-4,2)
    end
    for i=0,20 do
      local u,v=knot(i)
      local q,r=at(u,v)
      q("clay",-3,-2,0,-3,3,-2,3,2,0,3,-3,2)
      q(i%4==0 and "sand" or "fox",-3,-2,0,-3,2,-2,1,1,-2,2)
      r("honey",-3,-1,-2,-2,-1,-2)
    end
    for i=4,16,4 do
      local u,v=knot(i)
      local a,b=knot(i+1)
      local _,r=at(u,v)
      local m=math.atan(b-v,a-u)
      local dx,dy=math.sin(m)*3,math.cos(m)*3
      r("bark",-dx,dy,0,0,dx,-dy)
      r("honey",-dx,dy,-dx*.5,dy*.5)
    end
    local function club(col,...)
      local a={...}
      local sn,cs=math.sin(math.rad(angle)),math.cos(math.rad(angle))
      for i=1,#a,2 do
        local u,v=a[i],a[i+1]
        a[i],a[i+1]=tx-x+u*cs-v*sn,ty-y+u*sn+v*cs
      end
      p(col,table.unpack(a))
    end
    club("coal",-7,5,-10,-2,-8,-8,-5,-11,0,-12,4,-10,0,-6,1,-2,5,-2,9,-6,10,1,7,6,1,9,-5,8)
    club("rock",-6,5,-9,-2,-7,-7,-4,-10,0,-11,2,-10,-2,-6,0,-1,6,-1,8,-4,9,1,5,6,0,8)
    club("bone",-6,4,-9,-2,-7,-7,-4,-10,1,-10,-3,-7,-2,-1,5,1,8,-3,7,2,2,6,-3,5)
    club("glare",-8,-1,-7,-6,-5,-9,0,-10,-5,-6,-5,-2,-2,1)
    club("rock",-6,0,-4,-2,-2,-1,-2,1,-4,3,-6,2)
    club("dusk",-5,0,-4,-1,-3,0,-4,1)
    club("rock",1,2,3,1,4,3,2,4)
    club("ash",-6,-6,-4,-7,-5,-4)
    if k.loaded then
      club("bark",-2,-7,1,-11,6,-12,9,-9,8,-5,5,-2,0,-3)
      club("ember",-1,-7,2,-10,6,-11,8,-8,6,-4,2,-3)
      club("honey",0,-7,3,-10,6,-9,5,-7,1,-5)
      club("milk",1,-7,3,-9,4,-8,2,-7)
    end
  end
  foot(-1,true)
  foot(1,true)
  p("bark",-21,-7,19,-6,22,8,14,13,-2,15,-18,12)
  p("fox",-15,5,20,5,14,12,-2,13,-13,11)
  foot(-1,false)
  foot(1,false)
  shell()
  if k.front then
    p,l=at(50,y+2)
    for _,side in ipairs({1,-1}) do
      p("bark",side*6,0,side*15,-11,side*14,-15,side*8,-14,side*4,-5)
      l("blush",side*8,-6,side*12,-12,side*12,-9)
    end
    p("fox",-13,1,-10,-6,0,-10,10,-6,13,1,11,8,2,13,-2,13,-11,8)
    p("blue",-9,-6,-5,-10,5,-10,9,-6,0,-3)
    l("silver",-6,-8,-3,-9,2,-9)
    p("wheat",-11,5,-4,6,0,2,4,6,11,5,4,11,-4,11)
    for _,side in ipairs({1,-1}) do
      c:circle(50+side*7,y+3,3,"outline",true)
      c:px(49+side*7,y+2,"milk")
    end
    p("coal",-4,7,0,6,4,7,2,10,-2,10)
    l("silver",-2,7,0,7)
  else head() end
  c:outline("outline")
end
-- Two diagonal pairs. A planted paw recedes by four pixels per pose.
local walk={{6,0},{2,0},{-2,0},{-6,0},{-8,1},{-5,4},{1,5},{6,3}}
local run={{9,0},{3,0},{-3,0},{-9,0},{-11,4},{-6,7},{3,8},{9,5}}
local clips={
  {"idle",150,{
    {},{nod=-1,tail=-2},{y=-1,nod=-2,ear=2,tail=-4},
    {y=-1,nod=-3,neck=26,tail=-5},{nod=-1,neck=27,tail=-3},
    {y=1,nod=1,shut=true,ear=-2},{y=1,nod=2,tail=1},{nod=1},
  }},
  {"patrol",100,{
    {y=1,nod=1},{nod=2,tail=-2},{y=-1,tail=-3},{nod=-1,ear=-2,tail=-2},
    {y=1,nod=1},{nod=2,tail=1},{y=-1,tail=-1},{nod=-1,ear=1,tail=-3},
  }},
  {"turn",100,{
    {},{x=3,width=.87,neck=17,nod=-2,spread=-3},
    {x=6,width=.77,front=true,spread=-2,y=-1},
    {x=6,width=.77,front=true,spread=-2,y=1},
    {x=3,width=.87,neck=19,nod=2,spread=2},{},
  }},
  {"pursuit",50,{
    {y=2,nod=2,tail=-6},{y=1,nod=3,tail=-8},{y=-1,nod=4,tail=-9},
    {y=-2,nod=2,tail=-5},{y=2,nod=1,tail=-3},{y=1,nod=3,tail=-6},
    {y=-1,nod=4,tail=-8},{y=-2,nod=2,tail=-7},
  }},
  {"hurt",50,{
    {x=-1,neck=19,shut=true,nod=-3,ear=-4},{x=-1,y=-3,neck=17,shut=true,nod=-6,ear=-5},
    {x=-1,y=-2,neck=19,shut=true,nod=-4,tail=-8},{y=2,nod=3,tail=-5},{},
  }},
  {"defeat",100,{
    {x=-1,y=-2,nod=-3,tail=-4},{y=-3,shut=true,ear=-5,nod=-5,tail=-8},
    {y=1,shut=true,nod=2,spread=3,tail=-9},
    {y=5,height=.8,shut=true,ear=-4,nod=1,spread=6,sling={14,46,8,56,10,57,-12}},
    {y=3,height=.94,shut=true,ear=-6,nod=2,spread=5,sling={14,41,8,55,10,56,-8}},
    {y=5,height=.88,shut=true,ear=-6,nod=1,spread=6,sling={14,55,10,49,11,45,-45}},
    {y=5,height=.86,shut=true,ear=-6,nod=1,spread=6,sling={16,59,12,48,13,51,-72}},
    {y=5,height=.86,shut=true,ear=-6,nod=1,spread=6,sling={16,59,12,48,13,51,-72}},
  }},
  -- Cock the cup above the shell, lean on the front paws and release.
  {"attack",100,{
    {sling={14,44,8,56,9,51,5},nod=1},
    {sling={14,55,9,52,10,44,145},loaded=true,y=2,nod=3},
    {sling={13,36,6,54,9,41,20},loaded=true,y=1,ear=-2},
    {sling={21,17,6,57,5,25,0},loaded=true,y=2,ear=-5},
    {sling={33,15,4,55,7,11,0},loaded=true,y=3,nod=2,spread=2},
    {sling={30,16,5,57,6,13,-10},loaded=true,y=4,nod=2,spread=3},
    {sling={46,15,4,50,12,8,25},loaded=true,y=3,nod=2,spread=3},
    {sling={66,20,2,42,18,3,65},y=1,nod=4,spread=3,shut=true},
    {sling={73,28,2,33,26,1,92},y=3,nod=3,spread=3,shut=true},
    {sling={51,20,3,38,10,4,60},y=2,nod=1,spread=2},
    {sling={24,19,6,51,9,25,20},y=-1,nod=-2,ear=2},
    {tail=-3,nod=-1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      k.phase=i-1
      if name=="patrol" then k.gait=walk end
      if name=="pursuit" then k.gait,k.ear,k.neck=run,-4,28 end
      local face=name=="turn" and i>3 and -dir or dir
      draw(s:cel("animal",frame),face,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
