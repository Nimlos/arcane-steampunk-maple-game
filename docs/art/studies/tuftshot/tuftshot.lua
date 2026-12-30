-- Tuftshot, N02 study. Golden reed onion wading on branching black roots.
-- Side view, host plants (44,70) on the bank and supplies all world motion.
local palette=require("palette")
for _,swatch in ipairs({
  {"wine","#632440"},{"sienna","#a33e28"},{"amber","#df711c"},
  {"gold","#ffb729"},{"sun","#ffe96a"},{"milk","#fffcd2"},
  {"fir","#134552"},{"jade","#1d8271"},{"grass","#72b848"},
  {"lime","#c8eb5c"},{"red","#e32634"},{"coral","#ff6946"},
  {"bark","#442036"},{"nut","#85342a"},{"russet","#be5831"},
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
    l("pants_d",side*5,10,j,h,a,b-2,a+2,b-1)
    l("pants_l",j,h,j+side,h+1)
    l("pants_l",a+1,b-2,a+3,b-2)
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

  -- Centre of the cattail and its tilt from vertical determine the stem tip.
  local u,v=math.sin(math.rad(angle)),math.cos(math.rad(angle))
  local function seed(x,y) return hx+x*v-y*u,hy+x*u+y*v end
  local bx,by=seed(0,8)
  for i=0,30 do
    local t=i/30
    local x=t*t*bx-4*t*(1-t)*(k.bow or 5)
    local y=-10+(by+10)*t*(2-t)
    e("fir",x,y,2,2)
    e("grass",x-1,y,1,1)
  end
  local function pod(col,x,y,r)
    local a,b=seed(x,y)
    e(col,a,b,r,r)
  end
  for i=-6,6 do pod("bark",0,i,5) end
  for i=-6,5 do pod("nut",-1,i,4) end
  for i=-7,4 do pod("russet",-2,i,3) end
  for _,q in ipairs({{-3,-7},{-1,-9},{-4,-3},{-3,-2},{-2,2},{0,-5},{2,-7},{-4,2}}) do
    pod("fuzz",q[1],q[2],1)
  end
  pod("sun",-3,-7,1)
  pod("milk",-2,-8,0)
  pod("russet",2,-2,1)
  pod("russet",0,5,1)
  local spread=k.flare or 0
  for i=-5-spread,5+spread do
    pod("wine",i,8,2)
    pod("red",i,7,1+math.min(spread,1))
    if spread>0 then pod("coral",i,6,1) end
  end
  pod("coral",-3,7,1)
  pod("sun",-4,6,0)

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

  -- Broken blue splash crescents die away before the next foot lands.
  if k.step or k.splash then
    local n=k.splash or (k.step-1)%4
    local y=21-dy
    local x=10-4*n-dx
    if n<3 then
      l("pool",x+3,y,x+10,y,x+13+n,y-3)
      l("foam",x+6,y-1,x+10,y-1,x+13+n,y-5+n)
      e("milk",x+14+n,y-6+n,0,0)
      e("foam",x+17+n,y-8+n,1,1)
      e("milk",x+17+n,y-9+n,0,0)
      e("foam",-20-n,y-4-n,1,1)
      l("foam",-18-n,y-2,-14-n,y)
    end
  end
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
local fallen={-1,6,18,-29,8,-104,shut=true,bow=12,far=21}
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
    {-3,0,0,-12,-30,-34,shut=true},{-2,4,6,-24,-20,-64,shut=true,bow=10},
    {-1,6,14,-30,1,-98,shut=true,bow=12,splash=0},
    {-1,5,17,-29,8,-111,shut=true,bow=12,splash=1},fallen,fallen,
  }},
  -- Draw back for five beats, whip the stem across in two. At 700 ms
  -- the host launches one horizontal burr 40 forward and 36 above ground.
  {"attack",100,{
    {-1,1,2,3,-31,11},{-2,2,6,-6,-32,-14,flare=1},
    {-3,3,10,-16,-30,-36,flare=2},{-4,4,12,-23,-25,-57,flare=3},
    {-4,4,12,-25,-22,-71,flare=4},{-2,2,11,-17,-30,-44,bow=-4,flare=4},
    {2,0,7,5,-32,15,bow=-6,flare=3},{3,2,0,24,-15,90,bow=-3,far=13,splash=0},
    {3,3,-2,24,-10,112,bow=-2,far=15,splash=1},{1,2,4,20,-22,65,far=10},
    {0,0,4,11,-29,42},rest,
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
