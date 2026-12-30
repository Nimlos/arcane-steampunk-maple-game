-- Canopy Archmender. N11 ridge walkways, verdant brass beetle seen from the side.
-- 104 × 88. Host lifts (52,66) by 15px, retains this lift through defeat.
-- Cable Pulse leaves the forward clamp (+39,+6) at 700ms.
local palette = require("palette")
for _,swatch in ipairs({
  {"soot","#2a2036"},{"burnt","#613339"},{"umber","#a25434"},{"copper","#e58b39"},
  {"gold","#ffc858"},{"shine","#fff29c"},{"milk","#fff8d8"},{"cream","#efd5ac"},
  {"clay","#ba8580"},{"blue","#183958"},{"sea","#166371"},{"teal","#0d9b99"},
  {"aqua","#45d4be"},{"foam","#a8ffe1"},{"deep","#35165e"},{"mana","#6626a7"},
  {"lilac","#b054ed"},{"gleam","#f2caff"},{"ember","#fc521e"},{"hot","#ff9f15"},
  {"pine","#123f42"},{"leaf","#21704c"},{"jade","#55b841"},{"lime","#acf34f"},
  {"bud","#f2ff91"},{"wire","#f06037"},{"reed","#fcb067"},
}) do palette[#palette+1]=swatch end

local s=px.sprite{w=104,h=88,palette=palette}
local function round(x) return math.floor(x+.5) end
local ink="outline"

local function draw(c,k,reverse)
  local X,Y=50+(k.x or 0),49+(k.y or 0)
  local bank=k.bank or 0
  local tuck=k.tuck or 0
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do pts[#pts+1]={round(X+a[i]),round(Y+a[i+1])} end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,y,r,h) c:ellipse(X+x,Y+y,r,h or r,col,true) end
  local function b(col,x,y,w,h) c:fill(X+x,Y+y,w,h,col) end

  -- Telescoping brass links with an exposed steel piston on the return.
  local function link(x,y,u,v,r,lit)
    local n=math.max(math.abs(x-u),math.abs(y-v),1)
    for i=0,n do
      local a,d=round(x+(u-x)*i/n),round(y+(v-y)*i/n)
      e(ink,a,d,r+1)
    end
    for i=0,n do
      local a,d=round(x+(u-x)*i/n),round(y+(v-y)*i/n)
      e(lit and "umber" or "pants",a,d,r)
    end
    l(lit and "copper" or "iron_l",x,y,u,v)
    if lit then l("gold",x-1,y-1,u-1,v-1) end
  end
  local function pin(x,y,lit)
    e(ink,x,y,4)
    e(lit and "copper" or "umber",x,y,3)
    l(lit and "shine" or "gold",x-2,y-1,x-1,y-2,x+1,y-2)
    e("burnt",x,y,1)
    b("cream",x,y,1,1)
  end

  -- Alternating tripods. The planted claw advances -4 px per drawing.
  -- Unloaded shoes swing toward the shell and reopen before engagement.
  local function leg(j,side)
    local near=side==1
    local stride,lift=0,0
    if k.step then
      local i=(k.step-1+((j==0)==near and 4 or 0))%8+1
      stride=({8,4,0,-4,-8,-5,0,5})[i]
      lift=({0,0,0,0,0,4,7,5})[i]
    end
    local hx=j*14-1
    local hy=side*10
    local fx=(near and 2 or -4)+j*(26-tuck)+stride-(k.x or 0)
    local fy=side*((near and 25 or 28)-lift-tuck)-(k.y or 0)+tuck
    local bend=j==0 and -1 or j
    local kx=round(hx+(fx-hx)*.58)+bend*(6+lift//2)
    local ky=round(hy+(fy-hy)*.55)-side*math.abs(j)*3
    link(hx,hy,kx,ky,2,near)
    link(kx,ky,fx,fy,1,false)
    local sx,sy=round((kx+fx)*.5),round((ky+fy)*.5)
    link(kx,ky,sx,sy,2,true)
    pin(kx,ky,near)
    -- Forked shoes roll along the lashing.
    local gap=lift>0 and 6 or 5
    for _,a in ipairs({-1,1}) do
      p("burnt",fx,fy-side*2,fx+a*gap,fy-side,fx+a*gap,fy+side*3,
        fx+a*(gap-3),fy+side*5,fx+a*2,fy+side,fx,fy+side)
      l(near and "copper" or "umber",fx+a*2,fy,fx+a*gap,fy,fx+a*gap,fy+side*3,fx+a*(gap-1),fy+side*3)
      b("gold",fx+a*gap-1,fy-1,2,1)
    end
    e(ink,fx,fy,2)
    e("gold",fx,fy,1)
  end
  for j=-1,1 do leg(j,-1) end
  e("soot",-2,1,23,14)
  e("burnt",-3,3,20,11)
  for i=-17,7,6 do
    l("copper",i,8,i+3,12)
    l("umber",i+1,8,i+4,12)
  end
  for j=-1,1 do leg(j,1) end

  -- Paired leaves shade the gauge. Wind flattens the longer vane first.
  for i=0,1 do
    local x=-21-10*i+bank*3
    local y=-25+i*6+(k.feel or 0)//2+(k.step and 1 or 0)
    p(ink,x-6,y-3,x+4,y-2,x+10,y+1,-7,-13,-18,-9,x-3,y+6)
    p("leaf",x-5,y-2,x+4,y-1,x+9,y+2,-10,-14,-18,-10,x-2,y+5)
    p("jade",x-5,y-2,x+3,y-1,x+8,y+2,-14,-14,x+1,y+3)
    l("lime",x-5,y-2,x+3,y-1,x+6,y+1)
    l("gold",x-2,y+1,x+6,y+5,-15,-12)
    l("bud",x-4,y-2,x-1,y-2)
  end

  -- The rear plate slides behind the head during the pivot.
  local baseX=X
  X=X+bank*3
  p(ink,-31,-1,-28,-8,-23,-13,-15,-17,-4,-18,5,-16,11,-11,13,2,7,10,-10,13,-24,9,-31,5)
  p("pine",-30,0,-27,-7,-22,-12,-14,-16,-4,-17,4,-15,10,-10,11,2,7,9,-10,12,-23,8,-30,4)
  p("leaf",-29,0,-25,-8,-17,-14,-4,-17,4,-15,9,-10,9,-1,-8,8,-22,5,-29,3)
  p("jade",-29,1,-26,-8,-19,-13,-13,-16,-3,-16,5,-12,7,-6,-2,0,-17,3,-23,1)
  p("lime",-28,-3,-25,-9,-18,-14,-10,-16,-4,-16,-12,-12,-20,-9,-24,-4)
  l("bud",-24,-9,-19,-13,-13,-15,-9,-15)
  l("milk",-21,-12,-19,-13,-17,-13)
  -- A fluted tail guard and cream enamel inlay.
  l("pine",-27,4,-24,-3,-18,-9,-11,-12)
  l("gold",-28,3,-25,-4,-19,-10,-15,-12)
  l("cream",-27,4,-23,-1,-20,-3)
  l("lime",-24,4,-18,2)
  l("copper",-30,3,-24,6,-13,9,0,8,7,5)
  l("gold",-30,2,-23,5,-18,6)
  b("shine",-28,3,2,1)
  b("milk",-23,-6,2,1)
  l("bud",-27,-3,-25,-6)
  l("pine",-25,1,-22,2,-20,2)
  for i=0,2 do
    local x=1+i*3
    l("pine",x,-12+i,x+3,-6+i)
    l("lime",x-1,-12+i,x+1,-8+i)
  end

  -- Pressure globe. The meniscus tips opposite the direction of recoil.
  local g=-9
  e(ink,g,-1,12)
  e("umber",g,-1,11)
  e("gold",g-1,-2,10)
  e(ink,g,-1,9)
  e("sea",g,-1,8)
  e("teal",g-1,-3,6,5)
  local surge=k.surge or 0
  for i=-8,8 do
    local bot=math.floor(math.sqrt(68-i*i))-1
    local top=math.max(-2-bot,-2+round(surge*i/7-i*i/36))
    b("deep",g+i,top,1,bot-top+1)
    b("mana",g+i,top,1,math.max(1,bot-top-1))
    b("lilac",g+i,top,1,1)
  end
  l("gleam",g-5,-6,g-3,-7,g-1,-7)
  l("milk",g-6,-3,g-5,-5,g-4,-5)
  l("lilac",g+2,5,g+4,4,g+5,3)
  b("gleam",g-2,3-(k.bubble or 0),2,1)
  b("gleam",g+2,1,1,1)
  for _,a in ipairs({-1,1}) do
    for _,d in ipairs({-1,1}) do
      b("burnt",g+a*7-1,d*8-2,3,3)
      b("shine",g+a*7-1,d*8-2,2,1)
    end
  end
  X=baseX-bank*7+(k.neck or 0)
  Y=Y+(k.nod or 0)
  -- Jointed feelers and their club-shaped ceramic insulators.
  for i=0,1 do
    local x=36+6*i-bank*(3+i)
    local y=-27+i*10+(k.feel or 0)
    l("umber",14+i*4,-9,29+i*4,y+4,x,y)
    l("gold",15+i*4,-9,30+i*4,y+4,x+1,y)
    e("burnt",x,y,3,2)
    e("jade",x+1,y-1,3,2)
    b("shine",x,y-2,3,1)
  end

  -- Hinged porcelain cowl shelters a single amber survey lens.
  e(ink,16,-3,13,12)
  e("blue",16,-4,12,10)
  e("soot",21,-3,9,8)
  e("burnt",22,-3,8,7)
  e(ink,22,-3,7,6)
  p("clay",4,-2,4,-9,9,-14,17,-16,23,-14,30,-9,23,-10,15,-8,10,1)
  p("cream",4,-5,5,-10,11,-15,18,-16,24,-14,30,-10,17,-11,11,-7,8,-1)
  p("milk",5,-9,11,-15,18,-16,23,-14,16,-14,11,-11,9,-8)
  l("copper",11,-5,15,-10,24,-12,30,-10)
  l("shine",15,-11,22,-13,25,-13)
  pin(8,-2,true)
  local a=k.eye or 4
  if a>0 then
    e("ember",23,-3,5,a)
    e("hot",24,-3,4,math.max(a-1,1))
    e(k.fire and "milk" or "shine",25,-3,2,math.max(a-1,1))
    b("milk",22,-3-a//2,2,1)
    if a>=3 then
      l("milk",20,-4,21,-5,22,-5)
      b("ember",24,-1,2,1)
    end
  else
    l("pants_l",19,-2,26,-4)
  end
  -- Pull the bows out against a loose braid. The lower strand snaps straight
  -- as the jaw rollers spread, then sings back past rest on the return.
  X,Y=baseX,49+(k.y or 0)
  local reach=29+(k.spread or 0)-bank*6
  local low=20+(k.drop or 0)-tuck
  local sag=k.sag or 5
  local last
  for x=-reach,reach do
    local y=round(low+sag*(1-(x/reach)^2))
    if last then
      l(ink,x-1,last-1,x,y-1)
      l(ink,x-1,last+2,x,y+2)
      l("wire",x-1,last+1,x,y+1)
    end
    b(k.fire and "milk" or (x%5==1 and "wire" or "gold"),x,y,1,1)
    last=y
  end
  for _,side in ipairs({-1,1}) do
    local x=side*reach
    local root=side*15-bank*2
    local elbow=side*(reach-7)
    link(root,9,elbow,11,3,true)
    pin(root,9,true)
    link(elbow,11,x,low-2,2,false)
    -- Hook jaws curl inward under the wire.
    local function jaw(col,...)
      local pts={...}
      for j=1,#pts,2 do
        pts[j]=x+side*pts[j]
        pts[j+1]=low+pts[j+1]
      end
      p(col,table.unpack(pts))
    end
    jaw(ink,-10,-8,-6,-12,1,-9,6,-3,6,3,2,7,-6,7,-1,3,-2,-2)
    jaw("pine",-9,-8,-6,-11,0,-8,5,-3,5,3,1,6,-4,6,0,3,-1,-2)
    jaw("jade",-9,-8,-6,-11,0,-8,4,-3,4,2,2,4,1,-2,-3,-5)
    jaw("lime",-8,-9,-6,-11,0,-8,2,-5,-3,-7)
    l("bud",x-side*6,low-11,x,low-8)
    l("lime",x+side*4,low+2,x+side,low+5,x-3*side,low+5)
    pin(elbow,11,true)
    e(ink,x,low,3)
    e(k.fire and "milk" or "gold",x,low,2)
    e(k.fire and "lime" or "umber",x,low,1)
  end
  c:outline(ink)
  if reverse then
    for y=0,87 do
      for x=0,51 do
        local v=c:get(x,y)
        c:px(x,y,c:get(103-x,y))
        c:px(103-x,y,v)
      end
    end
  end
end

local idle={
  {},{feel=-1,bubble=1},{y=-1,feel=-2,bubble=2},{y=-1,feel=-1,bubble=3},
  {nod=1,feel=2,eye=2},{y=1,feel=3,eye=1},{y=1,feel=1},{feel=1},
}
local patrol,pursuit={},{}
for i=1,8 do
  local h=({0,1,0,-1})[(i-1)%4+1]
  patrol[i]={step=i,y=h,feel=-h*2,surge=h,nod=h}
  pursuit[i]={step=i,x=2,y=h*2,neck=2,nod=1,eye=3,feel=3-h*2,surge=h*2,spread=1}
end
local turn={
  idle[1],{bank=1,y=-1,feel=-2},{bank=2,y=-2,feel=-4,eye=2},
  {bank=2,y=-2,feel=-3,eye=2},{bank=1,y=1,feel=3},idle[1],
}
local hurt={
  {x=-4,y=-2,neck=-2,eye=1,spread=-3,surge=3},
  {x=-6,y=-3,neck=-2,eye=0,spread=-5,feel=6,surge=4},
  {x=-3,y=-1,eye=1,feel=4,surge=2},
  {x=1,y=2,feel=-2,surge=-2},idle[1],
}
local defeat={
  hurt[1],{x=-4,y=-5,eye=1,tuck=3,feel=-3,surge=3},
  {x=-3,y=0,eye=0,tuck=5,nod=2,feel=4,spread=-2,surge=2},
  {y=7,eye=0,tuck=8,nod=3,feel=7,spread=-4,drop=2},
  {y=13,eye=0,tuck=10,nod=4,feel=11,spread=-5,drop=0,surge=-3},
  {y=10,eye=0,tuck=9,nod=2,feel=9,spread=-5,drop=2,surge=2},
  {y=12,eye=0,tuck=10,nod=3,feel=13,spread=-5,drop=1,surge=1},
  {y=12,eye=0,tuck=10,nod=4,feel=14,spread=-5,drop=1},
}
local attack={
  {feel=-2,spread=-3,sag=6},{y=-1,eye=3,spread=0,sag=6,feel=-3},
  {y=-2,eye=3,spread=4,sag=4,feel=-4,surge=1},
  {y=-2,eye=2,spread=7,sag=2,feel=-5,surge=2},
  {y=-2,eye=1,spread=10,sag=1,feel=-5,surge=1},
  {y=-1,eye=1,spread=12,sag=0,feel=-3,fire=true},
  {y=-1,eye=1,spread=12,sag=0,feel=-2,fire=true},
  {y=2,eye=4,spread=12,sag=0,drop=1,feel=4,fire=true,surge=-3},
  {y=-3,eye=1,spread=11,sag=-3,feel=5,surge=3},
  {y=-2,eye=2,spread=5,sag=6,feel=3,surge=2},
  {y=1,eye=3,spread=1,sag=2,feel=-2,surge=-1},idle[1],
}
local frame=0
for _,clip in ipairs({
  {"idle",idle,150},{"patrol",patrol,100},{"turn",turn,100},
  {"pursuit",pursuit,50},{"hurt",hurt,50},{"defeat",defeat,100},{"attack",attack,100},
}) do
  local tag,poses,ms=table.unpack(clip)
  for _,face in ipairs({"right","left"}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      draw(s:cel("Canopy Archmender",frame),k,(face=="left")~=(tag=="turn" and i>3))
      s:duration(frame,ms)
    end
    s:tag(tag.."_"..face,first,frame)
  end
end
return s
