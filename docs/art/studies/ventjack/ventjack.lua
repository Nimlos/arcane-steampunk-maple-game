-- Ventjack, N14 steam vents. The survey bell walks on a pair of steel
-- clamps. Ground (56,82). A separate host effect carries Pressure Line.
local palette=require("palette")
for _,sw in ipairs({
  {"ink","#292239"},{"slate","#39465c"},{"blue","#627c97"},{"shine","#bbdae2"},
  {"oxide","#6c3135"},{"bronze","#ac5126"},{"amber","#e98b26"},{"gold","#ffc84a"},
  {"cream","#fff29c"},{"white","#ffffee"},{"wine","#8d1534"},{"red","#e92629"},
  {"flare","#ff8051"},{"turq","#10758a"},{"aqua","#22e6dd"},
  {"pool","#351464"},{"plum","#6726ae"},{"wave","#b163ff"},{"foam","#ffcfff"}
}) do palette[#palette+1]=sw end
local s=px.sprite{w=112,h=92,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,face,k)
  local dx,dy=k.dx or 0,k.dy or 0
  local turn=k.turn or 0
  local ox,oy=0,0
  local function points(...)
    local a,t={...},{}
    for i=1,#a,2 do t[#t+1]={ox+a[i],oy+a[i+1]} end
    return t
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,y,w,h) c:ellipse(ox+x,oy+y,w,h or w,col,true) end
  local function r(col,x,y,w,h) c:fill(ox+x,oy+y,w,h,col) end

  -- A pinned parallel linkage follows each planted steel shoe.
  local function leg(side)
    local near=side<0
    local stride,lift=0,0
    if k.step then
      local i=(k.step+(near and 0 or 4))%8+1
      stride=({8,4,0,-4,-8,-6,0,6})[i]
      lift=(k.run and {0,0,0,0,0,6,9,5} or {0,0,0,0,0,3,6,4})[i]
    end
    local spread=near and k.rear or k.front
    local u=side*(11+(spread or 0)-math.floor(turn/5))+stride-3
    local v= -6-lift-(near and (k.up or 0) or k.down or 0)
    local x=side*8+dx-3
    local y=-20+dy
    local a=round((x+u)/2)+side*6
    local b=math.min(y+6,v-3)
    ox,oy=56,82
    p("outline",x-5,y,x+5,y,a+4,b,u+4,v+3,u-4,v+3,a-4,b)
    p("slate",x-3,y,x+3,y,a+3,b,u+3,v+2,u-2,v,a-3,b)
    l("blue",a-2,b,u-2,v)
    l("shine",a,b,u,v)
    e("outline",a,b,4)
    e(near and "amber" or "bronze",a,b,3)
    e("ink",a,b,2)
    r(near and "cream" or "gold",a-1,b-1,2,2)
    ox,oy=56+u,82+v
    p("ink",-6,4,-5,-1,-3,-3,3,-3,7,0,8,4)
    p(near and "bronze" or "oxide",-6,2,-4,-2,3,-2,6,0,7,2)
    p(near and "gold" or "amber",-5,1,-3,-2,2,-2,5,0,5,1)
    l(near and "cream" or "gold",-4,0,-3,-1,1,-1)
    for i=-5,5,5 do r("blue",i,3,3,1) end
  end
  leg(1)
  leg(-1)
  local x,y=53+dx,56+dy
  ox,oy=x,y

  -- Twin vent stacks with sliding check valves.
  for i=0,1 do
    local h=-17-i*5+(k.valve or 0)
    local a=-19+i*7+turn
    r("ink",a-3,h,7,17)
    r("bronze",a-2,h,4,16)
    r("amber",a-2,h,2,12)
    r("outline",a-4,h-1,9,5)
    r("slate",a-3,h,7,3)
    r("shine",a-3,h,4,1)
    r("red",a-2,h+2,5,1)
  end

  -- Outer bronze bell, enamel shoulder, inset black face.
  e("ink",0,0,20,13)
  e("oxide",0,-1,20,13)
  e("bronze",-1,-3,19,12)
  e("amber",-2,-5,17,11)
  e("gold",-4,-8,14,8)
  p("cream",-16,-11,-10,-15,-4,-15,-7,-13,-13,-11)
  l("white",-13,-13,-9,-15,-7,-15)
  p("oxide",-20,-1,-14,-7,4,-9,16,-7,20,-2,20,2,-20,4)
  p("bronze",-20,-2,-14,-8,4,-10,16,-8,19,-4,-3,-6)
  l("cream",-19,-4,-14,-8,-5,-9)
  p("ink",-16,5,-12,10,12,10,17,4,18,8,12,13,-13,13,-18,8)
  l("amber",-16,7,-12,10,12,10,16,7)
  l("gold",-16,6,-12,9,-7,9)

  local a=x+26-round(turn*1.5)+(k.extend or 0)
  local b=y+(k.ram or 0)
  ox,oy=a,b
  p("ink",-14-(k.extend or 0),y-b+5,-6,2,1,2,1,9,-6,9,-14-(k.extend or 0),y-b+10)
  l("blue",-13-(k.extend or 0),y-b+6,-6,4,-1,4)
  ox,oy=x+10-turn,y
  e("outline",0,0,10,8)
  e("slate",0,0,9,7)
  e("ink",1,-1,8,6)
  e("outline",1,-1,7,5)
  if k.off then
    l("blue",-3,-2,4,1)
  elseif k.shut then
    l("aqua",-3,-2,3,0,-3,1)
  else
    local col=k.heat and "flare" or "aqua"
    e(k.heat and "wine" or "turq",2,0,5,5)
    e(col,2,-1,4,4)
    e("outline",3,-1,2,3)
    r("white",0,-4,3,2)
    r("white",5,0,1,1)
  end
  if k.aim then p("bronze",-7,-5,8,-6,8,-1) end
  p("amber",-12,-7,-6,-10,4,-9,11,-7,12,-5,-4,-7)
  l("gold",-11,-8,-6,-10,3,-9,10,-7)
  l("cream",-6,-10,-2,-10)

  -- Liquid sloshes against the curved glass of the rear inspection port.
  ox=x-9-math.floor(turn*.55)
  e("outline",0,0,10)
  e("bronze",0,0,9)
  e("gold",-1,-1,8)
  e("ink",0,0,7)
  e("turq",0,0,6)
  for a=-6,6 do
    local base=math.floor(math.sqrt(39-a*a))
    local top=round(-1+1.3*math.sin((k.phase or 0)+a*.4))
    for b=math.max(top,-base),base do
      r(b==top and "wave" or b<=top+2 and "plum" or "pool",a,b,1,1)
    end
  end
  r("foam",-4,-4,3,2)
  r("white",-5,-3,2,3)
  r("wave",2,3,2,1)
  r("white",-7,-6,2,1)
  l("amber",6,6,8,3)

  -- Sliding carriage, drop hammer and scarlet test spike.
  ox,oy=a,b
  r("ink",-4,-15,9,22)
  r("blue",-3,-14,5,21)
  r("shine",-2,-13,2,19)
  local tip=math.min(80-b,k.tip or 17)
  p("wine",-4,4,4,4,4,tip-7,0,tip,-4,tip-7)
  p("red",-3,4,1,4,1,tip-3,0,tip,-3,tip-7)
  l("flare",-2,6,-2,tip-7,0,tip-2)
  if k.heat then l("cream",-1,7,-1,tip-5,0,tip) end
  for _,v in ipairs({-9,-5,2}) do
    r("outline",-6,v,13,5)
    r("bronze",-5,v+1,11,3)
    r(v==2 and "red" or "gold",-5,v+1,7,2)
    r(v==2 and "flare" or "cream",-4,v+1,2,2)
  end
  -- Redline and brass bezel follow the piston, needle races ahead.
  oy=b-16
  e("outline",0,0,9)
  e("bronze",0,0,8)
  e("gold",-1,-1,7)
  e("ink",0,0,7)
  e("shine",0,0,6)
  e("white",-1,-1,5)
  p("red",2,-5,5,-3,6,0,4,0,1,-3)
  for _,t in ipairs({{-5,0},{-4,-3},{-1,-5},{2,-5}}) do r("ink",t[1],t[2],1,2) end
  local angle=k.dial or -2.35
  l("wine",0,1,round(5*math.cos(angle)),round(5*math.sin(angle)))
  e("ink",0,1,1)
  l("cream",-7,-4,-4,-7,-2,-7)
  c:outline("outline")
  if face<0 then c:map(function(i,j) return c:get(111-i,j) or false end) end
