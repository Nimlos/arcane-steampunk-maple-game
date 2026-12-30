-- Glintfin, N03. Right-facing inlet fish with a signal stripe and a pair
-- of cyan sails. Waterline (44,60). Host supplies wake and breach path.
local palette=require("palette")
for _,sw in ipairs({
  {"deep","#212051"},{"plum","#743166"},{"berry","#b42e61"},{"rose","#f6477a"},
  {"peach","#ff938d"},{"cream","#fff7d4"},{"apricot","#ec773d"},{"gold","#ffd049"},
  {"violet","#424093"},{"iris","#7671d1"},{"steel","#7c8db6"},{"silver","#cddfed"},
  {"lagoon","#10507d"},{"reef","#008eb2"},{"cyan","#13dae6"},{"ice","#9bfff2"},
}) do palette[#palette+1]=sw end
local s=px.sprite{w=88,h=74,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,face,k)
  local bob,pitch,tail,fan,flutter=table.unpack(k)
  local yaw=k.yaw or 1
  local ca,sa=math.cos(pitch),math.sin(pitch)
  local function at(x,y)
    return 44+round((x*ca-y*sa)*yaw+(k.dx or 0)),50+bob+round(y*ca+x*sa)
  end
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do pts[#pts+1]={at(a[i],a[i+1])} end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,y,w,h)
    local u,v=at(x,y)
    c:ellipse(u,v,math.max(1,round(w*yaw)),h,col,true)
  end

  -- Forked caudal, both tips lag the stem. The tail sweeps toward the
  -- viewer during the coil, exposing the gold underside.
  local tuck=k.tuck or 0
  local a=-19+tuck*.18
  local b=tail*.42
  local theta=-tail*.057
  local ct,st=math.cos(theta),math.sin(theta)
  for _,side in ipairs({1,-1}) do
    local function rays(...)
      local path={...}
      for i=1,#path,2 do
        local x=path[i]*(1-tuck*.024)
        local y=side*path[i+1]*(1+flutter*.065)
        path[i],path[i+1]=a+x*ct-y*st,b+x*st+y*ct
      end
      return table.unpack(path)
    end
    p("deep",rays(3,-2,-6,6,-11,11,-17,12,-13,5,-15,3,-5,0,4,0))
    p("berry",rays(2,0,-6,5,-11,10,-15,11,-11,5,-4,0))
    p("rose",rays(-3,2,-11,10,-15,11,-9,6))
    l("gold",rays(-15,11,-11,10,-6,5))
    l("peach",rays(-11,8,-5,1))
  end
  p("plum",-8,-6,a-3,b-4,a-6,b,a-3,b+4,-8,7)
  p("rose",-9,-6,a-4,b-2,a-4,b+1,-9,4)
  l("gold",a-3,b,a+2,b-1,-10,-2)

  -- The top sail curves back from the crown. Fold from the short ray
  -- outward, leaving a slim luminous edge visible even at speed.
  local h=-14-14*fan
  local u=-23+flutter
  p("deep",10,-11,4,h+5,-6,h,u,h-1,u+7,h+5,u+2,h+6,-13,h+10,-16,h+11,-7,-6)
  p("reef",8,-11,3,h+6,-6,h+1,u+3,h,u+9,h+5,u+5,h+6,-8,-8)
  p("cyan",6,-13,2,h+6,-6,h+1,u+3,h,u+10,h+5,-5,h+6)
  l("ice",u+3,h,-6,h+1,1,h+5)
  l("deep",3,-11,-4,h+6,u+6,h+2)
  l("cyan",-3,-11,-8,h+8,u+6,h+6)

  -- Body, belly reflection and the indigo mantle.
  p("deep",-19,b-3,-12,-8,-3,-13,6,-14,14,-13,20,-10,25,-5,27,0,26,4,
    22,8,15,12,6,14,-3,13,-12,8,-19,b+3)
  p("plum",-18,b-2,-9,-7,4,-10,19,-9,24,-4,25,4,14,11,3,13,-8,9,-18,b+2)
  p("berry",-17,b,-10,-7,8,-10,23,-6,25,2,18,8,6,11,-7,7)
  p("rose",-16,b,-11,-6,0,-10,15,-9,23,-6,25,-1,18,6,3,7,-7,4)
  p("violet",-15,-4,-10,-8,-2,-12,9,-13,17,-11,23,-6,13,-7,7,-5,1,-7,-9,-4)
  p("deep",-14,-4,-6,-8,1,-9,10,-8,17,-10,22,-7,10,-4,2,-6)
  l("iris",-11,-7,-3,-11,5,-12,11,-12)
  l("ice",-7,-9,-3,-11,1,-11)
  p("steel",-10,6,3,8,16,6,24,4,21,8,14,11,6,13,-2,12)
  p("silver",-6,6,7,7,25,2,21,7,12,10,3,11)
  p("cream",5,7,24,3,19,7,11,9)

  -- Staggered scale rows and the signal stripe.
  for i=-2,1 do
    local x=i*5
    local y=-4+math.abs(i)
    p("berry",x-2,y,x,y-2,x+2,y,x,y+2)
    l("peach",x-1,y,x,y-1,x+1,y)
    l("plum",x,3,x+2,5,x+4,3)
  end
  for i=-3,1 do
    local x,y=i*5+1,math.floor(i*i*.32)-2
    p("apricot",x-3,y,x,y-2,x+3,y,x,y+3)
    p(k.flash and "cream" or "gold",x-2,y,x,y-2,x+2,y,x,y+1)
    l("cream",x-1,y-1,x,y-2,x+1,y-1)
  end
  -- Crescent gill and amber-ringed eye.
  l("plum",11,-6,8,-2,8,3,12,7,16,7)
  l("peach",11,-5,9,-2,9,2,12,5)
  l("gold",10,2,13,5,16,5)
  e("deep",17,-2,6,6)
  e("gold",17,-2,5,5)
  e("apricot",17,-1,4,4)
  e("outline",18,-2,4,4)
  if k.shut then
    e("rose",17,-2,6,5)
    l("deep",13,-3,17,-1,21,-3)
  else
    l("reef",17,0,19,0,20,-1)
    e("cream",17,-4,1,1)
    l("ice",20,-3,20,-3)
  end
  local jaw=k.jaw or 0
  p("deep",21,3,27,1,26,3+jaw,23,5+jaw)
  p("gold",21,4,26,3+jaw,23,6+jaw,20,6)
  l("cream",21,4,24,4+jaw)
  l("peach",23,-3,25,-1,26,1)

  -- Long near pectoral, opening clear of the belly on release.
  local j=math.min(19-bob,7+10*fan+flutter)
  local x=-23+fan*7
  p("deep",8,3,6,8,-2,j-1,x,j,x+6,j-5,x+2,j-5,x+10,j-10,-2,3)
  p("reef",6,4,3,8,-3,j-2,x+3,j-1,x+9,j-6,x+5,j-6,-3,5)
  p("cyan",5,4,-2,9,x+4,j-1,x+10,j-6,-4,5)
  l("ice",4,5,-4,9,x+4,j-1)
  l("deep",2,4,-4,7,x+7,j-6)
  l("gold",6,3,7,5,5,8)
  c:outline("outline")
  if face<0 then c:map(function(x,y) return c:get(87-x,y) or false end) end
end

-- Bob, pitch in radians, tail sweep, sail spread and tip lag. Keep the
-- gills pulsing through the pause at the very top of the idle stroke.
local clips={
  {"idle",150,{
    {0,0,0,1,0},{-1,-.04,2,.97,1},{-2,-.05,3,.9,1,jaw=1},
    {-2,-.02,1,.81,0,jaw=1},{-1,.02,-1,.76,-1},
    {0,.04,-3,.82,-1,shut=true},{1,.04,-3,.91,-1},{1,.02,-2,.98,0},
  }},
  {"patrol",100,{
    {0,-.04,0,.68,0},{-1,-.07,3,.58,1,tuck=2},{-1,-.06,5,.47,1,tuck=4},
    {-1,-.03,4,.48,0,tuck=2},{0,0,0,.54,-1},{1,.04,-4,.64,-1,tuck=2},
    {1,.05,-6,.76,0,tuck=4},{1,.01,-4,.75,1,tuck=2},
  }},
  {"turn",100,{
    {0,0,-2,.7,1},{-1,.06,-6,.91,1,yaw=.78,tuck=4},
    {-2,.1,-10,1.14,0,yaw=.52,tuck=8},{-2,.07,-7,1.17,-1,yaw=.52,tuck=10},
    {-1,0,2,.96,-1,yaw=.78,tuck=5},{0,-.03,3,.74,0},
  }},
  {"pursuit",50,{
    {-1,.04,0,.33,1},{0,.09,7,.28,1,tuck=4},{1,.1,10,.23,0,tuck=7},
    {1,.06,7,.18,-1,tuck=4},{0,.02,0,.21,-2},{-1,-.03,-7,.28,-1,tuck=3},
    {-2,-.05,-10,.38,0,tuck=6},{-2,-.02,-7,.4,1,tuck=3},
  }},
  {"hurt",50,{
    {0,-.04,-3,.68,1,dx=-2,shut=true},{-4,-.23,-4,1,1,dx=-5,tuck=6,shut=true,jaw=3},
    {-5,-.17,0,1.12,1,dx=-4,tuck=5,shut=true,jaw=2},
    {-3,-.08,4,.97,0,dx=-2,jaw=1},{-1,0,3,.8,-1},
  }},
  {"defeat",100,{
    {-2,-.11,2,.8,0,dx=-2,jaw=2},{-5,-.29,-3,1.04,1,tuck=4,jaw=3},
    {-6,-.14,-6,.94,0,tuck=5,jaw=2},{-3,.12,-8,.75,-1,tuck=4,jaw=1},
    {1,.34,-6,.57,-2},{4,.45,-2,.4,-1},{4,.36,2,.32,0},{4,.31,4,.25,0},
  }},
  -- Shoal Breach. Curl into the bubble ring, snap straight and flash
  -- the scales as both sails open at 700 ms. Host advances 23 and lifts 11.
  {"attack",100,{
    {0,.06,-2,.9,0},{2,.15,-6,.71,-1,tuck=3},{3,.23,-10,.48,-2,tuck=7,dx=-2},
    {4,.25,-13,.37,-2,tuck=12,dx=-4},{4,.19,-16,.28,-2,tuck=16,dx=-5},
    {2,-.04,-13,.42,-1,tuck=13,dx=-4},{-2,-.27,-9,.84,0,tuck=6,jaw=2},
    {-5,-.37,-6,1.55,1,jaw=4,flash=true},{-4,-.18,-2,1.29,1,jaw=2},
    {-2,.05,4,1,0,jaw=1},{1,.16,7,.68,-1,tuck=2},{1,.06,3,.74,-1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      if name=="defeat" then k.shut=true end
      draw(s:cel("fish",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
