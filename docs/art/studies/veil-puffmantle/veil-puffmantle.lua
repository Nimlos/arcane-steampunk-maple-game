-- Veil Puffmantle, Wet lichen line. Fog peninsula variant, 88 x 80.
-- Host moves the ground anchor (44,66) and sends Mist Roll on pose 8.
local palette=require("palette")
for _,swatch in ipairs({
  {"night","#302039"},{"mulberry","#54304b"},{"blush","#b4606b"},
  {"root","#254040"},{"fern","#447453"},{"moss","#86ae47"},{"bud","#d0df68"},
  {"wine","#812b50"},{"rose","#cc4566"},{"gill","#ff7793"},{"pink","#ffc6b2"},
  {"reef","#24426a"},{"kelp","#1c7280"},{"lagoon","#21aaa5"},
  {"pool","#65dabb"},{"spindrift","#b2f4d0"},{"pearl","#efffdc"},
  {"haze","#6277a1"},{"mist","#9cd6e3"},{"silver","#dbf7fa"},
  {"coral","#ff614d"},{"apricot","#ff9c4d"},{"cream","#fff6d0"},
  {"dew","#fffef4"},{"gold","#ffe049"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=88,h=80,palette=palette}
local function round(x) return math.floor(x+.5) end

-- Pearl colonies wrap around the parasol, with a bright lip on the
-- sunward side. The two outer colonies disappear over its shoulders.
local spots={
  {-23,-6,4,3},{-16,-11,2,2},{-14,-14,1,1},{-5,-13,5,4},
  {0,-10,1,1},{4,-8,2,2},{12,-15,4,2},{18,-6,5,4},
  {13,-4,1,1},{23,-11,2,1},{-7,-3,2,1},{-20,-17,4,3},
}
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
  -- A dark plum puffball wears a ragged collar of fresh growth.
  local h=k.height or 11
  local w=k.width or 14
  oval(0,0,w,h,"night")
  oval(-3,-1,w-4,h-2,"mulberry")
  for i=-2,2 do
    local a,b=i*5,h-3-math.abs(i)
    oval(a,b,4,3,"root")
    oval(a-1,b-1,3,2,i>0 and "fern" or "moss")
    line(a-2,b+1,a-4,b+2,i>0 and "fern" or "moss")
    if i<1 then line(a-2,b-2,a,b-1,"bud") end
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
  -- Gills branch into a pair of lace panels. Water weights the tips.
  -- On intake the panels unroll until the outer drops meet the roots.
  for _,side in ipairs({-1,1}) do
    local prev
    for i=0,4 do
      local u=side*(.54+.1*i)
      local a=dir*(cx-x)+round(radius*u)
      local b=rim(u)-y
      local spread=k.spread or 0
      local swing=k.drag or -(k.flick or 0)
      local len=({8,13,9,15,7})[i+1]
      local bottom=math.min(63-y,round((b+len)*(1-spread)+(63-y-i%2)*spread))
      if bottom>b+2 then
        local tip=a+swing+side*round(spread*(i-1))
        local mid=round((bottom+b)/2)
        local bend=a+round(swing*.35)+side
        for t=0,1 do
          local col=t==0 and "mist" or "haze"
          line(a+t,b,bend+t,mid,col)
          line(bend+t,mid,tip+t,bottom,col)
        end
        if prev then
          line(prev[1],prev[2],bend,mid,"mist")
          line(prev[3],prev[4]-1,bend,mid,"silver")
        end
        line(bend,mid,tip,bottom,"silver")
        if i%2==1 or spread>.6 then
          oval(tip,bottom,1,1,"lagoon")
          line(tip-1,bottom,tip,bottom-1,"dew")
        end
        prev={bend,mid,tip,bottom}
      end
    end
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
      if lift>=5 and rib>.8 then col=k.charge and "cream" or "pink" end
      c:px(a,b+j,j==edge and "mulberry" or col)
    end
    -- The crown is taller than its sides and has soft scallops along
    -- the lip. Work in cap coordinates so each freckle follows the squash.
    local top=math.max(2,round(depth*fold*(1-.35*u*u)))
    local bottom=round(2*math.cos(5*math.pi*u)+.5)
    for j=-top,bottom do
      local p,q=u*29,j*23/depth
      local bright=-.55*u-.042*q
      local col=bright>1 and "spindrift" or (bright>.7 and "pool" or (bright>.22 and "lagoon" or (bright>-.24 and "kelp" or "reef")))
      if j>-top+1 and j<bottom-1 then
        for _,patch in ipairs(spots) do
          local X,Y=(p-patch[1])/patch[3],(q-patch[2])/patch[4]
          if X*X+Y*Y<=1 then
            col=X+Y>.75 and "kelp" or (X+Y>-.5 and "spindrift" or "pearl")
          end
        end
      end
      if j==-top and u<0 then col="dew"
      elseif j==bottom then col="wine"
      elseif j==bottom-1 then col="coral"
      elseif j==bottom-2 then col=k.charge and "cream" or "pink"
      elseif j==bottom-3 then col="coral"
      elseif j==bottom-4 then col="rose" end
      c:px(a,b+j,col)
    end
  end
  -- A clump of moss on the uphill shoulder cradles two drops.
  local ax=dir*(cx-x)-round(radius*.54)
  local ay=rim(-.54)-y-round(depth*.71)
  local flick=k.flick or 0
  for i=-1,1 do
    line(ax,ay,ax-3+i*5+flick,ay-4-i,"root")
    oval(ax-2+i*3+flick,ay-3-i,3,2,"fern")
    oval(ax-3+i*3+flick,ay-4-i,2,1,"moss")
  end
  line(ax-3,ay-1,ax-7+flick,ay-5,"bud")
  for _,drop in ipairs({{-4,-6,2},{1,-8,3}}) do
    local a,b,r=ax+drop[1]+flick,ay+drop[2],drop[3]
    oval(a,b,r,r,"night")
    oval(a,b-1,r-1,r-1,"kelp")
    line(a-1,b-2,a,b-2,"mist")
    line(a-1,b-2,a-1,b-2,"dew")
  end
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
      depth=({24,22,21,23})[j],radius=({28,30,31,29})[j]}
    if run then
      k.dx,k.tilt,k.flick,k.eye=3,k.tilt+3,k.flick-2,3
      k.dy=k.dy+1
      k.lift=3
      k.sway=k.sway+2
      k.drag=({-4,-6,-5,-3})[j]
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
  -- Unfurl to ground, lean into the roll and flick the front hem open.
  -- The host starts the wave 36 forward and 5 above the floor on pose 8.
  {"attack",100,{
    {dy=1,radius=30,depth=21,spread=.08,drag=-1},
    {dy=2,radius=31,depth=19,spread=.25,drag=1,eye=0},
    {dx=-1,lift=3,tilt=-1,spread=.55,drag=2,eye=3,flick=1},
    {dx=-2,dy=-2,lift=6,depth=24,radius=30,tilt=-2,spread=.8,eye=3,flick=2},
    {dx=-3,dy=-3,lift=8,depth=23,radius=32,tilt=-2,spread=1,eye=3,flick=1,charge=true},
    {dx=-3,dy=-3,lift=9,depth=21,radius=34,tilt=-1,spread=1,eye=3,flick=-1,charge=true},
    {dx=-1,dy=-2,lift=7,depth=22,radius=34,tilt=2,spread=1,eye=0,flick=-3,charge=true},
    {dx=2,dy=7,height=6,width=19,lift=-2,depth=12,radius=35,tilt=-3,spread=1,drag=2,eye=0,flick=-4,charge=true},
    {dx=-2,dy=5,height=7,width=18,lift=-1,depth=15,radius=33,tilt=-5,spread=.45,drag=7,eye=0,flick=1},
    {dx=-2,dy=-1,lift=2,depth=23,radius=29,tilt=-2,spread=.15,drag=5,flick=3},
    {dy=-2,depth=25,radius=28,tilt=2,drag=-2,flick=1},{},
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
