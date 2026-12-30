-- Conefoot, N05. A burrowing russet pika uses its cream brush as a
-- kickstand. The little green pine sprig is caught in the ear fur.
local palette = require("palette")
for _,sw in ipairs({
  {"wine","#592739"},{"bark","#8d3933"},{"red","#bf4e29"},
  {"fur","#e8752d"},{"flame","#ffa83e"},{"glint","#ffde75"},
  {"hush","#b97b65"},{"buff","#ffc978"},{"milk","#fff1bf"},
  {"light","#ffffee"},{"pink","#f58468"},{"pine","#1a6157"},
  {"leaf","#62bf66"},{"jade","#19a998"},
}) do palette[#palette+1]=sw end
local s = px.sprite{w=92,h=76,palette=palette}
local function round(v) return math.floor(v+.5) end
local function pose(c,f,k)
  local ox,oy=0,0
  local function at(x,y) ox,oy=x,y end
  local function X(x) return 45.5+f*(.5+round(ox+x)) end
  local function Y(y) return 64+round(oy+y) end
  local function pts(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]={X(a[i]),Y(a[i+1])} end
    return b
  end
  local function p(t,...) c:poly(pts(...),t) end
  local function l(t,...) c:path(pts(...),t) end
  local function o(t,x,y,w,h) c:ellipse(X(x),Y(y),w,h,t,true) end
  local function dot(t,x,y) l(t,x,y,x,y) end
  local x,y=k.x or 0,k.y or 0
  local lean=k.lean or 0
  local hx,hy=x+6+lean,y-18+(k.nod or 0)
  local function ear(a,b,far)
    at(a,b)
    o("wine",0,0,5,5)
    o(far and "red" or "flame",0,-1,4,4)
    if not far then
      o("wine",1,0,3,3)
      o("red",1,1,2,2)
      l("pink",0,2,1,1,3,1)
      l("glint",-4,-1,-3,-3,-1,-4,1,-4)
      l("fur",-3,2,-1,4,1,4)
    end
  end
  -- Soft tail flattens under the rump during a kick.
  local tx,ty=x-14+(k.tailX or 0),y-7+(k.tail or 0)
  at(tx,ty)
  o("hush",1,0,7,5)
  o("buff",0,-1,6,4)
  p("milk",4,0,0,1,-1,0,-6,0,-5,-2,-8,-5,-4,-4,-4,-7,0,-5,2,-6,5,-2)
  l("light",-6,-4,-3,-3,-3,-5,-1,-4)
  l("glint",-5,1,-2,2,0,2)
  local function cone()
    at(k.cone[1],k.cone[2])
    p("outline",-6,-1,-4,-4,1,-4,6,-1,6,1,1,4,-4,4,-6,2)
    for i=0,3 do
      for j=0,(i<3 and 1 or 0) do
        local u,v=-4+i*3,(i==3 and 0 or j*3-2+i%2)
        p("bark",u-1,v-1,u+1,v-1,u+1,v+1,u,v+2,u-1,v+1)
        l(j==0 and "flame" or "red",u-1,v-1,u,v,u+1,v-1)
        if j==0 then dot("glint",u-1,v-1) end
      end
    end
  end
  local function leg(far)
    local d=far and (k.back or {5,0}) or (k.foot or {0,0})
    local ax,ay=d[1],d[2]
    local hip=x+(far and 1 or -6)
    local knee=hip+round((ax-hip)*.48)
    at(0,0)
    if k.kick then
      for h=-3,2 do
        l(h==-3 and "wine" or "bark",knee-2,y-6+h,ax,ay-2+h)
      end
    end
    l("wine",knee,y-7,ax,ay-2)
    l("bark",knee,y-6,ax,ay-1)
    at(knee-2,y-7+round(ay*.25))
    o("wine",0,0,7,6)
    o(far and "bark" or "red",0,0,6,5)
    if not far then
      o("fur",-1,-1,5,4)
      l("flame",-6,-2,-4,-4,-1,-5,1,-5)
      l("glint",-4,-3,-2,-4)
      l("red",-3,0,-1,-1)
      l("red",-4,2,-2,1)
    end
    at(ax,ay-2)
    if k.kick then
      p("wine",-6,-1,2,-5,6,-5,7,-1,0,3,-4,3,-6,2)
      p(far and "bark" or "fur",-5,0,2,-4,5,-4,6,-1,0,2,-4,2)
      o(far and "hush" or "buff",3,-2,3,3)
      if not far then l("milk",-2,0,2,-4,4,-4) end
      l("bark",3,-2,5,-3)
      l("bark",4,0,6,-1)
      return
    end
    o("wine",0,0,6,2)
    o(far and "bark" or "red",1,0,5,2)
    o(far and "hush" or "buff",3,0,4,2)
    if not far then l("milk",1,-1,4,-2,6,-1) end
    l("bark",3,1,3,2)
    l("bark",5,0,5,1)
  end
  leg(true)
  at(x,y-10)
  o("bark",-1,0,12,9)
  o("red",-2,-1,11,8)
  o("fur",-3,-2,10,7)
  p("flame",-13,-3,-12,-6,-8,-9,-3,-9,-6,-5,-9,-6,-10,-4)
  l("glint",-12,-5,-9,-8,-7,-8)
  o("hush",5,2,6,6)
  o("buff",5,1,5,6)
  o("milk",5,0,4,5)
  if k.cone then cone() end
  leg(false)
  at(x+6+lean*.4+(k.paw or 0),y-9+(k.reach or 0))
  o("wine",0,0,3,4)
  o("red",0,0,2,3)
  o("buff",1,1,2,2)
  l("milk",0,0,2,0)
  dot("bark",1,3)
  if k.front then
    -- Face the viewer briefly at the pivot.
    for side=-1,1,2 do ear(8*side,hy-6,true) end
    at(0,hy)
    o("wine",0,0,11,9)
    o("fur",0,-1,10,8)
    o("flame",-1,-4,7,5)
    o("milk",0,5,9,4)
    for side=-1,1,2 do
      o("milk",side*5,0,3,3)
      o("outline",side*5,0,2,3)
      l("jade",side*5-1,2,side*5+1,2)
      l("light",side*5-1,-1,side*5,-2)
      l("pink",side*6,4,side*8,3)
      l("wine",0,4,side,5,side*2,5)
    end
    l("outline",-1,3,1,3,0,4)
    p("pine",-7,-3,-14,-5,-10,-6,-12,-9,-8,-7)
    o("glint",-8,-4,1,1)
    c:outline("outline")
    return
  end
  ear(hx+3,hy-7+(k.ears or 0),true)
  at(hx,hy)
  o("wine",0,0,10,9)
  o("red",0,0,10,8)
  o("fur",0,-1,9,7)
  p("flame",-8,-4,-3,-9,-5,-11,0,-9,4,-9,7,-6,1,-5,0,-3,-3,-5)
  l("glint",-3,-9,2,-8,4,-8)
  l("red",0,-6,1,-4)
  l("red",3,-7,4,-5)
  p("buff",-10,1,-6,2,-4,1,1,4,8,2,9,5,6,7,0,9,-7,7,-5,6,-10,5,-8,4)
  p("milk",-8,2,-4,3,-4,2,1,5,9,2,8,5,4,7,-1,7,-6,5,-3,5)
  o("milk",8,3,4,3)
  l("wine",7,5,9,5,10,4,10,3)
  l("outline",10,2,12,2,11,3,10,3)
  dot("pink",10,2)
  l("pink",-3,2,0,3)
  dot("wine",-1,2)
  dot("wine",1,3)
  l("milk",0,4,-4,4)
  l("light",1,5,-4,7)
  if k.shut then
    l("outline",1,1,3,0,6,1)
  else
    o("milk",4,0,3,3)
    o("outline",4,0,2,3)
    l("jade",3,2,5,2)
    l("light",3,-2,4,-2,3,-1)
    l("wine",0,-3,2,-4,5,-4)
    if k.focus then l("wine",0,-5,6,-2) end
  end
  ear(hx-7-(k.ears or 0),hy-6+(k.ears or 0),false)
  p("pine",0,6,-6,6,-10,2,-4,3,-8,-1,-3,0)
  l("leaf",-7,3,-3,4,-1,5)
  l("leaf",-6,0,-3,1,-1,4)
  o("wine",-1,5,2,2)
  o("flame",-1,5,1,1)
  dot("milk",-2,4)
  c:outline("outline")
end
-- Support changes every fourth pose. Each plant slides back four pixels
-- in the cel to cancel the host's horizontal travel.
local function bound(fast)
  local steps={}
  local contacts=fast and {{4,0},{0,0},{-7,-3},{-10,-5},{-9,-6},{-3,-6},{3,-5},{7,-3}}
      or {{5,0},{1,0},{-3,0},{-7,0},{-8,-2},{-4,-4},{0,-4},{4,-2}}
  for i=1,8 do
    local beat=(i-1)%4+1
    steps[i]={
      foot=contacts[i],back=contacts[(i+3)%8+1],
      y=(fast and {0,-1,-5,-3} or {0,0,-1,-2})[beat],
      tail=({0,-2,1,2})[beat],ears=({1,2,0,-1})[beat],
      nod=({2,1,-1,0})[beat]+(fast and 2 or 0),
      lean=fast and 4 or 2,focus=fast,
      paw=({2,0,-1,0,1,2,3,3})[i],
      reach=({1,2,1,-1,-2,-1,0,1})[i],
    }
  end
  return steps
end

local clips={
  {"idle",150,{
    {},{nod=-1,ears=-1,tail=-1},{y=-1,nod=-1,tail=-1},
    {y=-1,lean=1,ears=1,tail=-2},{lean=1,ears=-1,tail=-1},
    {nod=1,ears=1,tail=1,shut=true},{nod=1,tail=2},{ears=-1,tail=1},
  }},
  {"patrol",100,bound(false)},
  {"turn",100,{
    {},{lean=-2,nod=2,ears=2,tailX=4,foot={-3,-2}},
    {front=true,tailX=9,foot={-6,0},back={5,-2}},
    {front=true,tailX=10,y=-1,foot={-5,-2},back={6,0}},
    {lean=-1,nod=-1,tailX=5,tail=-3,back={6,0}},{}
  }},
  {"pursuit",50,bound(true)},
  {"hurt",50,{
    {nod=2,ears=2,shut=true},{x=-2,lean=-3,nod=-3,ears=3,tail=2,shut=true},
    {x=-3,lean=-2,nod=-4,tail=2,foot={3,-3},shut=true},
    {x=-1,nod=-1,ears=-1,tail=1},{nod=1,ears=1},
  }},
  {"defeat",100,{
    {lean=-3,nod=-3,tail=2,ears=1},{lean=-4,nod=-4,tail=2,foot={4,-4}},
    {nod=-2,ears=2,tail=-2,foot={3,-2}},
    {nod=3,lean=3,ears=2,tail=-4,paw=4},
    {nod=9,lean=6,tail=-3,foot={-6,0},paw=5},
    {nod=7,lean=5,ears=2,tail=-1,foot={-7,0},paw=6},
    {nod=9,lean=6,ears=1,tail=1,foot={-7,0},paw=6},
    {nod=9,lean=6,ears=2,tail=2,foot={-7,0},paw=6},
  }},
  -- The cone rolls into the instep. Brace on the brush, draw both
  -- knees back, then snap out. Host takes the cone at (+25,-15).
  {"attack",100,{
    {nod=3,lean=2,cone={15,-4},tail=-2,paw=3},
    {lean=1,nod=2,foot={6,0},back={9,0},cone={15,-4},tail=1},
    {lean=-3,nod=-1,foot={6,-2},back={11,-3},cone={15,-6},tail=2},
    {lean=-7,nod=-2,kick=true,foot={7,-3},back={11,-8},cone={14,-9},tail=2},
    {lean=-9,nod=-2,ears=-1,kick=true,foot={6,-4},back={10,-10},cone={13,-10},tail=2},
    {lean=-8,ears=2,kick=true,foot={5,-4},back={9,-10},cone={12,-10},tail=2},
    {lean=-10,nod=-1,ears=2,kick=true,foot={9,-5},back={12,-10},cone={16,-11},tail=2},
    {lean=-12,nod=-3,kick=true,foot={15,-7},back={17,-12},tail=2},
    {lean=-10,nod=-2,ears=-1,kick=true,foot={14,-8},back={15,-11},tail=2},
    {lean=-6,nod=-1,kick=true,foot={8,-4},back={10,-7},tail=2},
    {lean=1,nod=2,ears=2,foot={2,0},back={6,0},tail=-1},{}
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
      if name=="attack" then k.focus=i<11 end
      pose(s:cel("pika",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,hold)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
