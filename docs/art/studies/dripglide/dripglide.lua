-- Dripglide, N11 Sun pockets. Draft 128 x 86 side view.
-- Root (64,76) sits below the belly. Host handles lift, fall and rain burst.
local palette=require("palette")
for _,sw in ipairs({
  {"pine","#153747"},{"fir","#165652"},{"jade","#1c8965"},{"leaf","#64b842"},
  {"lime","#b7e65a"},{"citron","#f8fb94"},{"gold","#ffa743"},{"peach","#ff7950"},
  {"rose","#ad414c"},{"sand","#d49569"},{"butter","#ffdb87"},{"milk","#fff4c9"},
  {"pool","#126590"},{"reef","#13b2c7"},{"wave","#53e6dc"},{"ice","#befff4"},
  {"spark","#fffef8"}
}) do palette[#palette+1]=sw end
local s=px.sprite{w=128,h=86,palette=palette}
local function rnd(x) return math.floor(x+.5) end
local function draw(c,dir,k)
  local dy,beat,tip=k[1],k[2],k[3]
  local bank=k.bank or 1
  local ox,oy=0,0
  local function at(x,y)
    return 64+rnd((ox+x)*bank+(k.dx or 0)),64+dy+rnd(oy+y)
  end
  local function path(...)
    local a,pts={...},{}
    for i=1,#a,2 do pts[#pts+1]={at(a[i],a[i+1])} end
    return pts
  end
  local function p(col,...) c:poly(path(...),col) end
  local function l(col,...) c:path(path(...),col) end
  local function e(col,x,y,w,h)
    local a,b=at(x,y)
    c:ellipse(a,b,math.max(1,rnd(w*bank)),h,col,true)
  end
  local function bead(x,y,r)
    e("pool",x,y,r,r)
    e("wave",x,y-1,r-1,math.max(1,r-1))
    l("spark",x-1,y-r,x,y-r)
  end

  -- A recurved brush. Shift successive locks by increasing amounts as
  -- the tail catches up with a stroke. Keep the root fixed on the rump.
  local function brush(col,...)
    local a={...}
    for i=1,#a,2 do
      local t=math.max(0,math.min(1,(-a[i+1]+6)/41))
      a[i]=a[i]+t*45*(1-bank)
      a[i+1]=a[i+1]+tip*t
    end
    p(col,table.unpack(a))
  end
  brush("pine",-9,3,-27,4,-42,0,-49,-8,-54,-20,-51,-20,-54,-32,
    -49,-40,-42,-44,-43,-47,-30,-44,-24,-39,-23,-32,-26,-27,-34,-26,-27,-16,-15,-9)
  brush("jade",-10,1,-29,2,-42,-3,-49,-13,-52,-28,-48,-38,-39,-44,
    -30,-42,-25,-38,-24,-31,-30,-27,-36,-29,-32,-21,-28,-15,-20,-8)
  brush("leaf",-21,-5,-34,-6,-43,-12,-40,-10,-48,-19,-46,-18,-52,-30,
    -48,-39,-41,-44,-42,-46,-32,-43,-26,-39,-24,-34,-27,-29,-33,-28,-38,-32,-35,-20,-30,-13)
  brush("lime",-49,-23,-53,-31,-49,-39,-41,-44,-32,-43,-27,-39,-37,-39,
    -44,-34,-45,-25,-48,-29)
  brush("butter",-43,-43,-37,-44,-40,-46,-30,-43,-25,-39,-24,-32,-29,-28,
    -34,-29,-36,-33,-32,-36,-30,-34,-33,-33,-31,-31,-28,-34,-33,-39,-42,-38)
  brush("milk",-46,-40,-39,-44,-32,-43,-28,-41,-34,-41,-31,-38,-38,-40)
  brush("citron",-52,-32,-49,-38,-45,-39,-48,-36,-47,-36)
  brush("butter",-50,-16,-47,-13,-43,-12,-46,-18,-38,-10,-30,-7,-37,-7,-34,-4,-44,-7)
  brush("lime",-38,-14,-34,-12,-28,-10,-34,-10)

  local water=k.water or 0
  local function sail(far)
    local side=far and 1 or -1
    ox,oy=far and 6 or -3,far and -3 or 2
    local h=far and (k.fold and 5 or beat-7) or beat
    local span=k.span or 0
    local a,b=-20-span,(far and 28 or 11)+span
    local u,v=h+side*2,h-side*2
    local low=math.max(h,0)+(k.fold or 5)
    -- A dark triangular fold marks the return of the leading arm.
    if far then
      p("pine",8,-1,b-2,v-3,b+1,v+2,11,low-1)
      p("jade",8,-3,b-3,v-2,b,v+1,13,low-3)
    end
    local dark=far and "pine" or "fir"
    p(dark,-12,1,a,u,a+4,u+6,-10,low-1,1,low+2,12,low-1,b-3,v+6,b,v,11,0)
    p(far and "jade" or "leaf",a+1,u+1,-9,-3,9,-3,b-1,v+1,12,low-3,1,low,-8,low-3)
    p(far and "leaf" or "lime",a,u,a+5,u+2,-9,low-6,1,low-3,9,low-6,b,v,
      b-3,v+6,8,low-3,1,low,-10,low-3,a+3,u+6)
    l(far and "lime" or "butter",a,u,a+4,u+6,-10,low-2,1,low+1,8,low-2,b-3,v+6,b,v)
    for _,x in ipairs({-10,1,8}) do
      local y=low-(x==1 and 0 or 3)
      l("jade",x,y-1,x*.65,-1)
      if not k.fold then bead(x,y+2,1) end
    end
    -- Each rain pocket hangs between the two flexed limbs. Its lip
    -- stays level even as the wrists draw upwards around it.
    if water>0 then
      local y=-water+(far and -7 or 0)
      local m=(a+b)//2
      local w=math.min(water+4,(b-a)//2-2)
      local r=y+math.floor(water*.65)
      p("pool",m-w,y,m-w+2,r-2,m-4,r+2,m+4,r+2,m+w-2,r-2,m+w,y)
      p("reef",m-w,y,m-w+3,r-3,m-3,r+1,m+4,r,m+w-2,r-3,m+w,y)
      p("wave",m-w,y,m-w+3,y+3,m+1,y+4,m+w-1,y+1,m+w,y)
      l("ice",m-w,y-1,m-3,y,m+4,y,m+w,y-1)
      l("spark",m-w+2,y-2,m-w+6,y-2)
      l("spark",m+2,y+2,m+5,y+2)
      if water>6 then
        bead(m-5,y-5,2)
        bead(m+6,y-3,1)
      end
    end
    for _,x in ipairs({a,b}) do
      local y=x==a and u or v
      local sign=x==a and -1 or 1
      e("pine",x,y,4,3)
      e(far and "sand" or "gold",x+sign,y-1,3,2)
      l("butter",x,y-3,x+sign*3,y-3)
      l("rose",x+sign*2,y+1,x+sign*4,y)
      l("peach",x+sign*2,y-2,x+sign*2,y-1)
    end
    ox,oy=0,0
  end
  sail(true)
  e("pine",-2,0,20,10)
  e("jade",-2,-1,19,9)
  p("leaf",-20,-3,-15,-9,-18,-11,-7,-9,-9,-12,8,-10,16,-5,2,1,-14,2)
  p("lime",-18,-8,-9,-9,-12,-11,1,-9,5,-7,-7,-7,-5,-5)
  p("sand",-17,0,-10,0,11,-4,20,-2,16,6,8,10,-7,9,-13,6)
  p("milk",-14,0,4,-3,17,-4,17,3,9,7,0,7,-4,5,-2,7,-10,5)

  ox,oy=14+(k.neck or 0),-6+(k.nod or 0)
  e("pine",4,-11,5,7)
  e("jade",4,-12,4,5)
  e("rose",5,-13,2,3)
  e("fir",0,0,13,11)
  e("leaf",0,-2,12,10)
  p("lime",-9,-7,-6,-13,-1,-11,-3,-15,4,-11,8,-8,3,-9,0,-6,-2,-8)
  l("citron",-4,-11,-1,-10,2,-10)
  p("sand",-10,-1,5,0,14,-1,16,2,13,7,7,10,-4,10,-10,7,-13,3)
  p("milk",-13,-3,-6,0,-7,-2,-1,1,5,2,11,-1,15,0,15,4,10,7,0,8,-9,6,-6,5,-12,3,-9,2)
  local ear=k.ear or 0
  p("pine",-11,-2,-16,-9+ear,-17,-17+ear,-13,-16+ear,-12,-19+ear,-5,-14+ear,-4,-7)
  p("lime",-12,-5,-16,-15+ear,-13,-14+ear,-12,-17+ear,-6,-13+ear,-5,-8)
  p("rose",-11,-5,-13,-12+ear,-10,-13+ear,-7,-10+ear,-7,-7)
  l("peach",-11,-10+ear,-10,-7,-8,-6)
  p("butter",-3,0,-1,-6,5,-8,9,-5,10,0,6,4,0,3)
  if k.shut then
    l("outline",-1,-3,3,0,8,-3)
    l("outline",2,0,6,0)
  else
    e("outline",4,-2,4,5)
    e("rose",4,-1,3,4)
    e("gold",5,0,2,2)
    e("outline",5,-3,2,3)
    e("spark",3,-4,1,1)
    l("milk",6,1,7,0)
  end
  l("peach",-3,2,0,2)
  e("outline",15,0,2,1)
  l("rose",9,4,11,5,13,4)
  if k.call then e("rose",11,5,2,2) l("peach",10,6,12,6) end
  ox,oy=0,0
  sail(false)
  c:outline("outline")
  if dir<0 then
    for y=0,85 do
      for x=0,63 do
        local a,b=c:get(x,y),c:get(127-x,y)
        c:px(x,y,b)
        c:px(127-x,y,a)
      end
    end
  end
end

-- Body heave, membrane height, tail lag. Positive Y points down.
local clips={
  {"idle",150,{
    {0,-5,0},{1,-8,2,ear=1},{2,-9,4,nod=1},{1,-6,5,nod=1},
    {0,-2,3},{-1,1,0,shut=true},{-2,0,-2,nod=-1},{-1,-3,-2},
  }},
  {"patrol",100,{
    {1,-8,2},{2,-11,5,ear=2},{1,-7,7,span=1},{0,0,6,span=3,nod=-1},
    {-2,5,4,span=4,nod=-2},{-3,3,1,span=2,nod=-2},{-2,1,-1,nod=-1},{0,-4,0},
  }},
  {"turn",100,{
    {0,-5,2},{-1,-10,5,bank=.88,neck=-2,ear=2},
    {-3,-14,9,bank=.62,neck=-3,nod=1,span=4},
    {-3,-13,10,bank=.62,neck=-3,nod=1,span=4},
    {-1,-6,7,bank=.88,neck=-1,ear=2},{0,-2,4},
  }},
  {"pursuit",50,{
    {1,-10,10},{2,-13,13},{2,-7,15},{0,0,17},
    {-2,6,16},{-3,4,14},{-2,0,11},{0,-6,9},
  }},
  {"hurt",50,{
    {0,3,-2,dx=-2,shut=true,call=true},{-2,5,-4,dx=-5,ear=4,shut=true,call=true},
    {-3,0,-7,dx=-4,nod=3,shut=true,ear=4},{-2,-4,-5,dx=-2,nod=2,ear=3},{0,-6,0},
  }},
  {"defeat",100,{
    {-1,3,1,call=true},{-3,6,4,ear=2},{-1,0,6,nod=2,ear=4},
    {0,-8,4,nod=4,ear=5},{1,-10,-3,nod=5,ear=6},
    {0,-3,9,nod=5,ear=6,fold=3,span=-2},
    {0,-2,17,nod=5,ear=6,fold=3,span=-2},
    {0,-2,17,nod=5,ear=6,fold=3,span=-2},
  }},
  -- Rain Shake. Scoop, hold, squeeze, then snap both arms out.
  -- The host draws the circular spray on pose eight at 700 ms.
  {"attack",100,{
    {0,-6,0,water=2},{1,-9,2,water=4,ear=1},
    {2,-13,4,water=7,nod=1},{2,-15,6,water=10,nod=2,call=true},
    {1,-17,5,water=12,nod=2,call=true},{0,-19,2,water=14,nod=2,shut=true},
    {2,-20,-3,water=15,shut=true,neck=-2,ear=3},
    {-3,6,-6,span=9,neck=4,nod=-2,call=true,ear=3},
    {-2,4,0,span=6,neck=3,nod=-1,ear=2},
    {0,-3,7,span=3,neck=1},{1,-8,6,nod=1},{0,-6,2},
  }},
}

local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local start=frame+1
    for i,k in ipairs(poses) do
      if name=="pursuit" then k.neck,k.ear,k.span,k.nod=4,4,4,1 end
      if name=="defeat" then k.shut=true end
      frame=frame+1
      draw(s:cel("squirrel",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),start,frame)
  end
end
return s
