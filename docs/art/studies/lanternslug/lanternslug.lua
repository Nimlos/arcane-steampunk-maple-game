-- Lanternslug, Dripping trunks. The foot stays on y69 as each
-- contraction runs to the front of the skirt. The host moves (52,70).
local palette=require("palette")
for _,sw in ipairs({
  {"depth","#23204c"},{"dusk","#492566"},{"plum","#77388b"},
  {"berry","#b34e9a"},{"peony","#eb7caf"},{"dew","#ffc9ca"},
  {"deep","#154164"},{"lagoon","#17677f"},{"jade","#1fa39e"},
  {"tide","#59dbc2"},{"froth","#b6ffda"},{"ember","#c65a49"},
  {"honey","#ffab37"},{"lemon","#ffeb55"},{"flare","#fffec1"}
}) do palette[#palette+1]=sw end
local s=px.sprite{w=104,h=80,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,dir,k)
  local function X(x) return 52+dir*round(x) end
  local function Y(y) return 70-round(y) end
  local function pts(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]={X(a[i]),Y(a[i+1])} end
    return b
  end
  local function p(col,...) c:poly(pts(...),col) end
  local function l(col,...) c:path(pts(...),col) end
  local function e(col,x,y,w,h) c:ellipse(X(x),Y(y),w,h or w,col,true) end
  local wave,hx,hy,tilt,fold=k[1],k[2],k[3],k[4],k[5] or 0
  local front,tail=k.front or hx+9,k.tail or -23
  local function crest(x)
    return math.sin(x*.39-wave*math.pi/4)
  end

  -- A single broad muscle, with a turquoise ribbon around its edge.
  for x=tail,front do
    local rim=math.min(1,(x-tail+1)/7,(front-x+1)/4)
    local rise=crest(x)*(k.surge or 1)
    local h=round((7+rise)*rim)
    local bottom=2+round(math.max(0,rise-1)+(1-rim)*2)
    h=math.max(h,bottom+1)
    l("deep",x,bottom,x,h)
    l("jade",x,bottom+1,x,h)
    if rim>.65 then
      l("tide",x,math.max(bottom+1,h-2),x,h)
      if rise>.2 then l("froth",x,h,x,h) end
    end
  end
  local a,b=hx,hy
  local t=tail
  p("depth",t+2,5,t+7,9,a-11,b+4,a+5,b+1,front-1,5,a-2,4,a-13,6,t+9,5)
  p("lagoon",t+4,6,t+10,9,a-9,b-2,a+5,b,a+5,6,a-8,5,a-13,7,t+11,6)
  l("tide",t+2,5,t+7,9,t+10,10)
  -- Far stalk leads the gaze. The second stalk bends back into the mantle.
  local function stalk(side)
    if fold>=1 then return end
    local x=a+side*4
    local u=a+side*(7+(k.spread or 0))+tilt
    local v=b+(side==1 and 14 or 17)+(k.lag or 0)*side
    u=u+(a-u-2)*fold
    v=v-(v-b+1)*fold
    local m=(x+u)/2-side*1.5
    local n=(v+b)/2+1
    for i=0,2 do
      local radius=3-i
      local col=({"depth","jade","tide"})[i+1]
      local j=i==2 and -1 or 0
      p(col,x-radius+j,b-1,m-radius+j,n,u-radius+j,v,u+radius+j,v,
        m+radius+j,n,x+radius+j,b-1)
    end
    local r=side==1 and 5 or 6
    e("depth",u,v,r)
    e("honey",u,v,r-1)
    e("lemon",u,v+1,r-2)
    e("flare",u-2,v+2,2,1)
    if k.shut then
      l("depth",u-2,v,u,v-1,u+3,v)
    else
      e("outline",u+1,v,2,3)
      e("flare",u,v+2,1)
      l("honey",u+2,v-2,u+2,v-2)
    end
  end
  stalk(1)
  stalk(-1)
  if fold<1 then
    e("deep",a,b-3,8,7)
    e("jade",a+1,b-2,7,6)
    e("tide",a+2,b-1,6,4)
    l("froth",a+4,b+2,a+6,b+1)
    l("depth",a+1,b-2,a+3,b-3,a+5,b-3,a+7,b-2)
    l("peony",a-2,b-1,a,b-1)
  end

  -- The cascading mantle folds shut over both eyes during Ribbon Slide.
  local height=b+5+round(fold*2)
  local width=a-t-2+round(fold*14)
  local function mantle(...)
    local coords={...}
    for i=1,#coords,2 do
      coords[i]=t+2+coords[i]*width/36
      coords[i+1]=6+(coords[i+1]-6)*(height-6)/17
    end
    return table.unpack(coords)
  end
  p("depth",mantle(0,6,6,12,10,14,15,20,21,23,29,23,33,21,36,17,33,13,32,8,28,5,21,7,16,5,10,7,5,6))
  p("plum",mantle(2,7,7,12,11,14,16,20,22,23,29,22,33,20,35,17,31,13,29,8,24,10,16,7,10,9))
  p("berry",mantle(5,9,13,15,17,20,23,23,29,22,32,20,25,19,21,15,18,16,13,13))
  p("dusk",mantle(10,9,16,11,20,10,25,13,29,16,26,10,29,8,23,9,17,6))
  l("peony",mantle(11,14,16,20,22,23,28,23,31,22))
  l("dew",mantle(17,20,21,22,24,22))
  l("berry",mantle(1,7,7,12,10,13))
  l("peony",mantle(34,18,32,17,29,11,30,9,28,7))
  l("berry",mantle(11,9,16,7,21,9,25,8))
  for _,spot in ipairs({{8,10,1},{14,12,2},{19,16,1},{24,16,3},{27,20,1},{21,11,1}}) do
    local x,y=mantle(spot[1],spot[2])
    local r=spot[3]
    if height<17 then r=math.max(1,r-1) end
    e("ember",x,y,r)
    e(k.dim and "berry" or "honey",x,y+.5,r)
    if not k.dim then
      e("lemon",x,y+1,r-1)
      l("flare",x-1,y+1,x,y+1)
    end
  end
  c:outline("outline")
end
-- Ripple phase, head x and height, stalk lean, fraction tucked.
-- Loose eye tips lag changes of course. The tail catches up on the
-- compression half of each stride and stays behind as the face advances.
local clips={
  {"idle",150,{
    {0,10,18,0},{1,10,19,1,lag=-1},{2,11,20,2,lag=-1},
    {3,11,20,3},{4,11,19,2,lag=1},{5,10,18,0,lag=1},
    {6,9,17,-2,shut=true},{7,9,17,-1},
  }},
  {"patrol",100,{
    {0,12,17,3,tail=-25,surge=2},{1,11,18,4,tail=-23,surge=2},
    {2,9,19,3,tail=-21,surge=2},{3,8,20,1,tail=-19,surge=2},
    {4,8,21,-2,tail=-18,surge=2},{5,10,20,-2,tail=-19,surge=2},
    {6,12,18,0,tail=-22,surge=2},{7,13,17,2,tail=-24,surge=2},
  }},
  {"turn",100,{
    {0,9,17,0},{1,7,18,-4,tail=-20,spread=2},
    {2,3,20,-4,tail=-15,front=14,spread=2},
    {3,3,20,-3,tail=-15,front=14,spread=2},
    {4,7,19,2,tail=-19},{5,10,18,2},
  }},
  {"pursuit",50,{
    {0,16,15,7,tail=-28,surge=3},{1,15,15,8,tail=-26,surge=3},
    {2,13,17,8,tail=-23,surge=3},{3,10,19,7,tail=-19,surge=3},
    {4,8,21,4,tail=-17,surge=3},{5,9,20,2,tail=-18,surge=3},
    {6,12,18,3,tail=-22,surge=3},{7,15,16,5,tail=-26,surge=3},
  }},
  {"hurt",50,{
    {1,6,16,5,shut=true},{2,2,18,-3,shut=true,spread=3},
    {3,1,21,-7,shut=true,spread=2},{4,4,19,-6,shut=true},
    {5,8,17,-2,lag=2},
  }},
  {"defeat",100,{
    {0,6,18,2,shut=true},{1,3,22,-7,shut=true,spread=3},
    {2,5,20,-9,.15,shut=true,lag=-2},{3,5,15,-8,.45,shut=true},
    {4,6,13,-4,.8,shut=true},{5,7,6,0,1,dim=true,tail=-26,front=23},
    {6,5,8,0,1,dim=true,tail=-24,front=21},
    {7,6,6,0,1,dim=true,tail=-25,front=22},
  }},
  -- Both eyes disappear on the fifth beat. The guard keeps the hard
  -- leading edge as the foot uncoils and slides 32 px under host motion.
  {"attack",100,{
    {0,10,19,1,spread=1},{1,7,21,-2,spread=3},
    {2,4,19,-4,.3,tail=-21},{3,3,16,-3,.65,tail=-19,shut=true},
    {4,2,15,0,1,tail=-18,front=17,surge=2},
    {5,3,14,0,1,tail=-20,front=18,surge=3},
    {7,13,12,0,1,tail=-25,front=29,surge=3},
    {9,20,11,0,1,tail=-29,front=35,surge=3},
    {11,18,12,0,1,tail=-27,front=33,surge=2},
    {12,12,14,0,.7,tail=-24,front=27,shut=true},
    {13,9,18,-3,.25,tail=-21,front=22},
    {14,10,20,-1,lag=-1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local start=frame+1
    for i,key in ipairs(poses) do
      frame=frame+1
      draw(s:cel("slug",frame),name=="turn" and i>3 and -dir or dir,key)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),start,frame)
  end
end
return s
