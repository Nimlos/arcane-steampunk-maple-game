-- Fumarole, N14 steam chimneys. Root anchor (48,78). The crown is a
-- hollow corolla on a crook, with a second layer of folding guard petals.
local palette=require("palette")
for _,sw in ipairs({
  {"peat","#492439"},{"bark","#853945"},{"cork","#c46038"},{"ginger","#f69246"},
  {"sage","#183949"},{"moss","#166459"},{"leaf","#30a465"},{"tip","#b1df61"},
  {"clay","#ba392b"},{"fire","#f9751a"},{"sun","#ffbc15"},{"gold","#ffe948"},{"lit","#fffac1"}
}) do palette[#palette+1]=sw end
local s=px.sprite{w=96,h=88,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,d,k)
  local x,y=k[1],54+k[2]
  local function points(...)
    local a,ps={...},{}
    for i=1,#a,2 do ps[#ps+1]={48+round(a[i]),round(a[i+1])} end
    return ps
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,y,w,h) c:ellipse(48+round(x),round(y),w,h,col,true) end
  local function root(side,near)
    local f=(k.step or 0)*(near and 1 or -1)
    local a=x+side*7
    local b=side*(near and 14 or 9)+f
    local z=76-(near and (k.lift or 0) or (k.far or 0))
    local j=b+side*2
    p("peat",a-4,y+3,a+4,y+3,j+4,z-7,b+3,z-3,b+6,z-1,b+6,z,b-4,z,j-4,z-7)
    p(near and "cork" or "bark",a-3,y+5,a+2,y+5,j+2,z-7,b,z-3,b+4,z-2,b-3,z-2,j-3,z-7)
    l(near and "ginger" or "cork",j-2,z-6,j-2,z-8,a-2,y+5)
    l("skin_l",b+2,z-3,b+4,z-2)
    l("peat",b,z,b+1,z-2)
  end
  root(-1,false) root(1,false)
  root(-1,true) root(1,true)
  local h=14-(k.flat or 0)
  local w=16+(k.swell or 0)
  e("peat",x,y,w,h)
  e("bark",x-1,y-1,w-1,h-1)
  e("cork",x-3,y-3,w-4,h-3)
  l("ginger",x-w+2,y,x-w+3,y-4,x-w+6,y-6)
  l("peat",x-w+1,y+3,x-w+4,y+3,x-w+6,y+1)
  l("ginger",x-w+2,y+4,x-w+4,y+4)
  l("peat",x-8,y+5,x-5,y+7,x-1,y+7,x+2,y+9,x+5,y+8)
  l("cork",x-4,y+8,x-2,y+8)
  local fx=x+(k.gaze or 5)
  e("peat",fx,y,10,6)
  for _,i in ipairs({-1,1}) do
    local a=fx+i*5
    e("outline",a,y,4,5)
    if k.shut then l("sun",a-2,y+1,a,y,a+2,y+1)
    else
      e("sun",a+1,y,2,3) e("lit",a+1,y-1,1,2)
      l("outline",a-i*2,y-2,a+i*2,y-4)
    end
    l("ginger",a-3,y+4,a-1,y+5)
  end
  l("outline",fx-2,y+4,fx,y+3,fx+2,y+4)

  -- Curved stalk, with ridges crossing the expanding throat.
  local u,v=x+k[3],y+k[4]
  local bend=k.bend or 0
  if not k.flat then e("sage",x,y-16,6,6) end
  for i=0,30 do
    local t=i/30
    local a=x+(u-x)*t*t-7*math.sin(math.pi*t)
    local b=y-10+(v-y+10)*t-9*bend*math.sin(math.pi*t)
    local r=5+round(t*t*2)
    e("sage",a,b,r,r) e("moss",a-1,b-1,r-2,r-2)
    e(i%8==4 and "tip" or "leaf",a-3,b-1,1,2)
  end
  for _,i in ipairs({-1,1}) do
    local a=x+i*(i<0 and 29 or 23)
    local b=y-13+(k.wave or 0)
    p("sage",x,y-8,a,b-5,a-i*4,b+6,a-i*11,b+10,x,y-6)
    p("leaf",x,y-9,a-i*13,b-6,a,b-5,a-i*7,b+4,a-i*12,b+6)
    p("moss",x,y-8,a,b-5,a-i*7,b+4,a-i*12,b+6)
    l("tip",x+i*6,y-10,a-i*11,b-4,a-i*4,b-4)
    l("leaf",a-i*10,b-1,a-i*11,b+3)
    p("sage",x,y-7,x+i*4,y-15,x+i*15,b-9,x+i*13,y-12,x+i*6,y-7)
    p("leaf",x,y-9,x+i*6,y-15,x+i*14,b-8,x+i*10,y-12)
    l("tip",x+i*4,y-13,x+i*12,b-8)
  end
  -- Rotate the bell on its heel. The rim remains open during discharge.
  local angle=k.angle or .32
  local sn,cs=math.sin(angle),math.cos(angle)
  local spread=k.spread or 1
  local function petal(col,...)
    local ps={...}
    for i=1,#ps,2 do
      ps[i]=ps[i]*(.45+.55*spread)
      ps[i],ps[i+1]=u+cs*ps[i]-sn*ps[i+1],v+sn*ps[i]+cs*ps[i+1]
    end
    p(col,table.unpack(ps))
  end
  for _,i in ipairs({-1,1}) do
    local a=i*spread
    petal("clay",0,3,14*a,4,23*a,-3,20*a,-11,6*a,-10)
    petal("sun",0,2,14*a,1,23*a,-5,20*a,-11,6*a,-10)
    petal("gold",5*a,-4,17*a,-11,21*a,-10,21*a,-7)
    petal("lit",15*a,-10,18*a,-11,20*a,-10,18*a,-9)
    petal("fire",0,2,14*a,-4,18*a,-4,12*a,0)
    petal("clay",0,4,10*a,9,16*a,8,13*a,-2,2*a,-5)
    petal("gold",1,2,11*a,7,16*a,6,12*a,-2)
    petal("sun",0,1,8*a,2,14*a,6,10*a,6)
  end
  petal("clay",-12,-14,12,-14,8,-2,3,4,-4,4,-9,-3)
  petal("fire",-11,-14,9,-14,4,-3,0,3,-7,-1)
  petal("sun",-11,-14,4,-13,0,-1,-5,0,-9,-5)
  petal("gold",-10,-13,-5,-11,-5,-2,-8,-5)
  petal("lit",-9,-11,-7,-11,-7,-6,-8,-6)
  petal("gold",-15,-14,-13,-19,-7,-21,-1,-19,6,-21,13,-18,14,-13,8,-10,2,-11,-5,-9,-12,-10)
  petal("lit",-15,-14,-13,-19,-7,-21,-1,-19,-10,-17,-13,-12)
  petal("fire",-11,-15,-7,-18,0,-16,6,-18,11,-16,10,-13,3,-13,-4,-11,-10,-12)
  petal("peat",-9,-14,-5,-16,1,-14,6,-16,9,-14,1,-13,-5,-12)
  c:outline("outline")
  if d<0 then
    for row=0,87 do
      for a=0,47 do
        local b=95-a
        local left,right=c:get(a,row),c:get(b,row)
        c:px(a,row,right) c:px(b,row,left)
      end
    end
  end
