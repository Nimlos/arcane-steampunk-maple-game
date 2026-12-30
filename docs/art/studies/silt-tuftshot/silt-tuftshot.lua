-- Silt Tuftshot, N06 study. Sun-bleached walking reed with a spinning burr.
-- Side view, host plants (44,70) on the bank and supplies all world motion.
local palette=require("palette")
for _,swatch in ipairs({
  {"wine","#632440"},{"sienna","#a33e28"},{"amber","#e88b44"},
  {"gold","#ffce76"},{"sun","#fff4ab"},{"milk","#fffcd2"},
  {"fir","#134552"},{"jade","#097473"},{"grass","#23ba93"},
  {"lime","#acffd0"},{"coral","#ff6946"},
  {"bark","#442036"},{"nut","#8b4935"},{"russet","#bf4925"},
  {"fuzz","#ee9959"},{"pool","#398baf"},{"foam","#74e9ee"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=88,h=80,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,face,k)
  local dx,dy,ear,hx,hy,angle=table.unpack(k)
  local function at(x,y) return {44+round(x+dx),round(47+y+dy)} end
  local function pts(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]=at(a[i],a[i+1]) end
    return b
  end
  local function p(col,...) c:poly(pts(...),col) end
  local function l(col,...) c:path(pts(...),col) end
  local function e(col,x,y,w,h)
    local pt=at(x,y)
    if w==0 and h==0 then c:px(pt[1],pt[2],col) return end
    c:ellipse(pt[1],pt[2],w,h,col,true)
  end

  -- Forking taproots. Separate the toes at each contact.
  local function root(side,x,y)
    local a,b=x-dx,y-dy
    local j=(a+side*7)/2+side*4
    local h=b-6
    p("outline",side*3,8,j,h-2,j+side*2,h,a+2,b-2,a+5,b,a-4,b,a-1,b-3,j,h+2,side*3,14)
    l("nut",side*5,10,j,h,a,b-2,a+2,b-1)
    l("fuzz",j,h,j+side,h+1)
    l("russet",a+1,b-2,a+3,b-2)
    l("outline",j,h,j+side*3,h+4,j+side*6,h+5)
    l("outline",a,b-2,a+5,b-3,a+7,b-1)
  end
  if k.step then
    -- Alternating contacts. Hold each toe fixed for four host steps at 4 px.
    local stride={10,6,2,-2,-6,-10,-4,6}
    local lift={0,0,0,0,0,3,6,4}
    for _,side in ipairs({-1,1}) do
      local n=(k.step-1+(side==1 and 4 or 0))%8+1
      root(side,stride[n],21-lift[n])
    end
  else
    root(1,10,21)
    root(-1,-10,21)
  end

  -- Leaf blades crease along the pale midrib. Tips fold under their own weight.
  local function blade(d,rise,w)
    local v=-20+rise
    p("fir",0,-9,10*d,v+1,19*d,v-3,w*d,v-2,(w+3)*d,v+6,
      (w-6)*d,v+2,15*d,v+10,5*d,-5)
    p("jade",1,-9,12*d,v+1,20*d,v-2,w*d,v-1,(w-5)*d,v+2,14*d,v+7)
    p("grass",3*d,-10,12*d,v+1,20*d,v-3,w*d,v-2,(w-8)*d,v,14*d,v+3)
    l("lime",4*d,-10,14*d,v+2,20*d,v-1,(w-4)*d,v-2)
    l("sun",15*d,v-1,19*d,v-2)
    l("grass",w*d,v-1,(w+2)*d,v+4)
    l("fir",13*d,v+5,18*d,v+2)
  end
  blade(1,k.far or ear+3,23)
  blade(-1,ear,29)

  -- The stalk grows over the crown, then bows past the brow to aim low.
  local function stem(t)
    local bx=k.bow or -7
    local by=k.arch or -26
    return 2*bx*t*(1-t)+hx*t*t,-12*(1-t)^2+2*by*t*(1-t)+hy*t*t
  end
  for i=0,48 do
    local x,y=stem(i/48)
    e("fir",x,y,2,2)
    e("grass",x-1,y,1,1)
    if i%16<3 then e("lime",x-1,y,1,1) end
  end

  -- A flattened ring of hooked husks turns edge on as the case unwinds.
  local h=k.edge or 1
  local function point(a,r)
    local v=math.rad(a+angle)
    return at(hx+r*math.cos(v),hy+h*r*math.sin(v))
  end
  for i=0,330,30 do
    local a=point(i-16,7)
    local b=point(i,12)
    local d=point(i+17,8)
    c:poly({a,b,d},"sienna")
    c:path({a,b},"fuzz")
    c:path({b,d},"bark")
  end
  local function disc(col,x,y,w,r)
    e(col,hx+x,hy+y,w,math.max(1,round(r*h)))
  end
  disc("bark",0,0,9,9)
  disc("russet",0,-1,8,8)
  disc("fuzz",-1,-2,7,6)
  disc("sienna",0,-1,7,7)
  disc("gold",0,-1,6,6)
  disc("sun",-1,-2,5,5)
  if h>.5 then
    local spiral={}
    for i=0,540,15 do
      spiral[#spiral+1]=point(i,0.35+i/104)
    end
    c:path(spiral,"jade")
    l("grass",hx-1,hy,hx+1,hy)
    e("milk",hx-3,hy-4,1,1)
    l("milk",hx-6,hy-6,hx-4,hy-7)
    l("coral",hx+5,hy+5,hx+7,hy+3)
  else
    l("jade",hx-6,hy-1,hx-3,hy,hx+4,hy,hx+7,hy-1)
    l("milk",hx-6,hy-2,hx+3,hy-2)
    e("bark",hx+8,hy,1,2)
    e("sun",hx+8,hy,1,1)
  end

  -- Bulb skin. Each scale catches the early sun along its curled edge.
  p("sienna",-16,-2,-6,-10,-3,-16,3,-14,9,-8,15,-4,18,2,17,9,13,13,6,15,-6,15,-14,12,-18,6)
  p("amber",-17,-2,-8,-9,-3,-15,2,-14,16,-2,17,6,12,11,3,14,-9,13,-17,9,-19,4)
  p("gold",-16,-2,-5,-11,-3,-15,1,-14,12,-6,15,-2,13,6,7,10,-7,10,-16,6)
  p("sun",-15,1,-12,-4,-4,-10,0,-12,6,-6,1,-7,-5,-3,-8,3,-8,7,-14,6)
  p("milk",-12,-1,-9,-5,-5,-6,-9,-1)
  l("milk",-14,1,-14,3)
  l("sienna",-2,-12,-8,-9,-15,-6,-19,-1,-20,6,-15,11)
  l("sun",-8,-8,-15,-5,-18,-1,-19,3)
  l("amber",-3,-10,-6,-6,-7,-2,-7,6,-4,11)
  l("gold",-15,9,-12,11,-8,12)
  l("sun",-4,9,0,11,5,11)
  l("sun",3,-10,9,-5)
  l("wine",-7,14,0,15,8,14)
  p("fir",-8,-16,-2,-14,0,-18,2,-14,8,-15,4,-10,-1,-8)
  p("grass",-7,-16,0,-13,6,-14,0,-10)
  l("lime",-6,-15,-1,-12)
  -- Tidal whorl in the waxy outer sheath.
  if not k.look or k.look>=4 then
    l("jade",-8,-3,-12,-4,-16,-1,-16,4,-13,7,-9,6,-8,2,-10,0,-13,1,-13,3,-11,3)
    l("grass",-15,0,-15,4,-13,6,-10,5)
    l("milk",-14,0,-14,3,-12,5)
  end
  local function eye(x,w)
    if k.shut then
      l("outline",x-w,2,x,1,x+w,2)
      l("outline",x-w,3,x,2,x+w,3)
      return
    end
    e("amber",x,1,w+1,5)
    e("outline",x,1,w,4)
    e("pool",x,3,w-1,1)
    l("foam",x-1,4,x,4)
    e("milk",x-1,-1,1,1)
    e("milk",x+1,1,0,0)
  end
  local look=k.look or 6
  eye(look-6,3)
  eye(look+7,2)
  if k.aim then
    l("bark",look-10,-4,look-3,-1)
    l("bark",look+4,-1,look+9,-4)
    e("outline",look+1,6,2,2)
    l("coral",look,7,look+2,7)
  else
    l("outline",look-1,5,look+1,k.shut and 4 or 6,look+3,5)
  end
  l("coral",look-11,5,look-9,5)
  l("coral",look+9,5,look+10,5)
  c:outline("outline")

  if face<0 then
    for y=0,79 do
      for x=0,43 do
        local a,b=c:get(x,y),c:get(87-x,y)
        c:px(x,y,b)
        c:px(87-x,y,a)
      end
    end
  end
end

-- Bulb shift, bulb drop, leaf droop, local pod centre x/y and tilt in degrees.
local rest={0,0,0,6,-32,23}
local fallen={-1,6,18,-29,9,-104,shut=true,bow=-24,arch=-11,far=21,edge=.43}
local clips={
  {"idle",150,{
    rest,{0,-1,1,4,-31,17},{0,-1,-1,2,-32,10},
    {0,0,-3,1,-33,6},{0,1,-2,2,-33,11},
    {0,1,1,5,-32,19,shut=true},{0,1,3,8,-31,29},{0,0,2,8,-31,30},
  }},
  {"patrol",100,{
    {0,0,-1,4,-32,17},{0,1,2,7,-31,24},{0,0,4,7,-30,27},{0,-2,1,4,-30,22},
    {0,0,-2,2,-32,12},{0,1,2,1,-32,9},{0,0,3,0,-31,5},{0,-2,0,1,-30,9},
  }},
  {"turn",100,{
    rest,{1,1,3,9,-30,31,look=4},{0,-1,4,6,-30,22,look=0,far=3},
    {0,-1,3,-4,-31,-14,look=1,far=4},{1,1,-2,2,-33,6,look=5},rest,
  }},
  {"pursuit",50,{
    {3,0,0,-6,-31,-17},{3,2,4,-3,-31,-8},{3,-1,7,-1,-30,3},{3,-3,4,-4,-29,-10},
    {3,0,-1,-8,-31,-25},{3,2,2,-10,-30,-31},{3,-1,6,-8,-29,-24},{3,-3,5,-6,-29,-18},
  }},
  {"hurt",50,{
    {-3,2,4,10,-29,36,shut=true},{-6,-1,6,11,-29,44,shut=true},
    {-5,-2,0,4,-30,16,shut=true},{-2,1,-4,-4,-32,-14},rest,
  }},
  {"defeat",100,{
    {-4,1,4,11,-29,43,shut=true},{-5,-2,-2,2,-29,17,shut=true},
    {-3,0,0,-12,-30,-34,shut=true},{-2,4,6,-24,-20,-64,shut=true,bow=-16},
    {-1,6,14,-28,1,-98,shut=true,bow=-20,edge=.75},
    {-1,5,17,-29,8,-111,shut=true,bow=-22,arch=-12,edge=.4},fallen,fallen,
  }},
  -- Skipping Burr. The host releases the seed at 700 ms, 40 px forward,
  -- 8 px above the floor. The stalk recoils before lifting its head.
  {"attack",100,{
    {-1,1,2,10,-30,42,bow=-2},
    {-2,2,4,18,-26,74,bow=8,edge=.86},
    {-3,2,7,26,-18,112,bow=18,edge=.62},
    {-3,3,9,29,-5,166,bow=24,arch=-23,edge=.46},
    {-4,4,11,29,8,212,bow=23,arch=-20,edge=.35,far=0},
    {-4,4,12,28,11,260,bow=24,arch=-19,edge=.32,far=-2},
    {-2,4,10,30,11,318,bow=25,arch=-16,edge=.32,far=-4},
    {3,3,2,26,12,360,bow=22,arch=-15,edge=.32,far=-7},
    {0,4,-2,24,10,382,bow=23,arch=-22,edge=.36,far=-8,shut=true},
    {-1,2,2,27,-4,406,bow=24,arch=-22,edge=.56},
    {0,0,4,19,-24,436,bow=8,edge=.82},rest,
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      if name=="patrol" or name=="pursuit" then k.step=i end
      if name=="pursuit" or (name=="attack" and i>=2 and i<=10) then k.aim=true end
      frame=frame+1
      local face=name=="turn" and i>3 and -dir or dir
      draw(s:cel("reed",frame),face,k)
      s:duration(frame,hold)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
