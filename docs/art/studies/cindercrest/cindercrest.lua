-- Cindercrest • fresh lava shelves. Ground (52,70). Host owns the leap arc.
local palette=require("palette")
for _,sw in ipairs({
  {"jet","#211f32"},{"coal","#323049"},{"ash","#4e5071"},{"lilac","#8183af"},
  {"pearl","#cfcae3"},{"wine","#8d3144"},{"rust","#db482e"},{"papaya","#ff8238"},
  {"yolk","#ffbf56"},{"milk","#fff4bb"},{"jade","#1a7f88"},{"mint","#53efc2"}
}) do palette[#palette+1]=sw end
local s=px.sprite{w=104,h=80,palette=palette}
local c
local ink="outline"
local function r(n) return math.floor(n+.5) end
local function e(col,x,y,w,h) c:ellipse(r(x),r(y),w,h,col,true) end
local function l(col,...) local a,t={...},{}
  for i=1,#a,2 do t[#t+1]={r(a[i]),r(a[i+1])} end
  c:path(t,col)
end
local function p(col,...) local a,t={...},{}
  for i=1,#a,2 do t[#t+1]={r(a[i]),r(a[i+1])} end
  c:poly(t,col)
end
-- Raised, banded tail. The tip uncurls after the base.
local function tail(x,y,bend,tip)
  local samples={
    {0,0,6},{-7,1,6},{-13,1,5},{-18,-1+bend*.2,5},
    {-22,-5+bend*.4,4},{-24,-10+bend*.6,4},{-24,-15+bend*.8,3},
    {-22,-19+bend,3},{-18,-21+bend,3},{-14,-21+bend+tip*.4,2},
    {-11,-19+bend+tip*.7,2},{-11,-16+bend+tip,2},{-13,-15+bend+tip,1}
  }
  for pass=1,2 do
    for i=1,#samples-1 do
      local a,b=samples[i],samples[i+1]
      for j=0,4 do
        local u=j/5
        local xx,yy=x+a[1]*(1-u)+b[1]*u,y+a[2]*(1-u)+b[2]*u
        local rad=r(a[3]*(1-u)+b[3]*u)
        local band=(i==3 or i==6 or i==9 or i>=11)
        if pass==1 then e(ink,xx,yy,rad+1,rad+1)
        else
          e(band and "rust" or "jet",xx,yy,rad,rad)
          e(band and "papaya" or "coal",xx-1,yy-1,rad-1,rad-1)
          e(band and "yolk" or "ash",xx-1,yy-2,math.max(1,rad-2),math.max(1,rad-2))
          if j==3 then e(band and "milk" or "lilac",xx-1,yy-rad+1,1,1) end
        end
      end
    end
  end
end
local function leg(x,y,fx,fy,front,far,wide)
  local elbow=r((x+fx)/2)+(front and -5 or 5)
  local ey=math.min(fy-3,y+3)
  local size=front and 3 or 4
  for pass=1,2 do
    local rim=pass==1 and 1 or 0
    local col=pass==1 and ink or far and "jet" or "coal"
    for j=0,10 do
      local t=j/10
      e(col,x+t*(elbow-x),y+t*(ey-y),size+rim,size+rim)
      e(col,elbow+t*(fx-elbow),ey+t*(fy-ey),2+rim,2+rim)
    end
  end
  if not far then
    e("ash",x-1,y-1,size-1,size-1)
    l("lilac",x-2,y-size+1,x,y-size+1)
    e("papaya",elbow,ey-1,1,1)
    l("ash",elbow-1,ey+2,fx-1,fy-1)
  end
  for i=-1,1 do
    local tx,ty=fx+3+3*i,fy+2
    if wide then tx,ty=fx+6-math.abs(i)*2,fy+5*i end
    l(ink,fx,fy,tx,ty)
    e(ink,tx,ty,2,2)
    e(far and "wine" or "papaya",tx,ty,1,1)
    if not far then l("yolk",tx-1,ty-1,tx,ty-1) end
  end
end
local function eye(x,y,shut)
  e(ink,x,y,6,7)
  if shut then l("lilac",x-4,y,x-1,y+2,x+4,y-1) return end
  e("jade",x,y,5,6)
  e("mint",x,y+1,5,4)
  l("milk",x-3,y+3,x,y+5,x+3,y+3)
  e(ink,x+1,y,2,5)
  e("milk",x-2,y-3,2,2)
  l("rune_l",x+2,y+2,x+3,y+2)
end
local function head(x,y,fan,shut,bark)
  -- A folded blaze under the jaw opens into a ribbed semicircle.
  local h=7+r(fan*.5)
  local cy=y+13+fan-h
  local w=5+r(fan*.6)
  e(ink,x+3,cy,w+1,h+1)
  e("wine",x+3,cy,w,h)
  e("rust",x+3,cy,w-1,h-2)
  e("papaya",x+3,cy,w-2,h-4)
  for i=-2,2 do
    local tx=x+3+i*w*.4
    local ty=cy+(h-2)*(1-.1*i*i)
    l("yolk",x+3,y+4,tx,ty)
    if fan>2 then e("milk",tx,ty,1,1) end
  end
  e(ink,x-1,y-1,12,10)
  e(ink,x+7,y,9,7)
  e("jet",x-1,y-1,11,9)
  e("coal",x-2,y-3,10,7)
  e("coal",x+7,y,8,6)
  p("ash",x-11,y-3,x-8,y-8,x-3,y-10,x+4,y-9,x+12,y-5,x+13,y-3,x+1,y-3,x-7,y+1)
  l("lilac",x-10,y-5,x-7,y-8,x-3,y-10,x+3,y-9)
  l("pearl",x-6,y-8,x-3,y-9)
  l("papaya",x-10,y+1,x-5,y-2,x,y-1)
  e("yolk",x-8,y+3,1,1)
  e("papaya",x-5,y+4,1,1)
  l("yolk",x+9,y-4,x+12,y-3)
  l(ink,x+11,y-1,x+12,y-1)
  p("papaya",x-3,y+3,x+10,y+4,x+15,y+1,x+13,y+4,x+7,y+6,x+2,y+6)
  l("milk",x+3,y+5,x+9,y+5)
  l(ink,x-3,y+2,x+1,y+4,x+10,y+4,x+15,y+1)
  if bark then
    p(ink,x,y+3,x+16,y+1,x+14,y+8,x+4,y+7)
    p("wine",x+4,y+4,x+15,y+3,x+13,y+7)
    l("papaya",x+4,y+6,x+12,y+7,x+14,y+6)
    l("milk",x+12,y+3,x+12,y+4)
  end
  eye(x+1,y-2,shut)
end
local function pose(k)
  local x,y=52+(k.x or 0),55+(k.y or 0)
  local hx,hy=x+13+(k.neck or 0),y-6+(k.nod or 0)
  local function limb(front,far)
    local f=k[(front and "fore" or "hind")..(far and "Far" or "")] or {0,0}
    leg(x+(front and 5 or -10),y+1,52+(front and 12 or -14)+(far and 4 or -2)+f[1],65-f[2],front,far,front and k.wide)
  end
  tail(x-11,y+1,k.bend or 0,k.tip or 0)
  limb(false,true)
  limb(true,true)
  e(ink,x-2,y,17,9)
  e("jet",x-2,y,16,8)
  e("coal",x-4,y-2,14,6)
  e("ash",x-5,y-4,11,4)
  l("lilac",x-16,y-5,x-11,y-7,x-4,y-8,x+2,y-7)
  l("pearl",x-11,y-7,x-8,y-7)
  l("wine",x-7,y+6,x+2,y+7,x+9,y+5)
  l("papaya",x-3,y+6,x+3,y+6,x+7,y+4)
  for i=-2,1 do
    local xx=x+i*6
    e("rust",xx,y-4,2,2)
    e("yolk",xx-1,y-5,1,1)
    e("lilac",xx+2,y,1,1)
  end
  limb(false,false)
  head(hx,hy,k.fan or 0,k.shut,k.bark)
  limb(true,false)
end
-- Pivot over planted front pads, tail passes behind forehead.
local function pivot()
  tail(60,50,-4,-1)
  for _,side in ipairs({-1,1}) do
    leg(52+side*7,53,49+side*17,65,false,true)
  end
  e(ink,52,54,15,12)
  e("coal",52,54,14,11)
  e("rust",52,55,8,9)
  e("papaya",52,55,7,7)
  l("yolk",49,56,52,61,55,56)
  e(ink,52,46,16,11)
  e("coal",52,46,15,10)
  e("ash",50,42,12,6)
  l("lilac",43,39,48,37,55,37)
  for _,side in ipairs({-1,1}) do
    eye(52+side*9,45)
    leg(52+side*8,57,49+side*9,65,true,false)
    l(ink,52+side*2,49,52+side*3,49)
  end
  l("yolk",44,52,50,54,54,54,60,52)
end
-- Each diagonal supports four host steps at 4 px/pose.
local function gait(fast)
  local steps={{6,0},{2,0},{-2,0},{-6,0},{-9,2},{-5,5},{1,5},{6,2}}
  local keys={}
  for i=1,8 do
    local j=(i+3)%8+1
    local wave=({0,2,3,2,0,-2,-3,-2})[i]
    local stride=({1,0,-1,0})[(i-1)%4+1]
    if fast then
      steps[5]={-11,4}
      steps[6]={-6,7}
      steps[7]={3,7}
      steps[8]={9,4}
    end
    keys[i]={fore=steps[i],hindFar=steps[i],hind=steps[j],foreFar=steps[j],
      bend=wave*(fast and 2 or 1),tip=-stride*2,
      y=stride*(fast and 2 or 1),neck=fast and 3 or 0,nod=(fast and 3 or 0)-stride}
  end
  return keys
end
local clips={
  {"idle",150,{
    {},{nod=-1,tip=1,fan=1},{y=-1,nod=-1,bend=-1,fan=2},
    {y=-1,tip=-1,bend=-2,fan=1},{bend=-2,tip=-2},
    {nod=1,shut=true,bend=-1,tip=-1},{y=1,bend=1},{bend=1,tip=1}
  }},
  {"patrol",100,gait(false)},
  {"turn",100,{
    {y=1,nod=1},{neck=-5,bend=-3,fore={-6,5},hindFar={4,3}},
    {pivot=true},{neck=-6,bend=4,foreFar={-4,5},hind={5,4}},
    {y=-1,nod=-1,bend=3,tip=-2},{}
  }},
  {"pursuit",50,gait(true)},
  {"hurt",50,{
    {neck=-2,shut=true,tip=2},{x=-4,y=-3,shut=true,nod=-2,bend=5,fore={1,5}},
    {x=-5,y=-2,nod=-3,bend=3,tip=2,shut=true,fore={-1,4}},
    {x=-3,y=2,tip=3,bend=-4},{y=1,bend=-2,tip=-1}
  }},
  {"defeat",100,{
    {x=-3,y=-2,bark=true,nod=-3,fore={2,4}},
    {x=-4,y=-5,nod=-2,bend=6,fore={5,9},foreFar={4,7},hind={-4,4}},
    {x=-3,y=-1,nod=2,bend=-2,fore={6,5},foreFar={6,4},hind={-5,2}},
    {y=4,nod=2,bend=-7,fore={9,0},hind={-6,0}},
    {y=2,nod=2,bend=-2,tip=1,fore={8,1},hind={-6,0}},
    {y=4,nod=2,bend=5,fore={9,0},hind={-6,0}},
    {y=4,nod=2,bend=8,tip=1,fore={9,0},hind={-6,0}},
    {y=4,nod=2,bend=8,tip=3,fore={9,0},hind={-6,0}}
  }},
  -- Frill Pounce. Bright tell over the planted hind feet. At contact
  -- the leading pad reaches 36 px ahead plus 26 px of host travel.
  {"attack",100,{
    {y=1,nod=-2,fan=2,bend=1},
    {x=-1,y=1,nod=-5,fan=5,bend=3,fore={1,5}},
    {x=-2,y=2,nod=-8,fan=9,bend=1,wide=true,fore={6,11},foreFar={5,7}},
    {x=-3,y=3,nod=-9,fan=11,bend=-3,wide=true,fore={7,12},foreFar={7,9}},
    {x=-4,y=4,nod=-10,fan=12,bend=-6,wide=true,fore={8,13},foreFar={7,10}},
    {y=1,nod=-6,neck=2,fan=11,bend=-6,wide=true,fore={12,13},foreFar={8,11},hind={-4,0}},
    {neck=4,nod=-3,fan=7,bend=2,bark=true,wide=true,fore={16,12},foreFar={10,9},hind={-10,6},hindFar={-8,5}},
    {neck=5,nod=1,fan=3,bend=6,bark=true,wide=true,fore={18,7},foreFar={11,11},hind={-9,7},hindFar={-8,5}},
    {y=2,neck=3,nod=1,bend=-1,fore={12,0},foreFar={8,0},hind={-5,4},hindFar={-2,5}},
    {y=4,nod=1,shut=true,bend=-6,fore={9,0},foreFar={5,0},hind={-3,0}},
    {y=2,nod=1,bend=-3,tip=-2,fore={4,3}},
    {y=-1,nod=1,bend=1,tip=-1}
  }}
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,keys=table.unpack(clip)
  for _,dir in ipairs({"right","left"}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      c=s:cel("Cindercrest",frame)
      if name=="defeat" then k.shut=true end
      if k.pivot then pivot() else pose(k) end
      if (dir=="left") ~= (name=="turn" and i>3) then
        c:map(function(x,y) return c:get(103-x,y) or false end)
      end
      s:duration(frame,ms)
    end
    s:tag(name.."_"..dir,first,frame)
  end
end
return s