end
-- Body displacement, then corolla heel relative to body. The two
-- diagonals trade support every four frames, advancing 16 px per plant.
local function stride(chase)
  local keys={}
  local lean=chase and 3 or 0
  for i,step in ipairs({8,4,0,-4,-8,-5,0,5}) do
    local j=(i-1)%4+1
    local up=({0,3,6,4})[j]+(chase and j>1 and 2 or 0)
    local rise=({0,2,-1,-3})[j]
    keys[i]={lean,rise,({1,3,4,2})[j]+lean,({-27,-28,-23,-24})[j]+lean,
      angle=({.34,.4,.45,.39,.33,.31,.39,.41})[i]+lean*.12,
      wave=({-2,-3,1,3})[j],step=step,far=i<=4 and up or 0,lift=i>4 and up or 0}
  end
  return keys
end
local clips={
  {"idle",150,{
    {0,0,1,-26},{0,-1,2,-26,angle=.36,wave=1},
    {0,-2,3,-26,angle=.39,wave=2},{0,-1,3,-27,angle=.4,wave=1},
    {0,0,2,-27,angle=.36},{0,1,0,-26,angle=.28,wave=-2},
    {0,2,-1,-25,angle=.24,wave=-3,shut=true},{0,1,0,-25,angle=.26,wave=-1},
  }},
  {"patrol",100,stride(false)},
  {"turn",100,{
    {0,0,1,-26},{1,2,4,-24,gaze=3,angle=.25,lift=3},
    {0,-1,2,-23,gaze=1,angle=.07,lift=5,shut=true,wave=2},
    {0,-2,-2,-23,gaze=1,angle=-.07,far=4,wave=3},
    {1,1,-2,-27,gaze=4,angle=.21,far=2,wave=-2},
    {0,0,1,-26},
  }},
  {"pursuit",50,stride(true)},
  {"hurt",50,{
    {-3,2,6,-24,wave=2,shut=true},{-8,-2,4,-23,angle=.14,shut=true,lift=4},
    {-7,-1,-5,-25,angle=-.26,wave=3,lift=3,shut=true},
    {-3,2,-6,-26,angle=-.13,wave=-4},{-1,1,-3,-26,angle=.14},
  }},
  {"defeat",100,{
    {-4,-2,3,-25},{-6,-1,-3,-25,angle=-.35,lift=5},
    {-5,3,-8,-21,angle=-.72,wave=-4},{-1,6,-12,-15,angle=-1.24,flat=3},
    {0,9,-16,-10,angle=-1.5,spread=.77,flat=5,wave=4},
    {0,11,-19,-7,angle=-1.73,flat=7,wave=5,spread=.55},
    {0,12,-19,-7,angle=-1.73,flat=8,wave=6,spread=.55},
    {0,12,-19,-7,angle=-1.73,flat=8,wave=6,spread=.55},
  }},
  -- Draw breath and fold, lower to the steam lane. Host fires on the
  -- eighth pose, from the throat at +37 forward, 18 up.
  {"attack",100,{
    {-1,1,0,-25,angle=.2,wave=-2},{-3,-1,-2,-26,angle=.2,wave=-3,swell=1},
    {-4,-2,1,-25,angle=.47,spread=.86,swell=2},
    {-4,-1,6,-22,angle=.87,spread=.62,swell=3,bend=.4},
    {-4,1,12,-18,angle=1.18,spread=.47,swell=4,bend=.75,wave=-4},
    {-2,2,17,-12,angle=1.46,spread=.4,swell=4,bend=1,wave=-5},
    {0,2,21,-4,angle=1.73,spread=.4,swell=3,bend=1.4,wave=-6},
    {1,3,21,1,angle=1.68,spread=.45,swell=1,bend=1.6,wave=-7},
    {-3,2,23,0,angle=1.68,spread=.47,bend=1.5,shut=true,wave=-6},
    {-4,1,19,-9,angle=1.39,spread=.56,bend=1,wave=-4},
    {-2,0,10,-19,angle=.91,spread=.81,bend=.4,wave=2},
    {0,-1,3,-25,angle=.49,spread=1,wave=1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      if name=="defeat" then k.shut=true end
      draw(s:cel("plant",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