end
local function stride(run)
  local keys={}
  for i=1,8 do
    local beat=(i-1)%4+1
    keys[i]={step=i-1,run=run,aim=run,dx=run and 3 or 0,
      dy=(run and {2,0,-3,-1} or {1,0,-2,-1})[beat],
      valve=({-2,1,2,0})[beat],ram=({-1,1,2,0})[beat],
      dial=(run and -1.6 or -2.35)+({.2,.35,0,-.2})[beat]}
  end
  return keys
end
local clips={
  {"idle",150,{
    {},{dy=1,ram=-1,dial=-2.2},{dy=2,ram=-1,valve=-1,dial=-1.95},
    {dy=1,valve=-3,dial=-1.7},{valve=-2,ram=1,dial=-1.5},
    {dy=-1,ram=2,dial=-1.85,shut=true},{dy=-1,ram=1,valve=1,dial=-2.1},
    {valve=1,dial=-2.5},
  }},
  {"patrol",100,stride(false)},
  {"turn",100,{
    {},{turn=3,dy=2,up=3,ram=-2},{turn=8,dy=-1,up=4,ram=-3},
    {turn=8,dy=-2,down=4,ram=-4},{turn=3,dy=1,down=2,ram=-3},{},
  }},
  {"pursuit",50,stride(true)},
  {"hurt",50,{
    {dx=-4,dy=-1,ram=2,shut=true,valve=-3,dial=-1.7},
    {dx=-7,dy=-4,ram=-1,shut=true,valve=-4,dial=-.5,down=5},
    {dx=-5,dy=-3,ram=-4,shut=true,dial=-1.1,down=3},
    {dx=-1,dy=2,ram=-3,dial=-2.6},{},
  }},
  {"defeat",100,{
    {dx=-3,dy=-3,valve=-2,dial=-1,shut=true},
    {dx=-5,dy=-4,ram=-4,valve=-4,dial=-.4,shut=true,down=5},
    {dx=-3,dy=1,ram=-4,valve=-5,dial=-1,shut=true,down=2},
    {dy=7,rear=5,front=3,ram=-1,dial=-2.5,shut=true},
    {dy=10,rear=9,front=5,valve=3,dial=-3,off=true},
    {dy=8,rear=8,front=4,ram=-2,valve=1,dial=-2.6,off=true},
    {dy=10,rear=9,front=5,valve=4,dial=-3,off=true,phase=0},
    {dy=10,rear=9,front=5,valve=4,dial=-3,off=true,phase=0},
  }},
  -- Clamp twice, raise the hammer along its slide, snap down on frame 8.
  -- Spike meets ground at (88,81) facing right, (23,81) facing left.
  {"attack",100,{
    {dy=1,up=3,rear=2,aim=true,ram=-2,extend=1,dial=-2},
    {dy=3,rear=6,aim=true,ram=-5,extend=3,dial=-1.7},
    {dy=1,rear=6,down=3,front=2,aim=true,ram=-6,extend=5,dial=-1.4},
    {dy=4,rear=6,front=4,aim=true,ram=-9,extend=7,dial=-1.1,valve=-2},
    {dy=2,rear=6,front=4,aim=true,ram=-11,extend=8,dial=-.7,valve=-3,heat=true},
    {dy=-1,rear=6,front=4,aim=true,ram=-13,extend=9,dial=-.4,valve=-5,heat=true},
    {dy=-3,rear=6,front=4,aim=true,ram=-10,extend=9,dial=-.2,valve=-6,heat=true,tip=21},
    {dy=6,rear=6,front=4,aim=true,ram=1,extend=9,dial=0,valve=-7,heat=true,tip=17},
    {dy=3,rear=6,front=4,shut=true,ram=2,extend=9,dial=-1,valve=2,tip=19},
    {dy=4,rear=6,front=4,shut=true,ram=-2,extend=9,dial=-1.8,valve=-1},
    {dy=1,rear=4,front=2,down=2,ram=-3,extend=6,dial=-2.6},
    {dy=-1,rear=2,up=2,ram=-1,extend=2,dial=-2.5},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      k.phase=k.phase or (i-1)*math.pi/4
      frame=frame+1
      draw(s:cel("body",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
