-- Skimrunner, N04. The sled's centre is 54,74 on the ice.
-- The host advances the machine and throws up crystals along its two tracks.
local palette = require("palette")
for _,swatch in ipairs({
  {"deep","#18233e"},{"blue","#254061"},{"smoke","#35678a"},{"rim","#72b9d1"},
  {"candy","#a8e8ed"},{"snow","#fffde7"},{"chestnut","#76333b"},{"rust","#ad4727"},
  {"copper","#ef6d29"},{"amber","#ee951c"},{"gold","#ffca28"},{"sun","#ffeb82"},
  {"wine","#851d3d"},{"red","#e62d3a"},{"blush","#ff7460"},
  {"grape","#331653"},{"plum","#6625af"},{"lilac","#c470fe"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=108,h=90,palette=palette}
local round=function(x) return math.floor(x+.5) end
local function draw(c,face,k)
  local dy,tilt,spread,angle,wind=table.unpack(k)
  local bank=k.bank or 1
  local ox,oy,slope=0,0,0
  local function at(x,y)
    return 54+face*round((x+ox)*bank),74+round(y+oy+x*slope)
  end
  local function path(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]={at(a[i],a[i+1])} end
    return b
  end
  local function p(col,...) c:poly(path(...),col) end
  local function l(col,...) c:path(path(...),col) end
  local function disc(x,y,r,col)
    local u,v=at(x,y)
    c:ellipse(u,v,round(r*bank),r,col,true)
  end
  local function pin(x,y)
    disc(x,y,3,"deep")
    disc(x,y,2,"amber")
    l("sun",x-1,y,x-1,y-1,x,y-1)
    disc(x,y,0,"chestnut")
  end

  -- Scissor struts and two recurved, hollow-ground steel skates.
  for _,side in ipairs({-1,1}) do
    local x=side*(21+spread)
    local a,b=side*16+(k.shift or 0),-19+dy+side*tilt*.5
    p("deep",a-4,b,a+4,b,x-1,-6,x-9,-6)
    p("smoke",a-2,b,a+2,b,x-3,-6,x-7,-6)
    l("rim",a-2,b,x-7,-6)
    p("deep",a-3,b,a+4,b,x+10,-5,x+4,-5)
    p("rust",a-2,b,a+3,b,x+9,-5,x+5,-5)
    l("gold",a,b,x+6,-6)
    ox=x
    p("deep",-16,-5,9,-5,16,-11,16,-7,14,-4,9,-2,-13,-2)
    p("rim",-14,-4,10,-4,15,-9,14,-6,9,-3,-12,-3)
    l("snow",-12,-4,-7,-4,-5,-3,1,-3)
    l("candy",11,-4,15,-8)
    pin(-5,-7)
    pin(6,-7)
    ox=0
  end
  ox,oy,slope=k.shift or 0,dy,tilt/32
  -- Survey marker. Ripple trails out from the mast.
  local mx,my=-24+(k.mast or 0),-58+(k.drop or 0)
  p("deep",-23,-26,-20,-26,mx+1,my,mx-1,my)
  l("amber",-22,-27,mx,my)
  for i=1,20 do
    local y=my+6+round(math.sin(wind-i*.29)*i*.13+i*(k.drag or .1))
    local x=mx-i
    local h=round((20-i)*.27)
    l("wine",x,y-h,x,y+h)
    l("red",x,y-h,x,y+round(h*.5))
    if i<16 then l(i==4 and "sun" or "blush",x,y-h,x,y-h+1) end
  end
  pin(mx,my)
  -- Aft exhaust cuff.
  p("chestnut",-22,-32,-36,-38,-36,-25,-22,-23)
  for i=-35,-29,3 do
    l("copper",i,-36,i,-27)
    l("sun",i,-36,i,-34)
  end
  -- Keel, riveted shell and gold chisel nose.
  p("deep",-31,-31,-20,-40,11,-39,31,-31,39,-22,27,-14,-19,-14,-31,-22)
  p("blue",-25,-30,29,-29,34,-23,25,-17,-17,-17)
  p("rust",-26,-34,-16,-41,10,-41,30,-32,38,-24,24,-19,-24,-20)
  p("amber",-26,-34,-16,-41,11,-40,30,-31,37,-25,24,-22,-24,-23)
  p("gold",-25,-34,-15,-40,10,-40,29,-31,32,-27,18,-25,-24,-26)
  l("sun",-25,-34,-15,-40,7,-40)
  l("sun",17,-25,32,-27,36,-25)
  l("chestnut",24,-19,20,-25)
  l("deep",33,-23,25,-21)
  for i=0,2 do
    l("rust",1+i*4,-29,4+i*4,-24)
    l("sun",2+i*4,-29,5+i*4,-24)
  end
  for i=-10,20,6 do disc(i,-18,1,"brass") end

  -- Smoked enamel cowl. Copper seams separate the side panes.
  p("deep",-24,-36,-13,-46,-6,-49,8,-49,18,-46,27,-36,19,-29,-14,-31)
  p("blue",-21,-36,-12,-45,-6,-48,7,-48,16,-45,22,-37,17,-31,-13,-33)
  p("smoke",-19,-37,-11,-45,-5,-47,7,-47,13,-44,8,-39,-9,-37)
  l("rim",-18,-39,-10,-45,-5,-47,5,-47)
  l("snow",-10,-45,-6,-47,-3,-47)
  l("copper",-3,-48,-8,-43,-10,-35)
  l("gold",-3,-48,-7,-43)
  l("amber",10,-47,6,-41,5,-31)
  l("sun",10,-47,7,-42)
  -- Sloshing violet fuel inside glass.
  p("deep",-10,-39,-6,-42,2,-42,3,-40,2,-30,-11,-30)
  p("rim",-9,-38,-6,-41,1,-41,1,-32,-9,-32)
  local wave=round(math.sin(wind))
  p("grape",-9,-37+wave,-5,-36,1,-37-wave,1,-32,-9,-32)
  l("plum",-8,-35,-5,-34,0,-35)
  l("lilac",-8,-37+wave,-5,-36,0,-37-wave)
  l("snow",-6,-39,-5,-40,-3,-40)
  l("candy",-7,-37,-7,-35)

  -- Forward ranging lens, recessed under a saffron visor.
  local eye=22+(k.look or 0)
  disc(eye,-36,11,"deep")
  disc(eye,-36,10,"rust")
  disc(eye,-37,9,"gold")
  disc(eye+1,-36,8,"deep")
  disc(eye+1,-36,6,"blue")
  if not k.off then
    disc(eye+2,-36,5,k.brake and "red" or "rune")
    disc(eye+3,-37,4,k.brake and "gold" or "rune_l")
    disc(eye+4,-37,2,"deep")
    disc(eye+2,-39,1,"snow")
  end
  local lid=k.lid or 0
  p("chestnut",9,-45,16,-49,25,-48,34,-41+lid,24,-40+lid,11,-41)
  p("gold",9,-46,16,-49,25,-48,33,-42+lid,22,-42+lid,11,-42)
  l("sun",10,-46,16,-49,24,-48)
  pin(12,-40)

  -- Exposed five-spoke flywheel with an off-centre balance weight.
  disc(-17,-29,14,"deep")
  disc(-17,-29,13,"chestnut")
  disc(-17,-30,12,"copper")
  disc(-17,-31,11,"amber")
  disc(-17,-29,10,"rust")
  disc(-17,-29,9,"deep")
  l("sun",-28,-34,-25,-38,-21,-41,-16,-42)
  l("snow",-26,-37,-24,-39)
  for i=1,5 do
    local t=angle+i*math.pi*.4
    local u,v=math.cos(t),math.sin(t)
    local x,y=-17+10*u,-29+10*v
    p("rust",-17-v,-29+u,x-v,y+u,x+v,y-u,-17+v,-29-u)
    l("copper",-17,-29,x,y)
    disc(x,y,1,"sun")
    if i==1 then pin(-17+7*u,-29+7*v) end
  end
  disc(-17,-29,5,"chestnut")
  disc(-17,-30,4,"copper")
  pin(-17,-29)
  c:outline("outline")
end

-- Suspension height, nose pitch, skate spread, flywheel angle and flag phase.
local clips={
  {"idle",150,{
    {0,0,0,0,0},{-1,0,0,.1,.8},{-2,-1,0,.2,1.6,look=1},
    {-2,-1,0,.3,2.4,look=1},{-1,0,0,.4,3.2},{0,1,0,.3,4,lid=3},
    {1,1,0,.2,4.8,lid=9},{1,0,0,.1,5.6,lid=2},
  }},
  {"patrol",100,{
    {0,1,0,0,0},{1,0,1,.785,1.6},{0,-1,1,1.57,3.2},
    {-1,0,0,2.36,4.8},{0,1,0,3.14,6.3},{1,1,1,3.93,7.9},
    {0,0,1,4.71,9.5},{-1,0,0,5.5,11},
  }},
  {"turn",100,{
    {0,-1,0,0,0},{2,-2,2,.5,1,bank=.84,look=-2},
    {3,-1,3,1,2,bank=.53,look=-3,lid=3},
    {3,1,3,1.2,3,bank=.53,look=-3,lid=3},
    {1,1,2,1.7,4,bank=.84},{0,0,0,2,5},
  }},
  {"pursuit",50,{
    {2,2,2,0,0},{1,2,3,.785,1.6},{0,2,4,1.57,3.2},
    {1,1,3,2.36,4.8},{2,2,2,3.14,6.3},{2,2,3,3.93,7.9},
    {1,3,4,4.71,9.5},{1,2,3,5.5,11},
  }},
  {"hurt",50,{
    {1,-3,1,0,0,lid=6,shift=-3},{-2,-5,2,-.4,1,lid=9,shift=-6,mast=4},
    {-1,-4,3,-.6,2,lid=9,shift=-4,mast=3},{3,2,2,-.4,3,lid=5,shift=-1},
    {1,1,0,-.2,4,lid=2},
  }},
  {"defeat",100,{
    {-1,-4,2,0,0,shift=-4,lid=6},{-3,-6,3,-.6,1,shift=-5,mast=4},
    {1,-2,4,-1,2,mast=2},{6,5,7,-1.3,3,drop=6,drag=.3},
    {3,3,6,-1.5,4,drop=11,drag=.45},{7,4,8,-1.6,5,drop=15,drag=.55},
    {7,4,8,-1.6,5.4,drop=18,drag=.62},{7,4,8,-1.6,5.4,drop=18,drag=.62},
  }},
  {"attack",100,{
    {0,-1,0,0,0},{-2,-2,-1,.2,1,shift=-1,lid=1},
    {-1,-2,-3,.55,2,shift=-2,lid=2},{2,-1,-4,1.15,3,shift=-3,lid=3},
    {4,0,-5,2,4,shift=-4,lid=4},{3,2,-3,3,5,shift=-1,lid=4,mast=-3},
    {2,3,3,4.1,6,shift=4,lid=3,mast=-5,drag=-.16},
    {1,3,7,5.3,7,shift=6,lid=3,mast=-6,drag=-.22},
    {3,2,8,6.4,8,shift=4,lid=2,mast=-5,drag=-.2},
    {2,-3,5,7.2,9,shift=2,mast=-1},{-2,-2,2,7.7,10,mast=2},
    {-1,0,0,8,11},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      if name=="pursuit" then k.shift,k.mast,k.lid,k.drag=3,-4,2,-.16 end
      if name=="defeat" and i>1 then k.off,k.lid=true,7 end
      k.brake=name=="attack" and i>2 and i<10
      local face=name=="turn" and i>3 and -dir or dir
      frame=frame+1
      draw(s:cel("sled",frame),face,k)
      s:duration(frame,hold)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
