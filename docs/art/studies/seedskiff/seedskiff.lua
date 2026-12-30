-- Seedskiff, proposed N07 terrace sower. Side view, ground anchor (52,76).
-- A sloping sail, six seed-shaped shutters and three telescoping legs.
local palette = require("palette")
for _,swatch in ipairs({
  {"wine","#632539"},{"copper","#a5522c"},{"ochre","#e79131"},
  {"gold","#ffce55"},{"light","#ffed9d"},{"gleam","#fffce3"},
  {"rust","#ab3130"},{"poppy","#ef5123"},{"tangerine","#ff8c35"},
  {"pine","#123c47"},{"reef","#087264"},{"jade","#1fba76"},{"bud","#9be769"},
  {"mana","#381566"},{"wave","#782dba"},{"glint","#ebadfc"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=104,h=90,palette=palette}
local function round(n) return math.floor(n+.5) end

local function draw(c,face,k)
  local scale=k.scale or 1
  local dx,dy=k.dx or 0,k.dy or 0
  local function X(x) return 52+face*round(dx+x*scale) end
  local function Y(y) return 50+round(dy+y) end
  local function pts(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]={X(a[i]),Y(a[i+1])} end
    return b
  end
  local function p(col,...) c:poly(pts(...),col) end
  local function l(col,...) c:path(pts(...),col) end
  local function e(col,x,y,w,h) c:ellipse(X(x),Y(y),round(w*scale),h or w,col,true) end
  local function bolt(x,y)
    e("outline",x,y,3)
    e("copper",x,y,2)
    l("gold",x-1,y+1,x-1,y-1,x+1,y-1)
    l("gleam",x-1,y-1,x,y-1)
  end

  -- A sliding brass cuff rides the dark inner strut.
  local function leg(hip,foot,side,step,lift,far)
    local x=foot+(step or 0)-dx
    local y=22-dy-(lift or 0)
    local a=(hip+x)/2+side*(7+dy*.48+(lift or 0)*.6)
    local b=(y+6)/2-3
    for i=-2,2 do
      local color=math.abs(i)==2 and "outline" or (i<0 and "iron_l" or "pants")
      l(color,hip+i,5,a+i,b,x+i,y)
    end
    p(far and "wine" or "copper",hip-2,5,hip+2,5,a+1,b+1,a-1,b)
    l(far and "copper" or "gold",hip,5,a,b)
    p(far and "wine" or "rust",x-3,y,x+1,y-3,x+4,y+1,x+4,y+2,x-4,y+2)
    l("outline",x-4,y+2,x+4,y+2)
    l(far and "copper" or "gold",x-3,y,x,y-2,x+1,y-2)
    bolt(a,b)
  end
  local steps=k.steps or {}
  leg(0,0,-1,steps[1],steps[2],true)
  leg(-13,-18,-1,steps[3],steps[4])
  leg(12,18,1,steps[5],steps[6])

  -- The leech streams behind the mast. A golden swallow marks the cloth.
  local fold=k.fold or 0
  local ax,ay=-7-fold*19,-41+fold*28
  local tx,ty=-34+(k.wind or 0),-19+fold*11+(k.flap or 0)
  l("copper",ax,ay,-4,-4,-18,-6,tx,ty)
  l("gold",ax-1,ay,-5,-4)
  p("pine",ax,ay+2,tx-1,ty-1,tx+4,ty+1,tx+2,ty+4,tx+10,ty+4,-5,-6)
  p("reef",ax-1,ay+3,tx+1,ty-1,tx+8,ty+2,-7,-9)
  p("jade",ax-2,ay+4,tx+1,ty-1,tx+10,ty-3,-10,-15)
  l("bud",ax-2,ay+4,tx+1,ty-1)
  local mx,my=(ax+tx)/2,(ay+ty)/2
  p("light",mx-3,my+3,mx+3,my+3,mx,my+1,mx+4,my+2,mx+6,my+4,mx+8,my+4,mx+5,my+6,mx,my+8,mx+3,my+5)
  l("gold",mx+3,my+4,mx+6,my+4)
  l("gold",tx+1,ty+2,-6,-8)
  p("rust",ax,ay,ax-12,ay+(k.flap or 0),ax-9,ay+2,ax-14,ay+4,ax,ay+4)
  l("tangerine",ax,ay,ax-11,ay+(k.flap or 0))
  e("gold",ax,ay,1)

  local wx,wy=9-fold*16,-26+fold*21
  l("wine",wx-2,wy,1,-2,wx+2,wy)
  l("gold",wx,wy,2,-2)
  -- Shutters rotate around their radial shafts to present a narrow edge.
  local shut=k.shut or 0
  for i=0,5 do
    local angle=math.rad((k.angle or 0)+60*i)
    local u,v=math.cos(angle),math.sin(angle)
    local function blade(col,...)
      local t={...}
      for j=1,#t,2 do
        local r,w=t[j],t[j+1]*(1-shut*.92)
        t[j],t[j+1]=wx+u*r-v*w,wy+v*r+u*w
      end
      p(col,table.unpack(t))
    end
    l("gold",wx,wy,wx+u*14,wy+v*14)
    blade("wine",5,0,10,-4,15,-3,14,2,9,3)
    blade("poppy",6,0,10,-3,15,-3,13,1,9,2)
    blade("gold",9,-2,14,-3,13,0,10,0)
    blade("light",12,-3,15,-3,14,0,12,1)
  end
  e("outline",wx,wy,5)
  e("ochre",wx,wy,4)
  e("light",wx-1,wy-1,3)
  bolt(wx,wy)

  -- Seed release, low in the beak. The toothed rail drops before discharge.
  local mx,my=24+(k.reach or 0),4+(k.drop or 0)
  p("outline",9,2,mx-1,my-4,mx,my+4,10,9)
  for i=1,5 do
    local x=mx-3*i
    l("ochre",x,my-3,x,my-5,x+1,my-5,x+1,my-2)
  end
  l("iron_l",12,4,mx,my-1)
  l("copper",12,6,mx,my+2)
  p("wine",mx-3,my-4,mx+2,my-4,mx+2,my+4,mx-3,my+4)
  l("gold",mx-2,my+2,mx-2,my-4,mx+1,my-4)
  l("light",mx-1,my-3,mx-1,my)
  l(k.fire and "gleam" or "outline",mx+2,my-3,mx+2,my+3)

  -- Enamel seed hopper with a high, swept transom.
  p("wine",-24,-10,-11,-6,12,-9,17,0,11,9,2,11,-11,10,-19,4)
  p("rust",-23,-9,-10,-8,11,-9,15,2,7,8,-9,9,-18,3)
  p("poppy",-22,-8,-11,-9,7,-9,4,0,-8,6,-17,2)
  p("tangerine",-22,-8,-8,-8,-13,-2,-18,0)
  l("gold",-23,-9,-14,-7,4,-9)
  l("light",-21,-8,-16,-7)
  l("ochre",-18,3,-11,7,5,7,12,4)
  l("gold",-17,3,-11,6,-8,6)
  l("gleam",-18,-5,-15,-5)
  bolt(-15,0)
  -- Convex glass over a sloshing meniscus.
  e("wine",-3,0,9,8)
  e("ochre",-3,-1,8,7)
  e("light",-4,-2,7,6)
  e("outline",-3,-1,7,6)
  e("pine",-3,-1,6,5)
  e("mana",-3,0,6,4)
  local slosh=k.slosh or 0
  l("wave",-8,-1+slosh,-5,0,0,0,2,-1-slosh)
  l("glint",-7,-1+slosh,-5,0,-3,0)
  l("wave",-4,3,-1,3,1,2)
  l("gleam",-8,-2,-7,-4,-5,-5)
  l("rune_l",1,-4,2,-3)

  -- Kingfisher-like brow and glass finder.
  e("wine",12,-4,10,9)
  e("ochre",12,-5,9,8)
  e("outline",14,-4,8,7)
  e("pine",14,-4,7,6)
  if k.blink then
    l("iron_l",10,-3,16,-3,19,-4)
  else
    e("rune",16,-4,4,5)
    e("rune_l",16,-5,3,4)
    e("pine",17,-4,2,3)
    l("gleam",15,-7,17,-7,17,-6)
  end
  local brow=k.brow or 0
  p("rust",2,-8,8,-14,16,-14,24,-8+brow,14,-9,6,-7)
  p("poppy",4,-10,9,-14,15,-14,22,-9+brow,13,-11)
  l("tangerine",5,-11,9,-14,14,-14)
  l("light",7,-12,10,-13,12,-13)
  l("gold",5,-7,11,-10,18,-10,24,-8+brow)
  bolt(6,-6)
  c:outline("outline")
end

-- Outer pair take load together, then the far leg catches the hull.
-- Five stance drawings at four pixels per pose span half a stride.
local function walk(run)
  local keys={}
  local lane={8,4,0,-4,-8,-6,0,6}
  local clearance={0,0,0,0,0,3,run and 8 or 5,4}
  for i=1,8 do
    local j=(i+3)%8+1
    local lift=clearance[i]
    keys[i]={
      steps={lane[j],clearance[j],lane[i],lift,lane[i],lift},
      dx=run and 3 or 0,dy=({1,2,0,-1})[(i-1)%4+1]*(run and 2 or 1),
      wind=run and -5 or -2,flap=({1,0,-2,-1})[(i-1)%4+1],
      angle=16+(i-1)*(run and 22.5 or 15),brow=run and 3 or 0,
      slosh=({1,0,-1,0})[(i-1)%4+1],
    }
  end
  return keys
end
local clips={
  {"idle",150,{
    {angle=16},{angle=22,flap=-1},{angle=31,dy=-1,flap=-2,wind=-1},
    {angle=42,dy=-1,flap=-1,wind=-2,slosh=1},
    {angle=53,flap=1,wind=-2},{angle=62,flap=2,wind=-1,blink=true},
    {angle=68,dy=1,flap=1,slosh=-1},{angle=72,dy=1},
  }},
  {"patrol",100,walk(false)},
  {"turn",100,{
    {angle=16,dy=1},{angle=25,scale=.84,dy=3,steps={0,0,2,4,0,0}},
    {angle=35,scale=.58,dy=1,flap=-2,blink=true,steps={0,0,0,3,0,0}},
    {angle=37,scale=.58,dy=-1,flap=-1,blink=true,steps={0,0,0,0,0,4}},
    {angle=31,scale=.84,dy=2,flap=2,steps={0,0,0,0,3,3}},
    {angle=23,dy=1,flap=1},
  }},
  {"pursuit",50,walk(true)},
  {"hurt",50,{
    {dx=-4,dy=-2,angle=21,slosh=2,blink=true},
    {dx=-7,dy=-3,angle=11,wind=4,blink=true,steps={0,0,0,0,-4,8}},
    {dx=-5,dy=1,angle=0,wind=4,slosh=-2,steps={0,0,0,0,-1,5}},
    {dx=-2,dy=4,angle=-6,wind=-2,slosh=-1,brow=2},
    {dy=2,angle=-4,wind=-1,brow=1},
  }},
  -- The mast hinges at the transom and the wheel comes to rest on deck.
  -- No host lift. Keep all feet and hull above the ground line.
  {"defeat",100,{
    {dx=-5,dy=-3,angle=32,slosh=2,steps={0,0,0,0,0,6}},
    {dx=-4,dy=1,angle=46,flap=-2,slosh=1,fold=.12},
    {dx=-2,dy=7,angle=57,fold=.33,shut=.25,slosh=-2},
    {dy=13,angle=70,fold=.65,shut=.58,slosh=-2},
    {dy=10,angle=86,fold=.93,shut=.84,flap=2,slosh=2},
    {dy=12,angle=90,fold=.84,shut=.75,slosh=1},
    {dy=13,angle=94,fold=1,shut=.86},
    {dy=13,angle=94,fold=1,shut=.86},
  }},
  -- Seed Drill. Pose 8 at 700 ms releases one host seed at (+37,-10).
  {"attack",100,{
    {dy=-1,angle=26,brow=1,shut=.1},
    {dy=-2,angle=41,brow=2,shut=.3,reach=2,drop=2,wind=-2},
    {dy=0,angle=51,brow=3,shut=.6,reach=4,drop=4,wind=-3},
    {dy=2,angle=56,brow=4,shut=.85,reach=6,drop=6,flap=1},
    {dy=4,angle=57,brow=4,shut=1,reach=8,drop=8,flap=2},
    {dy=5,dx=-2,angle=57,brow=4,shut=1,reach=7,drop=7,slosh=1},
    {dy=5,dx=-3,angle=57,brow=4,shut=1,reach=6,drop=7,slosh=1},
    {dy=4,dx=-4,angle=81,brow=2,shut=.35,reach=15,drop=8,fire=true,slosh=2,wind=4},
    {dy=1,dx=-6,angle=105,shut=0,reach=12,drop=9,blink=true,wind=3,flap=-2},
    {dy=-2,dx=-3,angle=127,reach=7,drop=6,slosh=-2,wind=1,flap=-2},
    {dy=1,angle=144,reach=3,drop=2,slosh=-1,flap=1},
    {dy=1,angle=154,flap=1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      if name=="defeat" then k.blink=true end
      draw(s:cel("skiff",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,hold)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
