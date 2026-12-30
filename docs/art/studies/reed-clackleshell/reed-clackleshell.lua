-- Reed Clackleshell, N10 flooded reed beds. A study in early sun.
-- Family valve rig and pedal wave adapted from Clackleshell.
-- Ground anchor (46,68). The host supplies the jet and ground travel.
local palette=require("palette")
for _,swatch in ipairs({
  {"ginger","#f56a25"},{"honey","#ffae32"},{"rust","#9d3732"},
  {"spruce","#104650"},{"pine","#117465"},{"mint","#30bc85"},
  {"lemon","#ecfba2"},{"lime","#92da54"},{"pond","#419d4b"},
  {"plum","#392042"},{"grotto","#552653"},{"berry","#913660"},
  {"wine","#bc3c62"},{"rose","#f65969"},{"coral","#ff8669"},
  {"peach","#ffbc89"},{"ivory","#ffebbf"},{"gleam","#fffef4"},
  {"violet","#653686"},{"iris","#9350b5"},{"lilac","#d588dd"},
  {"shell","#ffc5da"},{"blue","#746acc"},{"frost","#9ae5fc"},
  {"kelp","#16384a"},{"lagoon","#17646a"},{"tide","#229782"},
  {"jade","#51d69e"},{"foam","#c9ffd3"},{"gold","#ffc552"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=92,h=80,palette=palette}
local function round(v) return math.floor(v+.5) end

local function draw(c,k)
  local angle,y,reach=k[1],k[2],k[3]
  local width=k.w or 1
  local x=46+(k.x or 0)
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do
      pts[#pts+1]={x+round(a[i]*width),y+round(a[i+1])}
    end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,a,b,r,h)
    c:ellipse(x+round(a*width),y+round(b),r*width,h or r,col,true)
  end

  -- A pedal wave pushes down under the shell. The tip curls up to advance.
  local floor=66-y
  local toe,heel=23+(k.tip or 0),-24+(k.heel or 0)
  local t=floor-(k.curl or 0)
  local crest=k.crest or 0
  if floor>11 then
    p("kelp",-16,4,14,5,toe-9,t-7,toe-4,t-8,toe,t-6,toe+2,t-3,
      toe,t,toe-8,floor,heel+3,floor,heel,floor-2,heel+5,floor-4,-14,8)
    p("lagoon",heel+2,floor-2,-12,8,12,8,toe-5,t-7,toe,t-5,toe,t-2,
      toe-9,floor-2,crest,floor-1)
    p("tide",heel+3,floor-2,crest-8,floor-5,crest,floor-4,toe-8,t-6,
      toe-4,t-7,toe,t-5,toe-1,t-3,toe-10,floor-3,crest,floor-2)
    p("jade",toe-13,t-4,toe-6,t-7,toe-3,t-7,toe-1,t-5,toe-5,t-5,toe-9,t-3)
    l("foam",toe-7,t-6,toe-4,t-7)
    l("jade",crest-9,floor-4,crest-4,floor-4,crest-1,floor-3)
    l("kelp",crest-3,floor,crest-1,floor-1,crest+2,floor-1,crest+4,floor)
  end

  -- Nacre cavity and a pearl tucked against the hinge.
  if angle>2 then
    local h=math.sin(math.rad(angle))
    p("plum",-23,1,-17,-9*h,-6,-28*h,-1,-18*h,9,-11*h,21,3)
    p("violet",-18,0,-6,-22*h,9,-10*h,13,0)
    local a,b=-3,-math.min(7,19*h)
    e("grotto",a,b,8)
    e("blue",a,b,7)
    e("lilac",a-1,b-1,6)
    e("frost",a-1,b-2,5)
    e("foam",a-2,b-2,4)
    e("gleam",a-3,b-3,2)
    l("shell",a+1,b+4,a+4,b+2,a+5,b)
    -- Two muscular siphons. Each bends from a common root behind the
    -- mantle. At full pressure the flared openings rotate to face forward.
    local aim=k.aim or 0
    local function siphon(far)
      local u=18+reach-(far and 8*(1-aim) or 0)
      local v=-4-reach*.65+(k.bend or 0)-(far and 11 or 0)
      v=v*(1-aim)+(far and -10 or 0)*aim
      local function stem(f)
        return 14+(u-14)*(f+f*(1-f)*(1-aim)),
          1+(v-1)*(f*f+2*f*(1-f)*aim)
      end
      for i=0,24 do
        local sx,sy=stem(i/24)
        e("berry",sx,sy,4)
      end
      for i=0,24 do
        local sx,sy=stem(i/24)
        local band=i%8<3
        e(band and "peach" or "ginger",sx,sy,3)
        e(band and "ivory" or "honey",sx-1,sy-1,2)
      end
      -- Cream annuli remain distinct on either side of the bend.
      for _,f in ipairs({.53,.81}) do
        local a,b=stem(f)
        local dx,dy=3*(1-aim),3*aim
        l("rust",a-dx,b+dy+1,a+dx+1,b-dy+1)
        l("ivory",a-dx,b+dy,a+dx+1,b-dy)
        l("peach",a-dx-1,b+dy-1,a+dx,b-dy-1)
      end
      local r,h=5-aim,4+aim
      e("rust",u,v,r,h)
      e("ginger",u,v-1,r-1,h-1)
      e("honey",u,v-2,r-1,h-2)
      e("plum",u+2*aim,v-2+aim,3-aim,1+2*aim)
      if k.flash then
        -- Light glances off a meniscus just before the jet breaks.
        e("tide",u+2,v-1,2,2)
        e("frost",u+2,v-2,1,2)
        l("gleam",u+1,v-3,u+2,v-3)
      end
      l("ivory",u-3,v-3,u-2,v-4,u,v-4)
    end
    siphon(true)
    siphon(false)
    local eye=math.min(8,angle*.32)
    e("lagoon",12,0,13,eye+2)
    e("jade",13,0,11,eye+1)
    e("foam",11,-eye+1,6,2)
    for _,a in ipairs({10,20}) do
      local b= -eye+2
      if k.shut then
        l("outline",a-2,b-1,a+1,b,a-2,b+1)
      else
        e("kelp",a,b,2,3)
        e("outline",a,b-1,2,2)
        e("gleam",a,b-2,1)
        l("rune",a,b+2,a+1,b+2)
      end
      l("coral",a-3,b+3,a-2,b+3)
      if k.focus then
        local sign=a==10 and 1 or -1
        l("outline",a-3*sign,b-4,a+2*sign,b-2)
      end
    end
    if k.flash then
      e("kelp",15,-1,2,1)
    else
      l("kelp",14,-2,15,-1,17,-2)
    end
  end

  -- Fluted lower bowl, scalloped edge and a continuous band of growth.
  p("plum",-24,-1,-18,0,-12,-1,-6,1,2,-1,9,1,16,0,21,2,27,0,25,5,18,9,
    12,10,8,11,-8,11,-17,8,-23,4)
  p("violet",-21,1,-5,3,22,3,18,7,9,10,-7,10,-16,7)
  for i=-2,2 do
    local a=i*9
    local depth=9-i*i*.7
    p("iris",a-4,2,a+3,2,a*.58+1,depth,a*.58-2,depth)
    p("lilac",a-4,2,a-1,3,a*.58-2,depth-1)
    l("shell",a*.82-2,depth-3,a*.82+1,depth-3)
  end
  l("rose",-23,0,-10,2,-6,3,3,1,10,3,16,2,21,4,26,2)
  l("peach",-23,-1,-10,1,-6,2,3,0,10,2,16,1,21,3,26,1)
  l("ivory",-17,0,-12,0)
  l("ivory",0,1,4,0)

  -- Upper valve swings on its rear umbo. Local ribs share a hinge and
  -- radiate into broad, individually lit lobes with pale seasonal rings.
  local sin,cos=math.sin(math.rad(angle)),math.cos(math.rad(angle))
  local function valve(...)
    local a={...}
    for i=1,#a,2 do
      local u,v=a[i]+23,a[i+1]
      a[i],a[i+1]=u*cos+v*sin-23,-u*sin+v*cos
    end
    return points(table.unpack(a))
  end
  local function cap(col,...) c:poly(valve(...),col) end
  local function seam(col,...) c:path(valve(...),col) end
  cap("kelp",-24,0,-26,-6,-22,-12,-15,-15,-7,-19,4,-20,16,-17,24,-10,27,-4,
    26,0,21,2,16,0,10,1,3,-1,-6,1,-13,-1)
  local ribs={
    {-25,-2,-27,-9,-24,-13,-19,-13,-15,-9},
    {-19,-7,-18,-16,-14,-19,-9,-19,-5,-14},
    {-10,-11,-7,-21,-1,-23,4,-22,8,-16},
    {1,-13,7,-20,13,-21,18,-18,19,-12},
    {10,-9,19,-15,24,-14,27,-10,26,-6},
    {14,-5,25,-8,28,-6,29,-3,26,0},
  }
  for i,r in ipairs(ribs) do
    local a,b,d,f,g,h,m,n,u,v=table.unpack(r)
    cap("spruce",-22,-2,a,b,d,f,g,h,m,n,u,v)
    cap("pine",-21,-3,a,b,d,f,g,h,m,n,u-2,v)
    cap("mint",-19,-4,a,b,d,f,g,h,m,n-1,m-3,n+3)
    cap("jade",-17,-6,a,b,d,f,g,h,m-2,n,g-1,h+3)
    seam("foam",a,b,d,f,g,h,m-2,n)
    seam("ivory",d,f,g,h)
    seam("lemon",-22+.78*(a+22),-2+.78*(b+2),-22+.78*(g+22),-2+.78*(h+2),
      -22+.78*(m+22),-2+.78*(n+2))
    seam("foam",-22+.56*(d+22),-2+.56*(f+2),-22+.56*(g+22),-2+.56*(h+2))
  end
  seam("gold",-23,-2,-14,-3,-6,-1,3,-3,10,-1,16,-2,21,0,26,-2)
  seam("ivory",-16,-3,-13,-3,-7,-2)
  -- A wet sheaf of grass caught in the growth rings at the hinge.
  cap("spruce",-22,-2,-30,-9,-31,-16,-26,-13,-23,-9,-23,-21,-19,-17,-18,-10)
  cap("pond",-23,-4,-29,-10,-30,-15,-26,-11)
  cap("lime",-21,-7,-22,-13,-22,-20,-19,-16)
  seam("lemon",-22,-20,-22,-13,-21,-9)
  seam("lime",-30,-15,-28,-10,-25,-7)
  e("grotto",-22,-1,5)
  e("iris",-23,-2,4)
  e("lilac",-24,-3,3)
  e("violet",-23,-2,2)
  l("shell",-26,-4,-24,-5,-22,-5)
  c:outline("outline")
end

-- Keys give valve angle, hinge height and siphon extension.
-- Ground travel is external. Each half stride moves the gripping
-- fold four pixels back per pose before the next wave reaches the toe.
local clips={
  {"idle",150,{
    {28,49,15},{29,48,15,bend=-1},{30,48,16,bend=-2},{29,48,17,bend=-1},
    {27,49,16},{25,50,14,bend=1,shut=true},{24,50,13,bend=2},{26,49,14,bend=1},
  }},
  {"patrol",100,{
    {27,50,16,tip=6,heel=-2,crest=6},{25,49,17,tip=2,heel=2,crest=2},
    {24,47,15,tip=-2,heel=6,crest=-2,curl=1},{26,48,14,tip=2,crest=-6,curl=4},
    {28,50,15,tip=6,heel=-2,crest=6},{27,49,16,tip=2,heel=2,crest=2},
    {25,47,16,tip=-2,heel=6,crest=-2,curl=2},{26,48,15,tip=2,crest=-6,curl=3},
  }},
  {"turn",100,{
    {28,49,15},{21,51,10,w=.87,shut=true},{0,52,0,w=.7,heel=4,tip=-4},
    {0,50,0,w=.7,heel=4,tip=-4},{23,48,9,w=.88},{28,49,15},
  }},
  {"pursuit",50,{
    {22,51,17,tip=9,heel=-6,crest=6},{19,50,18,tip=5,crest=2,bend=3},
    {18,46,16,tip=1,heel=8,crest=-2,bend=4},{21,47,14,tip=5,curl=5,crest=-6},
    {23,51,16,tip=9,heel=-6,crest=6},{21,50,18,tip=5,crest=2,bend=3},
    {19,46,17,tip=1,heel=8,crest=-2,bend=4},{20,47,15,tip=5,curl=4,crest=-6},
  }},
  {"hurt",50,{
    {34,48,16,x=-2,shut=true},{17,47,9,x=-4,shut=true},
    {0,51,0,x=-3},{13,50,6,x=-2,shut=true},{25,49,12},
  }},
  {"defeat",100,{
    {36,48,14,shut=true},{39,47,12,shut=true,bend=3},{30,50,6,shut=true},
    {10,52,2,shut=true,tip=-5},{0,55,0},{0,53,0,tip=-9,heel=8},
    {0,55,0},{0,55,0},
  }},
  -- Siphon Spit. The tips extend and turn forwards, then the
  -- braced mantle recoils as pressure drops, far siphon trailing.
  {"attack",100,{
    {24,51,13},{27,52,14,bend=-2},{32,50,16,bend=-3},
    {34,49,17,aim=.2},{31,49,18,aim=.4},{27,51,19,aim=.7,flash=true},
    {24,52,20,aim=.9,flash=true,heel=-4},
    {22,53,20,aim=1,flash=true,heel=-6,tip=6},
    {20,52,19,aim=1,x=-3,heel=-4,tip=5},
    {23,50,16,aim=.7,x=-2},{30,48,13,aim=.2},{29,48,14,bend=1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      local c=s:cel("clam",frame)
      k.focus=name=="pursuit" or name=="attack"
      draw(c,k)
      local face=name=="turn" and i>3 and -dir or dir
      if face<0 then c:map(function(x,y) return c:get(91-x,y) or false end) end
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
