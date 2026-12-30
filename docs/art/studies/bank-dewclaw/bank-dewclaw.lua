-- Bank Dewclaw, N08. Chalk, saffron and hanging water on the gravel bars.
-- 96x76, anchor (48,66). Host provides travel and loose gravel.
local pal=require("palette")
for _,swatch in ipairs({
  {"nut","#6e3440"},{"clay","#b3502c"},{"ochre","#e48628"},{"honey","#ffcb57"},
  {"pearl","#b7adb2"},{"ivory","#f2ddba"},{"chalk","#fff8d8"},{"foam","#ffffff"},
  {"dew","#2c1654"},{"violet","#5c239b"},{"wave","#9f52d9"},
  {"gleam","#e5a5ff"},{"pool","#81d4df"}
}) do pal[#pal+1]=swatch end
local s=px.sprite{w=96,h=76,palette=pal}
local ink="outline"
local function round(x) return math.floor(x+.5) end
local function draw(c,face,k)
  local dx,dy=k[1],k[2]
  local ox,oy,scale
  local function at(x,y,w) ox,oy,scale=x,y,w or 1 end
  local function X(x) return (face==1 and 44 or 51)+face*round(ox+x*scale) end
  local function Y(y) return 50+round(oy+y) end
  local function pts(...)
    local a,t={...},{}
    for i=1,#a,2 do t[#t+1]={X(a[i]),Y(a[i+1])} end
    return t
  end
  local function p(col,...) c:poly(pts(...),col) end
  local function l(col,...) c:path(pts(...),col) end
  local function e(col,x,y,w,h) c:ellipse(X(x),Y(y),w,h,col,true) end
  local function d(col,x,y) c:px(X(x),Y(y),col) end

  -- Alternating tripods. Knees reach out past the foot when folded.
  at(0,0)
  for side=0,1 do
    for j=-1,1 do
      local a=j*10+side*6-3
      local stride=k.step and (k.step+4*((j+side+1)%2))%8 or 0
      local toe=a+j*5+(k.step and ({6,2,-2,-6,-8,-4,2,7})[stride+1] or j*(k.splay or 0))
      local y=14-({0,0,0,0,2,5,4,2})[stride+1]
      local root=a+dx
      local knee=round((toe+root)/2)+j*4+side*2-1
      local h=math.min(y-3,6+round(dy*.6))
      p(side==1 and "nut" or ink,root-2,5+dy,knee-2,h-1,knee+1,h-1,toe,y,knee-1,h+2,root-2,8+dy)
      l(side==1 and "clay" or "nut",root,6+dy,knee,h,toe,y)
      if side==1 then
        p("clay",knee-2,h,knee+1,h,toe,y-1,toe-1,y-2)
        l("ochre",root-1,5+dy,knee-1,h-1,knee-1,h+1,toe-1,y-2)
        d("honey",knee-1,h)
        d("ivory",toe,y-1)
      end
    end
  end

  -- Crescent belly wraps up behind the water bead.
  at(dx,dy)
  p("nut",-18,-3,-12,-6,11,-4,16,-1,15,4,8,7,-4,9,-14,6,-18,2)
  p("clay",-17,-2,13,0,12,4,5,6,-5,8,-14,5,-17,1)
  p("ochre",-17,-2,11,0,8,4,-3,6,-12,4,-16,1)
  l("honey",-17,-2,-15,2,-9,4,-4,4)
  l("nut",-9,6,-8,4,-5,3)
  l("nut",-1,7,0,5,3,4)
  p(ink,-15,-4,-9,-9,3,-9,13,-6,16,-2,15,2,6,4,-7,4,-13,1)
  p("pearl",-14,-4,-9,-8,3,-8,13,-5,15,-2,14,1,7,3,-6,3,-12,0)
  p("ivory",-13,-4,-8,-8,1,-8,10,-6,13,-2,8,0,-6,1)
  p("chalk",-9,-6,-6,-8,2,-8,9,-6,6,-4,-6,-3)
  p("ochre",-2,-7,1,-8,4,-7,2,-4,4,-1,0,-2,-2,-4)
  p("ochre",7,-6,10,-6,9,-3,6,-2)
  l("honey",0,-7,1,-6)
  l("nut",6,0,8,1,10,0)
  d("foam",3,0)
  d("foam",5,-1)

  -- The bead pools on landing. Its free tip lags a sudden change in speed.
  local pool=k.pool or 0
  at(dx-8+(k.turn or 0)*2,dy-7+math.max(pool-2,0),1+math.max(pool-2,0)*.10)
  local t,h=k.tilt or 0,math.min(pool,3)
  local u=-13+h*2
  p("dew",-8,0,-7,-4,-3,-8,t,u,t+3,u+5,7,-4,8,0,6,4,2,6,-4,5,-7,3)
  p("dew",-7,0,-6,-4,-2,-8,t,u+2,t+2,u+6,6,-4,7,0,5,4,1,5,-4,4)
  p("violet",-6,-1,-3,-6,t,u+3,t+1,u+6,5,-3,4,1,0,3,-5,2)
  p("wave",-6,0,-4,-5,t,u+4,-1,-5,-2,-2,0,0,4,0,0,2,-4,2)
  l("gleam",-4*face,-3,-5*face,-1,-4*face,1)
  l("foam",-4*face,-3,-3*face,-4)
  l("wave",2,4,5,2)
  d("gleam",3,1)
  e("pearl",-6,5,2,1)
  l("foam",-7,4,-6,4)
  d("foam",-3,6)

  -- Independently raised eye stalks. The near eye leads the turn.
  at(dx,dy)
  for i=0,1 do
    local x=6+i*8+(k.look or 0)-(k.turn or 0)
    local y=-12+i+(k.lid or 0)
    p(ink,x-2,y,x+2,y,9+i*6-(k.turn or 0),-4,5+i*6-(k.turn or 0),-4)
    l("ochre",x,y,7+i*6-(k.turn or 0),-4)
    e("nut",x,y,3,3)
    if k.shut then
      e("clay",x,y,2,2)
      l(ink,x-2,y-1,x,y,x+2,y-1)
    else
      e("honey",x,y,2,2)
      e(ink,x+1,y,2,2)
      d("pool",x+1,y+1)
      l("foam",x,y-1,x+1,y-1)
    end
  end

  -- Flexing forearm and the long hooked upper finger.
  at(dx,dy)
  local wrist=k[3]-dx
  local drop=k[4]-dy
  p(ink,4,3,9,0,wrist+3,drop-3,wrist+3,drop+3,10,8,5,7)
  p("clay",6,4,10,1,wrist+2,drop-2,wrist+1,drop+2,10,7,7,6)
  l("honey",7,3,10,2,wrist,drop-1)
  at(k[3],k[4],k.scale)
  local b=k.bend or 0
  p("nut",-4,-2,0,-6,7,-7,14,-6,19,-3+b,21,1+b,20,5+b,18,7+b,
    17,2+b,14,b,10,-2,6,1,5,6,1,7,-4,4)
  p("pearl",-3,-2,1,-5,7,-6,14,-5,18,-2+b,20,1+b,19,5+b,
    18,1+b,14,-1+b,10,-2,5,1,4,5,1,6,-3,3)
  p("ivory",-3,-1,1,-5,8,-6,14,-5,18,-2+b,19,1+b,14,-2+b,9,-3,4,1,0,2)
  p("chalk",0,-3,3,-5,9,-6,14,-5,17,-2+b,12,-4,6,-4,2,-1)
  p("ochre",-3,-2,0,-4,4,-4,2,-1,4,2,1,5,-2,3)
  l("honey",-2,-2,1,-3,2,-3)
  l("foam",4,-5,7,-5)
  d("foam",4,-2)
  d("foam",6,-3)
  l("nut",1,4,4,2)
  local g=k.gap or 1
  p("nut",3,2,7,3,11,3+g,14,1+g,12,5+g,8,7+g,3,6)
  p("pearl",4,3,10,4+g,13,3+g,11,5+g,8,6+g,4,5)
  l("ivory",5,3,10,4+g,12,3+g)
  c:outline(ink)
end

-- Keys hold shell offset and the two wrist coordinates. Independent eye,
-- droplet and finger movement carries momentum through direction changes.
local function scuttle(fast)
  local poses={}
  for i=1,8 do
    local h=({0,-1,-2,-1,0,-1,-2,-1})[i]
    local swing=({-1,-2,-1,1,2,1,0,-1})[i]
    local k={fast and 2 or 0,h+(fast and 1 or 0),
      (fast and 18 or 14)+swing,3+h+swing,step=i-1,
      tilt=swing-(fast and 4 or 1),pool=h+1,look=fast and 2 or 0}
    if fast then k.lid=2; k.bend=2 end
    poses[i]=k
  end
  return poses
end
local clips={
  {"idle",150,{
    {0,0,14,4},{0,-1,14,4,tilt=1},{0,-1,15,3,tilt=2,pool=-1},
    {0,-2,16,2,tilt=2,look=1,gap=2},{0,-1,15,2,tilt=1,gap=2},
    {0,0,14,3,pool=1,shut=true},{0,1,13,5,pool=1,tilt=-2,lid=1},
    {0,0,13,5,tilt=-1},
  }},
  {"patrol",100,scuttle(false)},
  {"turn",100,{
    {0,0,14,4},{1,1,11,4,turn=2,tilt=3,look=-2,scale=.82},
    {3,-2,6,4,turn=5,tilt=3,look=-5,scale=.60},
    {3,-2,6,4,turn=5,tilt=-3,look=-5,scale=.60},
    {1,1,12,5,turn=2,tilt=-3,pool=1,scale=.82},{0,0,14,4},
  }},
  {"pursuit",50,scuttle(true)},
  {"hurt",50,{
    {-3,2,13,5,shut=true,pool=1,lid=2,tilt=4},
    {-5,-2,10,-3,shut=true,tilt=5,bend=-3},
    {-4,-3,9,-4,shut=true,tilt=1,bend=-2},
    {-2,1,11,3,tilt=-4,pool=1,lid=2},
    {0,0,14,4,tilt=-2},
  }},
  -- Collapse on the gravel, without a host lift. Hold the final cel.
  {"defeat",100,{
    {-2,2,12,5,shut=true,lid=2,tilt=3,pool=2},
    {-4,-3,10,-2,shut=true,tilt=4},
    {-5,-4,9,-6,shut=true,pool=-1,bend=-2},
    {-4,0,10,0,shut=true,tilt=-5,splay=2},
    {-2,5,12,7,shut=true,tilt=-6,lid=4,pool=4,splay=5,gap=0},
    {-2,3,12,4,shut=true,tilt=-3,lid=3,pool=2,splay=4},
    {-2,5,13,7,shut=true,lid=5,pool=4,splay=5,gap=0},
    {-2,5,13,7,shut=true,lid=5,pool=5,splay=5,gap=0},
  }},
  -- Gravel Sweep. Plant the hook, rake it back, then sweep out at 700 ms.
  {"attack",100,{
    {1,-1,17,1,look=2,tilt=-2,gap=3},
    {1,1,18,4,look=2,bend=3,lid=1},
    {-1,2,13,4,tilt=3,bend=3,lid=2,splay=1},
    {-3,3,7,4,tilt=4,bend=3,lid=3,splay=2,scale=.92},
    {-5,3,2,4,tilt=4,bend=3,lid=3,splay=3,scale=.83},
    {-5,2,0,4,tilt=2,bend=3,lid=2,splay=3,scale=.78},
    {-2,1,10,4,tilt=-3,bend=3,look=2,splay=2},
    {5,2,28,6,tilt=-6,bend=1,look=2,pool=1,splay=2},
    {4,1,26,2,tilt=-5,bend=-1,look=2,splay=2},
    {2,-2,22,-2,tilt=3,bend=-3,gap=2},
    {0,-1,17,0,tilt=4,bend=-1,gap=2},
    {0,0,14,4,pool=1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      draw(s:cel("crab",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
