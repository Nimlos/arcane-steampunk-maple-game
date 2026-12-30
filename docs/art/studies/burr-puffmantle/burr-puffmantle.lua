-- Burr Puffmantle, cactus shade. Draft 88 x 80 at (44,66).
-- The host drives travel and releases the burr at 700 ms.
local palette=require("palette")
for _,swatch in ipairs({
  {"night","#302039"},{"mulberry","#54304b"},{"blush","#b4606b"},
  {"root","#254040"},{"fern","#447453"},{"moss","#86ae47"},{"bud","#d0df68"},
  {"wine","#812b50"},{"rose","#cc4566"},{"gill","#ff7793"},{"pink","#ffc6b2"},
  {"toast","#aa4b34"},{"spice","#e06a34"},{"apricot","#ff9c4d"},
  {"honey","#ffca78"},{"butter","#ffe6a5"},{"cream","#fff6d0"},
  {"dew","#fffef4"},{"gold","#ffe049"},{"peach","#ffad78"},{"redpetal","#f43a3b"},
  {"sap","#abde65"},{"mintleaf","#61bf76"},{"jade","#298c69"},{"shade","#17515b"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=88,h=80,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,dir,k)
  local dx,dy=k.dx or 0,k.dy or 0
  local x,y=(dir==1 and 44 or 43)+dir*dx,48+dy
  local function line(a,b,u,v,col)
    c:line(x+dir*a,y+b,x+dir*u,y+v,col)
  end
  local function oval(a,b,w,h,col)
    c:ellipse(x+dir*a,y+b,w,h,col,true)
  end
  local function root(near)
    local f=k.near
    if not near then f=k.far end
    local a,b=near and -8 or 8,16-dy
    if f then a,b=f[1],b-f[2] end
    a=a-dx
    local hip=near and -6 or 6
    local leaf=near and "moss" or "fern"
    for j=-3,3 do
      line(hip+j,6,a+j,b-2,j>1 and "root" or "fern")
    end
    oval(a,b-2,5,2,"root")
    oval(a-2,b-3,4,2,leaf)
    oval(a+4,b-1,4,1,"root")
    line(a,b-2,a+6,b-2,leaf)
    line(a-2,b-2,a-6,b,"root")
    line(a-2,b-4,a-7,b-1,leaf)
    if near then
      line(a-2,b-5,a-5,b-3,"bud")
      line(a+1,b-3,a+3,b-3,"bud")
    end
  end
  root(false)
  root(true)
  -- A dark plum puffball wears a scarf of sun-dried leaves.
  local h=k.height or 11
  local w=k.width or 14
  oval(0,0,w,h,"night")
  oval(-3,-1,w-4,h-2,"mulberry")
  -- Two loose scarf ends trail the flower by a beat.
  local flutter=k.flutter or 0
  local tip=h-5+flutter
  for i=0,1 do
    local a,b=-25+i*4,tip+i*4
    for j=0,4 do
      line(a+1,b,-14,h-6+j,j==4 and "toast" or (j>1 and "apricot" or "honey"))
    end
    line(a,b,a+4,b-1,"butter")
    line(a+4,b-1,-14,h-6,"cream")
    line(a+5,b+1,-14,h-4,"spice")
  end
  for i=2,-2,-1 do
    local a,b=i*5,h-3-math.abs(i)
    oval(a,b,4,3,"toast")
    oval(a-1,b-1,3,2,i>0 and "apricot" or "honey")
    line(a+1,b-2,a-4,b+1,i>0 and "honey" or "butter")
    line(a-2,b+1,a-4,b+2,"spice")
    if i<1 then line(a-2,b-2,a,b-3,"cream") end
  end
  local gaze=k.gaze or 1
  local fx=round(gaze*5)
  oval(fx,-1,10,7,"night")
  oval(fx+1,-2,9,6,"outline")
  for _,side in ipairs({-1,1}) do
    local a=fx+side*5
    local eye=k.eye or 2
    if eye>0 then
      oval(a,0,2,eye,"apricot")
      oval(a,0,1,math.max(1,eye-1),"gold")
      line(a,-1,a+1,-1,"dew")
      if eye==2 then line(a-2,-2,a+2,-2,"night") end
    else line(a-1,0,a+1,0,"blush") end
    line(a-2,3,a,3,"blush")
  end
  -- Radial ribs fan open from the stalk. The front rim rolls upwards
  -- independently from the body, revealing the coloured underside.
  local lift=k.lift or 0
  local brim=y-7-lift
  local radius=k.radius or 29
  local depth=k.depth or 23
  local cx=x+dir*(k.sway or 0)
  local tilt=k.tilt or 1
  local function rim(u)
    return brim+round(u*tilt+3*u*u)
  end
  if lift>0 then
    for j=-4,4 do line(j,-3,j+dir*(cx-x),brim-y,j>1 and "wine" or "blush") end
  end
  for i=-radius,radius do
    local u=i/radius
    local a=cx+dir*i
    local b=rim(u)
    local fold=math.sqrt(1-u*u)
    local edge=round((4+math.max(0,lift)*.76)*fold)
    for j=0,edge do
      local rib=(7*u/(1-.44*j/(5+math.max(0,lift))))%1
      local col=rib<.25 and "wine" or (rib<.53 and "rose" or "gill")
      if lift>=5 and rib>.8 then col="pink" end
      c:px(a,b+j,j==edge and "mulberry" or col)
    end
    -- Water-filled ribs flare out from the flower. The grooves carry
    -- their shadow down to the scalloped ends of the pads.
    local top=math.max(2,round(depth*fold*(1-.33*u*u)))
    local bottom=round(2*math.cos(5*math.pi*u))
    for j=-top,bottom do
      local v=-j/top
      local rib=(2.5*u/(1-.18*v)+.5)%1
      local sun=.75*v-.45*u+.27*math.cos(2*math.pi*(rib-.34))
      local col=sun>1 and "bud" or (sun>.67 and "sap" or
        (sun>.3 and "mintleaf" or (sun>-.03 and "jade" or "shade")))
      if rib>.89 then col=sun>.5 and "jade" or "shade" end
      if j==-top then col=u<.3 and "cream" or "sap"
      elseif j==bottom then col="root"
      elseif j==bottom-1 then col="jade"
      elseif j==bottom-2 and u<.48 then col="sap" end
      c:px(a,b+j,col)
    end
  end
  -- Peach hooks, each sheathed in a small gold areole. The forward
  -- hooks roll down their ribs to gather at the casting lip.
  local gather=k.gather or 0
  local function hook(u,v,d)
    local cluster=u>0 and gather or 0
    local p=u+(.92-u)*cluster
    local a=dir*(cx-x)+round(p*radius)
    local b=rim(p)-y-round(depth*v*(1-cluster)+cluster*(u-.5)*12)
    if u>0 and k.regrow then
      oval(a,b,2,1,"toast")
      line(a,b-1,a+1,b-2,"peach")
      line(a-1,b-1,a,b-2,"butter")
      return
    end
    local side=u<0 and -1 or 1
    local reach=math.min(5,d+round(cluster*2))
    local tip=a+side*reach
    local rise=round((1-cluster)*(7-d)+cluster*(u-.5)*4)
    local t=b-rise
    oval(a,b+1,3,2,"shade")
    oval(a,b,2,2,"toast")
    oval(a-1,b-1,1,1,"honey")
    for j=-1,1 do
      line(a,b+j,tip,t+j,j<0 and "cream" or (j==0 and "peach" or "toast"))
    end
    line(tip,t-1,tip+side,t+1,"apricot")
    line(tip+side,t+1,tip,t+3,"peach")
    line(tip-side,t-1,tip,t-1,"dew")
  end
  hook(-.94,.18,4)
  hook(-.59,.23,3)
  hook(-.26,.5,2)
  if not k.spent then
    hook(.05,.2,2)
    hook(.22,.86,2)
    hook(.46,.51,3)
    hook(.73,.24,4)
    hook(.89,.39,4)
  end

  -- Scarlet cactus flower on the trailing shoulder, lagging the brim.
  local ax=dir*(cx-x)-round(radius*.54)
  local ay=rim(-.54)-y-round(depth*.71)
  local flick=k.flick or 0
  oval(ax,ay,6,3,"root")
  line(ax,ay-1,ax-9+flick,ay-2,"bud")
  ax=ax+flick
  ay=ay-5
  for _,petal in ipairs({{-2,-4},{3,-3},{6,0},{-6,-1},{-4,3},{2,3}}) do
    local a,b=ax+petal[1],ay+petal[2]
    oval(a,b,4,3,"wine")
    oval(a,b-1,3,2,"redpetal")
    line(a-2,b-2,a,b-3,"gill")
    line(a,b,ax,ay,"rose")
  end
  oval(ax,ay,3,2,"toast")
  oval(ax-1,ay-1,2,2,"gold")
  line(ax-2,ay-2,ax-1,ay-2,"cream")
  c:outline("outline")
end
-- Two four-pose support phases. The planted root moves back by the
-- exact four pixels that the host advances on every exposure.
local function walk(run)
  local keys={}
  local feet={{8,0},{4,0},{0,0},{-4,0},{-8,0},{-8,4},{0,6},{7,4}}
  for i=1,8 do
    local j=(i-1)%4+1
    local k={near=feet[i],far=feet[(i+3)%8+1],
      dy=({0,2,0,-2})[j],tilt=({1,3,2,-1,0,1,0,-2})[i],
      sway=({1,0,-1,-1,-1,0,1,1})[i],flick=({0,1,-1,-2})[j],
      flutter=({-2,-3,-1,0})[j],
      depth=({24,22,21,23})[j],radius=({28,30,31,29})[j]}
    if run then
      k.dx,k.tilt,k.flick,k.eye=3,k.tilt+3,k.flick-2,3
      k.dy=k.dy+1
      k.lift=3
      k.flutter=k.flutter-2
      k.sway=k.sway+2
    end
    keys[i]=k
  end
  return keys
end
local clips={
  {"idle",150,{
    {},{dy=-1,tilt=0},{dy=-2,tilt=-1,depth=24,flick=-1},
    {dy=-2,tilt=0,depth=24,flick=-2},{dy=-1,flick=-1},
    {tilt=2},{dy=1,tilt=2,eye=0,depth=22,radius=30,flick=1},
    {dy=1,tilt=1,depth=22,flick=1},
  }},
  {"patrol",100,walk(false)},
  {"turn",100,{
    {},{dy=2,sway=1,gaze=.5,tilt=2,near={-6,2},flick=1},
    {dy=-1,gaze=0,tilt=0,near={-5,4},radius=28},
    {dy=-2,gaze=.15,tilt=0,far={5,4},radius=28},
    {dy=1,gaze=.8,tilt=2,far={7,1},flick=-2},{},
  }},
  {"pursuit",50,walk(true)},
  {"hurt",50,{
    {dx=-2,dy=2,tilt=-2,sway=3,eye=0},
    {dx=-6,dy=-2,tilt=-7,sway=-2,eye=0,near={-9,0},far={6,4}},
    {dx=-5,dy=-1,tilt=-5,sway=-4,eye=0,flick=2,far={7,2}},
    {dx=-2,dy=2,tilt=-1,sway=-3,depth=21,radius=31},
    {dy=1,tilt=2,sway=1},
  }},
  -- The stalk buckles, the cap rebounds once, then drapes over the roots.
  {"defeat",100,{
    {dx=-3,tilt=-5,eye=0},{dx=-5,dy=-2,tilt=-8,far={7,3},eye=0},
    {dx=-4,dy=1,tilt=-7,flick=2,eye=0},
    {dx=-3,dy=5,height=7,width=18,tilt=-4,depth=20,eye=0},
    {dx=-2,dy=10,height=5,width=21,lift=-3,tilt=-2,depth=11,radius=36,eye=0},
    {dx=-2,dy=7,height=6,width=19,tilt=-3,depth=16,radius=33,eye=0,flick=-2},
    {dx=-2,dy=10,height=5,width=21,lift=-3,tilt=-2,depth=13,radius=35,eye=0},
    {dx=-2,dy=10,height=5,width=21,lift=-3,tilt=-2,depth=13,radius=35,eye=0},
  }},
  -- Twist back against both roots, then whip the clustered lip forward.
  -- On pose 8 the front edge is (81,46), 37 forward and 20 above ground.
  {"attack",100,{
    {dy=2,radius=30,depth=21,tilt=2},
    {dx=-1,dy=2,sway=-1,depth=22,gather=.15,eye=0},
    {dx=-3,sway=-2,lift=2,tilt=-3,gather=.35,flick=1},
    {dx=-5,sway=-3,dy=-1,lift=3,tilt=-6,gather=.6,eye=3,flick=2},
    {dx=-6,sway=-4,dy=-2,lift=4,tilt=-8,gather=.9,eye=3,radius=28},
    {dx=-6,sway=-4,dy=-1,lift=4,tilt=-8,gather=1,eye=3,radius=28,flick=-1},
    {dx=-1,sway=-3,dy=-2,lift=3,tilt=-4,gather=1,eye=3,flick=-3},
    {dx=5,sway=4,radius=28,depth=22,tilt=2,eye=0,flick=-3,spent=true,flutter=-3},
    {dx=4,sway=3,dy=3,depth=19,tilt=6,eye=0,flick=2,spent=true,flutter=-4},
    {dx=2,sway=1,dy=2,depth=21,tilt=4,flick=3,regrow=true,flutter=2},
    {dy=-1,depth=24,radius=28,tilt=0,flick=1,regrow=true},{},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      local face=name=="turn" and i>3 and -dir or dir
      draw(s:cel("puff",frame),face,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
