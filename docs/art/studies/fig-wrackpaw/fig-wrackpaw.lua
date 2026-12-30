-- Fig Wrackpaw, N12 Fig banks. River otter carrying a pair of ripe figs.
-- Right profile study, 88 x 76, origin (44,66) on the orchard roots.
local palette = require("palette")
for _,swatch in ipairs({
  {"wine","#502536"},{"nut","#713335"},{"bay","#a84b28"},{"rust","#db782b"},
  {"honey","#ffb946"},{"ginger","#ffe596"},{"milk","#fff7d5"},{"sand","#ffc987"},
  {"clay","#c47b58"},{"pool","#203d36"},{"deep","#2d7950"},{"vine","#62aa39"},
  {"leaf","#b4e655"},{"spray","#efffa1"},{"pink","#ff7982"},
  {"skin","#401c49"},{"fig","#702c7d"},{"bloom","#b355b7"},{"dew","#ffc9ee"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=88,h=76,palette=palette}
local ink="outline"
local function round(x) return math.floor(x+.5) end

local function draw(c,k)
  local ox,oy=0,0
  local function at(x,y) ox,oy=x,y end
  local function X(x) return 44+x+ox end
  local function pts(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]={X(round(a[i])),oy+round(a[i+1])} end
    return b
  end
  local function p(col,...) c:poly(pts(...),col) end
  local function l(col,...) c:path(pts(...),col) end
  local function e(col,x,y,w,h) c:ellipse(X(x),oy+y,w,h,col,true) end
  local function d(col,x,y) c:px(X(x),oy+y,col) end

  -- Hind quarters, head, near forepaw and flick of the tail.
  local h,y,n,v,a,b,t=table.unpack(k)
  local tx=k.tx or -26
  local m=round((h-7+tx)/2)
  local q=round((y+t)/2)+3
  p("wine",h-5,y-4,m,q-2,tx+4,t,tx,t-1,tx+1,t+2,tx+5,t+4,m,q+3,h-5,y+7)
  p("bay",h-6,y-2,m,q-2,tx+4,t,tx,t-1,tx+3,t+2,m,q+1,h-8,y+4)
  l("rust",tx+1,t,tx+4,t+1,m,q-1,h-7,y-1)
  l("honey",tx+1,t,tx+4,t+1,m,q-2)
  local function foot(x,j,far)
    at(x,j)
    p("wine",h-x-4,y-j,h-x+4,y-j,2,-1,-3,0)
    p("hair_d",-4,-2,-2,-4,2,-3,4,-4,6,-3,7,-1,6,0,-3,0)
    p(far and "wine" or "nut",-3,-2,-2,-3,2,-2,4,-3,6,-2,5,-1,-3,-1)
    l(far and "nut" or "rust",-2,-3,1,-2,3,-3)
    d("clay",5,-3)
    d("hair_d",3,-1)
    d("hair_d",0,-1)
  end
  foot(k.fx or 7,k.fy or 64,true)
  -- Extend the far paw ahead of the fruit before the near one lands.
  local reach=k.reach or 0
  at(n+5+reach,math.min(v+6,56))
  if reach>0 then
    p("wine",-reach-5,0,1,1,2,6,-reach-6,7)
    p("bay",-reach-3,1,0,2,0,4,-reach-4,5)
    l("rust",-reach-1,2,-2,2)
  end
  e("hair_d",1,4,4,4)
  e("nut",1,3,3,3)
  l("rust",1,2,3,2)
  if reach>0 then
    l("hair_d",1,6,2,4,3,4)
    d("clay",3,3)
  end
  at(h,y)
  e("wine",0,0,10,7)
  p("wine",-9,1,-8,-5,n-h-6,v-y,n-h+7,v-y,9,3,5,6,-2,6)
  p("bay",-10,0,-9,-4,n-h-6,v-y,n-h+4,v-y,7,3,-4,4,-9,2)
  p("rust",-10,0,-8,-5,n-h-5,v-y,1,-4,-3,-3,-4,-1,-7,-2)
  l("honey",-9,-3,-7,-5,-4,-6)
  e("clay",5,0,5,6)
  e("sand",5,-1,5,5)
  e("milk",6,-2,4,4)
  foot(k.x or -6,k.z or 64,false)
  at(h-4,y+1)
  e("nut",0,-1,5,4)
  e("bay",0,-1,5,3)
  e("rust",-1,-2,3,2)
  l("honey",-4,-2,-2,-3,0,-3)

  -- Little folded ears, a short blunt nose and two fans of whiskers.
  at(n,v)
  e("wine",0,0,10,8)
  e("bay",0,-1,10,7)
  e("rust",-1,-2,9,6)
  p("honey",-9,-2,-7,-6,-3,-8,2,-8,6,-6,1,-6,-2,-4,-2,-5)
  p("rust",-4,-6,-6,-9,-2,-8,-1,-9,2,-8,-1,-6)
  l("ginger",-6,-9,-3,-8,-1,-9,2,-8)
  local function ear(x)
    e("wine",x,-3,3,3)
    e("honey",x,-4,3,2)
    e("nut",x,-3,2,2)
    l("clay",x-1,-3,x,-4,x+1,-4)
  end
  ear(-8)
  if k.front then
    ear(8)
    e("sand",0,3,8,4)
    e("milk",0,3,6,3)
  else
    p("sand",-8,1,-4,3,1,2,6,-1,10,0,12,2,11,5,7,7,0,7,-6,5)
    p("milk",-6,2,-3,3,1,2,6,0,11,0,12,3,9,5,3,6,-2,5)
  end
  local function eye(x)
    l("ginger",x-2,-4,x,-5,x+1,-5)
    if k.shut then
      l(ink,x-2,-1,x+1,0,x-2,1)
    else
      e(ink,x,-1,2,2)
      l("milk",x-1,-2,x,-2)
      d("rune",x+1,0)
    end
  end
  if k.front then
    eye(-4)
    eye(4)
    e(ink,0,1,2,1)
    d("iron_l",-1,0)
    l("hair_d",-2,3,-1,4,0,3,1,4,2,3)
  else
    eye(2)
    l("hair_d",6,3,7,4,9,4,10,3,10,1)
    d("pink",8,5)
    e(ink,10,0,2,1)
    l("iron_l",9,-1,10,-1)
    d("nut",4,3)
    d("clay",2,4)
    l("sand",0,3,-7,0)
    l("sand",0,4,-8,5)
    l("milk",11,2,15,1)
    l("sand",11,3,14,4)
  end

  -- Closed fist and braided stem.
  at(0,0)
  v=math.min(v,53)
  p("hair_d",n-7,v+5,n-3,v+4,a+2,b-2,a+1,b+3,n-5,v+11,n-7,v+9)
  p("bay",n-6,v+5,n-3,v+5,a,b-1,a-1,b+2,n-5,v+10)
  l("honey",n-6,v+6,n-5,v+8,n-4,v+8)
  at(a,b)
  e("pool",-2,0,4,4)
  e("vine",-2,-1,4,3)
  l("leaf",-5,-2,-3,-3,0,-3)
  l("deep",-4,1,-1,-2,1,-2)
  l("spray",-3,-3,-2,-3)
  e("hair_d",2,-1,3,3)
  e("nut",2,-2,3,2)
  l("rust",1,-3,3,-3)
  d("hair_d",3,-1)
  -- Each fruit hangs from the same knot. The nearer one lags on landing.
  local dx,dy=table.unpack(k.tie or {10,-2})
  local function strand(col,j)
    l(col,2,j,round(dx/2),round(dy/2)+2+j,dx,dy+j)
  end
  strand("pool",1)
  strand("deep",0)
  strand("leaf",-1)
  at(a+dx,b+dy)
  if k.fold then
    p("pool",0,0,-4,0,-8,-4,-4,-4,0,-2)
    p("vine",-1,-1,-4,-1,-7,-4,-4,-3)
    l("leaf",-1,-1,-5,-3)
  else
    p("pool",0,1,1,-3,4,-5,9,-5,7,-1,4,0)
    p("vine",1,0,2,-3,4,-4,8,-5,6,-2,4,-1)
    l("leaf",1,-1,4,-3,7,-4)
  end
  local function fruit(x,j,far)
    l("pool",0,0,x,j-3)
    l("leaf",1,0,x+1,j-3)
    at(a+dx+x,b+dy+j)
    p("skin",-1,-4,1,-4,2,-2,4,0,4,2,2,4,-2,4,-4,2,-4,0,-2,-2)
    p("fig",-1,-3,0,-3,3,0,3,1,1,3,-2,3,-3,1,-3,0)
    p("bloom",-1,-3,0,-2,-1,1,-3,1,-3,0)
    l("bloom",1,-1,2,1,1,2)
    if not far then l("dew",-2,-1,-3,0) end
    d("pink",0,3)
    at(a+dx,b+dy)
  end
  fruit(4,4,true)
  fruit(k.sway or -2,5,false)
  l("pool",-2,-1,0,-2,2,-1,1,0,-2,0)
  l("leaf",-1,-1,1,0)
  d("spray",0,-1)
  c:outline(ink)
end

-- Pose keys give hip, head, paw and tail height. During the scamper each
-- planted webbed foot tracks back by 4 px/pose against host travel.
local rest={-2,55,3,44,5,56,59}
local clips={
  {"idle",150,{
    rest,{-2,55,3,44,5,55,58,tie={10,-1}},{-2,54,4,43,6,54,56,tie={11,-1}},
    {-2,54,4,42,6,54,55,tie={11,-2}},{-2,55,3,43,5,55,54,tie={10,-3},shut=true},
    {-2,56,3,45,5,56,55,tie={9,-3}},{-2,56,4,46,6,57,57,tie={9,-2}},{-2,55,4,45,6,56,59},
  }},
  {"patrol",100,{
    {-2,55,5,45,5,54,55,x=6,fx=-8,fy=61},
    {-2,56,6,46,6,55,54,x=2,fx=-10,fy=59},
    {-2,55,6,45,8,56,55,x=-2,fx=-4,fy=58},
    {-2,54,6,44,10,55,57,x=-6,z=63,fx=3,fy=61},
    {-2,55,5,45,10,54,58,x=-8,z=61,fx=6},
    {-2,56,6,46,8,55,56,x=-10,z=59,fx=2},
    {-2,55,6,45,6,56,54,x=-4,z=58,fx=-2},
    {-2,54,6,44,5,55,54,x=3,z=61,fx=-6,fy=63},
  }},
  {"turn",100,{
    rest,{-2,56,2,45,4,56,56,tx=-18},
    {0,55,0,43,0,55,53,tx=-13,front=true},
    {0,54,0,42,-2,54,54,tx=-14,front=true},
    {-2,55,2,44,3,55,57,tx=-19},rest,
  }},
  {"pursuit",50,{
    {-2,55,8,47,7,56,51,x=7,fx=-9,fy=60},
    {-2,56,9,48,9,56,50,x=3,fx=-12,fy=58},
    {-2,54,10,47,12,57,51,x=-1,fx=-6,fy=57},
    {-2,52,10,45,14,55,53,x=-6,z=61,fx=3,fy=59},
    {-2,55,8,47,13,56,55,x=-9,z=60,fx=7},
    {-2,56,9,48,10,56,53,x=-12,z=58,fx=3},
    {-2,54,10,47,7,57,50,x=-6,z=57,fx=-1},
    {-2,52,10,45,6,55,50,x=3,z=59,fx=-6,fy=61},
  }},
  {"hurt",50,{
    {-3,56,1,45,3,57,58,tie={10,-3},shut=true},
    {-5,54,-3,41,2,52,60,tie={11,-5},shut=true,fx=6,fy=61},
    {-5,53,-4,40,1,51,60,tie={12,-3},shut=true,fx=5,fy=60},
    {-4,55,-1,43,3,54,56,fx=6,fy=62},
    rest,
  }},
  {"defeat",100,{
    {-3,54,0,42,4,53,59,shut=true},
    {-4,52,-2,40,3,51,60,shut=true,fy=60},
    {-4,54,2,43,7,53,58,shut=true,fy=62},
    {-3,56,7,49,11,57,51,shut=true,fx=4},
    {-4,57,9,55,18,59,47,tie={10,-9},shut=true,fx=2,x=-9},
    {-5,56,9,53,17,60,53,tie={11,-6},shut=true,fx=1,x=-10},
    {-5,57,9,55,17,60,57,tie={9,-5},shut=true,fx=1,x=-10},
    {-5,57,9,55,17,60,58,tie={9,-5},shut=true,fx=1,x=-10},
  }},
  -- Fig Pounce. Host supplies all travel and lift. Fold the ankles
  -- under the haunches, kick back and bring both paws down on pose 8.
  {"attack",100,{
    {-2,56,3,45,3,56,56,tie={9,-2}},
    {-3,56,2,46,1,55,52,tie={7,-1},fx=5,x=-5},
    {-4,57,1,47,-2,54,49,fold=true,tie={5,0},fx=3,x=-4},
    {-4,57,0,48,-4,55,47,fold=true,tie={3,0},fx=2,x=-4},
    {-4,57,0,48,-5,55,46,fold=true,tie={2,-1},fx=1,x=-4},
    {-3,53,5,41,3,50,53,reach=5,fold=true,tie={4,0},fx=-7,x=-10},
    {-3,52,10,44,13,53,56,reach=10,tx=-31,fold=true,tie={-4,0},fx=-12,x=-15,fy=58,z=56},
    {0,55,9,49,18,60,46,reach=4,fold=true,tie={-8,-6},fx=-6,x=-11,fy=61,z=59},
    {0,57,8,51,17,60,44,tie={2,-6},fx=3,x=-7},
    {-1,56,6,47,12,57,50,tie={10,-2},sway=0},
    {-2,55,4,45,7,55,56,tie={11,-4}},rest,
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  local function first(i) return frame+i end
  for i,key in ipairs(keys) do
    local right=s:cel("otter",first(i))
    local left=s:cel("otter",first(i+#keys))
    if name=="turn" and i>3 then right,left=left,right end
    draw(right,key)
    for y=0,75 do
      for x=0,87 do
        local col=right:get(x,y)
        if col then left:px(87-x,y,col) end
      end
    end
    s:duration(first(i),hold)
    s:duration(first(i+#keys),hold)
  end
  s:tag(name.."_right",first(1),first(#keys))
  s:tag(name.."_left",first(#keys+1),first(2*#keys))
  frame=frame+2*#keys
end
return s
