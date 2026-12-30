-- Gustmill, Beacon hill. Host plants (62,84) and carries the gust.
local palette=require("palette")
for _,sw in ipairs({
  {"navy","#25233e"},{"blue","#274367"},{"teal","#267a88"},{"ice","#88c7ce"},
  {"claret","#701e39"},{"ruby","#b02136"},{"red","#ed3c32"},{"coral","#ff8151"},
  {"oxide","#723536"},{"copper","#bf6433"},{"amber","#f7ac39"},{"shine","#ffe895"},
  {"snow","#fffde7"},{"depth","#37155a"},{"mana","#7522ac"},{"glint","#e399ff"},
}) do palette[#palette+1]=sw end
local s=px.sprite{w=124,h=94,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,f,k)
  local function points(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]={62+f*round(a[i]),84+round(a[i+1])} end
    return b
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,y,w,h) c:ellipse(62+f*round(x),84+round(y),w,h or w,col,true) end
  local function bolt(x,y,r)
    e("outline",x,y,r+1)
    e("oxide",x,y,r)
    e("amber",x-1,y-1,r-1)
    l("shine",x-r+1,y-1,x-1,y-r+1)
    if r>2 then e("oxide",x,y,1) end
  end
  local function strut(x,y,u,v,r)
    for i=0,2 do
      for j=0,19 do
        e(({"outline","oxide","amber"})[i+1],x+(u-x)*j/19,y+(v-y)*j/19-i*.35,r-i)
      end
    end
  end
  local x,y=k.x or 0,-25+(k.y or 0)
  local function leg(side,foot)
    local u,v=table.unpack(foot or {side*10,0})
    local h=x+side*7
    local j=(u+h)*.5-6-(k.fold or 0)
    local m=(v+y)*.5+1
    strut(h,y+3,j,m,4)
    strut(j,m,u,v-5,3)
    bolt(j,m,3)
    p("navy",u-6,v-7,u-2,v-9,u+3,v-8,u+8,v-4,u+8,v-2,u-6,v-2)
    p(side==1 and "teal" or "blue",u-5,v-7,u-2,v-8,u+3,v-7,u+6,v-4,u-5,v-4)
    l("ice",u-5,v-6,u-3,v-7,u,v-7)
    l("amber",u+3,v-7,u+6,v-4,u+7,v-4)
    l("copper",u-5,v-3,u+6,v-3)
    l("navy",u-3,v-3,u-3,v-2)
    l("navy",u+4,v-3,u+4,v-2)
  end
  leg(-1,k.far)
  leg(1,k.near)
  -- A folding copper tower joins the rotor to its flywheel.
  local a,b=x-11+(k.tip or 0),y-27+(k.drop or 0)
  strut(x-9,y-7,a,b,4)
  strut(x+2,y-5,a,b,3)
  -- Generator casing, rear vent and beaked lamp.
  p("navy",x-10,y-5,x-23,y-13,x-21,y-2,x-14,y+3)
  l("red",x-22,y-11,x-13,y-8)
  l("amber",x-21,y-7,x-16,y-5)
  bolt(x-20,y+3,6)
  e("outline",x-20,y+3,5)
  e("ice",x-20,y+3,4)
  e("depth",x-20,y+4,4,3)
  e("mana",x-20,y+3,3,2)
  l("glint",x-23,y+2,x-21,y+3,x-17,y+2)
  l("snow",x-23,y+2,x-22,y+1,x-21,y)
  e("outline",x,y,18,13)
  e("oxide",x,y,17,12)
  e("amber",x-1,y-2,16,10)
  e("navy",x,y-1,15,11)
  e("blue",x-2,y-3,13,9)
  e("teal",x-3,y-6,11,6)
  l("shine",x-16,y-4,x-12,y-9,x-7,y-11,x,y-12)
  l("ice",x-5,y-10,x+1,y-10,x+5,y-8)
  l("copper",x-15,y+4,x-8,y+7,x+7,y+7,x+13,y+4)
  for i=0,2 do
    l("navy",x+i*3,y+1,x+i*3-1,y+4)
    l("ice",x+i*3+1,y+1,x+i*3,y+4)
  end
  -- Round sight glass and its liquid meniscus.
  local g=x-9
  bolt(g,y,7)
  e("outline",g,y,5)
  e("ice",g,y,4)
  e("depth",g,y+1,4,3)
  e("mana",g,y,3,2)
  l("glint",g-3,y-2,g-1,y-1,g+2,y-1,g+3,y-2)
  l("snow",g-3,y-1,g-2,y-3,g-1,y-3)
  e("glint",g+1,y+1,0)
  local h=x+10*(k.yaw or 1)
  p("oxide",h+3,y-6,h+9,y-6,h+15,y-1,h+6,y+1)
  p("amber",h+5,y-5,h+9,y-5,h+13,y-2,h+6,y-2)
  l("shine",h+8,y-5,h+11,y-4)
  e("outline",h,y-5,9,8)
  e("copper",h,y-5,8,7)
  e("navy",h,y-5,7,6)
  if not k.shut then
    e("rune",h+2,y-5,3,4)
    e("rune_l",h+2,y-6,2,3)
    l("snow",h+1,y-7,h+2,y-7)
  else
    l("rune_d",h-1,y-5,h+5,y-5)
  end
  p("claret",h-9,y-9,h-6,y-14,h+3,y-16,h+10,y-12,h+11,y-9,h+1,y-10,h-7,y-7)
  p("red",h-8,y-10,h-5,y-14,h+3,y-15,h+9,y-12,h,y-12)
  l("amber",h-6,y-9,h,y-11,h+9,y-11)
  l("snow",h-6,y-13,h-3,y-15,h+3,y-15,h+5,y-14)
  bolt(h-7,y-5,2)
  -- Three bent enamel sails. Compress across the axis as the axle pitches forward.
  local pitch=k.pitch or 0
  for i=0,2 do
    local t=math.rad(k.angle+i*120)
    local u,v=math.cos(t),math.sin(t)
    local function blade(fn,col,...)
      local q={...}
      for j=1,#q,2 do
        local r,w=q[j],q[j+1]
        local dx,dy=r*u-w*v,r*v+w*u
        q[j],q[j+1]=a+dx*(1-.59*pitch)-dy*.27*pitch,b+dy*(1-.1*pitch)+dx*.12*pitch
      end
      fn(col,table.unpack(q))
    end
    blade(p,"outline",3,-2,21,-6,26,-6,28,-1,25,7,21,8,10,3,3,2)
    blade(p,"claret",4,-1,23,-5,25,-5,27,-1,24,6,21,7,10,2,4,1)
    blade(p,"ruby",7,0,23,-5,25,-5,26,0,23,5,21,5)
    blade(p,"red",8,-1,24,-5,25,-1,22,3,17,2)
    blade(p,"coral",10,-2,24,-5,23,-3,14,0)
    blade(l,"amber",5,-1,23,-5,25,-5,27,-1)
    blade(l,"shine",10,-2,17,-4)
    blade(p,"snow",20,-4,23,-4,20,4,18,3)
    blade(l,"oxide",11,-2,12,2)
    blade(l,"shine",12,-2,13,2)
  end
  bolt(a,b,8)
  e("navy",a,b,6)
  e(k.shut and "blue" or "rune_d",a,b,4)
  e(k.shut and "navy" or "rune_l",a,b,2)
  local close=k.close or 0
  for i=0,close-1 do
    local w=math.min(4,2+i)
    l("copper",a-w,b-4+i,a+w,b-4+i)
    l("oxide",a-w,b+4-i,a+w,b+4-i)
  end
  l("shine",a-6,b-4,a-3,b-7,a,b-7)
  c:outline("outline")
