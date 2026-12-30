-- Archmender, N06 study. A brass wall beetle going right on an aqueduct.
-- 104 × 88. The host lifts (52,66) 15 px, carries the scuttle 4 px/pose
-- and launches the rivet at (+46,-11) relative to this anchor at 700 ms.
local palette = require("palette")
for _,swatch in ipairs({
  {"soot","#2a2036"},{"burnt","#613339"},{"umber","#a25434"},{"copper","#e58b39"},
  {"gold","#ffc858"},{"shine","#fff29c"},{"milk","#fff8d8"},{"cream","#efd5ac"},
  {"clay","#ba8580"},{"blue","#183958"},{"sea","#166371"},{"teal","#0d9b99"},
  {"aqua","#45d4be"},{"foam","#a8ffe1"},{"deep","#35165e"},{"mana","#6626a7"},
  {"lilac","#b054ed"},{"gleam","#f2caff"},{"ember","#fc521e"},{"hot","#ff9f15"},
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
    local fy=side*((near and 26 or 28)-lift-tuck)-(k.y or 0)+tuck
    local bend=j==0 and -1 or j
    local kx=round(hx+(fx-hx)*.58)+bend*(6+lift//2)
    local ky=round(hy+(fy-hy)*.55)-side*math.abs(j)*3
    link(hx,hy,kx,ky,2,near)
    link(kx,ky,fx,fy,1,false)
    local sx,sy=round((kx+fx)*.5),round((ky+fy)*.5)
    link(kx,ky,sx,sy,2,true)
    pin(kx,ky,near)
    -- Forked shoes grasp a seam in the stone.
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

  -- The rear plate slides behind the head during the pivot.
  local baseX=X
  X=X+bank*3
  p(ink,-31,-1,-28,-8,-23,-13,-15,-17,-4,-18,5,-16,11,-11,13,2,7,10,-10,13,-24,9,-31,5)
  p("blue",-30,0,-27,-7,-22,-12,-14,-16,-4,-17,4,-15,10,-10,11,2,7,9,-10,12,-23,8,-30,4)
  p("sea",-29,0,-25,-8,-17,-14,-4,-17,4,-15,9,-10,9,-1,-8,8,-22,5,-29,3)
  p("teal",-29,1,-26,-8,-19,-13,-13,-16,-3,-16,5,-12,7,-6,-2,0,-17,3,-23,1)
  p("aqua",-28,-3,-25,-9,-18,-14,-10,-16,-4,-16,-12,-12,-20,-9,-24,-4)
  l("foam",-24,-9,-19,-13,-13,-15,-9,-15)
  l("milk",-21,-12,-19,-13,-17,-13)
  -- A fluted tail guard and cream enamel inlay.
  l("blue",-27,4,-24,-3,-18,-9,-11,-12)
  l("gold",-28,3,-25,-4,-19,-10,-15,-12)
  l("cream",-27,4,-23,-1,-20,-3)
  l("aqua",-24,4,-18,2)
  l("copper",-30,3,-24,6,-13,9,0,8,7,5)
  l("gold",-30,2,-23,5,-18,6)
  b("shine",-28,3,2,1)
  b("milk",-23,-6,2,1)
  l("foam",-27,-3,-25,-6)
  l("blue",-25,1,-22,2,-20,2)
  for i=0,2 do
    local x=1+i*3
    l("blue",x,-12+i,x+3,-6+i)
    l("aqua",x-1,-12+i,x+1,-8+i)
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
    e("copper",x+1,y-1,3,2)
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
  -- Slide, ram and muzzle. The corrugated section disappears as it cocks.
  local m=39+(k.ram or 0)-bank*7
  local y=7+(k.drop or 0)
  b(ink,10,y-5,m-9,11)
  b("pants",13,y-4,m-14,9)
  b("iron_l",15,y-3,m-16,2)
  for i=19,m-8,4 do
    b("burnt",i,y-4,2,9)
    b("copper",i,y-4,1,6)
    b("shine",i,y-3,1,1)
  end
  p("umber",9,y-4,15,y-6,21,y-5,21,y+5,16,y+6,10,y+4)
  b("copper",11,y-3,9,5)
  b("gold",13,y-4,8,2)
  b("burnt",13,y,6,2)
  l("burnt",11,y+2,15,y+4,20,y+4)
  b("gold",19,y+3,1,1)
  b(k.fire and "milk" or "hot",14,y,4,1)
  b("burnt",m-9,y-6,10,13)
  b("copper",m-8,y-5,7,10)
  b("cream",m-8,y-5,4,8)
  b("milk",m-8,y-4,4,2)
  b("clay",m-8,y+2,4,2)
  b("gold",m-3,y-5,2,10)
  b("shine",m-3,y-4,2,2)
  b("umber",m-3,y+1,2,3)
  b("soot",m-1,y-3,2,7)
  b(k.fire and "shine" or "copper",m,y-2,1,5)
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
  pursuit[i]={step=i,x=2,y=h*2,neck=2,nod=1,eye=3,feel=3-h*2,surge=h*2,ram=1}
end
local turn={
  idle[1],{bank=1,y=-1,feel=-2},{bank=2,y=-2,feel=-4,eye=2},
  {bank=2,y=-2,feel=-3,eye=2},{bank=1,y=1,feel=3},idle[1],
}
local hurt={
  {x=-4,y=-2,neck=-2,eye=1,ram=-3,surge=3},
  {x=-6,y=-3,neck=-2,eye=0,ram=-5,feel=6,surge=4},
  {x=-3,y=-1,eye=1,feel=4,surge=2},
  {x=1,y=2,feel=-2,surge=-2},idle[1],
}
local defeat={
  hurt[1],{x=-4,y=-5,eye=1,tuck=3,feel=-3,surge=3},
  {x=-3,y=0,eye=0,tuck=5,nod=2,feel=4,ram=-2,surge=2},
  {y=7,eye=0,tuck=8,nod=3,feel=7,ram=-4,drop=2},
  {y=13,eye=0,tuck=10,nod=4,feel=11,ram=-5,drop=3,surge=-3},
  {y=10,eye=0,tuck=9,nod=2,feel=9,ram=-5,drop=2,surge=2},
  {y=12,eye=0,tuck=10,nod=3,feel=13,ram=-5,drop=3,surge=1},
  {y=12,eye=0,tuck=10,nod=4,feel=14,ram=-5,drop=3},
}
local attack={
  {feel=-2},{x=-1,y=-1,eye=3,ram=-2,feel=-3},
  {x=-2,y=-2,eye=3,ram=-4,feel=-4,surge=1},
  {x=-3,y=-2,eye=2,ram=-6,feel=-5,surge=2},
  {x=-4,y=-2,eye=1,ram=-7,feel=-5,surge=1},
  {x=-5,y=-1,eye=1,ram=-8,feel=-3,fire=true},
  {x=-5,y=-1,eye=1,ram=-8,feel=-2,fire=true},
  {x=2,y=-1,eye=2,ram=7,feel=3,fire=true,surge=-4},
  {x=-4,y=-3,eye=1,ram=3,feel=5,surge=4},
  {x=-2,y=-2,eye=2,ram=-2,feel=3,surge=2},
  {y=1,eye=3,ram=-1,feel=-2,surge=-1},idle[1],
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
      draw(s:cel("Archmender",frame),k,(face=="left")~=(tag=="turn" and i>3))
      s:duration(frame,ms)
    end
    s:tag(tag.."_"..face,first,frame)
  end
end
return s
