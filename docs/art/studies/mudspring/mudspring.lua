-- Mudspring, N02 Reed delta. Right-facing 80 x 68 study. The host moves
-- the floor anchor (40,58) and supplies the Cheek Vault trajectory.
local palette=require("palette")
for _,swatch in ipairs({
  {"wine","#713047"},{"earth","#a94039"},{"clay","#db6234"},{"peach","#ff9748"},
  {"honey","#ffca62"},{"cream","#ffe79c"},{"gleam","#fffce3"},
  {"deep","#1d3852"},{"bay","#146179"},{"teal","#169696"},
  {"lagoon","#36d4b8"},{"foam","#a2ffdc"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=80,h=68,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,k)
  local dx,y,tail,rise,paddle,lift=table.unpack(k)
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
    e("wine",x,v,a,a)
    e(far and "clay" or "peach",x,v-1,a-1,a-1)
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

  -- Swing the tail out of view for the two passing poses. Let the eyes
  -- travel through the turn before the new leading paddle touches down.
  if k.front then
    p("deep",-7,-5,-5,-15,0,-20,4,-18,6,-5)
    p("teal",-5,-6,-3,-14,0,-19,3,-17,4,-7)
    l("foam",0,-19,-2,-15,-2,-12)
    for _,side in ipairs({-1,1}) do
      local x=side*16
      p("deep",x*.45,0,x,4,x+4*side,10,x,11,x*.5,9)
      p("teal",x*.45,0,x,5,x+2*side,9,x*.5,8)
      l("lagoon",x*.7,3,x,7)
    end
    e("wine",0,0,14,10)
    e("clay",0,-1,14,10)
    e("peach",0,-2,13,9)
    e("honey",0,4,10,5)
    e("cream",-1,4,8,4)
    for _,side in ipairs({-1,1}) do
      local x=side*11
      e("earth",x,0,5,5)
      e("clay",x,-1,5,4)
      e("peach",x-1,-1,3,3)
      l("cream",x-2,-3,x,-3)
      eye(side*7,-10,false)
      l("earth",side*2,-3,side*2,-2)
    end
    l("wine",-5,0,-2,2,2,2,5,0)
    c:outline("outline")
    return
  end

  -- Forked caudal fin and the flexible, striped peduncle.
  local t=tail
  p("deep",-19,t,-27,t-6,-33,t-6,-32,t-2,-29,t+1,-32,t+5,-30,t+7,-25,t+6,-19,t+3)
  p("teal",-20,t,-27,t-5,-33,t-6,-29,t,-24,t+1,-30,t+5,-26,t+5)
  l("lagoon",-32,t-6,-27,t-5,-23,t-2)
  l("foam",-32,t-6,-30,t-6)
  l("lagoon",-30,t+5,-26,t+3)
  p("wine",-6,-6,-16,-2,-23,t,-22,t+3,-14,5,-4,8)
  p("clay",-6,-6,-16,-2,-22,t,-21,t+2,-12,4,-5,2)
  l("peach",-21,t,-16,-2,-11,-4)
  l("earth",-18,t*.6,-17,2+t*.6)
  -- A scalloped wet sail fans upward from the spine.
  local h=-7-rise
  p("deep",-16,-1,-19,h+6,-14,h+6,-13,h+2,-8,h+3,-6,h,0,h+2,3,-7)
  p("teal",-16,-2,-19,h+6,-14,h+7,-13,h+2,-8,h+4,-6,h,-1,h+2,1,-7)
  l("lagoon",-18,h+6,-14,h+7,-13,h+2,-8,h+4,-6,h,-1,h+2)
  l("foam",-6,h,-4,h+1)
  for i=0,2 do
    local x=-6-i*6
    l("bay",x,h+2+i*3,x+4,-5+i)
    l("lagoon",x+1,h+2+i*3,x+5,-6+i)
  end
  l("honey",-4,h+5,-3,h+6)

  -- The paddles splay on contact and sweep back clear of the mud.
  local function fin(far)
    local ax=far and 10 or -1
    local x=ax+(far and 5 or -3)+paddle
    local v=(11-y-lift)/squash
    local u=(v+4)/2
    p("deep",ax-3,2,ax+2,2,x+2,v-3,x+6,v-1,x+6,v,x-4,v,x-5,v-2,x-4,v-4)
    p(far and "bay" or "teal",ax-2,3,ax+1,3,x+1,v-3,x+5,v-1,x-3,v-1,x-4,v-3)
    if not far then
      l("lagoon",ax-2,3,x-3,v-4,x-2,v-2)
      l("lagoon",ax,4,x+2,v-2)
      l("foam",ax-2,3,ax-3,u-1)
      l("bay",x,v-2,x-1,v-4)
    end
  end
  fin(true)
  -- The head and belly overlap the root of the tail.
  e("wine",3,0,15,10)
  e("clay",3,-1,15,9)
  e("peach",1,-3,13,7)
  e("earth",11,0,10,8)
  e("peach",10,-2,11,7)
  p("honey",-12,1,-4,3,6,2,20,1,18,5,14,7,8,9,0,9,-7,7)
  p("cream",-8,2,5,1,17,3,13,6,7,7,-4,6)
  l("honey",-11,-6,-7,-9,-3,-9)
  l("cream",-9,-8,-7,-9)
  for _,spot in ipairs({{-12,-2},{-8,-4},{-6,0},{-3,-6},{-1,-3},{-10,1}}) do
    local x,v=spot[1],spot[2]
    l("earth",x,v,x+1,v)
    l("cream",x,v-1,x+1,v-1)
  end
  l("wine",12,-1,15,1,19,1,21,0)
  l("cream",16,2,19,2)
  l("wine",19,-3,19,-3)
  local r=k.cheek or 5
  e("earth",5,0,r,r)
  e("clay",5,-1,r-1,r-1)
  e("peach",4,-1,r-2,r-2)
  l("cream",3,-r+2,5,-r+2)
  l("honey",5,1,6,1)
  eye(16,-9,true)
  eye(7,-10,false)
  fin(false)
  c:outline("outline")
end

-- Fore-aft weight, body height, tail flick, sail spread, paddle stroke
-- and clearance from the mud. The two short skips share a contact rhythm.
local rest={0,0,-3,11,0,0}
local clips={
  {"idle",150,{
    rest,{0,-1,-5,12,0,0},{0,-1,-7,13,0,0,cheek=6},
    {0,-1,-4,12,0,0,cheek=6},{0,0,-1,11,0,0},
    {0,1,1,10,0,0,shut=true,squash=.95},{0,1,0,9,0,0,squash=.95},
    {0,0,-2,10,0,0},
  }},
  {"patrol",100,{
    {0,2,-7,10,3,0,squash=.9},{0,-2,-3,12,-1,0},
    {0,-5,1,11,-5,6},{0,-3,-3,9,0,4},
    {0,2,-8,9,3,0,squash=.9},{0,-2,-4,11,-1,0},
    {0,-4,2,12,-5,6},{0,-2,-2,10,0,4},
  }},
  {"turn",100,{
    rest,{0,1,-7,9,-2,0,bank=.85,squash=.95},
    {0,-2,front=true},
    {0,-1,front=true},
    {0,1,-1,10,-1,0,bank=.85,squash=.95},rest,
  }},
  {"pursuit",50,{
    {0,3,-10,7,4,0,squash=.8},{0,-3,-1,8,0,0,cheek=4},
    {0,-7,3,7,-8,9,cheek=4},{0,-4,-1,6,1,5},
    {0,3,-8,6,4,0,squash=.8},{0,-3,-2,9,0,0,cheek=4},
    {0,-8,3,8,-9,10,cheek=4},{0,-5,-3,7,1,5},
  }},
  {"hurt",50,{
    {-2,-2,-2,7,2,2,shut=true},{-4,-4,1,9,5,6,shut=true},
    {-4,-3,-4,13,4,4,shut=true},{-2,2,-9,12,1,0,squash=.9},rest,
  }},
  {"defeat",100,{
    {-3,-2,0,13,2,2},{-4,-5,3,11,4,6},
    {-3,-2,-2,9,3,3},{-2,3,-10,7,1,0,squash=.8},
    {-1,1,-7,8,0,0,squash=.95},{-1,4,-3,7,-2,0,squash=.7},
    {-1,4,0,5,-4,0,squash=.7},{-1,5,1,4,-6,0,squash=.6,cheek=4},
  }},
  -- Cheek Vault. Deflate the cheeks and reef the sail, then snap forward
  -- into the host leap. The nose leads on frame 8, 700 ms from the cue.
  {"attack",100,{
    {0,-1,-4,13,0,0,cheek=6},{-1,0,-7,11,1,0,cheek=6},
    {-2,1,-9,9,2,0,squash=.95},{-3,2,-10,7,3,0,squash=.9,cheek=4},
    {-4,3,-12,5,4,0,squash=.8,cheek=3},
    {-4,4,-14,4,4,0,squash=.7,cheek=3},{-2,1,-5,5,-2,0,squash=.9,cheek=3},
    {4,0,1,5,-10,6,squash=.85,bank=1.12,cheek=3},
    {3,0,-5,8,-6,5,squash=.9,bank=1.06,cheek=4},
    {1,2,-10,12,3,0,squash=.9,shut=true},{0,-1,-7,13,1,0,cheek=6},rest,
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
