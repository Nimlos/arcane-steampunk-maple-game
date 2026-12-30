-- Strandrunner, N10 shell line study. Ground (52,72), charge ends 34 px
-- ahead of the anchor. Host supplies all travel.
local palette=require("palette")
for _,sw in ipairs({
  {"ink","#251a32"},{"cord","#622139"},{"bark","#973137"},{"russet","#d34929"},
  {"copper","#f47832"},{"fire","#ffb33f"},{"rim","#ffe394"},
  {"berry","#c84f58"},{"rose","#ff9581"},{"toast","#c58465"},{"fluff","#ffce8d"},
  {"honey","#ffefbf"},{"pearl","#fffef4"},{"foam","#c9f3ea"},{"surf","#86c1cb"},
  {"blue","#627aa1"},{"deep","#383957"},{"gold","#ffa923"},
}) do palette[#palette+1]=sw end
local s=px.sprite{w=104,h=82,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,face,k)
  local dx,dy=k.dx or 0,k.dy or 0
  local span=k.span or 1
  local function X(x) return 52+face*round(x*span) end
  local function Y(y) return 56+round(y) end
  local function pts(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]={X(a[i]),Y(a[i+1])} end
    return b
  end
  local function p(col,...) c:poly(pts(...),col) end
  local function l(col,...) c:path(pts(...),col) end
  local function e(col,x,y,w,h)
    c:ellipse(X(x),Y(y),math.max(1,round(w*span)),h,col,true)
  end

  -- A soft keel of light fur under the tail sweeps through the tide.
  local function tail()
    local x,y=dx-14,dy+2
    for i=1,30 do
      local t=i/30
      local u=dx-14-i
      local v=round((1-t)*dy+2+8*math.sin(4*t)+t*(k.tail or 0))
      local w=i<9 and 3 or (i<20 and 2 or 1)
      p("cord",x,y-w,u,v-w,u,v+w,x,y+w)
      l(i>24 and "honey" or "copper",x,y-w,u,v-w)
      l(i>24 and "fluff" or "berry",x,y-w+1,u,v-w+1)
      x,y=u,v
    end
  end
  tail()
  local function foot(front,far,stride,lift)
    local x=front and 8 or -12
    local u,v=x+stride,13-lift
    local h=x+dx
    local joint=(h+u)/2+(front and -2 or 3)
    local bend=8+dy*.5-lift*.45
    p(far and "ink" or "cord",h-4,2+dy,joint-3,bend,u-2,v+1,u+2,v,
      joint+2,bend,h+4,2+dy)
    if not far then
      e("bark",h,dy+4,front and 4 or 6,4)
      e("russet",h-1,dy+3,front and 3 or 5,4)
      l("copper",h-3,dy+3,h-2,dy+5,h,dy+6)
      l("bark",joint,bend,u,v)
    end
    p(far and "cord" or "berry",u-2,v+1,u-2,v-1,u+2,v-1,u+4,v+1)
    l(far and "bark" or "rose",u,v-1,u+2,v-1,u+3,v)
    l(far and "berry" or "fluff",u+2,v,u+2,v+1)
  end
  local a,b=k.a or {0,0},k.b or {3,0}
  foot(false,true,b[1],b[2])
  foot(true,true,a[1],a[2])

  local x,y=dx-4,dy
  e("cord",x,y,17,11)
  e("bark",x-1,y-2,16,10)
  e("russet",x-2,y-3,15,9)
  p("copper",x-17,y-5,x-13,y-10,x-8,y-12,x+2,y-12,x+7,y-9,
    x-3,y-6,x-1,y-9,x-10,y-5,x-7,y-8)
  l("fire",x-14,y-8,x-9,y-11,x-3,y-12,x+1,y-12)
  l("rim",x-10,y-10,x-7,y-11)
  p("toast",x-6,y+6,x+2,y+7,x+12,y+4,x+11,y+9,x+5,y+11,x-3,y+10)
  l("fluff",x,y+8,x+6,y+8,x+10,y+6)
  foot(false,false,a[1],a[2])
  foot(true,false,b[1],b[2])

  -- Near ear, cheek and tapering shovel muzzle.
  x,y=dx+9+(k.neck or 0),dy-3+(k.nod or 0)
  if not k.front then
    e("cord",x,y,11,11)
    e("russet",x,y-1,11,10)
    p("copper",x-10,y-4,x-5,y-11,x-10,y-13,x-2,y-13,x+2,y-11,
      x+7,y-10,x+10,y-6,x+2,y-7,x-2,y-4,x-1,y-7)
    l("fire",x-8,y-12,x-2,y-12,x+1,y-10,x+5,y-10)
    p("bark",x+5,y-6,x+11,y-1,x+18,y+3,x+18,y+8,x+3,y+10)
    p("toast",x-8,y+3,x+1,y+1,x+14,y+3,x+18,y+7,x+5,y+10,x-5,y+9,x-11,y+6)
    p("fluff",x-10,y+3,x-4,y,x+1,y+2,x+8,y+1,x+14,y+4,x+4,y+9,
      x-3,y+8,x-8,y+6,x-4,y+5)
    l("honey",x-7,y+3,x-3,y+2,x+1,y+4,x+6,y+3)
    l("cord",x+3,y+6,x+5,y+7,x+11,y+6)
    e("ink",x+15,y+4,3,2)
    l("rose",x+14,y+3,x+16,y+3)

    local u,v=x-7-(k.ear or 0),y-6+(k.ear or 0)
    e("cord",u,v,6,6)
    e("copper",u,v-1,5,5)
    e("bark",u+1,v,4,4)
    e("berry",u,v,3,3)
    l("rose",u-2,v,u-2,v+1,u,v+2)
    l("rim",u-4,v-4,u-2,v-6,u+1,v-6)
    p("russet",u+1,v+2,x-3,y-2,x-6,y+1,x-10,y+1)

    u,v=x+4,y-2
    if k.shut then
      l("ink",u-3,v+1,u,v-1,u+3,v+1)
    else
      e("honey",u,v+1,4,4)
      e("ink",u,v,4,4)
      l("gold",u-2,v+2,u,v+3,u+2,v+2)
      l("pearl",u-2,v-2,u-1,v-2,u-1,v-1)
      if k.brace then
        p("bark",u-5,v-6,u+5,v-4,u+4,v-1)
        l("fire",u-4,v-6,u+4,v-4)
      end
    end

  end

  -- Overlapping fluted valves nest on the flattened nose.
  local function shell(cx,cy)
    p("deep",cx-2,cy+4,cx-7,cy-3,cx-7,cy-7,cx-4,cy-9,cx,cy-9,
      cx+2,cy-10,cx+6,cy-8,cx+7,cy-4,cx+6,cy+1,cx+2,cy+5)
    p("surf",cx-2,cy+3,cx-6,cy-4,cx-6,cy-7,cx-3,cy-8,cx+2,cy-9,
      cx+5,cy-7,cx+6,cy-4,cx+5,cy,cx+2,cy+3)
    p("foam",cx-2,cy+2,cx-6,cy-5,cx-5,cy-7,cx+2,cy-9,
      cx+5,cy-6,cx+4,cy-2,cx+1,cy+2)
    for i=-1,1 do
      local r=cx+i*4
      l("surf",r+1,cy-6,cx+i+1,cy+1)
      l("pearl",r,cy-7,r,cy-5,cx+i,cy)
      l("honey",r-2,cy-7,r,cy-8,r+1,cy-7)
    end
    l("blue",cx-2,cy+2,cx+1,cy+3,cx+4,cy+1)
    l("pearl",cx-4,cy-7,cx-2,cy-8,cx+1,cy-8)
  end
  local sx,sy=x+18,y+7
  if k.front then
    for _,side in ipairs({-1,1}) do
      e("cord",side*12,-8,6,6)
      e("rose",side*12,-9,4,4)
    end
    e("russet",0,-2,16,11)
    e("fluff",0,3,14,7)
    for _,side in ipairs({-1,1}) do
      e("ink",side*9,-3,4,4)
      e("pearl",side*9-1,-5,1,1)
      l("gold",side*9-1,0,side*9+1,0)
    end
    sx,sy=0,9
  end
  shell(sx,sy)
  if k.spill then
    local a,b,u,v=table.unpack(({
      {3,-6,9,-14},{5,-4,14,-10},{7,-1,15,-3},{7,0,15,0},
    })[k.spill])
    shell(sx+a,sy+b)
    shell(sx+u,sy+v)
  else
    shell(sx-1,sy-9+(k.knock or 0))
    shell(sx-2+(k.lean or 0),sy-18+2*(k.knock or 0))
  end

  if not k.front then
    e("ink",x+10,y+3,2,1)
    l("rose",x+9,y+2,x+10,y+2)
  end
  c:outline("ink")
  local whisk=k.whisk or 0
  if whisk<1 and not k.front then
    for j=-1,1 do
      local length=1-whisk
      local tip=x+9+round(27*length)
      local lift=j*9*length+(k.sniff or 0)
      l("deep",x+20-11*whisk,y+5+lift*.5,tip,y+5+lift)
      l("honey",x+7,y+5,x+13-4*whisk,y+5+j*3,tip,y+4+lift)
    end
  end
end

-- Patrol plants opposite pairs. Each planted paw backs up four pixels
-- from one exposure to the next, cancelling the host's horizontal step.
local walk={{6,0},{2,0},{-2,0},{-6,0},{-7,1},{-3,3},{1,4},{5,2}}
local chase={{7,0},{1,0},{-5,0},{-9,1},{-6,4},{-1,5},{5,4},{9,2}}
local function gait(paws,run)
  local keys={}
  for i=1,8 do
    local j=(i-1)%4+1
    keys[i]={
      a=paws[i],b=paws[(i+3)%8+1],
      dy=run and ({0,2,0,-2})[j] or ({0,1,0,-1})[j],
      nod=({0,0,-1,0})[j],ear=run and 2 or 0,brace=run,
      tail=({0,-2,-5,-6,-5,-3,-1,1})[i]-(run and 4 or 0),
      lean=({0,1,0,-1})[j],sniff=({0,-2,-1,2})[j],
    }
  end
  return keys
end
local clips={
  {"idle",150,{
    {},{nod=-1,tail=-3,sniff=-2},{dy=-1,nod=-1,tail=-6,lean=-1},
    {dy=-1,tail=-7,sniff=2},{tail=-5,ear=1,sniff=-1},
    {dy=1,tail=-3,shut=true,ear=2,knock=1},
    {nod=-1,tail=-1,ear=1,sniff=-2},{tail=1,lean=1},
  }},
  {"patrol",100,gait(walk,false)},
  {"turn",100,{
    {},{span=.83,tail=-5,dy=-1,b={0,3},lean=2},
    {span=.57,tail=-10,front=true,dy=1,a={2,0},b={-2,1}},
    {span=.57,tail=-7,front=true,dy=1,a={2,1},b={-2,0}},
    {span=.82,tail=-4,dy=-1,a={-2,2},lean=-2},{tail=-1},
  }},
  {"pursuit",50,gait(chase,true)},
  {"hurt",50,{
    {dx=-2,dy=-1,shut=true,ear=1,tail=-4,knock=-1},
    {dx=-4,dy=-3,shut=true,ear=2,tail=-12,nod=-1,lean=4,b={-1,4}},
    {dx=-3,dy=-2,shut=true,ear=2,tail=-14,lean=3,b={-1,2}},
    {dx=-2,dy=2,tail=-8,lean=-2,knock=1,ear=1},{tail=-3},
  }},
  {"defeat",100,{
    {dx=-2,dy=-2,tail=-5,ear=1,lean=2,b={0,3}},
    {dx=-4,dy=-3,tail=-12,lean=4,knock=-1,b={-1,6}},
    {dx=-3,dy=-1,tail=-15,lean=5,b={-2,4}},
    {dx=-2,dy=3,nod=2,tail=-9,ear=2,spill=1},
    {dy=2,nod=1,tail=-6,ear=1,spill=2},
    {dy=3,nod=2,tail=-1,ear=2,spill=3},
    {dy=3,nod=2,tail=1,ear=2,spill=4},
    {dy=3,nod=2,tail=1,ear=2,spill=4},
  }},
  -- Shell Charge. Cock back, tuck whiskers and lock shell hinges,
  -- then hold the prow upright through impact at 700 ms.
  {"attack",100,{
    {nod=-1,tail=-2,sniff=-3},
    {dx=-1,dy=-1,nod=-1,tail=-4,lean=-2,whisk=.18},
    {dx=-2,dy=1,tail=-7,ear=1,whisk=.4,brace=true},
    {dx=-3,dy=2,tail=-11,ear=2,whisk=.72,brace=true,knock=1},
    {dx=-4,dy=3,tail=-14,ear=3,whisk=1,brace=true,lean=2},
    {dx=-2,dy=2,tail=-15,ear=3,whisk=1,brace=true,lean=2,a={-6,0},b={4,2}},
    {dy=1,tail=-12,ear=3,whisk=1,brace=true,lean=2,a={-9,2},b={6,0}},
    {dy=2,tail=-8,ear=3,whisk=1,brace=true,lean=2,a={2,0},b={-6,0}},
    {dx=-1,dy=3,tail=-5,ear=2,whisk=1,brace=true,knock=1,a={6,0},b={-8,2}},
    {dx=-2,dy=1,tail=-2,ear=1,whisk=.75,shut=true,lean=3,a={2,0},b={-1,3}},
    {dy=-1,nod=-1,tail=1,whisk=.28,lean=-1},{sniff=2},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      if name=="defeat" then k.shut,k.whisk=true,1 end
      frame=frame+1
      draw(s:cel("shrew",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