end
-- The three identical blades repeat every 120 degrees. A planted boot
-- tracks four pixels of host travel per pose before the other takes over.
local function stride(run)
  local feet={{8,0},{4,0},{0,0},{-4,0},{-8,0},{-10,-3},{-4,-6},{5,-4}}
  local keys={}
  for i=1,8 do
    local j=(i-1)%4+1
    keys[i]={near=feet[i],far=feet[(i+3)%8+1],angle=-125+(i-1)*30,
      x=run and 3 or 0,y=({1,2,0,-1})[j],tip=(run and 5 or 0)+({1,2,0,-1})[j],
      drop=run and 2 or 0,fold=run and 2 or 0}
  end
  return keys
end
local keys={
  {"idle",150,{
    {angle=-125},{angle=-114,y=1},{angle=-101,y=1,tip=1},{angle=-85,tip=1},
    {angle=-65,y=-1},{angle=-46,y=-1,tip=-1},{angle=-30,tip=-1,shut=true},{angle=-16},
  }},
  {"patrol",100,stride(false)},
  {"turn",100,{
    {angle=-125},{angle=-108,x=-1,y=2,tip=3,yaw=.65,near={8,-3}},
    {angle=-95,y=1,tip=9,yaw=.18,near={6,-2},far={-8,0}},
    {angle=20,y=1,tip=9,yaw=.18,near={8,0},far={-6,-3}},
    {angle=11,x=1,y=2,tip=4,yaw=.65,far={-9,-2}},{angle=-5},
  }},
  {"pursuit",50,stride(true)},
  {"hurt",50,{
    {angle=-114,x=-3,y=2,tip=-2,shut=true},
    {angle=-121,x=-6,y=-1,tip=-5,near={9,-4},shut=true},
    {angle=-127,x=-5,tip=-6,near={8,-2},shut=true},
    {angle=-128,x=-2,y=2,tip=-2},{angle=-125},
  }},
  -- Axle folds back onto the ridge, counterweight tugs both boots apart.
  {"defeat",100,{
    {angle=-118,x=-3,y=1,tip=-3},
    {angle=-105,x=-5,y=-1,tip=-5,near={10,-3}},
    {angle=-93,x=-6,y=2,tip=-9,drop=4,near={12,0}},
    {angle=-85,x=-5,y=6,tip=-13,drop=8,near={14,0},far={-13,0},fold=3},
    {angle=-81,x=-3,y=10,tip=-15,drop=11,near={17,0},far={-15,0},fold=5},
    {angle=-86,x=-3,y=9,tip=-14,drop=9,near={16,0},far={-15,0},fold=4},
    {angle=-89,x=-3,y=10,tip=-15,drop=11,near={17,0},far={-15,0},fold=5},
    {angle=-89,x=-3,y=10,tip=-15,drop=11,near={17,0},far={-15,0},fold=5},
  }},
  -- Brace, close the hub shutters, snap the axle out. Frame 8 releases
  -- the descending gust from (34,-30) relative to the ground anchor.
  {"attack",100,{
    {angle=-125,x=-1,y=1,tip=1},
    {angle=-114,x=-2,y=2,tip=5,pitch=.12,close=1,near={12,-3}},
    {angle=-98,x=-3,y=3,tip=10,pitch=.34,close=2,near={14,0}},
    {angle=-76,x=-3,y=4,tip=17,pitch=.55,close=4,near={14,0}},
    {angle=-49,x=-4,y=4,tip=22,pitch=.72,close=5,near={14,0}},
    {angle=-16,x=-1,y=4,tip=29,drop=4,pitch=.85,close=5,near={14,0}},
    {angle=23,x=2,y=4,tip=36,drop=10,pitch=.98,close=5,near={14,0}},
    {angle=70,x=5,y=5,tip=40,drop=17,pitch=1,close=5,near={14,0}},
    {angle=112,x=1,y=4,tip=38,drop=14,pitch=.97,close=5,near={14,0}},
    {angle=146,x=-2,y=2,tip=29,drop=7,pitch=.8,close=3,near={14,0}},
    {angle=174,x=-2,y=-1,tip=12,drop=3,pitch=.38,close=1,near={12,-3}},
    {angle=195,y=1,tip=3},
  }},
}
local n=0
for _,clip in ipairs(keys) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local start=n+1
    for i,k in ipairs(poses) do
      n=n+1
      if name=="defeat" then k.shut=true end
      draw(s:cel("mill",n),name=="turn" and i>3 and -dir or dir,k)
      s:duration(n,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),start,n)
  end
end
return s
