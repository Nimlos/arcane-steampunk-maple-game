-- Sunspot Lantern Moth, N09. A jade and honey pollinator in profile.
-- The host carries the belly (48,55) along the flight path and adds pollen.
local palette = require("palette")
for _,swatch in ipairs({
  {"night","#172441"},{"tide","#184967"},{"lagoon","#157d83"},
  {"jade","#25bc9e"},{"mint","#85f4c9"},{"silk","#faffd6"},
  {"wine","#842746"},{"rust","#d14a2a"},{"flame","#ff8241"},
  {"gold","#ffbf37"},{"honey","#ffe984"},{"wool","#ebac74"},
}) do palette[#palette+1]=swatch end
local s = px.sprite{w=96,h=88,palette=palette}
local function round(x) return math.floor(x+.5) end

-- Near and far wing tips in profile. The wrist leads on the downstroke.
local wings={
  high={-19,-31,3,-32}, push={-24,-24,5,-27},
  open={-30,-11,-6,-17}, low={-31,8,-11,2},
  deep={-22,22,-7,16}, fold={-23,12,-2,10},
  tuck={-24,-4,2,-9}, lift={-22,-21,6,-24},
  shut={-9,-27,1,-29}, peak={-11,-33,6,-34},
  flare={-22,-32,19,-31}, brake={-26,-25,16,-24},
  rest={-25,-8,-14,-12}, fallen={-29,-3,-18,-4},
}
local function draw(c,face,k)
  local scale=k.scale or 1
  local function at(x,y)
    return 48+round(x*scale+(k.x or 0)),48+round(y+k[2])
  end
  local function path(...)
    local a,pts={...},{}
    for i=1,#a,2 do pts[#pts+1]={at(a[i],a[i+1])} end
    return pts
  end
  local function p(col,...) c:poly(path(...),col) end
  local function l(col,...) c:path(path(...),col) end
  local function dot(col,x,y,rx,ry)
    local X,Y=at(x,y)
    c:ellipse(X,Y,math.max(1,round(rx*scale)),ry or rx,col,true)
  end
  local flash=k.flash or 0
  local function wing(far)
    local tip=wings[k[1]]
    local dx,dy=tip[far and 3 or 1],tip[far and 4 or 2]
    local spread=(far and .78 or 1)*(k.spread or 1)
    local function fan(...)
      local a,pts={...},{}
      for i=1,#a,2 do
        local u,t=a[i]*spread,a[i+1]/32
        -- The leading edge bows forward as it meets the air.
        pts[#pts+1]={at((far and 4 or 0)+dx*t+u+10*t*(1-t),-4+dy*t)}
      end
      return pts
    end
    local function pane(col,...) c:poly(fan(...),col) end
    local function vein(col,...) c:path(fan(...),col) end
    local base=far and "night" or "tide"
    local mid=far and "lagoon" or "jade"
    local rim=far and "jade" or "mint"
    -- Scalloped hindwing and long rounded forewing.
    pane("night",1,0,-12,1,-18,6,-17,9,-20,12,-19,16,-11,23,1,16)
    pane(base,-1,2,-11,3,-16,7,-14,10,-18,13,-16,17,-9,21)
    pane(mid,-3,3,-13,6,-15,8,-6,6,-14,11,-16,14,-13,16,-5,13)
    vein("gold",-16,14,-14,13,-13,14)
    vein(rim,-12,8,-10,7,-6,6)
    pane("night",0,0,-9,9,-14,18,-13,23,-9,29,-4,32,5,32,9,29,11,23,10,14,6,6)
    pane(base,-1,1,-8,11,-12,20,-7,27,3,31,8,28,10,21,8,12,4,5)
    pane(mid,0,2,-4,12,-8,17,-11,18,-8,23,-1,27,5,26,9,22,8,14,5,8)
    pane(far and "tide" or "lagoon",-2,4,-6,14,-10,19,-5,17,0,11)
    vein(rim,2,4,7,14,9,21,7,27,4,30)
    vein(rim,-9,21,-4,16,0,6)
    vein(base,1,3,3,13,7,17)
    vein("honey",-10,23,-8,25)
    vein("gold",-6,27,-4,29)
    vein("silk",-2,30,2,30)
    -- Concentric patches lie flat on the wing and foreshorten on edge.
    local X,Y=table.unpack(fan(0,21)[1])
    local function patch(col,r,offset)
      local h=math.max(1,round(math.abs(dy)*r/32))
      c:ellipse(X-(offset or 0),Y-(offset or 0),math.max(1,round(r*spread*scale)),h,col,true)
    end
    patch("night",6+flash)
    patch(flash>=2 and "silk" or "gold",5+flash)
    patch(flash>=2 and "gold" or "rust",4+flash)
    patch("night",3+flash)
    patch(flash>=2 and "honey" or "gold",1+flash)
    if flash>=2 then
      local arm=flash+1
      c:line(X-arm,Y,X+arm,Y,"silk")
      c:line(X,Y-arm,X,Y+arm,"silk")
    elseif math.abs(dy)>14 then patch("silk",1,1) end
  end
  wing(true)
  -- A delayed ripple travels down two rust-coloured swallowtails.
  local pitch=k.pitch or 0
  for j=1,2 do
    local length=j==1 and 21 or 15
    for i=length,0,-1 do
      local t=i/length
      local x=-10-i
      local y=2-pitch*.5+t*((j==1 and 4 or 12)+(k.tail or 0)+
        4*math.sin(5*t-k[3]+j*.7))
      local w=(i>length-2 and 0 or t>.5 and t<.84 and 2 or 1)
      if k.ground then y=math.min(6-w,1+t*(j==2 and 11 or 6)) end
      l("wine",x,y-w,x,y+w+1)
      l("rust",x,y-w,x,y)
      if w>0 then l(t>.62 and "gold" or "flame",x,y-w,x,y-w+1) end
    end
  end
  -- Soft fur breaks into plates of honey-coloured scales towards the tail.
  for i=4,0,-1 do
    local x,y=-3*i,1-pitch*i/6
    local r=i==4 and 3 or i>1 and 4 or 5
    dot("wine",x,y,r+1,r)
    dot("rust",x-1,y-1,r-1,r-1)
    dot("gold",x-2,y-1,r-2,r-2)
    l("honey",x-2,y-r+2,x-3,y)
  end
  local foot=k.foot or 0
  for j=0,2 do
    local x=-4+6*j
    local endY=k.ground and 7 or 10-j
    l("outline",x,3,x-1,6,x+1-foot,endY,x+2-foot,endY)
    l("rust",x,4,x,6)
  end
  wing(false)
  local h=9+(k.neck or 0)
  local b=-2+pitch*.45
  -- The far comb flexes a beat after the head.
  for j=1,2 do
    local x=h+(j==1 and 11 or 14)
    local y=b-(j==1 and 14 or 8)+(k.bend or 0)
    l("night",h+j,b-3,x-5,y+2,x,y)
    p("rust",x-5,y+2,x-3,y-1,x+2,y-2,x,y+1)
    l("gold",x-5,y+2,x-1,y-1,x+2,y-2)
    l("honey",x-3,y,x-3,y-2)
    l("gold",x-1,y-1,x-1,y-3)
  end
  p("wine",h-3,b-6,h-9,b-7,h-8,b-4,h-12,b-3,h-10,b,h-12,b+3,h-8,b+3,h-9,b+6,h-4,b+5,h-2,b+7,h,b+3)
  p("wool",h-3,b-6,h-8,b-7,h-7,b-4,h-11,b-3,h-8,b-1,h-11,b+2,h-7,b+2,h-8,b+5,h-4,b+3,h-3,b+5,h,b+3)
  p("silk",h-4,b-6,h-8,b-7,h-6,b-4,h-10,b-3,h-6,b-2,h-8,b+1,h-4,b,h-3,b+3)
  dot("night",h,b,6,5)
  p("lagoon",h-3,b+2,h-5,b-2,h-3,b-5,h+2,b-5,h+5,b-2,h+2,b-1)
  l("mint",h-4,b-3,h-2,b-5,h+1,b-5)
  l("jade",h-3,b+2,h-1,b+3,h+3,b+3)
  if k.shut then
    l("honey",h-1,b,h+1,b+1,h+4,b)
  else
    dot("wine",h+1,b,3,3)
    dot("gold",h+1,b-1,2,2)
    dot("silk",h,b-2,1)
  end
  c:outline("outline")
  -- Mirror after rasterization so the polygon edges match on both sides.
  if face<0 then
    for y=0,87 do
      for x=0,47 do
        local left,right=c:get(x,y),c:get(95-x,y)
        c:px(x,y,right)
        c:px(95-x,y,left)
      end
    end
  end
end
local keys={
  -- Each pose chooses a wing silhouette, body rise and streamer phase.
  {"idle",150,{
    {"high",0,0},{"push",1,.8,bend=1},{"open",0,1.6,bend=2},
    {"low",-2,2.4,pitch=-1},{"deep",-3,3.2,pitch=-2,foot=1},
    {"fold",-3,4,foot=1},{"tuck",-2,4.8,neck=-1,shut=true},
    {"lift",-1,5.6,bend=-1},
  }},
  {"patrol",100,{
    {"high",0,0,pitch=2},{"push",1,.8,bend=1,pitch=1},
    {"open",0,1.6,bend=1},{"low",-1,2.4},{"deep",-2,3.2},
    {"fold",-2,4,pitch=1},{"tuck",-1,4.8,pitch=2},{"lift",0,5.6,pitch=2},
  }},
  {"turn",100,{
    {"push",0,0},{"high",-1,.8,scale=.84,neck=-1,tail=3},
    {"peak",-2,1.6,scale=.55,neck=-2,tail=7,foot=1},
    {"shut",-2,2.4,scale=.55,neck=-2,tail=8,foot=1},
    {"high",-1,3.2,scale=.82,neck=-1,tail=4},{"push",0,4},
  }},
  {"pursuit",50,{
    {"push",0,0},{"open",1,.8},{"low",0,1.6},{"deep",-1,2.4},
    {"fold",-2,3.2},{"tuck",-2,4},{"lift",-1,4.8},{"high",0,5.6},
  }},
  {"hurt",50,{
    {"tuck",0,1,neck=-3,x=-2,shut=true,bend=3},
    {"shut",-2,2,neck=-4,x=-5,shut=true,pitch=-3,bend=5,spread=.55},
    {"peak",-3,3,neck=-3,x=-4,shut=true,pitch=-2,tail=4,spread=.65},
    {"high",-2,4,neck=-2,x=-2,tail=4},{"push",0,5},
  }},
  -- The host lowers the belly to the floor as the legs curl under.
  {"defeat",100,{
    {"shut",-2,1,neck=-3,pitch=-3},{"peak",-3,2,pitch=-2,tail=2},
    {"high",-2,3,pitch=2,tail=-4},{"push",-1,4,pitch=4,tail=-9},
    {"open",-3,5,pitch=4,tail=-13},{"rest",-2,6,pitch=2,ground=true},
    {"fallen",-2,6.6,pitch=2,ground=true},{"fallen",-2,6.6,pitch=2,ground=true},
  }},
  -- Lantern Flash closes the two wings together before the 700 ms burst.
  {"attack",100,{
    {"high",0,0},{"lift",1,.7,neck=-1,bend=1},{"tuck",2,1.4,neck=-2,bend=2},
    {"fold",2,2.1,neck=-2,spread=.8},{"tuck",1,2.8,neck=-3,spread=.6},
    {"shut",-1,3.5,neck=-3,spread=.58,shut=true},
    {"peak",-3,4.2,neck=-2,flash=1,spread=.8,shut=true},
    {"flare",-2,4.9,neck=1,flash=4,spread=1.13,bend=1},
    {"brake",0,5.6,flash=3,spread=1.1,bend=2},
    {"open",1,6.3,flash=1,bend=3},{"tuck",1,7,bend=1},{"lift",0,7.7},
  }},
}
local frame=0
for _,clip in ipairs(keys) do
  local name,hold,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      if name=="pursuit" then k.pitch,k.neck,k.tail,k.foot,k.bend=4,2,-9,4,2 end
      if name=="patrol" then k.tail,k.foot=-4,2 end
      if name=="defeat" then k.shut,k.bend,k.foot=true,5,4 end
      frame=frame+1
      draw(s:cel("moth",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,hold)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
