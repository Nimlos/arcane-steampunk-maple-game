-- Sailjaw | Far breaker study, N15. Indigo hunter with a folding sunlit sail.
-- Profile 128 x 90, belly tangent to the water at (64,80). Host supplies breach.
local palette = require("palette")
for _,swatch in ipairs({
  {"deep","#232044"},{"night","#30316a"},{"blue","#394e9e"},{"wave","#5577cb"},
  {"pool","#3abccb"},{"ice","#9bf7ec"},{"foam","#fff9dc"},{"shell","#ecd6bd"},
  {"slate","#8791b9"},{"wine","#77314a"},{"ember","#c85433"},{"amber","#fa8b24"},
  {"sun","#ffcb39"},{"ray","#fff590"},{"gum","#eb6a64"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=128,h=90,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,face,k)
  local beat,lash,sail,dip,flap,jaw=table.unpack(k)
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do
      local x,y=a[i],a[i+1]
      local h=math.max(0,(-30-y)/27)
      if x < -27 then
        local bend=math.min(1,(-x-27)/12)
        x=x+bend*beat+lash*math.max(0,(-x-39)/17)
        y=y+bend*math.min(2,beat*.42)
      elseif h>0 then
        x=x+sail*h*.8
        y=y-sail*h
      end
      if x>12 then
        local pitch=dip*(x-12)/32
        -- Fan the lower jaw down while the nose rises. Taper the pitch
        -- across the throat so the centre of mass stays on the water.
        y=y+pitch*(pitch>0 and math.min(1,-y/13) or 1)
        x=x+(k.thrust or 0)*(x-12)/32
      end
      pts[#pts+1]={64+face*round(x*(k.scale or 1)),80+math.min(-2,round(y*(k.height or 1)))}
    end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end

  -- Forked scythe tail with a longer upper lobe.
  p("deep",-31,-21,-44,-34,-56,-39,-51,-31,-46,-26,-44,-20,-45,-16,-52,-5,-43,-8,-34,-16)
  p("blue",-31,-21,-44,-33,-53,-37,-43,-25,-40,-18)
  p("wave",-36,-24,-44,-32,-53,-37,-48,-32)
  p("blue",-43,-16,-50,-6,-43,-10,-38,-15)
  p("sun",-55,-38,-46,-35,-42,-31,-49,-31)
  l("ray",-55,-38,-48,-35)
  p("amber",-51,-6,-48,-11,-45,-8)
  l("pool",-43,-23,-39,-20,-35,-20)

  -- Sail membrane fans from the back. A hooked leading ray and trailing
  -- scallops keep its profile clear as it folds in the current.
  p("wine",-27,-25,-19,-34,-25,-33,-19,-41,-23,-41,-17,-47,-19,-57,-12,-56,-3,-52,5,-45,10,-35,16,-28)
  p("amber",-26,-26,-16,-35,-23,-34,-16,-42,-21,-42,-16,-47,-18,-56,-9,-54,0,-49,7,-39,11,-30)
  p("sun",-18,-56,-10,-54,0,-49,7,-38,11,-29,1,-33,-14,-44,-10,-44,-16,-48)
  p("ray",-18,-56,-10,-54,-2,-50,4,-43,8,-35,-1,-45,-8,-50)
  l("foam",-17,-56,-11,-55,-6,-53)
  p("ember",-13,-52,-4,-41,3,-30,-7,-40)
  p("ember",-17,-40,-4,-35,2,-29,-8,-32)
  l("sun",-21,-35,-16,-40,-11,-38)
  l("ray",-21,-42,-16,-46,-11,-44)
  p("night",-24,-26,-16,-31,-6,-32,7,-29,-2,-26)

  -- Torpedo-shaped trunk, countershaded belly and broken surf bars.
  p("night",-41,-22,-30,-23,-15,-29,0,-32,11,-32,24,-29,37,-24,44,-19,44,-16,38,-14,23,-12,20,-3,11,-2,-4,-2,-17,-7,-30,-15,-40,-17)
  p("blue",-40,-21,-28,-23,-15,-28,0,-32,10,-32,23,-29,36,-24,43,-19,34,-18,20,-19,13,-16,-4,-16,-19,-19,-34,-18)
  p("wave",-33,-22,-15,-28,0,-32,10,-32,23,-29,37,-23,27,-24,20,-25,0,-25,-18,-22)
  p("pool",-29,-23,-11,-29,1,-32,11,-32,23,-29,8,-30,-8,-27)
  l("ice",-15,-28,-4,-31,5,-32,10,-32)
  l("foam",-9,-30,-5,-31)
  for _,x in ipairs({-21,-12,-3}) do
    local y=-28-x*.33
    p("night",x,y,x+5,y-1,x+1,y+4,x,y+8,x-2,y+4)
    l("pool",x-1,y+4,x-2,y+6)
  end
  p("slate",-35,-16,-20,-14,-12,-13,1,-12,16,-15,24,-14,21,-8,20,-5,13,-2,-3,-2,-16,-7)
  p("shell",-14,-11,5,-11,16,-15,23,-15,21,-8,20,-5,2,-5)
  l("ice",-31,-17,-20,-16,-16,-15)
  l("foam",-24,-16,-22,-16)
  for i=0,2 do
    local x=7+i*4
    p("deep",x,-22,x-1,-17,x+1,-12,x-3,-16,x-2,-20)
    l("pool",x-3,-20,x-4,-17)
  end

  -- The mouth opens at the hinge beneath the eye.
  local gape=math.min(10,jaw)
  p("outline",18,-16,25,-17,41,-17,39-gape,-14,36-gape,-10+jaw,25,-7,20,-11)
  p("wine",21,-14,33-gape*.6,-14,31-gape*.5,-10+jaw,25,-9)
  p("gum",25,-11,33,-11+jaw,35,-9+jaw,28,-9)
  p("slate",20,-11,27,-8,39,-12+jaw,36,-8+jaw,29,-5+jaw,20,-4,12,-3)
  p("shell",21,-11,26,-8,39,-11+jaw,36,-9+jaw,30,-7+jaw,25,-7)
  if jaw>=2 then
    local tooth=math.min(8,jaw)
    for i=0,2 do
      local x=28+i*4
      p("foam",x,-9+tooth,x+2,-13+tooth,x+3,-10+tooth)
    end
  end
  p("shell",20,-16,34,-19,43,-18,43,-16,32,-14,25,-14)
  for i=0,3 do
    local x,y=25+i*4,-14-math.floor(i/2)
    p("foam",x,y,x+3,y,x+1,y+2+i%2)
  end
  l("deep",39,-19,41,-19)
  p("ice",29,-26,32,-25,36,-20,32,-21)
  p("ice",35,-24,38,-22,40,-20,37,-20)
  l("foam",30,-26,32,-25)
  p("deep",16,-26,26,-23,31,-22,28,-18,22,-18,19,-20)
  if not k.shut then
    p("sun",20,-24,29,-22,27,-19,23,-19,21,-21)
    p("outline",25,-23,27,-22,26,-19,24,-20)
    l("foam",22,-22,23,-22)
  else
    p("blue",18,-25,30,-22,27,-19,20,-20)
    l("outline",20,-21,25,-19,29,-20)
  end
  l("ice",15,-27,20,-26,26,-24)

  -- Near pectoral fin flares out as the shark brakes.
  local f=-18+flap
  p("deep",2,-16,7,-11,3,-7,-7,-4,f,-3,f+5,-6,f+10,-12,-3,-16)
  p("blue",-2,-15,4,-13,0,-9,f+3,-4,f+11,-12)
  p("wave",-2,-15,2,-14,f+7,-7,f+11,-12)
  l("pool",-2,-15,f+11,-12,f+7,-8)
  p("amber",f+1,-4,f+7,-8,f+9,-5)
  l("sun",f+2,-4,f+7,-8)
  c:outline("outline")
end

-- Two narrow passing poses. The nose swings through centre while the tail
-- passes behind the fan and the near flipper changes sides.
local function bank(c,face)
  local function p(col,...)
    local pts,a={},{...}
    for i=1,#a,2 do pts[#pts+1]={64+face*a[i],80+a[i+1]} end
    c:poly(pts,col)
  end
  p("wine",-12,-26,-9,-38,-14,-52,-8,-49,0,-33,1,-26)
  p("sun",-12,-50,-6,-45,0,-31,-7,-29)
  p("amber",-11,-47,-4,-34,-10,-34)
  p("night",-10,-17,-29,-7,-20,-7,0,-11,25,-6,16,-14,6,-17)
  p("sun",-29,-7,-23,-10,-21,-7)
  p("deep",-17,-20,-13,-28,-5,-32,4,-32,14,-27,18,-20,17,-12,10,-4,4,-2,-6,-2,-13,-7)
  p("blue",-16,-19,-12,-28,-2,-32,7,-31,15,-25,17,-18,2,-13)
  p("pool",-11,-28,-4,-32,4,-32,10,-29,1,-30)
  p("slate",-13,-16,13,-15,14,-10,8,-4,4,-2,-4,-2,-11,-7)
  p("shell",-10,-15,13,-14,11,-8,4,-5,-4,-6)
  p("outline",-8,-13,4,-14,14,-14,12,-10,6,-8,-3,-9)
  for i=-6,10,4 do p("foam",i,-14,i+3,-14,i+1,-11) end
  for _,x in ipairs({-9,12}) do
    p("deep",x-3,-24,x+4,-23,x+3,-18,x-2,-18)
    p("sun",x-2,-23,x+3,-22,x+2,-19,x-1,-19)
    p("outline",x,-22,x+1,-22,x+1,-19)
  end
  p("wave",-5,-19,2,-24,8,-23,14,-18,11,-14,-3,-14)
  p("ice",-2,-20,0,-22,7,-22,11,-19,4,-20)
  p("shell",-4,-16,11,-16,10,-14,-2,-14)
  c:outline("outline")
end

-- Tail root sweep, tip lag, sail extension, snout pitch, fin reach, gape.
local clips={
  {"idle",150,{
    {0,0,0,0,0,0},{1,-1,1,-1,1,1},{2,0,2,-1,3,1},{2,2,2,0,4,0},
    {0,3,1,1,3,0},{-1,2,-1,1,1,0},{-2,0,-2,0,-1,0},{-1,-1,-1,0,-1,0},
  }},
  {"patrol",100,{
    {0,-3,-3,0,0,0},{4,-2,-4,1,-2,0},{6,2,-3,1,-3,1},{3,6,-2,0,-2,1},
    {0,4,0,-1,0,1},{-3,2,0,-1,3,0},{-4,0,-1,-1,4,0},{-2,-2,-2,0,2,0},
  }},
  {"turn",100,{
    {0,2,0,0,2,0},{6,4,1,-1,-2,1,scale=.75},{front=true},
    {front=true},{4,7,-3,2,2,1,scale=.72},{1,4,-2,1,3,0},
  }},
  {"pursuit",50,{
    {-1,-3,-8,0,-5,2},{5,-2,-9,1,-6,2},{8,4,-10,2,-7,1},{4,8,-10,1,-7,1},
    {0,6,-9,0,-6,2},{-4,4,-7,-1,-5,3},{-5,1,-6,-2,-4,3},{-2,-2,-7,-1,-4,2},
  }},
  {"hurt",50,{
    {3,-2,4,-5,3,5,shut=true},{8,2,7,-9,6,8,scale=.9,shut=true},
    {6,7,3,-6,5,6,scale=.94,shut=true},{1,6,-3,-2,2,3},{-2,1,-1,1,0,1},
  }},
  {"defeat",100,{
    {2,1,2,-2,1,3},{4,2,5,-6,4,7},{7,4,1,-3,3,5},
    {5,6,-4,4,-1,2,height=.91},{-1,4,-12,9,-4,1,height=.78},
    {-3,0,-17,10,-6,0,height=.61},{0,-1,-18,9,-7,0,height=.65},
    {1,1,-18,10,-7,0,height=.64},
  }},
  {"attack",100,{
    {1,-2,3,2,1,0},{3,0,8,5,3,0},{6,4,13,9,5,0},
    {8,6,17,12,6,0},{7,9,18,13,6,0},{0,6,13,4,-1,3},
    {-4,2,4,-7,-5,10,thrust=1},{-3,-1,-5,-10,-7,12,thrust=1},
    {2,-2,-11,-4,-6,0},{5,2,-9,3,-3,0},{3,5,-5,2,1,1},{0,2,-1,0,1,0},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      local face=name=="turn" and i>3 and -dir or dir
      if name=="defeat" then k.shut=true end
      local render=k.front and bank or draw
      render(s:cel("shark",frame),face,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
