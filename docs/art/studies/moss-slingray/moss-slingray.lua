-- Moss Slingray · N11 canopy gaps. 112 × 96 in side elevation.
-- The host lifts (56,62) by 24 px. The last occupied deck row is 85.
-- Right poses in local pixels, then mirrored about the centre of the cel.
local palette = require("palette")
for _,swatch in ipairs({
  {"navy","#18313c"},{"deep","#145156"},{"bay","#238075"},
  {"sky","#53c69b"},{"glaze","#b3f6bb"},{"milk","#fffbdc"},
  {"oxide","#6c303d"},{"copper","#c45b33"},{"flare","#ff9c46"},
  {"sun","#ffdd83"},{"mint","#30f6d2"},{"sea","#058e9c"},
  {"plum","#39175f"},{"mana","#6624a1"},{"wave","#b55bec"},{"glint","#ebc4ff"},
  {"root","#154437"},{"moss","#518434"},{"leaf","#95c835"},{"dew","#e4fa76"},
  {"rubber","#106244"},{"hose","#2baa4a"},{"stripe","#7ce64e"},
}) do palette[#palette+1]=swatch end
local s = px.sprite{w=112,h=96,palette=palette}
local function round(x) return math.floor(x+.5) end

-- Each flight key sets hull heave, steering vane elevation, whip flex and
-- hose drift. Aim and recoil are keyed independently of the vanes.
local function draw(c,k)
  local dy,lift,whip,swing = table.unpack(k)
  local bank,pitch,dx = k.bank or 1,k.pitch or 0,k.dx or 0
  local function X(x) return 56+dx+round((x-56)*bank) end
  local function Y(x,y) return y+dy+round((x-56)*pitch/36) end
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do
      pts[#pts+1]={X(a[i]),Y(a[i],a[i+1])}
    end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,y,w,h)
    c:ellipse(X(x),Y(x,y),round(w*bank),h or w,col,true)
  end

  -- A flexible conductor trails the hull. The last copper kite acts as a rudder.
  local last
  for i=0,30 do
    local t=i/30
    local y=round(45+8*math.sin(4.4*t)*t+whip*t*t)
    if last then
      l("navy",38-i,last+1,37-i,y+1)
      l(i%6==1 and "sun" or "copper",38-i,last,37-i,y)
    end
    last=y
  end
  p("oxide",3,last-4,9,last-2,12,last+3,6,last+1)
  l("flare",3,last-4,8,last-2,10,last)
  l("mint",6,last-1,8,last)
  p("navy",20,42,37,42,42,50,24,51,30,48)
  p("copper",20,42,34,43,38,47,28,46)
  l("sun",20,42,32,43)
  l("flare",25,50,35,48)

  -- Swept foils pivot independently. The root stays riveted to the hull
  -- while the outer lip bends and the three copper vanes fan open.
  local function foil(far)
    local rise=far and round(22+lift*.48) or 28+lift
    local reach=far and 19 or 28
    local root=far and 70 or 46
    local function wing(poly,col,...)
      local a={...}
      for i=1,#a,2 do
        local u,v=a[i],a[i+1]
        a[i]=root+round(u*reach/28-v*math.max(0,27-rise)/64)
        a[i+1]=45-round(v*rise/28)
      end
      if poly then p(col,table.unpack(a)) else l(col,table.unpack(a)) end
    end
    local function skin(...) wing(true,...) end
    local function line(...) wing(false,...) end
    skin("navy",-14,0,-12,8,-17,18,-28,28,-19,27,-10,24,-2,19,4,11,6,3,3,-4,-7,-4)
    for n=0,2 do
      local y=n*6
      skin("oxide",-9,y+1,-22+n*2,y+5,-10,y+7,-4,y+2)
      line(far and "copper" or "flare",-21+n*2,y+5,-12,y+6,-6,y+3)
      line("copper",-16+n*2,y+4,-10,y+3)
    end
    skin(far and "deep" or "bay",-11,1,-11,11,-16,19,-27,28,-15,25,-7,21,0,16,5,7,3,0,-5,-3)
    skin(far and "bay" or "sky",-23,27,-13,23,-6,19,0,11,3,3,5,5,2,13,-4,20,-14,25)
    line(far and "sky" or "glaze",-27,28,-17,26,-9,23,-2,18,3,11)
    line(far and "bay" or "deep",-19,23,-11,16,-7,9,-7,5)
    line(far and "glaze" or "milk",-24,27,-17,26,-13,25)
    skin(far and "copper" or "flare",-15,18,-8,15,-3,15,-2,13,-8,13,-13,15)
    line("sun",-14,18,-8,15,-4,15)
    line("glaze",-7,11,-5,9)
    line("sky",-10,7,-9,4)
  end
  foil(true)

  -- Bellied nacelle with two curled scoops ahead of the eye.
  p("navy",26,46,43,37,57,32,75,32,87,36,95,40,96,46,88,52,75,57,47,58,33,51)
  p("deep",32,46,49,37,74,34,89,39,89,48,74,54,46,53)
  p("bay",30,45,46,36,60,31,76,31,89,36,94,41,73,43,58,47,44,47)
  p("sky",41,40,55,33,62,31,76,31,89,36,91,39,80,37,66,36,55,40)
  l("glaze",45,38,60,31,76,31,88,36)
  l("milk",56,33,62,31,68,31)
  l("milk",71,31,73,31)
  p("oxide",32,48,49,52,72,52,89,48,83,53,71,56,48,56)
  l("flare",35,49,49,53,70,53,82,51)
  l("sun",46,52,59,53)
  p("deep",81,36,90,35,97,32,101,28,100,34,96,39,88,43)
  p("sky",83,36,93,35,101,28,99,34,94,37,87,39)
  l("milk",86,36,94,34,100,29)
  p("oxide",80,53,95,49,102,45,106,40,105,47,100,52,91,54,83,54)
  p("flare",83,52,95,49,102,45,106,40,104,46,98,50,91,52)
  l("sun",90,50,97,48,102,45,106,40)
  p("sky",79,50,92,46,98,46,92,48,85,50)
  l("glaze",85,48,93,46,96,46)

  -- Cushions of salt moss. Small curled spore stalks spring back with the whip.
  local sway=round(whip/3)
  l("root",66,30,63+sway,23,59+sway,22,58+sway,24)
  l("leaf",65,28,63+sway,23,60+sway,22)
  l("root",71,30,73+sway,23,77+sway,20)
  l("dew",71,28,73+sway,23)
  for _,spore in ipairs({{58+sway,23},{77+sway,20}}) do
    local x,y=table.unpack(spore)
    e("oxide",x,y,2)
    e("flare",x-1,y-1,2)
    l("milk",x-2,y-2,x-1,y-2)
  end
  for _,pad in ipairs({{85,34,4},{79,32,5},{72,31,5},{65,30,5},{59,32,4},{53,33,3}}) do
    local x,y,r=table.unpack(pad)
    e("root",x,y,r+1,r-1)
    e("moss",x-1,y-1,r,r-1)
    e("leaf",x-2,y-2,r-2,r-3)
    l("dew",x-r+1,y-2,x-r+2,y-3,x-r+4,y-3)
    e("moss",x,y+1,1)
  end

  -- Glass sight tube. The free surface banks against the hull. Bubbles
  -- move up through the purple volume, behind a fixed white reflection.
  p("navy",51,35,66,35,71,39,71,48,68,51,50,51)
  p("deep",51,37,65,37,69,39,69,47,66,49,51,49)
  p("bay",53,37,65,37,68,39,61,40,53,39)
  local roll=k.roll or 0
  p("plum",51,40-roll,58,41-roll,63,42,69,40+roll,69,47,66,49,51,49)
  p("mana",52,41-roll,60,42,65,43,69,41+roll,67,46,59,47,52,45)
  l("wave",52,40-roll,60,41,64,41,69,40+roll)
  l("glint",56,40-roll,59,41)
  e("wave",64,46-roll,1)
  e("glint",63,45-roll,0)
  e("wave",58,47+roll,1)
  e("glint",57,46+roll,0)
  e("glint",60,44-roll,0)
  l("rune_l",54,37,59,37)
  l("glaze",55,38,54,43)
  l("glint",67,47,68,45)
  for _,x in ipairs({51,70}) do
    l("oxide",x,36,x,49,x-2,51)
    l("flare",x-1,36,x-1,47)
    l("sun",x-1,37,x-1,40)
  end

  -- Brass lens hood and recessed iris.
  e("navy",82,43,11,10)
  e("oxide",82,43,10,9)
  e("copper",81,42,10,8)
  e("flare",81,41,9,7)
  l("milk",73,38,77,35,81,34)
  e("navy",83,43,8)
  e("outline",84,43,7)
  if k.shut then
    l("deep",78,43,84,45,90,43)
    l("bay",79,43,83,44)
  else
    e("sea",85,43,5,6)
    e("mint",85,43,4,5)
    e("navy",86,43,2,4)
    e("rune_l",83,41,2,2)
    e("milk",82,40,1)
    l("glaze",85,47,87,46)
    if k.warn then
      p("navy",76,39,90,42,90,39,84,35,79,36)
      l("flare",76,37,89,41)
    end
  end
  l("sun",73,45,74,47)
  l("sun",84,52,87,51)
  e("milk",77,37,0)
  e("sun",79,51,0)
  e("sun",92,40,0)
  foil(false)
  e("navy",44,46,6)
  e("copper",44,46,5)
  e("sun",43,45,4)
  e("oxide",44,46,3)
  e("navy",44,46,2)
  l("mint",43,46,45,45)

  -- A weighted hose swings below the keel. The forearm hoists the
  -- spray head as the hose straightens, then slides back on release.
  local angle=math.rad(k.angle or 37-round(swing*.45))
  local cos,sin=math.cos(angle),math.sin(angle)
  local u,v=k.u or 61+swing,k.v or 66
  local function at(a,b)
    return u+round(a*cos-b*sin),v+round(a*sin+b*cos)
  end
  local ax,ay=at(3,-2)
  for j=-2,2 do
    l(j==-1 and "sun" or math.abs(j)==2 and "navy" or "copper",68+j,54,ax+j,ay)
  end
  e("navy",68,55,4)
  e("copper",68,55,3)
  e(k.warn and "mint" or "sun",67,54,2)
  local bend=k.bend or 79
  for _,band in ipairs({{4,0,"navy"},{3,0,"rubber"},{2,-1,"hose"},{1,-2,"stripe"}}) do
    for i=0,30 do
      local t=i/30
      local x=round(41*(1-t)^2+2*(36+swing)*t*(1-t)+u*t*t)
      local y=round(53*(1-t)^2+2*bend*t*(1-t)+v*t*t)
      e(band[3],x,y+band[2],band[1])
    end
  end
  for _,y in ipairs({54,58}) do
    e("oxide",40,y,6,3)
    e("copper",40,y-1,5,2)
    l("sun",36,y-2,41,y-3)
  end
  local function barrel(col,a,b,r)
    local verts={}
    for _,q in ipairs({{a,-r},{b,-r},{b,r},{a,r}}) do
      local x,y=at(q[1],q[2])
      verts[#verts+1]={X(x),Y(x,y)}
    end
    c:poly(verts,col)
  end
  local function stripe(col,a,b,h)
    local x,y=at(a,h)
    l(col,x,y,at(b,h))
  end
  barrel("navy",-2,20,5)
  barrel("rubber",1,16,4)
  barrel("hose",1,16,2)
  stripe("stripe",1,16,-2)
  for _,a in ipairs({-2,10,16}) do
    barrel("oxide",a,a+4,5)
    barrel("copper",a,a+3,4)
    stripe("flare",a,a+3,-2)
    stripe("sun",a,a+3,-3)
    stripe("milk",a,a+1,-3)
    stripe("flare",a,a+2,3)
  end
  barrel("navy",19,21,4)
  barrel(k.warn and "mint" or "sea",20,21,3)
  stripe("milk",20,21,-2)
  local cx,cy=at(1,0)
  e("oxide",cx,cy,4)
  e("sun",cx,cy,3)
  e("navy",cx,cy,2)
  e("mint",cx-1,cy-1,1)
  c:outline("outline")
end
local clips={
  {"idle",150,{
    {0,0,0,0},{-1,2,-2,1},{-2,3,-3,2,roll=1},{-1,2,-1,1},
    {0,0,2,0},{1,-2,4,-1},{2,-3,5,-2,roll=-1},{1,-2,3,-1},
  }},
  {"patrol",100,{
    {0,-4,2,-3},{-1,-1,0,-4},{-1,0,-3,-5},{-1,-2,-5,-5,roll=1},
    {0,-5,-3,-4},{1,-8,0,-3},{1,-10,4,-2},{1,-8,5,-2,roll=-1},
  }},
  {"turn",100,{
    {0,-5,2,-3},{-1,0,0,-1,bank=.84},{-2,5,-2,2,bank=.55},
    {-2,4,2,-4,bank=.55},{-1,0,4,-5,bank=.84},{0,-5,4,-4},
  }},
  {"pursuit",50,{
    {0,-12,-4,-7},{0,-10,-6,-8},{-1,-8,-7,-9},{-1,-10,-4,-9,roll=1},
    {0,-13,-2,-8},{1,-16,1,-7},{1,-18,2,-6,roll=-1},{1,-16,0,-6},
  }},
  {"hurt",50,{
    {0,-9,2,-2,dx=-2,bank=.97,shut=true},{-3,-15,5,3,dx=-4,bank=.93,pitch=-4,shut=true,roll=2},
    {-2,1,7,5,dx=-3,bank=.95,pitch=-3,shut=true},{-1,4,3,4,dx=-1,pitch=-1},{0,1,-1,1},
  }},
  {"defeat",100,{
    {-1,-4,1,0,pitch=-3,angle=31},{-2,6,4,3,pitch=-4,angle=26},
    {0,0,5,4,roll=2,angle=24},{4,-8,0,3,pitch=3,angle=13},
    {10,-13,-3,1,v=67,bend=73,angle=-6,pitch=5},
    {8,-16,-7,0,v=66,bend=75,angle=-4,pitch=3},
    {11,-20,1,0,v=67,bend=72,angle=-6,pitch=4},
    {11,-20,1,0,v=67,bend=72,angle=-6,pitch=4},
  }},
  -- Wash Hose. A short backswing, aim, lock the couplings and recoil.
  -- At 700 ms the spray exits at (99,62) before mirroring.
  {"attack",100,{
    {0,-5,1,-3,angle=41},{-1,0,3,-4,angle=45},{-2,3,5,-2,angle=37,u=63},
    {-3,5,4,0,angle=21,u=69,v=65,bend=77},{-4,5,1,0,angle=7,u=76,v=64,bend=74},
    {-3,4,-1,0,angle=0,u=79,v=65,bend=70},{-2,-3,-5,0,angle=0,u=82,v=64,bend=67},
    {0,-17,-7,0,angle=0,u=78,v=62,roll=-2,bend=65},
    {1,-19,-4,0,angle=-4,u=73,v=62,roll=-1,bend=68},
    {1,-13,2,0,angle=7,u=70,v=63,bend=74},
    {0,-6,5,1,angle=22,u=65,v=65},{0,-2,3,1,angle=34},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,side in ipairs({"right","left"}) do
    local start=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      local c=s:cel("carrier",frame)
      if name=="pursuit" then k.pitch=2 k.v=62 end
      if name=="defeat" then k.shut=true end
      k.warn=name=="attack" and i<9
      draw(c,k)
      if (side=="left")~=(name=="turn" and i>3) then
        for y=0,95 do
          for x=0,55 do
            local a,b=c:get(x,y),c:get(111-x,y)
            c:px(x,y,b)
            c:px(111-x,y,a)
          end
        end
      end
      s:duration(frame,ms)
    end
    s:tag(name.."_"..side,start,frame)
  end
end
return s
