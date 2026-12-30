-- Wrackpaw, N01 Barrier islands. Russet sea otter with a shell-weighted
-- kelp lash. Right profile, 88 x 76, origin (44,66) on the rock.
local palette = require("palette")
for _,swatch in ipairs({
  {"wine","#562632"},{"nut","#853633"},{"bay","#b24b2c"},{"rust","#db6b30"},
  {"honey","#ffab4a"},{"ginger","#ffdb83"},{"milk","#fff6d2"},{"sand","#fac38d"},
  {"clay","#c47b58"},{"pool","#0f3941"},{"deep","#15605a"},{"kelp","#20a578"},
  {"leaf","#9ede54"},{"spray","#deffb5"},{"rose","#b73958"},{"pink","#ff7982"},
  {"pearl","#ffcdaf"}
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
  local tx=k.tx or -23
  p("wine",h-5,y-3,h-10,y+2,tx+4,t,tx,t-1,tx+2,t+2,tx+6,t+3,h-6,y+7,h,y+3)
  p("bay",h-5,y-2,h-10,y+2,tx+4,t,tx,t-1,tx+3,t+1,tx+7,t+1,h-8,y+4)
  l("honey",tx+1,t,tx+4,t,tx+7,t-1)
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
  at(n+5,math.min(v+6,56))
  e("hair_d",1,4,4,4)
  e("nut",1,3,3,3)
  l("rust",1,2,3,2)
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

  -- Paw and green coils.
  at(0,0)
  v=math.min(v,53)
  p("hair_d",n-7,v+5,n-3,v+4,a+2,b-2,a+1,b+3,n-5,v+11,n-7,v+9)
  p("bay",n-6,v+5,n-3,v+5,a,b-1,a-1,b+2,n-5,v+10)
  l("honey",n-6,v+6,n-5,v+8,n-4,v+8)
  at(a,b)
  e("pool",-2,0,4,4)
  e("kelp",-2,-1,4,3)
  l("leaf",-5,-2,-3,-3,0,-3)
  l("deep",-4,1,-1,-2,1,-2)
  l("spray",-3,-3,-2,-3)
  e("hair_d",2,-1,3,3)
  e("nut",2,-2,3,2)
  l("rust",1,-3,3,-3)
  d("hair_d",3,-1)
  -- Each key is a pair of cubic control points and a weighted tip.
  -- Let the shell trail the wrist, then reverse the bend as it pulls taut.
  if k.lash then
    at(0,0)
    local x1,y1,x2,y2,x3,y3=table.unpack(k.lash)
    local function curve(col,dx,dy)
      local path={}
      for i=0,30 do
        local u=i/30
        local w=1-u
        local function mix(q,r,s,t)
          return round(w^3*q+3*w*w*u*r+3*w*u*u*s+u^3*t)
        end
        path[i+1]={X(mix(a+2,x1,x2,x3))+dx,mix(b,y1,y2,y3)+dy}
      end
      c:path(path,col)
    end
    for j=-2,2 do
      curve("pool",j,0)
      curve("pool",0,j)
    end
    curve("deep",1,1)
    curve("deep",0,1)
    curve("kelp",0,0)
    curve("leaf",0,-1)
    curve("leaf",-1,0)
    at(x3,y3)
  else
    l("pool",0,2,3,4,7,4,10,0)
    l("kelp",0,1,3,3,7,3,10,-1)
    l("leaf",0,0,3,2,7,2,10,-2)
    at(a+10,b-1)
  end
  p("rose",-3,-1,-2,-3,2,-3,3,-1,1,2,-1,2)
  p("pink",-3,-1,-2,-3,1,-3,2,-1,0,1)
  l("pearl",-2,-2,0,1,0,-3)
  l("milk",-1,-3,0,-3)
  d("pearl",2,-2)
  c:outline(ink)
end

-- Pose keys give hip, head, paw and tail height. During the scamper each
-- planted webbed foot tracks back by 4 px/pose against host travel.
local rest={-2,55,3,44,5,56,59}
local clips={
  {"idle",150,{
    rest,{-2,55,3,44,5,55,58},{-2,54,4,43,6,54,56},
    {-2,54,4,42,6,54,55},{-2,55,3,43,5,55,54,shut=true},
    {-2,56,3,45,5,56,55},{-2,56,4,46,6,57,57},{-2,55,4,45,6,56,59},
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
    {-3,56,1,45,3,57,58,shut=true},
    {-5,54,-3,41,2,52,60,shut=true,fx=6,fy=61},
    {-5,53,-4,40,1,51,60,shut=true,fx=5,fy=60},
    {-4,55,-1,43,3,54,56,fx=6,fy=62},
    rest,
  }},
  {"defeat",100,{
    {-3,54,0,42,4,53,59,shut=true},
    {-4,52,-2,40,3,51,60,shut=true,fy=60},
    {-4,54,2,43,7,53,58,shut=true,fy=62},
    {-3,56,7,49,11,57,51,shut=true,fx=4},
    {-4,57,9,55,18,60,47,lash={24,62,27,54,30,54},shut=true,fx=2,x=-9},
    {-5,56,9,53,17,60,53,lash={20,62,25,57,29,59},shut=true,fx=1,x=-10},
    {-5,57,9,55,17,60,59,lash={22,64,26,60,28,62},shut=true,fx=1,x=-10},
    {-5,57,9,55,17,60,61,lash={22,63,26,62,28,62},shut=true,fx=1,x=-10},
  }},
  -- Kelp Lash. Gather for 500 ms, commit for 200 ms, hit on pose 8.
  -- Host adds spray at (82,49) right or (5,49) left on the hit.
  {"attack",100,{
    {-2,56,3,45,3,57,56},
    {-3,56,2,46,0,57,53,lash={6,63,12,60,12,54}},
    {-4,56,1,45,-5,55,51,lash={3,62,-4,65,-10,59}},
    {-4,55,0,44,-10,51,54,lash={-9,60,-19,59,-19,50}},
    {-4,54,0,42,-11,48,59,lash={-15,54,-23,50,-23,40}},
    {-3,53,1,41,-9,45,60,lash={-20,48,-26,34,-13,28}},
    {-2,54,5,44,10,52,54,lash={27,38,12,23,0,27}},
    {0,56,8,47,16,56,48,lash={24,49,30,53,38,49}},
    {0,56,8,48,15,58,49,lash={21,54,28,62,34,60}},
    {-1,56,6,47,11,58,53,lash={17,63,25,61,23,56}},
    {-2,55,4,45,7,56,58,lash={12,60,18,58,18,53}},rest,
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
