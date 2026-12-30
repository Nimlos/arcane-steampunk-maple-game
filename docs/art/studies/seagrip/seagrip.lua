-- Seagrip, N15 pool grazer. The host moves (54,74) through the hop.
local palette = require("palette")
for _,swatch in ipairs({
  {"deep","#16374b"},{"band","#126777"},{"reef","#159587"},
  {"pool","#3bd7ac"},{"mint","#9afac9"},{"milk","#fffbd9"},
  {"wine","#802e48"},{"rust","#c5462e"},{"persimmon","#f87a2a"},
  {"mango","#ffba37"},{"lemon","#ffea81"},{"foam","#feac87"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=108,h=84,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,face,k)
  local bob,curl,bunch,lean=table.unpack(k)
  local y,x=-13+math.min(0,bob),lean
  local function oval(col,u,v,a,b)
    local U,V=54+face*round(u),74+round(v)
    if a==0 or b==0 then c:line(U-a,V,U+a,V,col)
    else c:ellipse(U,V,a,b or a,col,true) end
  end
  local function line(col,...)
    local xy,points={...},{}
    for i=1,#xy,2 do
      points[#points+1]={54+face*round(xy[i]),74+round(xy[i+1])}
    end
    c:path(points,col)
  end

  -- A ray tapers from a broad shoulder to a little orange sensory pad.
  local function ray(root,bend,arch,tx,ty,far)
    local function point(t)
      local a,b=(1-t)^2,2*t*(1-t)
      return a*(x+root)+b*bend+t*t*tx,a*(y+4)+b*arch+t*t*ty
    end
    for pass=1,2 do
      for j=0,28 do
        local t=j/28
        local u,v=point(t)
        local r=round(5-3*t)
        if pass==1 then
          oval("deep",u,v,r+1)
        else
          local stripe=(j>=10 and j<=13) or (j>=20 and j<=22)
          oval(stripe and "deep" or "band",u,v,r)
          oval(stripe and "band" or "pool",u,v-1,r)
          if not stripe then
            oval(far and "mint" or "milk",u,v-r+1,1,0)
          end
        end
      end
    end
    for _,t in ipairs({.53,.81}) do
      local u,v=point(t)
      oval("milk",u,v-2,0)
    end
    oval("rust",tx,ty,2)
    oval("mango",tx,ty-1,1)
    oval("milk",tx-1,ty-1,0)
  end
  local function freeRay(side)
    local tuck=math.min(1,math.max(0,bunch*1.35+(side<0 and .1 or -.1)*bunch))
    local ext=(side<0 and 24 or 21)+(k.fan or 0)
    local tip=(side<0 and -18+curl or -14-curl)+(k.drop or 0)
    ray(side*6,side*(ext-3-7*tuck),-9+tuck,
        side*(ext*(1-tuck)+7*tuck),math.min(-6,tip*(1-tuck)-6*tuck),true)
  end
  freeRay(-1)
  freeRay(1)
  local function foot(side,shift,lift)
    local tx=side*(18-12*bunch+(k.fan or 0))+shift
    ray(side*5,side*(13-7*bunch)+shift/2,-10-lift,tx,-5-lift,false)
  end
  foot(-1,k.rear or 0,k.upRear or 0)
  foot(1,k.front or 0,k.upFront or 0)
  oval("deep",x,y+3,13,7)
  oval("reef",x,y+2,13,7)
  oval("pool",x+1,y+1,12,7)
  oval("mint",x+4,y+2,8,5)
  ray(-3,x-7,-9,(k.toe or 0)-3,-5-(k.upToe or 0),false)

  -- The orange mantle has radial ribs and a crown of rounded spines.
  local h=(k.h or 0)-math.max(0,bob)
  local function dot(col,u,v,a,b) oval(col,x+u,y+v,a,b) end
  dot("wine",-1,-5,13,7+h)
  dot("rust",-1,-6,13,7+h)
  dot("persimmon",-2,-7,11,6+h)
  dot("mango",-4,-9-h,7,3)
  for _,p in ipairs({{-11,-10},{-5,-13},{3,-12},{9,-9}}) do
    local u,v=p[1],p[2]-h
    dot("rust",u,v,2,2)
    dot("mango",u,v-1,2,1)
    dot("lemon",u-1,v-1,1)
    dot("milk",u-1,v-2,0)
  end
  for _,u in ipairs({-10,-5,1,7}) do
    local v=math.abs(u)<7 and -6 or -5
    dot("rust",u,v,3,2)
    dot("persimmon",u-1,v-1,3,2)
    dot("mango",u-1,v-1,2,1)
    dot("lemon",u-2,v-2,1,0)
  end
  dot("milk",-6,-10-h,2,0)
  dot("milk",-9,-9-h,1,0)
  -- Dark glossy eyes, coral freckles and a tiny puckering mouth.
  local gaze=k.gaze or 0
  for _,u in ipairs({2-gaze,10-gaze}) do
    if k.shut then
      line("outline",x+u-1,y+2,x+u,y+1,x+u+1,y+2)
    else
      dot("deep",u,1,2,3)
      dot("outline",u,1,2,2)
      dot("pool",u,3,1,0)
      dot("milk",u-1,0,0)
    end
  end
  dot("foam",-2-gaze,3,1,0)
  dot("milk",-4-gaze,2,0)
  if k.gasp then dot("wine",6-gaze,4,1)
  else line("deep",x+5-gaze,y+3,x+6-gaze,y+4,x+7-gaze,y+3) end
  c:outline("outline")
end
-- Two outer supports and the middle pad trade the load every four poses.
-- Stance toes retreat 4 px per pose, matching the host's horizontal travel.
local function scuttle(chasing)
  local keys={}
  local offsets={6,2,-2,-6,-8,-4,2,7}
  local rise={0,0,0,0,2,4,5,3}
  for i=1,8 do
    local j=(i+3)%8+1
    local wave=({0,2,3,2,0,-2,-3,-2})[i]
    local stride=({0,-1,-2,-1})[(i-1)%4+1]
    local high=chasing and 2 or 0
    keys[i]={stride-high,wave,chasing and -.14 or 0,chasing and 3 or 0,
      rear=offsets[i],front=offsets[i],toe=offsets[j],
      upFront=rise[i],upRear=rise[i],upToe=rise[j],
      drop=chasing and -5 or 0,gasp=chasing}
  end
  return keys
end
-- Keys describe mantle bounce, free ray curl, tuck fraction, body lean.
local clips={
  {"idle",150,{
    {0,0,0,0},{-1,2,0,0},{-2,3,0,0},{-2,2,0,1},
    {-1,0,0,1},{0,-2,0,1},{1,-3,0,0,shut=true},{0,-2,0,0},
  }},
  {"patrol",100,scuttle(false)},
  {"turn",100,{
    {0,0,0,0},{-1,2,.15,-1,gaze=3,upFront=2},
    {-3,3,.28,0,gaze=6,upToe=3},{-3,1,.28,0,gaze=6,upToe=2},
    {-1,-2,.15,0,gaze=3,upRear=2},{0,0,0,0},
  }},
  {"pursuit",50,scuttle(true)},
  {"hurt",50,{
    {-1,-1,.1,-2,shut=true},{-4,-3,.03,-5,drop=-5,shut=true,gasp=true},
    {-3,-2,.07,-4,drop=-7,shut=true},{1,2,.2,-2},{0,1,0,0},
  }},
  {"defeat",100,{
    {-2,0,0,-3,gasp=true},{-5,3,-.15,-4,drop=-6,gasp=true,shut=true},
    {-3,4,-.2,-4,drop=-8,shut=true},{0,2,-.25,-3,drop=-3,shut=true},
    {4,0,-.3,-2,drop=8,shut=true},{2,-1,-.38,-2,drop=10,shut=true},
    {4,1,-.45,-2,drop=12,shut=true},{5,0,-.5,-2,drop=14,shut=true},
  }},
  -- Draw the free rays under the mantle. Snap open at the host's landing.
  {"attack",100,{
    {-2,3,.06,-1,drop=-4},{-3,5,.25,-2,upRear=3},
    {-3,3,.53,-2,upFront=3,gasp=true},{-2,2,.78,-1,upToe=2,gasp=true},
    {3,0,1,0,shut=true},{-5,1,.73,1,h=2,gasp=true},
    {-4,4,.02,3,fan=5,drop=-8,upFront=5,upRear=2,upToe=3,gasp=true},
    {3,0,0,2,fan=8,drop=10,shut=true},{4,-1,0,1,fan=7,drop=11,shut=true},
    {-2,-2,0,0,fan=5,drop=6},{-1,2,0,-1,fan=1,drop=-2},{0,0,0,0},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      draw(s:cel("star",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
