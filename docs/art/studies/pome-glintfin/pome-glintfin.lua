-- Pome Glintfin, N12 floating orchard. Crimson fruit eater with a
-- pear lure. Side study, 88 x 74, waterline (44,60).
local palette=require("palette")
for _,sw in ipairs({
  {"deep","#351935"},{"plum","#71173f"},{"berry","#b21539"},{"rose","#ee2840"},
  {"peach","#ff916a"},{"cream","#fff7c7"},{"apricot","#f37519"},{"gold","#ffd043"},
  {"lemon","#ffea74"},{"tangerine","#ff5422"},{"jade","#06726a"},{"leaf","#45be64"},
  {"bud","#c3ef52"},{"ice","#9bfff2"},
}) do palette[#palette+1]=sw end
local s=px.sprite{w=88,h=74,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,face,k)
  local bob,pitch,tail,fan,flutter=table.unpack(k)
  local yaw=k.yaw or 1
  local ca,sa=math.cos(pitch),math.sin(pitch)
  local function at(x,y)
    return 44+round((x*ca-y*sa)*yaw+(k.dx or 0)),46+bob+round(y*ca+x*sa)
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

  -- Three leaf-shaped rays on the back, folding towards the tail.
  for i=2,0,-1 do
    local x=9-i*7
    local h=-14-(16-i*3)*fan
    local u=x-17+flutter-8*(1-fan)
    p("deep",x+3,-12,x,h+7,u+8,h+1,u,h,u+3,h+6,u+2,h+8,x-8,-10)
    p("apricot",x+1,-13,x-2,h+7,u+8,h+2,u+2,h+1,u+5,h+6,x-7,-11)
    p("berry",x,-13,x-3,h+9,u+6,h+5,x-6,-10)
    l("gold",u+3,h+1,u+8,h+2,x-2,h+7,x+1,-13)
    l("cream",u+4,h+1,u+8,h+2)
  end

  -- A round apple belly, lit across the back and tapering into the tail.
  p("deep",-19,b-3,-12,-11,-4,-16,5,-18,14,-16,22,-11,27,-4,27,4,
    22,11,15,16,8,18,0,18,-7,15,-14,9,-19,b+3)
  p("plum",-18,b-2,-10,-10,5,-15,21,-10,26,-4,26,4,19,12,10,16,0,17,-10,11,-18,b+2)
  p("berry",-17,b,-11,-10,-4,-15,5,-17,14,-15,21,-10,26,-4,25,2,17,8,7,13,-8,10)
  p("rose",-16,b,-11,-10,-4,-15,5,-17,14,-15,21,-10,24,-6,16,3,7,6,-6,5)
  p("tangerine",-13,-7,-4,-15,5,-17,13,-15,18,-12,7,-12,-3,-9)
  l("peach",-10,-10,-4,-14,4,-16,11,-15)
  l("cream",-6,-13,-3,-14,0,-14)
  p("apricot",-10,9,0,10,11,8,24,4,19,12,12,16,6,17,0,17,-7,14)
  p("gold",-9,9,0,9,16,7,20,10,14,14,7,16,0,16,-7,13)
  p("cream",-8,9,1,8,14,7,12,11,5,14,-2,14)

  -- Staggered rows of dappled scales and the family stripe.
  for i=-2,1 do
    local x=i*5
    local y=-9+math.abs(i)*2
    l("berry",x-2,y,x,y+2,x+2,y)
    l("peach",x-1,y,x,y+1,x+1,y)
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
    l("jade",17,0,19,0,20,-1)
    e("cream",17,-4,1,1)
    l("ice",20,-3,20,-3)
  end
  -- A projecting ladle jaw with a dark bowl and curled golden rim.
  local jaw=k.jaw or 0
  local tip=32+(k.reach or 0)
  p("deep",18,5,26,0,tip,1+jaw,tip-1,6+jaw,tip-6,10+jaw,17,12,12,7)
  p("plum",20,5,26,2,tip-2,2+jaw,tip-4,6+jaw,22,6+jaw)
  p("apricot",15,7,23,6+jaw,tip-1,2+jaw,tip-2,6+jaw,tip-6,9+jaw,19,11)
  p("gold",15,7,23,6+jaw,tip-1,2+jaw,tip-3,6+jaw,tip-7,8+jaw,19,10)
  l("cream",17,7,23,6+jaw,tip-2,3+jaw,tip-1,2+jaw)
  l("peach",23,-5,26,-2,27,0)
  l("deep",24,-3,25,-2)

  -- The angling stalk bows as the pear descends over the scoop.
  local drop=k.drop or math.max(0,round(-pitch*31-bob-4))
  local x,y=27+flutter+drop*.25-math.max(0,pitch*23),-24+drop
  local arch=-37+drop*.82+tail*.3
  l("deep",9,-15,11,arch+7,16,arch+1,22,arch,x,arch+4,x,y-6)
  l("jade",10,-14,12,arch+7,16,arch+2,22,arch+1,x-1,arch+4,x-1,y-6)
  l("bud",11,-16,13,arch+7,17,arch+2,22,arch+1)
  p("jade",x-1,y-6,x+2,y-11,x+9,y-12,x+6,y-7,x+2,y-6)
  p("leaf",x,y-7,x+3,y-11,x+8,y-11,x+4,y-8)
  l("bud",x+1,y-8,x+4,y-10,x+7,y-11)
  p("apricot",x-2,y-7,x+1,y-7,x+3,y-3,x+5,y,x+5,y+4,x+2,y+7,x-3,y+7,x-6,y+4,x-6,y)
  p("gold",x-2,y-7,x+1,y-7,x+2,y-2,x+4,y+1,x+3,y+4,x-2,y+6,x-6,y+3,x-6,y)
  e(k.flash and "cream" or "lemon",x-2,y+1,4,4)
  l("cream",x-4,y+1,x-4,y-1,x-2,y-3)
  l("berry",x-2,y+6,x,y+5,x+2,y+6)

  -- Long near pectoral, opening clear of the belly on release.
  local j=math.min(19-bob,7+10*fan+flutter)
  local x=-23+fan*7
  p("deep",8,3,6,8,-2,j-1,x,j,x+6,j-5,x+2,j-5,x+10,j-10,-2,3)
  p("berry",6,4,3,8,-3,j-2,x+3,j-1,x+9,j-6,x+5,j-6,-3,5)
  p("apricot",5,4,-2,9,x+4,j-1,x+10,j-6,-4,5)
  l("lemon",4,5,-4,9,x+4,j-1)
  l("deep",2,4,-4,7,x+7,j-6)
  l("gold",6,3,7,5,5,8)
  c:outline("outline")
  if face<0 then c:map(function(x,y) return c:get(87-x,y) or false end) end
end

-- Bob, pitch in radians, tail sweep, sail spread and tip lag. The pear
-- trails the head in recoil and folds down into the water on defeat.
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
    {-2,-.11,2,.8,0,dx=-2,jaw=2,drop=6},{-3,-.24,-3,1.04,1,tuck=4,jaw=3,drop=11},
    {-3,-.14,-6,.94,0,tuck=5,jaw=2,drop=10},{-1,.12,-8,.75,-1,tuck=4,jaw=1,drop=9},
    {1,.26,-6,.57,-2,drop=11},{3,.32,-2,.4,-1,drop=15},
    {3,.23,2,.32,0,drop=18},{4,.19,4,.25,0,drop=20},
  }},
  -- Pip Spit. The lure dips to meet the lip, then springs back as the
  -- jaw flicks out. Host spawns the seed at (81,46) at 700 ms.
  {"attack",100,{
    {0,.02,-2,.95,0,drop=2},{1,.05,-4,.87,1,drop=7,jaw=2},
    {2,.08,-6,.77,1,tuck=4,drop=13,jaw=4},{3,.1,-8,.62,0,tuck=6,drop=18,jaw=6},
    {3,.08,-10,.54,0,tuck=9,drop=21,jaw=7},{2,.04,-9,.49,0,tuck=11,drop=22,jaw=4},
    {0,-.08,-7,.42,1,tuck=12,drop=18,jaw=0,shut=true},
    {-2,0,0,1.27,0,jaw=1,reach=5,flash=true,drop=7},
    {-1,-.07,5,1.13,-1,drop=1,jaw=2,reach=2},
    {1,-.03,7,1.04,-1,drop=-1,jaw=1},{1,.05,4,.93,0,drop=2},{0,.03,1,.95,1,drop=1},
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
