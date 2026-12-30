-- Pearlfan, N15 coral nursery. The host moves the sole at (52,80).
local palette=require("palette")
for _,swatch in ipairs({
  {"deep","#28204c"},{"sea","#24526e"},{"surf","#268f9e"},{"reef","#48d6bf"},
  {"foam","#abffe1"},{"wine","#662449"},{"berry","#b42c62"},{"rose","#ee476d"},
  {"peony","#ff8091"},{"shell","#ffb5a1"},{"cream","#fff0bc"},{"amber","#ffac46"},
  {"milk","#fffef8"},{"iris","#ab9eef"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=104,h=90,palette=palette}
local function r(n) return math.floor(n+.5) end
local function draw(c,face,k)
  local x,y=k[1],k[2]
  local wave,fold,drop=k[3],k.fold or 0,k.drop or 0
  local function dot(col,u,v,a,b)
    c:ellipse(52+face*r(u),r(v),a,b or a,col,true)
  end
  local function path(col,...)
    local p,pts={...},{}
    for i=1,#p,2 do pts[#pts+1]={52+face*r(p[i]),r(p[i+1])} end
    c:path(pts,col)
  end

  -- Each comb has a bending spine and paired, fleshy branching barbs.
  local function plume(sx,sy,tx,ty,bow,w,near)
    local dx,dy=tx-sx,ty-sy
    local len=math.max(1,math.sqrt(dx*dx+dy*dy))
    local nx,ny=-dy/len,dx/len
    local function at(t,b)
      local d=(b or 0)+4*bow*t*(1-t)
      return sx+t*dx+nx*d,sy+t*dy+ny*d
    end
    local function stroke(col,off,a,b)
      local u,v=at(a,off)
      for i=1,10 do
        local h,l=at(a+(b-a)*i/10,off)
        path(col,u,v,h,l)
        u,v=h,l
      end
    end
    for i=0,30 do
      local t=i/30
      local u,v=at(t)
      dot("wine",u,v,r(1+w*math.sin(math.pi*t)^.65))
    end
    for i=1,4 do
      local t=.12+.15*i
      for _,side in ipairs({-1,1}) do
        local u,v=at(t)
        local a,b=at(t+.13,side*(w+1))
        dot("wine",a,b,2)
        path("wine",u,v,a,b)
      end
    end
    for i=1,24 do
      local t=i/24
      local u,v=at(t)
      dot(near and "rose" or "berry",u,v,r(w*math.sin(math.pi*t)^.65))
    end
    for i=1,4 do
      local t=.12+.15*i
      for _,side in ipairs({-1,1}) do
        local u,v=at(t)
        local a,b=at(t+.13,side*(w+1))
        local col=side<0 and "peony" or "rose"
        path(col,u,v,a,b)
        dot(col,a,b,1)
        if side<0 then dot(i==4 and "cream" or "shell",a,b-1,0) end
      end
    end
    stroke(near and "peony" or "rose",-1,.15,.96)
    stroke(near and "cream" or "shell",0,.44,1)
    dot("wine",tx,ty,3)
    dot("peony",tx,ty,2)
    dot("cream",tx-1,ty-1,1)
  end
  for i,t in ipairs({{-39,41},{-37,25},{-27,14},{-12,9},{4,11},{18,19},{28,32}}) do
    local sw=math.sin(wave+i*.7)
    local tx=t[1]+sw*2+(k.drag or 0)+6*(k.turn or 0)
    local ty=t[2]+y-47+math.cos(wave+i*.7)*1.5
    tx=tx+(x+6+i*3-tx)*fold
    ty=ty+(y-30+i*3-ty)*fold
    plume(x-11+i*2,y-2,tx,ty+(68-ty)*drop,4-i*.8+sw-6*fold,4,i%2==0)
  end

  -- Spotted mantle, with four gripping lobes along the foot.
  local sole=68+r(drop*4)
  dot("deep",0,sole,17,76-sole)
  dot("sea",-2,sole-1,17,76-sole)
  for side=0,1 do
    local stride,lift=0,0
    if k.step then
      local phase=(k.step-1+side*4)%8+1
      stride=({8,4,0,-4,-8,-5,0,5})[phase]
      lift=({0,0,0,0,0,3,5,3})[phase]
    end
    for _,toe in ipairs({-1,1}) do
      local u,v=toe*(9+drop*6)+stride,73-lift
      dot("deep",u,v,9,5)
      dot(side==0 and "sea" or "surf",u-1,v-1,8,4)
      dot(side==0 and "surf" or "reef",u-2,v-2,5,2)
      dot("amber",u-1,v-1,2,1)
      dot("cream",u-2,v-2,1)
    end
  end
  for i=0,12 do
    local t=i/12
    local u,v=x*t,64+(y-64)*t
    dot("sea",u,v,13,6)
    dot("surf",u-2,v-1,10,5)
    dot("reef",u-6,v-1,5,4)
  end
  for i=0,4 do
    local u,v=i*5-11+x*.38,66-i%2*4
    dot("sea",u,v,2)
    dot(i%2==1 and "foam" or "amber",u-1,v-1,1)
  end

  for i=1,4 do
    local tx=x-35+10*i+math.sin(wave+i)*2
    local ty=y-(14+(i%3)*3)*(1-drop)
    plume(x-7+i*2,y+2,tx,ty,3-i,3,true)
  end
  dot("deep",x,y+2,15,12)
  dot("surf",x,y,14,11)
  dot("reef",x-1,y-2,13,8)
  dot("foam",x-3,y-6,9,3)
  for i=0,2 do
    dot("wine",x-13-i*3,y-4+i*5,6,4)
    dot("rose",x-14-i*3,y-5+i*5,5,3)
    dot("shell",x-16-i*3,y-6+i*5,3,1)
  end
  if k.turn==1 then
    for _,side in ipairs({-1,1}) do
      path("deep",x+side*5,y,x+side*7,y-2,x+side*10,y-2)
      path("deep",x+side*5,y+1,x+side*7,y-1,x+side*10,y-1)
    end
  elseif k.shut then
    path("deep",x-1,y-4,x+5,y-1,x-1,y+1)
    path("deep",x-1,y-3,x+4,y-1,x-1,y+2)
  else
    dot("sea",x+3,y,6,7)
    dot("cream",x+3,y-1,6,6)
    dot("outline",x+4,y-1,5,5)
    dot("amber",x+4,y+1,4,3)
    dot("deep",x+5,y-1,3,4)
    dot("milk",x+3,y-3,1)
    dot("milk",x+6,y,0)
  end
  dot("peony",x-4,y+5,3,1)
  dot("cream",x-5,y+5,1)
  local lip=x+14-(k.turn or 0)*14
  local h=k.gulp or 0
  dot("wine",lip,y+3,4+h,4+h)
  dot("amber",lip,y+2,4+h,3+h)
  dot("cream",lip-1,y-h,2,1)
  dot("wine",lip+2,y+2,1+h,2+h)

  -- The outer two fronds curl into a cradle, then spring apart.
  local cup=k.cup or 0
  if cup>0 then
    plume(x+5,y-6,lip+10*cup,y-21+15*cup,-7,3,true)
    plume(x-4,y+5,lip+10*cup,y+17-7*cup,7,3,true)
  end
  if k.pearl then
    local u,v,a=lip+3+h,y+2,k.pearl
    dot("deep",u,v,a+1)
    dot("iris",u,v,a)
    dot("foam",u-1,v-1,a-1)
    dot("milk",u-1,v-2,a-2)
    dot("cream",u+2,v+2,1)
    path("milk",u-3,v-6,u-3,v)
    path("milk",u-6,v-3,u,v-3)
  end
  c:outline("outline")
end

local function gait(pursuit)
  local keys={}
  for i=1,8 do
    local phase=(i-1)%4+1
    local side=i<=4 and 1 or -1
    keys[i]={(pursuit and 9 or 4)+({0,-1,0,2})[phase],
      47+({1,3,0,-2})[phase]+(pursuit and 2 or 0),
      i*math.pi/4,step=i,drag=side*2-(pursuit and 3 or 0)}
  end
  return keys
end
local clips={
  {"idle",150,{
    {3,47,0},{4,46,.8},{4,45,1.6},{3,45,2.4,gulp=1},
    {2,46,3.2},{1,47,4},{1,48,4.8,shut=true},{2,48,5.6},
  }},
  {"patrol",100,gait(false)},
  {"turn",100,{
    {4,47,0},{2,49,.7,turn=.35},{0,51,1.4,turn=1,shut=true},
    {0,50,2.1,turn=1,shut=true},{2,46,2.8,turn=.35},{4,45,3.5},
  }},
  {"pursuit",50,gait(true)},
  {"hurt",50,{
    {-1,46,1,shut=true,drag=4},{-7,44,2,shut=true,fold=.3},
    {-6,47,3,shut=true,fold=.2},{-3,50,4,drag=-2},{1,49,5},
  }},
  {"defeat",100,{
    {-2,44,1,fold=.2},{-6,43,2,fold=.45},{-9,48,3,fold=.3},
    {-11,57,4,drop=.3},{-10,64,5,drop=.65},{-8,63,5.5,drop=.84},
    {-7,64,6,drop=.95},{-7,64,6.3,drop=1},
  }},
  -- Two gulps, pearl exposed, launch at tick 42. The host takes the
  -- projectile at (+33,-33) on pose 8, leaving just the open siphon.
  {"attack",100,{
    {3,48,0,gulp=1},{2,49,.5,gulp=2,fold=.1,cup=.1},
    {0,47,1,gulp=1,fold=.25,cup=.35,pearl=3},
    {-2,45,1.5,gulp=2,fold=.5,cup=.65,pearl=5},
    {-4,45,2,gulp=3,fold=.74,cup=.9,pearl=6},
    {-6,46,2.5,gulp=3,fold=.88,cup=1,pearl=6},
    {1,45,3,gulp=3,fold=.94,cup=1,pearl=6},
    {11,45,3.5,gulp=3,fold=.44,cup=.25,shut=true},
    {6,47,4,gulp=2,drag=5,shut=true},{0,50,4.5,drag=4},
    {1,49,5,drag=-1},{2,47,5.5},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      if name=="defeat" then k.shut=true end
      draw(s:cel("animal",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
