-- Bargewake. N12 river orchard study. Waterline (62,76).
-- The host owns the bow wave and all forward and vertical breach travel.
local palette=require("palette")
for _,sw in ipairs({
  {"abyss","#19183b"},{"shoal","#262467"},{"blue","#3047a7"},{"lake","#426bda"},
  {"pool","#0c5588"},{"teal","#008b9b"},{"foam","#23d2c2"},{"ice","#9ffce0"},
  {"wine","#722845"},{"red","#b33838"},{"sunset","#f06a34"},{"peach","#ffac55"},
  {"gold","#ffda4b"},{"cream","#fff7c8"},{"lilac","#a797ca"},{"pearl","#f0d7b6"}
}) do palette[#palette+1]=sw end
local s=px.sprite{w=124,h=94,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,face,k)
  local bob,pitch,tail,crown,fin=table.unpack(k)
  local yaw=k.yaw or 1
  local ca,sa=math.cos(pitch),math.sin(pitch)
  local function at(x,y)
    return 62+round((x*ca-y*sa)*yaw+(k.dx or 0)),51+bob+round(y*ca+x*sa)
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

  -- A double-lobed paddle. The flexible tips trail the thick stem.
  local tuck=k.tuck or 0
  local b=tail*.35
  for _,side in ipairs({1,-1}) do
    local function fan(...)
      local a={...}
      for i=1,#a,2 do
        local t=a[i]/25
        a[i],a[i+1]=-30-a[i]+t*tuck,side*a[i+1]+b+tail*t*.65
      end
      return table.unpack(a)
    end
    p("abyss",fan(0,-2,7,9,16,16,26,19,24,10,20,5,23,4,19,-1))
    p("blue",fan(1,0,9,9,16,14,25,18,22,10,15,4,21,3,17,0))
    p("teal",fan(3,2,15,13,24,17,20,10,13,5))
    p("foam",fan(7,6,16,14,24,17,19,12))
    l("gold",fan(25,18,16,15,9,10))
    l("lake",fan(9,2,16,3,20,3))
    l("ice",fan(22,15,18,13))
  end

  -- Dorsal web with five golden rays. Each ray hinges at its own root.
  local prev,rays=nil,{}
  for i,h in ipairs({11,16,21,25,22}) do
    local x=-31+10*i
    local y=-20+math.abs(i-3)*2
    local u=x-(17-2*i)*(1.55-crown*.75)
    local v=y-h*crown
    if prev then
      local a,d,r,t=table.unpack(prev)
      p("abyss",a,d+7,r,t+3,u-3,v+8,u,v+3,x,y+7)
      p("red",a,d+5,r+2,t+6,u-3,v+10,u,v+6,x,y+5)
      p("sunset",a,d,r+3,t+7,u-4,v+11,x,y+5)
    end
    prev={x,y,u,v}
    rays[i]=prev
  end
  for _,ray in ipairs(rays) do
    local x,y,u,v=table.unpack(ray)
    p("abyss",x-3,y+6,u-2,v+5,u,v,u+4,v+5,x+4,y+6)
    p("sunset",x-2,y+5,u-1,v+5,u,v+1,u+3,v+5,x+3,y+5)
    p("gold",x-1,y+2,u-1,v+5,u,v+1,u+2,v+5,x+1,y+1)
    l("cream",u,v+2,u,v+6,x-1,y)
  end

  -- Belly scutes and the high arched back.
  p("abyss",-40,b-6,-30,b-8,-17,-18,-6,-22,8,-24,22,-23,34,-19,42,-12,
    48,-4,47,10,40,17,28,23,13,26,-3,25,-17,20,-28,11,-40,b+6)
  p("shoal",-39,b-5,-30,b-7,-16,-17,4,-22,24,-21,42,-10,44,10,32,20,
    12,24,-3,23,-16,18,-28,10,-39,b+5)
  p("lilac",-21,12,-7,15,22,14,37,11,34,19,22,23,11,24,-4,23,-15,18)
  p("pearl",-12,16,7,17,28,13,32,18,22,21,9,22)
  p("blue",-39,b-4,-28,-6,-16,-16,0,-21,22,-21,38,-13,36,6,12,16,-7,16,-22,10,-36,b+3)
  p("lake",-29,-7,-15,-17,0,-22,19,-21,26,-16,12,-13,-5,-11,-16,-6)
  p("teal",-37,b-2,-21,-4,-11,-10,7,-13,17,-9,10,5,-11,9,-26,4)
  l("foam",-29,-8,-16,-17,-6,-20,6,-22,18,-22)
  l("ice",-15,-17,-6,-20,1,-21)
  -- Three staggered rows catch the sky along their upper edges.
  for row=-1,1 do
    for i=0,4 do
      local x=-23+i*8+row*3
      local y=row*7+math.floor((x+1)^2/115)-4
      if x>=-23 or row==0 then
        local bright=row==-1 or row==0 and i<3
        p("pool",x-4,y,x-1,y-3,x+4,y-2,x+4,y+2,x,y+4,x-4,y+2)
        p(bright and "teal" or "blue",x-3,y,x,y-3,x+4,y-2,x+2,y+1,x,y+2)
        l(bright and "foam" or "teal",x-3,y,x,y-3,x+2,y-3)
        if bright and i%2==0 then l("ice",x-1,y-2,x,y-3) end
      end
    end
  end

  -- A sweeping gill shield and a short blue snout.
  p("abyss",19,-19,32,-18,42,-11,48,-4,48,9,34,14,25,18,16,17,9,10,8,2,13,-12)
  p("pool",20,-18,33,-17,42,-10,47,-4,46,8,30,14,20,16,12,10,10,1,14,-11)
  p("teal",21,-18,34,-16,43,-9,47,-4,45,4,28,8,22,13,15,10,12,3,15,-9)
  p("foam",15,-7,19,-13,16,-2,17,6,22,11,16,9,13,2)
  l("gold",17,-12,13,-6,11,1,12,6,16,11,21,14)
  l("cream",14,-7,12,-2)
  p("blue",13,-17,18,-22,30,-19,39,-14,46,-7,47,-3,36,-4,24,-12)
  p("lake",16,-17,20,-21,30,-18,36,-15,22,-16)
  l("ice",19,-20,23,-20,27,-19)
  e("abyss",44,-4,2,1)
  l("foam",42,-5,44,-6)
  -- Gold iris, recessed beneath a slanting brow.
  if k.shut then
    l("abyss",23,-5,28,-1,35,-3)
    l("ice",24,-3,28,0,34,-1)
  else
    e("abyss",30,-6,9,9)
    e("sunset",30,-6,7,7)
    e("gold",30,-7,7,6)
    e("outline",32,-6,5,6)
    l("lake",30,-2,33,-2,35,-4)
    e("cream",30,-8,2,2)
    l("ice",35,-6,35,-5)
  end
  p("abyss",17,-15,23,-15,39,-10,36,-8,29,-9,22,-12)
  p("foam",18,-16,26,-16,38,-11,31,-11,22,-13)
  l("ice",20,-16,26,-16,32,-14)

  -- The broad shovel lip pivots below the eye to catch whole fruit.
  local j=k.jaw or 0
  p("outline",23,6,35,5,47,0,52,1+j,45,13+j,34,14)
  p("wine",29,7,40,5,47,2,50,2+j,44,12+j)
  p("red",34,8,44,6+j*.4,48,6+j,36,11)
  p("wine",22,7,32,8,44,5+j,49,-2+j,53,-3+j,56,0+j,55,7+j,49,14+j,40,18+j*.7,31,18,25,14)
  p("sunset",23,7,32,9,45,5+j,50,-2+j,53,-2+j,55,1+j,53,8+j,47,14+j,35,17,27,14)
  p("peach",23,7,32,9,45,5+j,50,-2+j,53,-2+j,54,1+j,49,9+j,40,13+j*.5,31,14,26,12)
  l("cream",24,7,32,9,45,5+j,50,-1+j,53,-2+j)
  l("gold",48,6+j,51,2+j,53,2+j)
  l("red",32,16,40,16+j*.7,45,14+j)

  -- Broad pectoral oar, feathering on the return stroke.
  local x,y=-17+fin*.45,21+fin
  p("abyss",13,2,17,7,13,14,5,20+fin*.5,x+3,y+3,x+7,y-2,x,y-2,x+6,y-9,-3,6,7,2)
  p("blue",12,4,15,7,10,14,3,19+fin*.5,x+6,y+1,x+13,y-4,x+2,y-3,x+8,y-9,1,6)
  p("teal",12,4,10,10,2,14+fin*.5,x+3,y-3,x+9,y-9,1,6)
  p("foam",10,4,0,9,x+4,y-3,x+9,y-9,1,6)
  l("ice",9,4,0,6,x+9,y-9,x+3,y-3)
  l("pool",9,7,1,10+fin*.3,x+5,y-4)
  l("gold",14,7,10,13,3,17+fin*.5,x+8,y)
  c:outline("outline")
  if face<0 then c:map(function(x,y) return c:get(123-x,y) or false end) end
end

-- Heave, pitch, caudal sweep, crown spread and pectoral drop.
local clips={
  {"idle",150,{
    {0,0,0,.81,0},{-1,-.02,3,.84,3},{-2,-.03,4,.86,6,jaw=1},
    {-2,-.02,2,.82,8,jaw=2},{-1,0,0,.78,6,jaw=2},
    {0,.02,-3,.74,2,jaw=1},{1,.03,-5,.74,-2,shut=true},{1,.02,-3,.78,-3},
  }},
  {"patrol",100,{
    {0,-.02,1,.65,0},{-1,-.05,6,.60,4,tuck=3},{-1,-.04,8,.56,6,tuck=6},
    {-1,-.02,5,.54,4,tuck=3},{0,.01,0,.56,-1},
    {1,.04,-6,.62,-6,tuck=3},{1,.05,-9,.67,-9,tuck=6},{1,.02,-6,.68,-6,tuck=3},
  }},
  {"turn",100,{
    {0,0,-2,.69,3},{0,.06,-8,.75,7,yaw=.78,tuck=7},
    {-1,.1,-11,.87,10,yaw=.52,tuck=12},{-1,.08,-7,.89,9,yaw=.52,tuck=11},
    {-1,.02,3,.83,6,yaw=.78,tuck=6},{0,-.02,5,.72,3},
  }},
  {"pursuit",50,{
    {-1,.01,0,.43,-10},{0,.05,8,.4,-8,tuck=6},{1,.07,13,.37,-4,tuck=10},
    {1,.05,9,.35,-2,tuck=5},{0,.02,0,.36,-5},{0,-.02,-8,.4,-9,tuck=4},
    {-1,-.04,-13,.47,-12,tuck=9},{-1,-.03,-9,.49,-13,tuck=5},
  }},
  {"hurt",50,{
    {0,-.06,-3,.7,1,dx=-2,shut=true},{-2,-.17,-6,.81,5,dx=-6,tuck=7,shut=true,jaw=5},
    {-3,-.13,-2,.92,9,dx=-5,tuck=6,shut=true,jaw=4},
    {-2,-.04,4,.85,6,dx=-3,jaw=2},{-1,0,5,.75,3},
  }},
  -- The animal stays level in the water. Only its appendages go slack.
  {"defeat",100,{
    {0,0,-6,.83,-3,jaw=3},{0,0,-11,.96,-7,tuck=5,jaw=6},
    {0,0,-7,.86,-4,tuck=6,jaw=5},{0,0,1,.64,2,tuck=4,jaw=3},
    {0,0,8,.46,7,tuck=3,jaw=2},{0,0,11,.34,11,tuck=2,jaw=2},
    {0,0,9,.29,10,jaw=2},{0,0,9,.29,10,jaw=2},
  }},
  -- Orchard Break. Extend the crown above the current as the tail loads.
  -- Host advances 33 px and lifts 13 px. Contact on pose 8 at 700 ms.
  {"attack",100,{
    {0,.01,0,.57,1},{1,.04,-4,.71,5,tuck=3},
    {2,.08,-9,.89,9,tuck=6,dx=-2},{3,.1,-13,1.04,10,tuck=10,dx=-3},
    {3,.09,-15,1.12,10,tuck=13,dx=-4},{2,.01,-12,1.09,6,tuck=9,dx=-3,jaw=2},
    {0,-.12,-6,1.03,-3,tuck=4,jaw=6},{0,-.22,0,1.02,-9,jaw=11},
    {0,-.14,6,.89,-12,jaw=7},{1,0,10,.66,-8,tuck=4,jaw=3},
    {2,.08,6,.51,1,tuck=3,jaw=1},{1,.04,2,.62,4},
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
