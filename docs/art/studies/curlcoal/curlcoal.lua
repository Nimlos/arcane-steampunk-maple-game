-- Curlcoal, Fern islands. A charcoal bulb walks on pale forked roots.
-- Three fiddleheads knot together, then fling spores in both directions.
-- Side view, host floor at (48,78). The host supplies the expanding halo.
local palette = require("palette")
for _,swatch in ipairs({
  {"coal","#30243e"},{"ash","#534066"},{"slate","#896988"},
  {"root","#ae7470"},{"bone","#edbc8c"},{"ivory","#fff1ba"},
  {"wine","#772033"},{"berry","#c22b36"},{"flame","#fc5031"},
  {"tangerine","#ff9832"},{"glow","#ffdd5b"},{"spark","#fffad6"},
  {"pine","#123842"},{"jade","#107061"},{"fern","#3bae70"},{"lime","#aae458"},
}) do palette[#palette+1]=swatch end
local s = px.sprite{w=96,h=88,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,face,k)
  local origin=face==1 and 48 or 47
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do
      pts[#pts+1]={origin+face*round(a[i]),78+round(a[i+1])}
    end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function d(col,x,y,r,b)
    if r==0 then c:px(origin+face*round(x),78+round(y),col) return end
    c:ellipse(origin+face*round(x),78+round(y),r,b or r,col,true)
  end
  local x,y=k.x or 0,-20+(k.y or 0)
  local function root(side,near)
    local step=k.far
    if (side==1)==near then step=k.step end
    local u,v=side*(near and 9 or 14)+(step and step[1] or 0),-2-(step and step[2] or 0)
    local h=x+side*(near and 4 or 7)
    local a,b=(h+u)/2+side*2,math.min(y+6,v-5)
    local hi,mid=near and "ivory" or "bone",near and "bone" or "root"
    p("outline",h-3,y,a-3,b,u-3,v-1,u-2,v,u+5,v,u+2,v-3,a+3,b-2,h+3,y)
    p(mid,h-2,y,a-2,b,u-2,v,u+4,v,u+1,v-2,a+2,b-2,h+2,y)
    l(hi,h-1,y,a-2,b,u-2,v-1,u-1,v)
    l(hi,u,v-2,u+1,v-1,u+2,v-1)
    l(mid,a,b,a+side*5,b+2,a+side*6,b+5)
  end
  root(-1,false) root(1,false)
  local function curl(side,tx,ty,r,twist)
    local dir=side==1 and -1 or 1
    local hx,hy=x+side*4,y-6
    local stroke={}
    local ax,ay=tx-dir*r*math.cos(twist),ty-r*math.sin(twist)
    for i=0,30 do
      local t=i/30
      local bow=t*(1-t)*4
      stroke[#stroke+1]={hx+(ax-hx)*t+bow*(side*3-2),hy+(ay-hy)*t+bow*3}
    end
    for i=1,62 do
      local theta=twist+i*.117
      local radius=r*(1-i/78)
      stroke[#stroke+1]={tx-dir*radius*math.cos(theta),ty-radius*math.sin(theta)}
    end
    for j,z in ipairs(stroke) do d("outline",z[1],z[2],3) end
    for j,z in ipairs(stroke) do d("wine",z[1],z[2],j>55 and 1 or 2) end
    for j,z in ipairs(stroke) do
      if j>72 then break end
      local a,b=z[1],z[2]
      d(j<18 and "berry" or "flame",a,b,j>52 and 0 or 1)
      if j>18 and j<53 then d(k.hot and "glow" or "tangerine",a-1,b-1,0) end
    end
    for _,i in ipairs({18,26,34,40}) do
      local a,b=table.unpack(stroke[i])
      local u,v=a-5*dir,b-4
      p("wine",a,b+2,u+dir,v+4,u,v,a+dir,b-1)
      p("flame",a,b,u,v,a+dir,b-1)
      l(k.hot and "spark" or "glow",u,v,u+dir*2,v+1)
    end
    d("tangerine",tx,ty,2)
    d(k.hot and "spark" or "glow",tx-1,ty-1,1)
    l("glow",tx-dir*3,ty-r,tx,ty-r-1,tx+dir*2,ty-r-1)
  end
  local spread=k.spread or 18
  curl(-1,x-spread+(k.sway or 0),y-23+(k.back or 0),7,k.twist or 0)
  curl(1,x+spread+(k.sway or 0),y-21+(k.front or 0),7,k.twist or 0)
  curl(0,x+2+(k.tip or 0),y-36+(k.high or 0),9,k.twist or 0)
  root(-1,true) root(1,true)
  d("outline",x,y,13,12)
  d("coal",x,y,12,11)
  d("ash",x-3,y-3,9,7)
  p("slate",x-11,y-3,x-7,y-7,x-5,y-7,x-8,y-2,x-11,y)
  p("outline",x-6,y-2,x+10,y-5,x+12,y+2,x+8,y+7,x,y+7,x-5,y+4)
  local function leaf(side,h,b,w)
    local a=x+side*h
    local t=y+b
    local u,v=x+side*(h*.62),y-9
    p("pine",x,y-6,u,v-w,a,t,u,v+w,x+side*4,y-2)
    p("jade",x,y-6,u,v-w,a,t,u,v+w-2,x+side*4,y-4)
    p("fern",x,y-6,u,v-w,a,t,u,v-1)
    l("lime",u-side*3,v-w+1,u,v-w,a,t)
    l("pine",x+side*3,y-6,u,v,a-side*3,t)
  end
  for _,side in ipairs({-1,1}) do
    leaf(side,17,-18+(k.leaf or 0),5)
    leaf(side,22,-5+(k.leaf or 0),4)
    leaf(side,17,1+(k.leaf or 0),3)
  end
  p("pine",x-7,y-10,x,y-16,x+9,y-9,x+3,y-3)
  p("fern",x-6,y-10,x,y-15,x+3,y-5)
  l("lime",x,y-15,x+2,y-8)
  for _,side in ipairs({-1,1}) do
    local a,b=x+(k.gaze or 4)+side*5,y+1
    if k.shut then
      l("root",a-2,b,a,b+1,a+2,b)
    else
      d("tangerine",a,b,2,3)
      d("glow",a,b-1,1,2)
      d("spark",a-1,b-2,1)
    end
  end
  local m=x+(k.gaze or 4)
  l("root",m-1,y+5,m,y+4,m+1,y+5)
  l("slate",x-9,y+3,x-7,y+6,x-5,y+7)
  d("bone",x-8,y+1,1)
  c:outline("outline")
end
-- Opposite pairs of roots carry the bulb. During support they travel four
-- pixels back each pose to cancel the host's forward movement.
local function walk(run)
  local steps={{6,0},{2,0},{-2,0},{-6,0},{-9,2},{-5,5},{2,6},{7,3}}
  local keys={}
  for i=1,8 do
    local beat=(i-1)%4+1
    local bob=({0,2,0,-2})[beat]
    local lag=({-1,-3,0,2,3,2,1,0})[i]
    keys[i]={step=steps[i],far=steps[(i+3)%8+1],y=bob,
      x=run and 3 or 0,sway=lag-(run and 7 or 1),tip=lag*2-(run and 12 or 2),
      front=run and 4 or lag,back=-lag,high=run and 5-lag or -lag,
      leaf=-bob,spread=run and 16 or 18}
  end
  return keys
end
local clips={
  {"idle",150,{
    {},{y=-1,sway=1,tip=2,front=1,leaf=1},
    {y=-2,sway=2,tip=4,back=-1,front=2,leaf=2},
    {y=-1,sway=2,tip=5,high=-2,back=-2},
    {tip=3,high=-2,leaf=-1},
    {y=1,sway=-2,tip=-1,front=-1,leaf=-2,shut=true},
    {y=2,sway=-3,tip=-3,high=1,front=-2},
    {y=1,sway=-1,tip=-2,high=1,back=1,leaf=1},
  }},
  {"patrol",100,walk(false)},
  {"turn",100,{
    {},{x=1,y=2,tip=5,sway=3,gaze=2,step={2,2}},
    {y=-1,tip=6,sway=2,spread=14,gaze=0,leaf=3,step={3,4}},
    {y=-2,tip=-7,sway=-2,spread=14,gaze=0,leaf=3,far={-2,4}},
    {y=1,tip=-5,sway=-3,gaze=2,far={-1,2}},{}
  }},
  {"pursuit",50,walk(true)},
  {"hurt",50,{
    {x=-3,y=2,tip=5,sway=4,leaf=-2,shut=true},
    {x=-6,y=-3,tip=9,sway=5,high=3,leaf=4,shut=true},
    {x=-5,y=-2,tip=-5,sway=-3,front=-3,leaf=2,shut=true},
    {x=-2,y=2,tip=-9,sway=-4,high=1,front=2},
    {tip=-4,sway=-2,leaf=-1},
  }},
  {"defeat",100,{
    {x=-2,y=-2,tip=4,sway=2},
    {x=-4,y=-3,tip=-5,sway=-3,leaf=3},
    {x=-3,y=1,tip=-10,high=5,front=5,spread=21},
    {y=5,tip=-14,high=12,front=11,spread=25,back=5,leaf=-3},
    {y=6,tip=-16,high=21,front=17,spread=28,back=16,leaf=3},
    {y=5,tip=-14,high=19,front=15,spread=26,back=17,leaf=1},
    {y=6,tip=-15,high=22,front=18,spread=27,back=18,leaf=4},
    {y=6,tip=-16,high=24,front=19,spread=27,back=19,leaf=5},
  }},
  -- Draw the outer shoots together, compress against the bulb, snap wide.
  {"attack",100,{
    {y=1,spread=20,front=-1,leaf=1},
    {y=-2,spread=17,front=-4,back=-3,tip=3,leaf=3,twist=.15},
    {y=-3,spread=12,front=-5,back=-4,high=1,tip=1,twist=.4},
    {y=-1,spread=9,front=-3,back=-1,high=3,tip=-2,twist=.7},
    {y=2,spread=7,front=-2,high=5,tip=-2,twist=1,hot=true,leaf=-3},
    {y=4,spread=6,high=7,tip=-2,twist=1.3,hot=true,leaf=-4,shut=true},
    {y=5,spread=7,high=8,tip=-2,twist=1.5,hot=true,leaf=-5,shut=true},
    {y=-4,spread=28,front=-3,back=-2,high=-3,twist=-.4,hot=true,leaf=4},
    {y=-2,spread=29,front=3,back=5,high=-2,twist=-.6,hot=true,leaf=5},
    {y=3,spread=24,front=5,back=4,high=3,tip=4,leaf=2},
    {y=2,spread=16,front=2,high=4,tip=2,leaf=-3},
    {spread=17,tip=-1,leaf=-1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      if name=="defeat" then k.shut=true end
      draw(s:cel("plant",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,hold)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
