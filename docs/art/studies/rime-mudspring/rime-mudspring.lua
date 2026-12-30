-- Rime Mudspring, N03 glacial inlets. Right-facing 80 × 68 proposal.
-- Shares the delta Mudspring's eyes and paddles. Floor anchor (40,58).
local palette=require("palette")
for _,swatch in ipairs({
  {"deep","#1d2953"},{"bay","#284995"},{"blue","#176ed1"},
  {"azure","#2eb3ef"},{"lagoon","#67e8ff"},{"foam","#c4faff"},
  {"rime","#8fb7eb"},{"snow","#e2f5ff"},{"white","#fffff5"},
  {"ember","#bf422a"},{"orange","#ff832b"},{"honey","#ffca62"},
  {"cream","#ffe79c"},{"gleam","#fffce3"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=80,h=68,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,k)
  local dx,y,tail,rise,stride=table.unpack(k)
  local bank=k.bank or 1
  local squash=k.squash or 1
  local function X(x) return 40+dx+round(x*bank) end
  local function Y(v) return 45+y+round(v*squash) end
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do pts[#pts+1]={X(a[i]),Y(a[i+1])} end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,v,w,h)
    c:ellipse(X(x),Y(v),math.max(1,round(w*bank)),math.max(1,round(h*squash)),col,true)
  end

  local function eye(x,v,far)
    local a=far and 5 or 6
    e("deep",x,v,a,a)
    e(far and "blue" or "azure",x,v-1,a-1,a-1)
    if k.shut then
      l("outline",x-3,v,x,v+1,x+3,v)
      return
    end
    e("cream",k.front and x or x+1,v,a-2,a-2)
    l("honey",x-3,v-a+2,x-1,v-a+1)
    if k.front then x=x-2 end
    e("outline",x+2,v,a-3,a-2)
    l("bay",x+1,v+2,x+3,v+2)
    l("gleam",x,v-2,x+1,v-2)
    l("gleam",x,v-2,x,v-1)
    l("foam",x+3,v+1,x+3,v+1)
  end

  local function cheek(x,v,r)
    e("bay",x,v,r,r)
    e("rime",x,v,r-1,r-1)
    e("snow",x-1,v-1,r-2,r-2)
    e("white",x-1,v-2,r-3,r-3)
    l("white",x-r+1,v-1,x-r+3,v-3,x-1,v-3)
    l("foam",x,v+2,x+2,v+2,x+3,v+1)
    l("azure",x+1,v+r-2,x+2,v+r-3)
  end

  -- Turn through a full face. The near fin plants before the far one.
  if k.front then
    p("bay",-4,-6,-2,-22,0,-25,3,-20,5,-6)
    p("azure",-2,-7,0,-22,2,-19,3,-7)
    p("orange",-2,-20,0,-25,2,-20)
    l("white",0,-25,-1,-23)
    for _,side in ipairs({-1,1}) do
      local x=side*16
      local v=11-y-(side==1 and 2 or 0)
      p("deep",x*.45,0,x,4,x+4*side,v-1,x+4*side,v,x*.5,v)
      p("blue",x*.45,0,x,5,x+2*side,v-1,x*.5,v-1)
      l("lagoon",x*.7,3,x,v-3)
    end
    e("deep",0,0,14,10)
    e("blue",0,-1,14,10)
    e("azure",0,-2,13,9)
    e("rime",0,4,10,5)
    e("snow",-1,4,8,4)
    for _,side in ipairs({-1,1}) do
      cheek(side*11,0,6)
      eye(side*7,-10,false)
      l("deep",side*2,-3,side*2,-2)
    end
    l("deep",-5,0,-2,2,2,2,5,0)
    c:outline("outline")
    return
  end

  -- A forked caudal fin. A pale bar breaks over the flexing tail.
  local t=tail
  p("deep",-19,t,-27,t-8,-34,t-9,-32,t-4,-28,t,-33,t+6,-27,t+7,-19,t+3)
  p("blue",-20,t,-27,t-7,-34,t-9,-28,t,-23,t+1,-31,t+5,-26,t+5)
  p("azure",-32,t-8,-28,t-7,-23,t-2,-28,t-4)
  l("lagoon",-33,t-9,-27,t-8,-23,t-4)
  l("foam",-32,t-9,-30,t-9)
  l("lagoon",-31,t+5,-26,t+3)
  l("orange",-33,t-8,-31,t-6)
  l("orange",-32,t+6,-29,t+5)
  p("deep",-6,-6,-16,-2,-23,t,-22,t+3,-14,5,-4,8)
  p("blue",-6,-6,-16,-2,-22,t,-21,t+2,-12,4,-5,2)
  l("azure",-21,t,-16,-2,-11,-4)
  l("foam",-18,t*.6-1,-17,2+t*.6)

  -- Four folding spines pull the darker webbing taut between them.
  local lean=k.lean or 9
  for i=3,0,-1 do
    local x=1-5*i
    local a=x-lean
    local h=-8-rise*(1-.18*i)+i
    local v=-7+2*i
    p("bay",x-6,v+3,a-4,h+8,a,h+2,x+3,v+1)
    p("blue",x-5,v+2,a-4,h+8,a,h+4,x,v)
    p("azure",x-1,v+2,a-1,h+5,a,h,a+2,h+4,x+2,v)
    l("lagoon",a,h+4,x,v)
    p("ember",a-2,h+6,a,h,a+2,h+5)
    p("orange",a-2,h+5,a,h,a+1,h+4)
    l("honey",a-1,h+2,a,h)
    l("snow",a,h,a,h+1)
  end
  -- Offset the webbed feet by half a cycle. During the support phase
  -- the toe retreats four pixels per pose against the host's travel.
  local steps={{6,0},{2,0},{-2,0},{-6,0},{-10,0},{-7,3},{-1,5},{5,3}}
  local function fin(far)
    local ax=far and 10 or -1
    local stroke,lift=0,0
    if stride then
      stroke,lift=table.unpack(steps[(stride-1+(far and 4 or 0))%8+1])
    end
    local x=(ax+(far and 5 or -5)+stroke-dx)/bank
    local v=(11-y-lift)/squash
    local u=(v+4)/2
    p("deep",ax-3,2,ax+2,2,x+2,v-3,x+6,v-1,x+6,v,x-4,v,x-5,v-2,x-4,v-4)
    p(far and "bay" or "blue",ax-2,3,ax+1,3,x+1,v-3,x+5,v-1,x-3,v-1,x-4,v-3)
    if not far then
      l("lagoon",ax-2,3,x-3,v-4,x-2,v-2)
      l("lagoon",ax,4,x+2,v-2)
      l("foam",ax-2,3,ax-3,u-1)
      l("bay",x,v-2,x-1,v-4)
    end
  end
  fin(true)

  e("deep",3,0,16,10)
  e("blue",3,-1,16,9)
  e("azure",1,-3,14,7)
  e("bay",11,0,10,8)
  e("azure",10,-2,11,7)
  p("rime",-12,1,-4,3,6,2,20,1,18,5,14,7,8,9,0,9,-7,7)
  p("snow",-8,2,5,1,17,3,13,6,7,7,-4,6)
  l("lagoon",-11,-6,-7,-9,-3,-9)
  l("foam",-9,-8,-7,-9)
  for _,x in ipairs({-12,-7,-2}) do
    local v=x==-12 and -5 or -8
    p("blue",x,v,x+3,v-1,x+2,v+5)
    l("bay",x+1,v,x+2,v+2)
    l("foam",x+1,v+6,x+2,v+6)
  end
  if k.spit then
    -- Project the lips beyond the snout for the single release pose.
    local b=k.spit
    p("azure",14,-5,20,-5,b-5,-2,b,-3,b,3,b-5,2,18,6,14,5)
    p("snow",16,1,b-5,1,b,2,b-4,2,17,6)
    l("deep",14,-1,18,0,b-2,0)
    l("lagoon",20,-4,b-5,-2,b-2,-3)
    e("blue",b-1,0,2,4)
    e("deep",b,0,1,3)
    l("foam",b-2,-3,b,-4)
    l("white",b-1,3,b+1,2)
  elseif k.cheek and k.cheek>7 then
    e("blue",21,0,2,2)
    l("deep",18,0,23,0)
    l("foam",21,-1,22,-1)
  else
    l("deep",12,-1,15,1,19,1,21,0)
    l("white",16,2,19,2)
  end
  l("deep",19,-3,19,-3)
  local r=k.cheek or 6
  local push=math.max(0,r-6)
  eye(16,-9-push*.45,true)
  eye(7,-10-push*.75,false)
  fin(false)
  cheek(5-push*.4,1-push*.3,r)
  if push>=4 then
    -- Glints from packed ice travel out with the stretching skin.
    for _,side in ipairs({-1,1}) do
      local x,v=3+side*(r-5),side*3-2
      l("rime",x-2,v,x+2,v)
      l("rime",x,v-2,x,v+2)
      l("white",x,v,x,v)
    end
  end
  c:outline("outline")
end

-- Body lean, height, tail beat, sail height and optional step.
local rest={0,0,-4,17}
local clips={
  {"idle",150,{
    rest,{0,-1,-6,18},{0,-1,-8,19,cheek=7,lean=8},
    {0,-1,-5,18,cheek=7},{0,0,-2,17},
    {0,1,1,16,shut=true,squash=.95},{0,1,0,15,lean=10,squash=.95},
    {0,0,-2,16},
  }},
  {"patrol",100,{
    {0,1,-7,14,1,squash=.95},{0,0,-4,16,2},
    {0,-2,0,18,3},{0,-1,-3,17,4,lean=10},
    {0,1,-8,14,5,squash=.95},{0,0,-5,15,6},
    {0,-2,-1,17,7,cheek=7},{0,-1,-2,16,8,cheek=7},
  }},
  {"turn",100,{
    rest,{0,1,-7,17,bank=.76,squash=.95},
    {0,-2,front=true},{0,-1,front=true},
    {0,1,-1,14,bank=.78,squash=.95},rest,
  }},
  {"pursuit",50,{
    {1,2,-10,10,1,lean=13,squash=.88},{2,0,-4,12,2,lean=12},
    {2,-3,2,13,3,lean=11,cheek=5},{1,-1,-4,12,4,lean=12},
    {1,2,-11,9,5,lean=14,squash=.88},{2,0,-5,11,6,lean=13},
    {2,-3,1,14,7,lean=11,cheek=5},{1,-1,-3,11,8,lean=12},
  }},
  {"hurt",50,{
    {-2,-2,-2,12,shut=true},{-4,-3,2,17,shut=true},
    {-3,-1,-5,20,shut=true},{-1,2,-10,18,squash=.88},rest,
  }},
  -- The paddles buckle under the belly. A last twitch travels down
  -- the sail to the tail tip after impact. No host lift.
  {"defeat",100,{
    {-2,-1,0,19},{-4,-3,2,21,lean=5},{-3,-1,-4,17,lean=7},
    {-2,4,-11,11,squash=.7},{-1,2,-7,9,squash=.83,lean=12},
    {-1,4,-2,7,squash=.7,lean=14},{-1,5,1,6,squash=.6,lean=15},
    {-1,6,3,4,squash=.5,lean=16,cheek=5},
  }},
  -- Sleet Spit. Brace on both paddles while filling the cheek. The
  -- host releases slush 36 px ahead, 14 px above the floor at 700 ms.
  {"attack",100,{
    {0,1,-6,15,lean=11},{-1,0,-8,19,lean=8,cheek=7},
    {-2,-1,-5,22,lean=6,cheek=8},{-3,-2,-2,25,lean=4,cheek=10},
    {-3,-3,0,28,lean=2,cheek=12},{-4,-4,2,29,lean=0,cheek=13},
    {-3,-4,-1,29,lean=0,cheek=14},
    {4,-1,-8,20,lean=8,cheek=4,spit=30,shut=true},
    {1,2,-12,10,lean=14,cheek=4,spit=24,shut=true,squash=.85},
    {-1,1,-7,12,lean=13,cheek=5,shut=true},
    {0,-1,-2,16,lean=10},rest,
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      local c=s:cel("fish",frame)
      if name=="defeat" then k.shut=true end
      draw(c,k)
      local face=name=="turn" and i>3 and -dir or dir
      if face<0 then c:map(function(x,y) return c:get(79-x,y) or false end) end
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
