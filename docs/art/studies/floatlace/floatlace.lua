-- Floatlace study. Side elevation in clear lake blues and warm spring greens.
-- The two floats swell in sequence, vent together and droop while empty.
local palette=require("palette")
for _,sw in ipairs({
  {"mask","#182542"},{"ivy","#164553"},{"pine","#17735d"},{"jade","#26ac66"},
  {"sprout","#94dc4c"},{"lime","#eafa81"},{"amber","#ec8032"},{"honey","#ffcb35"},
  {"cream","#fffad7"},{"sky","#a8e8ec"},{"deep","#223783"},{"blue","#265ecd"},
  {"lake","#108fd7"},{"cyan","#35dce8"},{"foam","#a2fffa"},{"ice","#f3ffff"},
}) do palette[#palette+1]=sw end
local s=px.sprite{w=92,h=86,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,f,k)
  local dx,dy=k[1],k[2]
  local bank=k.bank or 1
  local function X(x) return 46+f*round(dx+x*bank) end
  local function Y(y) return 54+round(dy+y) end
  local function points(...)
    local a,b={...},{}
    for i=1,#a,2 do b[#b+1]={X(a[i]),Y(a[i+1])} end
    return b
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,y,w,h) c:ellipse(X(x),Y(y),math.max(1,round(w*bank)),h,col,true) end
  local function star(x,y)
    for i=0,4 do
      local a=i*math.pi*.4
      local u,v=x+math.sin(a)*5,y-math.cos(a)*5
      local b,d=math.cos(a)*2,math.sin(a)*2
      p("ivy",x,y,u+b,v+d,u,v,u-b,v-d)
      p("sky",x,y,u+b*.75,v+d*.75,u,v,u-b*.75,v-d*.75)
      l("ice",x,y,u,v,u-b*.55,v-d*.55,x,y)
    end
    e("amber",x,y,2,2)
    e("honey",x,y-1,1,1)
    l("cream",x-1,y-1,x,y-1)
  end

  -- Diagonally paired stolons alternate support, each planted for four poses.
  local function root(side,near)
    local step=((k.step or 0)+(near==(side==1) and 0 or 4))%8+1
    local stride=k.step and ({6,2,-2,-6,-9,-5,2,8})[step] or 0
    local rise=k.step and ({0,0,0,0,2,5,6,3})[step] or 0
    local x=side*(near and 15 or 10)+stride-dx
    local y=16-dy-rise
    local u,v=x+side*2-stride*.45,y-(near and 7 or 5)
    local h=side*6
    p("mask",h,1,u,v-3,u+side*3,v,x+side*2,y-2,x+side*6,y-1,x+side*5,y,x-side*2,y,u-side*3,v+2,h,10)
    p(near and "pine" or "ivy",h,3,u,v-2,u+side*2,v,x+side,y-1,x+side*4,y,x-side,y,u-side*2,v+1,h,8)
    if near then
      l("jade",h,6,u,v-2,u+side,v,x,y-2,x+side*3,y-1)
      l("sprout",u-side*3,v-1,u,v-2)
      l("sprout",x+side*3,y-1,x+side*5,y-1)
    end
  end
  root(-1,false) root(1,false)
  e("ivy",-3,2,13,8)
  root(-1,true) root(1,true)

  -- Fiddleheads fold in as the sacs pressurise.
  local function curl(side)
    local t=k.fold or 0
    local a=side*(30-12*t)+(k.wind or 0)
    local b=-14+(k.wave or 0)*side+12*(k.wilt or 0)-5*t
    local function frond(col,d)
      l(col,side*6,1+d,a-side*3,b+11+d,a+side*3,b+8+d,a+side*6,b+4+d,
        a+side*6,b-2+d,a+side*3,b-5+d,a-side,b-5+d,a-side*4,b-2+d,
        a-side*4,b+1+d,a-side,b+3+d,a+side*2,b+1+d,a+side,b-1+d)
    end
    frond("pine",1) frond("jade",0) frond("sprout",-1)
    p("pine",side*11,3,a,b+10,a+side*6,b+9,a,b+14,a+side*3,b+14,side*19,5)
    l("sprout",side*12,2,a,b+11,a+side*5,b+9)
    l("lime",a-side*3,b-4,a-side,b-6,a+side*3,b-6)
  end
  curl(-1) curl(1)

  -- Scan each pear from neck to belly, with a sloshing meniscus and reflected light.
  local function float(side,q)
    local near=side<0
    local swell=q or 0
    local r=(near and 11 or 10)+swell*3
    local h=round((near and 31 or 27)+swell*6)
    local base=-7+(near and 2 or 0)+(k.sag or 0)
    local x=side*(11+swell*2)+(near and -3 or 0)+(k.wind or 0)
    local y=base-h+(near and -3 or 0)+(k.wave or 0)*side
    local neck=x+side*4
    local level=.47-swell*.28
    e("pine",x,base-1,5,6)
    for i=0,h do
      local t=i/h
      local w=round(r*(.2*(1-t)+math.sqrt(1-(2*t-1)^2)*(.48+.75*t)))
      local mid=x+side*4*(1-t)^3
      for j=-w,w do
        local u=j/r
        local water=round(h*level+math.sin(u*3+side+(k.wave or 0))*.95)
        local d=u*.56+t
        local col=d<.2 and "cyan" or d<.54 and "lake" or "blue"
        if i>=water then
          col=d<.36 and "foam" or d<.58 and "cyan" or d<.81 and "lake" or d<1.09 and "blue" or "deep"
          if i==water then col="foam" end
          if t>.77 and u>.1 and u<.73 and w-j<4 then col="lake" end
        end
        if j==-w then col="foam" elseif j==w then col="deep" end
        c:px(X(mid+j),Y(y+i),col)
      end
    end
    local g=x-r*.6
    l("ice",g,y+h*.45,g+1,y+h*.37,g+4,y+h*.26)
    l("ice",g+1,y+h*.45,g+2,y+h*.37)
    e("ice",g-1,y+h*.56,1,1)
    l("cyan",x+2,y+h*.9,x+r*.55,y+h*.81)
    e("foam",x+2,y+h*.69,1,1)
    l("sky",x+5,y+h*.58,x+5,y+h*.6)
    p("pine",neck-2,y+2,neck-6,y-4,neck,y-1,neck+5,y-4,neck+2,y+2)
    star(neck,y-2)
  end
  float(1,k.far) float(-1,k.near)
  -- A dark seed face under a folded lily pad.
  e("mask",4,0,14,10)
  e("ivy",2,4,12,5)
  e("mask",6,0,12,8)
  for _,x in ipairs(k.front and {-7,7} or {4,14}) do
    if k.shut then l("honey",x-2,1,x,2,x+2,1)
    else
      e("amber",x,0,2,4)
      e("honey",x,-1,2,3)
      l("cream",x,-3,x-1,-2,x-1,0)
    end
  end
  for i=-2,2 do
    local x,y=i*10,-8+math.abs(i)*2
    p("ivy",0,-14,x-6,y-3,x-4,y,x-5,y+4,x+2,y,x+5,y-5)
    p("jade",0,-14,x-6,y-4,x-5,y+2,x+1,y-2,x+3,y-5)
    p("sprout",0,-14,x-5,y-5,x-5,y,x-2,y-5)
    l("lime",x-5,y-2,x-4,y-5,0,-14)
  end
  star(k.front and -14 or -9,-7)
  if not k.front then
    l("pine",-12,5,-8,2,-4,2,-2,4,0,4)
    l("sprout",-11,4,-8,2,-6,2)
    l("sky",-7,1,-6,0)
    l("cyan",-3,3,-2,2)
  end
  local u,v=k.front and 0 or k.vent or 20,k.low or 6
  p("ivy",8,5,u,v-3,u,v+3,10,9,7,8)
  l("jade",9,6,u,v-2)
  e("sprout",u,v,3,4)
  e(k.jet and "cyan" or "mask",u+1,v,2,3)
  l("lime",u-2,v-2,u,v-4,u+1,v-4)
  c:outline("outline")
