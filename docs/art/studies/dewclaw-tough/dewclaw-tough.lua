-- Tough Dewclaw. Side-on pipe guard, red shell and a rolling crest of mana.
-- 112 × 88, feet at (56,74). Host supplies travel and impact debris.
local pal=require("palette")
for _,swatch in ipairs({
  {"wine","#542035"},{"brick","#972b31"},{"crab","#d54229"},
  {"ember","#f67432"},{"ochre","#ffae41"},{"sun","#ffdd78"},
  {"dew","#30154e"},{"plum","#56278e"},{"wave","#9043cf"},
  {"glint","#d899ff"},{"spark","#fffbea"}
}) do pal[#pal+1]=swatch end
local s=px.sprite{w=112,h=88,palette=pal}
local ink="outline"
local function round(x) return math.floor(x+.5) end

-- The shell and claw move independently. Swing the two jaws as a unit at
-- the wrist, with a second hinge for the mobile upper finger.
local function draw(c,face,k)
  local dx,dy,wx,wy,angle=table.unpack(k)
  local ox,oy,cos,sin,scale
  local function at(x,y,a,w)
    ox,oy,scale=x,y,w or 1
    cos,sin=math.cos(math.rad(a or 0)),math.sin(math.rad(a or 0))
  end
  local function point(x,y)
    return {(face==1 and 56 or 55)+face*round(ox+x*cos*scale-y*sin),
            74+round(oy+x*sin*scale+y*cos)}
  end
  local function pts(...)
    local a,t={...},{}
    for i=1,#a,2 do t[#t+1]=point(a[i],a[i+1]) end
    return t
  end
  local function p(col,...) c:poly(pts(...),col) end
  local function l(col,...) c:path(pts(...),col) end
  local function e(col,x,y,w,h)
    local pt=point(x,y)
    c:ellipse(pt[1],pt[2],w,h,col,true)
  end
  local function dot(col,x,y)
    local pt=point(x,y)
    c:px(pt[1],pt[2],col)
  end

  -- Two tripods. Each planted foot travels four pixels back per cel,
  -- matching both speeds. The wide outer knees fold above the ankle.
  at(0,0)
  for side=0,1 do
    for j=-1,1 do
      local a=-4+9*j+5*side
      local root=a+dx
      local i=k.step and (k.step+4*((j+side+1)%2))%8+1 or 1
      local toe=a+j*(2+(k.splay or 0))+(k.step and ({6,2,-2,-6,-8,-3,3,7})[i] or 0)
      local y=-2-({0,0,0,0,2,4,4,2})[i]
      local knee=round((toe+root)/2)+j*2+side*2-1
      local h=math.min(y-3,-8+round(dy*.65))
      p(ink,root-2,dy-10,knee-2,h-1,knee+1,h-2,knee+2,h,toe,y,toe-1,y,
        knee-1,h+1,root-2,dy-7)
      l("brick",root,dy-9,knee,h,toe,y)
      if side==1 then
        p("brick",knee-2,h-1,knee+1,h-1,toe,y-1,toe-1,y-2)
        l("ember",root,dy-10,knee-1,h-1,knee-1,h+1,toe-1,y-2)
        l("ochre",knee,h-1,knee+1,h)
        dot("sun",toe,y-1)
      end
    end
  end

  -- A crescent of overlapping belly plates cups the liquid.
  at(dx,dy)
  p("wine",-19,-16,-15,-13,4,-17,11,-14,10,-10,6,-7,-4,-5,-14,-7,-19,-11)
  p("brick",-18,-14,6,-14,6,-8,-5,-6,-14,-8,-18,-11)
  p("ember",-18,-15,-7,-12,6,-13,3,-10,-6,-8,-14,-10,-18,-12)
  l("ochre",-16,-11,-10,-9,-6,-9)
  l("wine",-12,-7,-11,-10,-9,-11)
  l("wine",-4,-6,-3,-9,0,-10)
  p("wine",-19,-17,-15,-15,-5,-18,4,-19,10,-17,12,-14,7,-11,-6,-10,-14,-12)
  p("crab",-18,-16,-12,-14,-5,-17,4,-18,10,-16,11,-15,6,-13,-6,-12,-14,-13)
  l("ochre",-18,-16,-15,-14,-9,-13,-4,-13,0,-15,4,-15)
  l("wine",1,-13,3,-12,5,-13)
  dot("sun",-2,-15)
  dot("sun",0,-16)

  -- The curl bends from the root, with the hooked lip trailing the wave.
  -- On collapse the lip runs out sideways into a broader pool.
  local h=k.pool or 0
  local t=k.tilt or 0
  local r=-15+h*2
  at(dx-11+(k.turn or 0)*1.6,dy-16,0,1+h*.065)
  p("dew",-6,0,-5,-5,-4+t,r+4,-3+t,r+1,t,r,3+t,r,5+t,r+2,
    5+t,r+4,3+t,r+5,2+t,r+3,t,r+3,1+t,r+5,5,-5,7,-1,6,2,2,4,-4,3)
  p("plum",-5,0,-4,-5,-3+t,r+3,-2+t,r+1,3+t,r+1,4+t,r+3,3+t,r+4,
    2+t,r+2,-1+t,r+2,t,r+5,5,-3,5,0,2,2,-3,2)
  p("wave",-5,0,-3,-5,-2+t,r+3,-1+t,r+6,-1,-4,-2,-2,0,0,4,0,1,1,-3,1)
  l("glint",-2+t,r+2,t,r+1,2+t,r+1)
  l("glint",-4*face,-3,-5*face,-1,-4*face,0)
  dot("spark",-4*face,-3)
  l("wave",2,3,4,2)
  dot("glint",3,-2)

  at(dx,dy)
  for i=1,0,-1 do
    local x=i*8+(k.look or 0)-(k.turn or 0)
    local y=-22+i+(k.lid or 0)
    local base=1+i*6-(k.turn or 0)
    p(ink,x-2,y,x+2,y,base+2,-16,base-2,-16)
    l("ember",x,y,base,-16)
    dot("ochre",base,-16)
    e("wine",x,y,3,3)
    if k.shut then
      e("brick",x,y,2,2)
      l(ink,x-2,y-1,x,y,x+2,y-1)
    else
      e("sun",x,y,2,2)
      e(ink,x+1,y,2,2)
      l("spark",x,y-1,x+1,y-1)
      dot("rune_l",x+1,y+1)
    end
  end

  -- A broad elbow swings out to clear the eyes as the crusher rises.
  at(0,0)
  local ax,ay=dx+5,dy-10
  local ex,ey=k.elbow or round((wx+ax)/2),k.bend or math.min(-6,wy+5)
  p(ink,ax-2,ay-1,ax+2,ay-3,ex+3,ey-2,ex+2,ey+2,ex-2,ey+2,ax-2,ay+2)
  p("brick",ax-1,ay,ax+2,ay-2,ex+2,ey-1,ex+1,ey+1,ex-1,ey+1)
  l("ember",ax,ay,ax+2,ay-2,ex,ey-1)
  p(ink,ex-3,ey,wx-3,wy,wx+3,wy,ex+3,ey,ex+1,ey+2,ex-1,ey+2)
  p("brick",ex-2,ey,wx-2,wy,wx+2,wy,ex+2,ey,ex,ey+1)
  l("ember",ex-1,ey,wx-1,wy)
  l("ochre",ex-1,ey,ex,ey+1)

  -- Squared heel and serrated jaws. Close the upper finger at impact.
  at(wx,wy,angle,k.scale)
  local g=k.gap or 0
  if g>=0 then g=3+g*.5 end
  p(ink,-6,-3,-3,-6,2,-7,6,-6-g,10,-7-g,14,-5-g,16,-2-g,16,-1-g,13,-1-g,
    11,-2-g,9,-1-g,7,-2-g,5,-1,5,2,8,2,10,1,12,3,15,2,15,4,11,7,
    -1,7,-5,4,-6,2)
  p("brick",-5,-3,-2,-5,3,-6,6,-5-g,10,-6-g,13,-5-g,15,-2-g,11,-3-g,
    9,-2-g,7,-3-g,4,-2,4,3,8,3,10,2,12,4,14,3,11,6,-1,6,-4,4,-5,2)
  p("crab",-5,-2,-2,-5,3,-6,6,-5-g,10,-6-g,14,-3-g,8,-4-g,4,-3,2,2,-2,4,-5,1)
  p("ember",-5,-2,-2,-5,4,-6,6,-5-g,10,-6-g,13,-4-g,7,-5-g,3,-4,-2,-1,-4,1)
  l("ochre",-4,-3,-1,-5,3,-5)
  l("sun",-2,-4,0,-5,2,-5)
  l("ochre",7,-6-g,10,-6-g,13,-4-g)
  l("wine",3,-2,2,1,-1,3,-3,3)
  l("crab",2,4,6,5,11,5,14,3)
  l("ochre",5,3,8,3,10,2)
  dot("sun",-2,-1)
  dot("ember",0,0)
  c:outline(ink)
end

-- Each key starts with shell x/y, wrist x/y and the angle of the claw.
local function scuttle(fast)
  local poses={}
  for i=1,8 do
    local h=({0,-1,-2,-1,0,-1,-2,-1})[i]
    local swing=({-1,-2,-1,1,2,1,0,-1})[i]
    poses[i]={fast and 2 or 0,h+(fast and 1 or 0),
      (fast and 17 or 10)+swing,-11+h+math.min(swing,1),swing*2-5,
      step=i-1,tilt=swing-(fast and 3 or 1),look=fast and 2 or 0,
      lid=fast and 1 or 0,gap=fast and 2 or 0}
  end
  return poses
end
local clips={
  {"idle",150,{
    {0,0,10,-10,-4},{0,-1,10,-10,-5,tilt=1},{0,-1,11,-11,-7,tilt=2},
    {0,-2,12,-12,-9,tilt=2,look=1,gap=1},{0,-1,12,-12,-7,tilt=1,gap=2},
    {0,0,11,-11,-5,pool=1,shut=true},{0,1,10,-9,-3,pool=1,tilt=-2,lid=1},
    {0,0,9,-9,-3,tilt=-1},
  }},
  {"patrol",100,scuttle(false)},
  {"turn",100,{
    {0,0,10,-10,-4},{1,1,8,-9,-6,turn=2,tilt=2,look=-2,scale=.82},
    {2,-2,1,-11,-8,turn=5,tilt=3,look=-2,scale=.55},
    {2,-2,1,-11,-8,turn=5,tilt=-3,look=-2,scale=.55},
    {1,1,8,-9,-4,turn=2,tilt=-2,pool=1,scale=.82},{0,0,10,-10,-4},
  }},
  {"pursuit",50,scuttle(true)},
  {"hurt",50,{
    {-3,2,11,-9,-3,shut=true,pool=1,lid=2,tilt=4},
    {-5,-2,10,-13,-18,shut=true,tilt=4,gap=2},
    {-4,-3,8,-14,-16,shut=true,tilt=1,gap=1},
    {-2,1,9,-10,-7,tilt=-4,pool=1,lid=2},
    {0,0,10,-10,-4,tilt=-2},
  }},
  {"defeat",100,{
    {-2,2,11,-9,0,shut=true,lid=2,tilt=3,pool=2},
    {-4,-3,10,-13,-13,shut=true,tilt=4},
    {-5,-4,8,-16,-20,shut=true,gap=2},
    {-4,0,9,-13,-14,shut=true,tilt=-4,splay=2},
    {-2,3,10,-9,0,shut=true,tilt=-5,lid=4,pool=4,splay=5,gap=-2},
    {-2,1,10,-11,-7,shut=true,tilt=-3,lid=3,pool=2,splay=4},
    {-2,3,11,-9,0,shut=true,lid=5,pool=4,splay=5,gap=-2},
    {-2,3,11,-9,0,shut=true,lid=5,pool=5,splay=5,gap=-2},
  }},
  -- Anvil Drop. Hoist, fold the curl back, and hit the floor at 700 ms.
  -- Hold the jaw down against the recoil before prising it loose.
  {"attack",100,{
    {1,1,12,-9,-4,look=2,tilt=1,lid=1},
    {0,2,14,-10,-12,look=2,tilt=2,lid=2,gap=2,splay=2},
    {-1,1,18,-16,-28,elbow=13,bend=-9,tilt=-1,gap=2,splay=2},
    {-2,-1,18,-24,-48,elbow=16,bend=-14,tilt=-3,gap=2,splay=2},
    {-3,-3,14,-32,-65,elbow=14,bend=-17,tilt=-5,splay=2},
    {-3,-4,13,-34,-75,elbow=14,bend=-19,tilt=-6,splay=2,gap=-1},
    {0,-2,23,-26,-30,elbow=18,bend=-14,tilt=-6,look=2,splay=2,gap=-2},
    {5,3,30,-9,0,elbow=20,bend=-6,tilt=-4,pool=3,shut=true,lid=2,splay=3,gap=-3},
    {4,2,29,-9,0,elbow=19,bend=-7,tilt=4,pool=2,look=2,lid=2,splay=3,gap=-3},
    {2,1,26,-10,5,elbow=16,bend=-8,tilt=3,pool=1,lid=1,splay=2,gap=-2},
    {0,-1,17,-12,-9,elbow=12,bend=-7,tilt=1,gap=1},
    {0,0,10,-10,-4,tilt=-1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      draw(s:cel("crab",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
