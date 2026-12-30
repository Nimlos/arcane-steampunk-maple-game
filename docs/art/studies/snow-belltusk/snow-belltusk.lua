-- Snow Belltusk, N04. Draft side-view study, 120 x 96, ground anchor (60,82).
-- The host moves the actor, casts the shadow and throws powder off the blades.
local palette = require("palette")
for _,swatch in ipairs({
  {"deep","#18223f"},{"blue","#293961"},{"slate","#3c5583"},{"haze","#577aad"},
  {"pool","#8bbadd"},{"foam","#e5faff"},{"wine","#482444"},{"clay","#94435b"},
  {"peach","#ef8f80"},{"orange","#ff8c26"},{"ice","#9cbbde"},{"frost","#d2e8ff"},
  {"sun","#ffcb54"},{"milk","#fffadb"},{"gold","#f28d24"},{"ochre","#b54b1b"},
  {"silver","#b8d5f1"},{"shadow","#6684ac"},{"russet","#883523"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=120,h=96,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,k)
  local dx,dy,hx,hy,tilt,lock,tail=table.unpack(k)
  local X,Y,A,Z=0,0,0,1
  local function at(x,y,a,z) X,Y,A,Z=x,y,a or 0,z or 1 end
  local function points(...)
    local coords,out={...},{}
    for i=1,#coords,2 do
      local x,y=coords[i],coords[i+1]*Z
      out[#out+1]={round(X+x*math.cos(A)-y*math.sin(A)),round(Y+x*math.sin(A)+y*math.cos(A))}
    end
    return out
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function oval(col,x,y,w,h)
    local pt=points(x,y)[1]
    c:ellipse(pt[1],pt[2],w,h,col,true)
  end

  -- A hock bent back under the skirt and a split, weight-bearing hoof.
  local function leg(x,front,far,stride)
    local step,lift=table.unpack(stride or {0,0})
    local ankle=x+step
    local hock=round((x+dx+ankle)/2)+(front and 2 or -4)
    local y=74-lift
    local knee=math.min(y-3,65+dy//2-lift)
    at(0,0)
    p("outline",x+dx-7,50+dy,hock-6,knee,ankle-4,y,ankle+5,y,hock+6,knee,x+dx+7,50+dy)
    p(far and "deep" or "blue",x+dx-6,50+dy,hock-5,knee,ankle-3,y,ankle+4,y,hock+5,knee,x+dx+6,50+dy)
    if not far then p("haze",hock-4,knee-4,hock-2,knee-5,ankle-1,y,ankle-3,y) end
    at(ankle,y)
    p("outline",-5,-1,4,-1,7,4,7,6,-6,6,-6,2)
    p(far and "deep" or "blue",-4,0,3,0,6,4,5,5,-5,5)
    l("outline",2,3,1,6)
    if not far then l("skin",-4,3,-3,1,2,1) end
  end
  leg(38,false,true,k.rf)
  leg(73,true,true,k.ff)
  leg(26,false,false,k.rn)
  leg(60,true,false,k.fn)

  at(23+dx,39+dy,tail)
  p("deep",4,0,-5,1,-10,-3,-9,-9,-12,-14,-5,-12,-2,-7,-4,-4,4,-4)
  p("haze",1,-2,-6,-2,-9,-5,-10,-13,-5,-10,-5,-5)
  l("foam",-10,-12,-7,-10,-6,-8)
  at(46+dx,45+dy,0,k.squash)
  p("deep",-31,-3,-28,-11,-19,-17,-8,-18,4,-24,0,-27,16,-25,
    28,-14,31,9,25,22,18,18,9,23,3,20,-7,23,-14,18,-22,21,-24,16,-32,19,-29,10,-33,12)
  -- Broken cream hem with long guard hair overhanging the knees.
  p("shadow",-30,7,-24,3,19,3,25,19,19,15,12,22,9,17,5,20,3,16,
    -5,21,-5,16,-14,18,-13,15,-21,20,-21,15,-30,18,-27,11)
  p("silver",-30,5,-13,0,9,3,19,10,12,19,12,13,6,17,6,12,-2,18,-1,11,-11,16,
    -10,11,-19,18,-18,12,-28,16,-24,9,-31,10)
  p("milk",-30,4,-13,3,-22,11,-21,8,-28,13,-26,8,-31,9)
  p("blue",-31,-3,-25,-11,-16,-15,2,-20,17,-22,28,-6,26,10,20,17,18,9,
    11,15,12,7,3,14,4,9,-6,13,-4,7,-17,13,-14,7,-28,10,-25,6,-32,8)
  p("slate",-32,6,-29,-6,-24,-12,-17,-15,-6,-17,6,-23,18,-22,20,-3,11,7,13,1,
    4,10,6,3,-4,7,-2,2,-15,9,-11,2,-24,7,-21,2)
  p("haze",-29,-1,-27,-8,-17,-15,-5,-16,8,-22,12,-16,0,-5,0,-10,-11,0,-8,-7,
    -20,1,-17,-5)
  p("pool",-29,-4,-23,-12,-16,-15,-6,-15,-18,-9,-16,-12)
  l("foam",-25,-10,-19,-14,-13,-14)
  l("pool",-13,-7,-7,-12,-2,-13)
  l("haze",-25,3,-20,-2)
  l("haze",-10,4,-6,0)
  -- Crimped winter fleece, silver tips and springy tufts at the haunch.
  p("deep",-31,-7,-24,-17,-17,-16,-20,-20,-10,-20,-6,-18,-3,-23,10,-21,4,-10,-8,-6,-6,-11,-20,-4,-18,-10)
  p("pool",-28,-10,-23,-16,-14,-15,-18,-19,-10,-18,-6,-16,-3,-21,9,-20,1,-12,-6,-9,-5,-14,-17,-7,-15,-13)
  p("frost",-25,-13,-23,-16,-12,-15,-17,-19,-10,-18,-6,-16,-3,-21,4,-20,-4,-14,-5,-16,-12,-11,-11,-14)
  l("milk",-17,-19,-10,-18,-7,-16)
  l("milk",-23,-16,-17,-15)
  p("pool",-31,-4,-25,-7,-28,-2,-24,-4,-29,1,-28,-2,-33,1)
  p("haze",-26,5,-21,-1,-15,-3,-20,3,-20,0)
  p("pool",-18,4,-9,-2,-13,4,-13,1)
  p("haze",-25,11,-17,5,-20,11,-21,9)
  p("silver",-19,14,-13,8,-15,14,-15,11)
  -- Shoulder ridge and cheek ruff.
  p("deep",21,-23,10,-25,4,-22,-9,-10,0,-13,-10,1,-1,-3,-7,9,3,4,0,13,11,9,19,16,30,3)
  p("slate",17,-23,5,-21,-5,-12,4,-15,-6,-2,2,-6,-3,6,8,1,4,10,16,6)
  p("pool",18,-22,7,-25,8,-22,-1,-15,9,-18,0,-9,11,-14,5,-6,17,-11)
  l("foam",3,-19,9,-22,16,-22)
  l("haze",2,0,8,-6)
  l("haze",6,4,10,0)

  p("silver",0,-17,7,-24,2,-28,13,-27,22,-21,11,-16,13,-21,5,-17,7,-20)
  p("milk",5,-27,12,-26,15,-24,9,-25,4,-21,8,-24)
  p("ice",-7,-3,-1,-10,6,-13,0,-6,1,-9)
  p("pool",-3,4,0,-1,6,-4,2,1,2,-1)
  at(72+hx,48+hy,tilt)
  -- Both tusks come into view as the weight crosses onto the other forefoot.
  if k.front then
    at(60,48+hy)
    p("deep",0,-28,-14,-26,-25,-14,-29,-3,-26,-4,-31,10,-25,9,-28,18,-20,15,-18,23,-12,20,-7,26,0,24)
    p("haze",0,-26,-15,-24,-23,-13,-27,-5,-22,-9,-28,6,-18,1,0,4)
    p("silver",0,3,-23,-2,-29,9,-24,7,-26,15,-18,11,-17,20,-10,17,-6,24,0,21)
    p("milk",-23,-3,-27,6,-19,2,-23,10,-10,2)
    oval("deep",0,0,21,19)
    oval("blue",0,0,19,17)
    oval("wine",-11,0,8,7)
    oval("outline",-10,0,6,6)
    oval("orange",-10,0,4,4)
    oval("outline",-9,-1,3,3)
    oval("milk",-10,-1,1,1)
    p("deep",-15,-17,-31,-19,-27,-10,-20,-6,-16,-7)
    p("pool",-16,-15,-29,-18,-24,-10,-18,-9)
    p("clay",-17,-12,-26,-16,-23,-11,-18,-9)
    p("blue",0,-26,-9,-25,-19,-17,-21,-7,-15,-10,-17,-4,-9,-8,-3,1,0,2)
    p("ice",0,-25,-9,-24,-18,-16,-20,-9,-14,-12,-15,-6,-8,-10,-4,-3,0,0)
    p("frost",0,-24,-9,-23,-16,-16,-18,-12,-12,-16,-13,-9,-7,-14,0,-3)
    p("foam",0,-23,-9,-21,-15,-16,-7,-18,0,-10)
    l("milk",-11,-19,-6,-21,-2,-21)
    p("outline",-6,12,-16,11,-24,6,-28,-4,-30,6,-27,14,-20,20,-10,21,-4,17)
    p("ochre",-7,13,-16,12,-25,7,-28,0,-29,6,-26,14,-19,19,-10,20,-6,17)
    p("gold",-7,13,-16,12,-25,7,-28,0,-27,10,-20,17,-10,19)
    p("sun",-7,13,-16,12,-25,7,-28,0,-25,10,-17,16,-11,16)
    l("milk",-8,13,-16,13,-22,10,-26,6)
    oval("clay",0,10,9,6)
    oval("peach",0,9,8,5)
    oval("wine",-4,10,2,3)
    l("skin_l",-6,6,-3,5,-1,5)
    c:mirror("x")
    c:outline("outline")
    return
  end
  local function tusk(far)
    local u=far and 5 or 0
    local v=far and -3 or 0
    local function blade(col,...)
      local t={...}
      for i=1,#t,2 do t[i],t[i+1]=t[i]+u,t[i+1]+v end
      p(col,table.unpack(t))
    end
    -- Wide, polished shovel tips with deep honey-coloured growth rings.
    blade("outline",-2,11,4,7,13,12,19,12,27,6,33,-4,36,-5,37,4,
      35,13,30,19,23,23,9,25,2,21)
    blade(far and "russet" or "ochre",0,12,4,9,13,13,20,13,28,6,34,-3,35,-3,36,4,
      34,13,29,18,22,22,9,24,3,20)
    blade(far and "ochre" or "gold",1,12,4,9,13,13,20,13,28,6,34,-3,
      35,4,31,13,26,18,20,20,10,22,4,19)
    blade(far and "gold" or "sun",2,12,4,9,13,13,20,13,28,6,34,-3,33,5,
      28,13,22,17,14,19,8,17)
    if not far then
      l("milk",4,10,12,14,20,14,28,7,34,-3)
      p("milk",27,8,34,-3,32,5,28,10)
      l("ochre",8,13,6,17,7,20)
      l("gold",11,15,10,18,11,20)
      l("sun",24,20,28,17,32,12)
      l("milk",18,16,21,15)
    end
  end
  tusk(true)
  p("deep",-16,-17,8,-17,17,-10,18,2,21,12,9,23,1,27,-4,22,-9,28,-11,20,-20,24,-17,16,-26,17,-21,10,-28,8,-21,2)
  p("shadow",-17,-12,0,-13,9,20,1,25,-5,19,-9,25,-10,17,-18,22,-14,14,-24,16,-18,9,-26,8)
  p("silver",-19,-9,-6,-12,-7,13,-15,19,-12,11,-22,14,-16,7,-24,7)
  p("milk",-21,1,-13,-5,-13,5,-20,10,-18,6,-24,6)
  oval("deep",1,0,17,17)
  p("blue",0,-9,11,-10,17,-5,17,3,24,6,20,14,8,17,-4,9,-12,11,-9,4,-16,5,-12,-3)
  p("deep",-11,-6,7,-9,12,-3,10,5,4,8,-5,7,-11,2)
  l("skin_d",-9,4,-5,5,-3,5)
  if k.shut then
    l("outline",-2,0,2,2,7,0)
    l("peach",-2,1,2,3,6,2)
  else
    oval("outline",3,0,6,6)
    oval("orange",4,0,4,4)
    oval("outline",5,-1,3,3)
    l("sun",3,3,6,3)
    oval("milk",4,0,1,1)
    l("outline",-5,-4,2,-4,8,-1)
  end
  -- Rounded wet snout and a cleft lower lip.
  p("deep",9,6,15,4,24,6,24,14,20,17,11,18,6,13)
  l("skin_d",12,15,18,16,21,15)
  p("clay",8,7,15,2,23,2,26,6,25,11,20,14,13,13)
  p("peach",11,6,15,2,23,2,25,5,20,6,17,10,13,9)
  l("skin_l",14,5,17,3,21,3)
  oval("wine",20,8,2,3)
  oval("outline",21,8,1,2)
  l("wine",25,7,24,9)
  tusk(false)

  local flick=k.ear or 0
  p("deep",-11,-13,-20,-20+flick,-31,-19+flick,-26,-9+flick,-18,-5+flick,-11,-6)
  p("haze",-13,-12,-22,-18+flick,-29,-18+flick,-24,-11+flick,-16,-7)
  p("wine",-13,-11,-20,-16+flick,-27,-16+flick,-23,-11+flick,-17,-8)
  l("peach",-25,-15+flick,-22,-12+flick,-18,-10)
  l("foam",-29,-18+flick,-23,-18+flick)
  -- The fringe drops across the eye as the neck loads.
  local drop=lock>2 and lock or 0
  if drop>0 then lock=0 end
  p("blue",-18,-9,-15,-20,-9,-24,-12,-30,-1,-28,7,-23,14,-24,22,-15,23,-5,18,-6,
    19,1,11,-3,6,-9,6+lock,-3+lock,-4+lock,2+lock,-3-lock,-3+lock,-14,1,-12,-6,-19,-3)
  p("ice",-17,-8,-14,-19,-7,-23,-10,-29,0,-27,8,-22,14,-23,21,-15,22,-7,16,-9,
    17,-2,10,-6,5,-13,4+lock,-5+lock,-2+lock,-1+lock,-1-lock,-6+lock,-12,-2,-10,-9,-17,-5)
  p("frost",-16,-9,-13,-18,-5,-23,-9,-28,0,-26,8,-21,14,-22,20,-15,21,-9,15,-13,15,-6,
    10,-10,5,-18,2+lock,-6+lock,-1+lock,-4+lock,-2,-11,-10,-5,-8,-13,-15,-8)
  p("foam",-14,-13,-11,-19,-4,-23,-8,-28,0,-25,7,-20,13,-21,18,-16,
    12,-18,11,-13,5,-18,-1+lock,-9+lock,0,-17,-9,-10,-6,-17)
  l("milk",-7,-27,-2,-25,2,-21)
  l("milk",-9,-19,-5,-21,-2,-21)
  l("milk",-6,-16,0,-20,4,-20)
  l("milk",10,-20,14,-19,16,-17)
  if drop>0 then
    p("blue",-9,-9,10,-10,11,drop-3,8,drop-5,4,drop,2,drop-3,-4,drop-1)
    p("ice",-7,-9,9,-10,10,drop-5,8,drop-7,4,drop-2,2,drop-5,-3,drop-3)
    p("frost",-7,-10,5,-18,8,-11,5,drop-5,2,drop-9,-3,drop-5)
    l("milk",0,-11,2,-14,4,-15)
  end
  c:outline("outline")
end

-- Stance moves four pixels backward each pose, opposite the host travel.
local function gait(fast)
  local steps={{8,0},{4,0},{0,0},{-4,0},{-8,0},{-6,4},{0,6},{6,4}}
  local function foot(i)
    local step=steps[(i-1)%8+1]
    return {step[1],step[2]+(fast and step[2]>0 and 2 or 0)}
  end
  local keys={}
  for i=1,8 do
    local beat=(i-1)*math.pi/4
    local body=round(math.sin(beat*2)*(fast and 3 or 2))
    local head=round(-math.cos(beat*2)*2)
    keys[i]={0,body,fast and 3 or 0,body+head+(fast and 1 or 0),
      (fast and .14 or 0)+.055*math.sin(beat*2),head-3,math.cos(beat)*.48,
      fn=foot(i),ff=foot(i+4),rn=foot(i+5),rf=foot(i+1),ear=body}
  end
  return keys
end
local rest={0,0,0,0,0,-3,0}
-- Body shift x/y, neck shift x/y, neck angle, fringe drop, tail swivel.
local clips={
  {"idle",150,{
    rest,{0,-1,0,0,-.02,-2,.25},{0,-2,-1,-2,-.05,-1,.52,ear=-3},
    {0,-2,-1,-3,-.08,-3,.29,ear=1},{0,-1,0,-2,-.04,-4,0},
    {0,0,0,0,0,-3,-.18},{0,1,1,1,.04,1,-.28,shut=true},
    {0,1,0,1,.02,-1,-.16},
  }},
  {"patrol",100,gait(false)},
  {"turn",100,{
    rest,{5,2,-3,2,.07,-2,-.35,rn={6,3},fn={-5,4}},
    {12,0,-12,0,0,-3,-.5,front=true,rn={15,0},fn={12,0}},
    {12,2,-12,2,0,-2,-.5,front=true,rn={15,0},fn={12,0}},
    {5,1,-3,2,.04,-1,.4,rn={6,4},fn={-5,4}},rest,
  }},
  {"pursuit",50,gait(true)},
  {"hurt",50,{
    {-1,1,-4,-1,-.12,0,-.1,shut=true},
    {-3,-2,-8,-7,-.34,2,-.34,shut=true,ear=4,fn={-4,6}},
    {-3,-1,-7,-6,-.28,1,-.48,shut=true,ear=5,fn={-3,4}},
    {-2,2,-3,1,.02,-4,.1},{0,1,0,1,.04,-2,.28},
  }},
  -- The hocks fold underneath the fleece. No host lift or translation.
  {"defeat",100,{
    {-2,0,-5,-3,-.21,1,-.45,shut=true},
    {-3,-2,-7,-5,-.35,2,-.32,shut=true,fn={-4,5}},
    {-3,2,-6,-1,-.18,1,.23,shut=true},
    {-2,6,-3,4,.09,-2,.5,shut=true,ear=4},
    {0,11,0,4,.22,-3,.2,shut=true,ear=5},
    {1,16,2,4,.17,0,-.4,shut=true,ear=6,squash=.82},
    {1,14,2,4,.15,2,-.59,shut=true,ear=6,squash=.90},
    {1,15,2,4,.17,2,-.75,shut=true,ear=7,squash=.86},
  }},
  -- Snow Plough. Brace on the rear pair, slide the blades level with the snow,
  -- then catch the weight on the forefeet. The host adds 23 px of travel.
  {"attack",100,{
    {0,1,-1,1,.04,-2,.2},
    {-1,2,-3,2,.15,1,.4,ear=1,fn={2,2}},
    {-2,4,-4,3,.26,4,.48,ear=2,fn={5,4}},
    {-3,5,-5,2,.39,7,.54,ear=4,fn={6,0}},
    {-4,6,-6,0,.55,9,.62,ear=6,fn={6,0}},
    {-2,6,-3,-1,.59,10,.34,ear=7,fn={3,0},ff={3,4},rn={-3,0}},
    {1,5,0,-1,.62,9,-.28,ear=7,fn={-5,0},ff={7,1},rn={-9,1},rf={3,5}},
    {3,4,3,-1,.62,8,-.6,ear=6,fn={-7,4},ff={-3,0},rn={-3,5},rf={1,0}},
    {3,5,2,0,.57,6,-.72,ear=5,fn={2,6},ff={-5,0},rn={2,0}},
    {2,3,1,2,.32,3,-.4,ear=2,fn={5,1},ff={-4,2}},
    {0,0,0,0,.03,-1,.15,ear=-3,fn={2,0}},
    rest,
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      local c=s:cel("herd",frame)
      draw(c,k)
      if (dir==-1) ~= (name=="turn" and i>3) then
        c:map(function(x,y) return c:get(119-x,y) or false end)
      end
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