end

local function creep(chase)
  local keys={}
  for i=1,8 do
    local stride=({0,1,0,-1})[(i-1)%4+1]
    local phase=({-1,-2,-1,0,1,2,1,0})[i]
    keys[i]={chase and 2 or 0,chase and (2*stride+1) or stride,step=i-1,
      wind=phase-(chase and 4 or 0),wave=phase,vent=chase and 23 or 20,
      fold=chase and .45 or 0}
  end
  return keys
end
local clips={
  {"idle",150,{
    {0,0},{0,-1,wind=-1},{0,-2,wind=-1,wave=1},{0,-1,wind=-2,wave=2},
    {0,0,wave=1},{0,1,wind=1,shut=true},{0,2,wind=2,wave=-1},{0,1,wave=-1},
  }},
  {"patrol",100,creep(false)},
  {"turn",100,{
    {0,0},{1,2,bank=.88,wind=2},{0,1,bank=.75,wind=3,front=true},
    {0,-1,bank=.75,wind=-3,front=true},{1,-2,bank=.9,wind=-2},{0,0},
  }},
  {"pursuit",50,creep(true)},
  {"hurt",50,{
    {-3,1,wind=4,shut=true},{-5,-2,wind=3,wave=2,shut=true,fold=.55},
    {-4,-3,wind=-2,wave=3,shut=true,fold=.7},{-2,1,wind=-3,wave=1,fold=.35},{0,0,wind=-1},
  }},
  {"defeat",100,{
    {-3,0,shut=true,wind=2},{-4,-3,wind=1,wave=1,shut=true,fold=.5},
    {-2,-2,wind=-2,near=-.3,far=-.2,shut=true},
    {0,3,wind=-3,sag=4,near=-.9,far=-.7,shut=true,wilt=.4},
    {1,6,sag=8,near=-1.6,far=-1.2,shut=true,wilt=.7},
    {0,5,sag=7,near=-1.7,far=-1.5,shut=true,wilt=.6},
    {0,6,sag=9,near=-1.9,far=-1.8,shut=true,wilt=.75},
    {0,6,sag=10,near=-2,far=-2,shut=true,wilt=.8},
  }},
  -- Bladder Vent. The host jet leaves the lip at (±27,-9) for 700–885 ms.
  {"attack",100,{
    {0,-1,wind=1},{-1,0,near=.5,fold=.16,wind=1},{-2,1,near=1,far=.25,fold=.4},
    {-3,2,near=.9,far=.78,fold=.75,wind=1},{-3,3,near=1,far=1,fold=1,low=5},
    {-4,4,near=1.2,far=1.1,fold=1,vent=19,low=5},{-4,4,near=1.25,far=1.25,fold=1,vent=22,low=5},
    {2,3,near=.35,far=.6,fold=.7,wind=-4,vent=24,low=6,jet=true},
    {-1,3,near=-1,far=-.7,fold=.25,wind=-3,vent=27,low=6,jet=true},
    {-2,4,near=-1.4,far=-1.25,wind=1,wilt=.35,shut=true,vent=23},
    {-1,2,near=-1,far=-1,wind=3,wilt=.25},{0,1,near=-.5,far=-.6,wind=1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      draw(s:cel("plant",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,hold)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
