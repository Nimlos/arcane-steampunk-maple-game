-- Bellowsled. Beacon track courier, enamelled in the shape of a puffin.
-- Ground at (57,76). The runner stays down while the boiler rides the springs.
local palette = require("palette")
for _,sw in ipairs({
  {"midnight","#22203b"},{"indigo","#313863"},{"sea","#245986"},{"blue","#3188ac"},
  {"pool","#73d5da"},{"ivory","#fff6c9"},{"ochre","#994120"},{"gold","#ec8b27"},
  {"sun","#ffcb51"},{"brick","#72263b"},{"berry","#b33136"},{"flame","#ea5136"},
  {"peach","#ff9456"},{"purple","#351261"},{"violet","#7126bc"},{"shine","#dc88ff"}
}) do palette[#palette+1]=sw end
local s=px.sprite{w=114,h=86,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,k,dir)
  local squeeze,bob,tilt,brake,jet=table.unpack(k)
  local scale=k.scale or 1
  local x,y=0,0
  local function X(u) return 57+round((x+u)*scale) end
  local function Y(v) return 76+y+v end
  local function points(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]={X(a[i]),Y(a[i+1])} end
    return b
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function disk(col,u,v,r) c:ellipse(X(u),Y(v),round(r*scale),r,col,true) end
  local function bolt(u,v)
    disk("outline",u,v,2);disk("gold",u,v,1);l("ivory",u-1,v,u,v-1)
  end

  -- A second ski peeks through the curl of the nearer one.
  p("midnight",-27,-8,24,-8,34,-13,36,-19,39,-17,38,-10,30,-5,-25,-5)
  l("brass",-25,-8,25,-8,33,-12,36,-18)
  p("indigo",-23,-6,-19,-14,18,-14,23,-6)
  l("iron_l",-20,-8,-16,-13,14,-13,19,-8)
  y=bob
  p("midnight",-28,-18,23,-18,19,-11,-24,-11)
  l("iron",-24,-13,17,-13)
  -- Steam whistle mounted on the sliding fuel cylinder.
  x=-19+squeeze
  local tail=-15-jet
  p("midnight",-6,-24,tail-3,-33,tail,-40,1,-32,1,-24)
  l("blue",-7,-28,tail,-36,tail+2,-38,-2,-32)
  l("iron_l",-5,-31,tail+2,-37)
  p("ochre",tail-4,-35,tail,-41,tail+4,-39,tail,-32)
  l("sun",tail-3,-35,tail,-40,tail+2,-39)
  l("ivory",tail,-40,tail+1,-40)
  -- Pleated red leather. The rear piston advances to a fixed stop.
  local rear=x+5
  x=0
  p("midnight",rear,-34,14,-34,14,-15,rear,-15)
  for i=0,4 do
    local a=rear+round((14-rear)*i/5)
    local b=rear+round((14-rear)*(i+1)/5)
    local m=round((a+b)/2)
    local t=-37-math.floor(squeeze/4)
    p("brick",a,-32,m,t,b,-32,b,-19,m,-14,a,-19)
    p("berry",a,-32,m,t,m,-17,a,-21)
    l("flame",a,-29,m,t+1,m,-22)
    l("peach",a,-31,m,t+1)
    l("outline",b,-32,b,-19)
    if b-a>3 then l("gold",m-1,-21,m,-21) end
  end
  -- Rounded pressure vessel and liquid sight glass.
  x=rear-6
  p("ochre",-9,-16,-11,-32,-7,-39,5,-39,9,-35,9,-16,6,-13,-6,-13)
  p("gold",-10,-28,-9,-35,-6,-39,5,-39,7,-34,7,-24,-8,-19)
  l("brick",7,-32,7,-18)
  l("sun",6,-30,6,-23)
  l("sun",-9,-32,-7,-37,-5,-38,4,-38,6,-36)
  l("ivory",-6,-38,-2,-38)
  l("outline",-9,-35,7,-35,8,-33)
  disk("midnight",-1,-26,9);disk("sea",-1,-26,7)
  disk("pool",-2,-27,6);disk("indigo",-1,-26,6)
  local h=-28+(k.liquid or 0)
  p("purple",-7,h,-2,h+1,5,h,4,-23,1,-20,-4,-21,-6,-23)
  l("violet",-6,h+1,-1,h+2,4,h+1,3,-23,0,-22,-3,-23)
  l("shine",-6,h,-2,h+1,4,h)
  l("ivory",-6,-28,-4,-31,-2,-31)
  l("rune_l",-5,-25,-5,-24)
  l("violet",1,-24,2,-25)
  l("shine",-2,-23,-2,-23)
  l("gold",3,-19,5,-21)
  l("sun",-8,-18,-6,-16,6,-16)
  l("ivory",-5,-16,-2,-16)
  -- Front stop, bird cowl, enamel brow and wedge-shaped plough.
  x=16+(k.nudge or 0)
  p("midnight",-6,-36,-2,-39,7,-37,11,-20,4,-13,-5,-13)
  l("gold",-6,-36,-6,-17,-4,-15,2,-15)
  l("sun",-5,-34,-5,-26)
  y=bob+tilt
  p("indigo",-6,-23,-7,-36,-3,-44,3,-47,10,-46,16,-41,16,-28,11,-20,4,-16)
  p("sea",-6,-30,-5,-39,0,-45,10,-45,15,-40,9,-33,3,-21,-3,-23)
  p("blue",-7,-34,-5,-40,1,-46,10,-45,14,-41,1,-40,-3,-33)
  l("pool",-5,-40,1,-46,9,-46)
  l("ivory",-2,-44,1,-46,4,-46)
  p("linen_d",0,-32,6,-39,14,-39,17,-32,13,-23,8,-20,4,-21)
  p("ivory",0,-34,5,-39,14,-39,15,-32,10,-24,6,-23,2,-26)
  p("ochre",13,-37,19,-34,22,-29,13,-27,10,-29)
  p("gold",13,-37,18,-35,22,-30,12,-31)
  l("sun",13,-36,17,-35,20,-32)
  l("outline",12,-30,21,-30)
  l("brick",16,-36,15,-32)
  disk("midnight",8,-34,5)
  if not k.shut then
    disk("gold",8,-34,3); disk("sun",9,-34,2)
    disk("outline",10,-34,1);l("ivory",7,-36,8,-36)
  else
    l("brass",5,-34,10,-33)
  end
  l("midnight",-1,-41,6,-40,13,-37)
  l("sun",-1,-42,6,-41,13,-38)
  bolt(-3,-34)
  l("blue",0,-43,3,-44,8,-44)
  l("pool",0,-43,3,-44)
  l("linen_d",3,-26,5,-24,7,-24)
  l("blue",-3,-29,0,-25,0,-27)
  l("pool",-3,-29,-2,-28)
  y=bob
  x=0
  y=math.min(2,bob)
  p("ochre",-28,-15,22,-15,26,-18,24,-12,18,-10,-24,-10)
  l("sun",-27,-15,21,-15,24,-17)
  l("ivory",-21,-15,-10,-15)
  for i=-20,16,12 do bolt(i,-12) end
  -- Toothed brake drops through the suspension slot.
  y=brake
  for i=-8,4,4 do
    p("iron_d",i,-11,i+3,-11,i+3,-7,i,-2)
    l("iron_l",i,-9,i,-4)
  end
  y=0
  p("ochre",-35,-10,-28,-7,19,-7,27,-10,31,-16,30,-21,34,-18,35,-13,31,-7,26,-3,21,-2,-27,-2,-32,-5)
  p("gold",-34,-9,-27,-7,20,-7,28,-11,31,-17,32,-13,29,-8,22,-5,-27,-4)
  l("sun",-34,-9,-27,-7,20,-7,28,-11,31,-17,31,-19)
  l("ivory",-24,-7,-11,-7)
  l("ochre",-19,-4,-11,-4,-8,-6)
  l("ochre",11,-4,18,-4,22,-6)
  l("ivory",25,-10,28,-11,30,-15)
  l("iron_l",-27,-2,20,-2,26,-3,31,-7)
  if brake==0 then
    for i=-8,4,4 do l("iron_d",i,-6,i,-2);l("iron_l",i+1,-6,i,-3) end
  end
  c:outline("outline")
  if dir==-1 then c:map(function(u,v) return c:get(113-u,v) or false end) end
end

-- Piston advance, sprung chassis drop, nod, brake lift, exhaust extension.
local clips={
  {"idle",150,{
    {0,0,0,-4,0},{1,0,-1,-4,0},{2,-1,-1,-4,1,liquid=1},
    {3,-1,0,-4,1,liquid=1},{3,0,0,-4,1},{2,1,1,-4,0,shut=true},
    {1,1,0,-4,0,liquid=-1},{0,0,0,-4,-1,liquid=-1},
  }},
  {"patrol",100,{
    {2,1,1,-5,1},{5,0,1,-5,2},{7,-1,0,-5,3,liquid=1},
    {6,-1,-1,-5,3},{3,0,-1,-5,2},{0,1,0,-5,1,liquid=-1},
    {-2,0,0,-5,1,liquid=-1},{-1,0,1,-5,0},
  }},
  {"turn",100,{
    {1,0,0,-4,0},{3,1,-2,-2,1,scale=.85},{6,2,-2,0,2,scale=.57},
    {6,2,-1,0,2,scale=.57},{4,0,0,-2,1,scale=.85},{1,0,1,-4,0},
  }},
  {"pursuit",50,{
    {4,1,3,-6,3,nudge=1},{8,2,2,-6,4,nudge=2},
    {10,1,2,-6,5,nudge=2,liquid=1},{8,0,2,-6,5,nudge=1,liquid=1},
    {3,-1,3,-6,4,nudge=1},{-2,0,3,-6,3,nudge=2,liquid=-1},
    {-4,1,2,-6,2,nudge=2,liquid=-1},{-2,1,1,-6,2,nudge=1},
  }},
  {"hurt",50,{
    {3,1,-2,-3,1,shut=true,nudge=-2},{-2,-2,-4,-1,2,shut=true,nudge=-5},
    {-5,-2,-3,0,4,shut=true,nudge=-4,liquid=1},
    {-3,1,1,0,2,shut=true,nudge=-2,liquid=1},{1,1,1,-3,0},
  }},
  {"defeat",100,{
    {-1,-1,-3,-3,2,nudge=-3},{-4,-3,-4,-1,3,nudge=-4,liquid=1},
    {-6,-1,0,0,3,nudge=-2,liquid=1},{-7,3,4,0,2,nudge=2},
    {-8,6,7,0,1,nudge=3,liquid=-1},{-9,4,5,0,0,nudge=2},
    {-9,6,6,0,-1,nudge=3,liquid=1},{-9,6,6,0,-1,nudge=3,liquid=1},
  }},
  -- Runner Dash. The brake clamps down twice before the bellows lock.
  -- Host advances 32 px. Ski tip reaches another 40 px at pose eight.
  {"attack",100,{
    {-3,1,-1,-1,2},{1,2,-2,0,4},{7,0,-2,-2,4,liquid=1},
    {13,1,-1,0,5,liquid=1},{17,2,1,0,5,shut=true},
    {17,2,3,-4,6,nudge=1},{7,1,4,-6,5,nudge=2,liquid=-1},
    {-6,1,4,-6,4,nudge=2,liquid=-1},{-7,0,3,-6,3,nudge=2},
    {-3,-1,0,-3,2,nudge=1,liquid=1},{3,2,-2,0,1,liquid=1},
    {1,1,0,-2,0},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      if name=="defeat" then k.shut=true end
      frame=frame+1
      draw(s:cel("sled",frame),k,name=="turn" and i>3 and -dir or dir)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
