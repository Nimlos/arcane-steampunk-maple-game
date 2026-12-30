-- Ordinary Dewclaw. Side-on amber crab, a small open pinch and liquid violet dew.
-- Ground at (48,66), 20x16 at rest. The guide moves the crab and adds the splash.
local pal=require("palette")
for _,swatch in ipairs({
  {"nut","#76313c"},{"clay","#c2512c"},{"amber","#f88a24"},
  {"honey","#ffcf56"},{"cream","#fff2b0"},{"foam","#ffffff"},
  {"plum","#391861"},{"dew","#6729a7"},{"wave","#aa56e6"},{"glint","#e6aaff"},
}) do pal[#pal+1]=swatch end
local s=px.sprite{w=96,h=80,palette=pal}
local ink="outline"

local function draw(c,dir,k)
  local function X(x) return dir==1 and 48+x or 47-x end
  local function dot(x,y,col) c:px(X(x),66+y,col) end
  local function line(x,y,u,v,col) c:line(X(x),66+y,X(u),66+v,col) end
  local function row(x,y,n,col) line(x,y,x+n-1,y,col) end
  local x,y,w,h=table.unpack(k)
  -- A short four-cel step gives each tripod two plants per patrol cycle.
  -- Each foot holds its place as the guide advances 4 px under it.
  for side=0,1 do
    for j=-1,1 do
      local root=5*j-2-side
      local i=k.step and (k.step+2*((side+j+1)%2))%4+1
      local toe=root+(k.plant or 0)+(i and ({2,-2,-3,1})[i] or j*(k.splay or 0))
      local sole=-2-(i and ({0,0,1,2})[i] or 0)
      local knee=math.floor((root+x+toe)/2)+math.min(j,0)
      local bend=math.min(sole-1,-5+y)
      line(root+x,-6+y,knee,bend,"nut")
      line(knee,bend,toe,sole,side==0 and ink or "clay")
      if side==1 then dot(knee,bend,"honey") end
    end
  end

  -- A crescent shell with a flared lip at the back and a scalloped belly.
  local function shell(a,b,n,col) row(x+a,y+b,n,col) end
  shell(-9,-8,14,"nut")
  shell(-9,-7,14,"clay")
  shell(-8,-6,12,"amber")
  shell(-6,-5,9,"nut")
  shell(-9,-9,1,"honey")
  shell(-9,-8,2,"amber")
  shell(-8,-7,3,"honey")
  shell(-6,-6,5,"honey")
  shell(-3,-7,6,"amber")
  shell(-1,-8,5,"honey")
  shell(-5,-5,1,"nut")
  shell(-1,-5,1,"nut")
  shell(-2,-7,1,"cream")
  shell(0,-8,2,"cream")

  -- A heavy meniscus with a mobile crest. On recoil the tip pools into the rim.
  local bx=x-5+(k.turn or 0)
  local pool=k.pool or 0
  local tip=k.tip or 0
  local function bead(a,b,n,col) row(bx+a,y+b,n,col) end
  bead(-2,-8,5,"plum")
  bead(-3,-9,7,"plum")
  bead(-3,-10,7,"dew")
  if pool<3 then bead(-2,-11,5,"dew") end
  bead(-2,-9,4,"wave")
  bead(2,-9,1,"glint")
  if pool>=2 then
    bead(-4,-9,9,"plum")
    bead(-3,-9,6,"wave")
  else
    local top=-15+2*pool
    line(bx+tip,top+y,bx-2,y-11,"dew")
    line(bx+tip,top+y,bx+2,y-11,"plum")
    for v=top+1,-12 do
      local u=math.floor(tip*(-11-v)/(-11-top)+.5)
      bead(u-dir,v,1,"wave")
      bead(u,v,1,"dew")
      bead(u+dir,v,1,"dew")
    end
    bead(-2*dir,-11,1,"glint")
  end
  bead(-2*dir,-10,1,"foam")
  bead(-dir,-10,1,"glint")

  -- Stalks swivel ahead of the feet, then fold flat under a hit.
  for j=0,1 do
    local ex=x+1+5*j+(k.look or 0)-(k.turn or 0)
    local ey=y-12+(k.lid or 0)+(j==1 and (k.peek or 0) or 0)
    line(x+1+3*j,-8+y,ex,ey,"clay")
    if k.shut then
      row(ex-1,ey,3,"nut")
      row(ex-1,ey+1,3,ink)
    else
      row(ex-1,ey-1,3,"honey")
      row(ex-1,ey,3,ink)
      dot(ex,ey+1,ink)
      dot(ex,ey-1,"foam")
      dot(ex+dir,ey-1,ink)
      dot(ex+1,ey+1,"rune_l")
    end
  end

  -- A jointed forearm behind two short fingers. Keep air between the tips.
  line(x+1,-5+y,w,h+(k.snap and 0 or 1),"nut")
  line(x,-5+y,w,h,"clay")
  line(x+1,-6+y,w,h-1,"amber")
  local gap=k.gap or 0
  local top=h-3-gap
  row(w-1,h-1,4,"nut")
  row(w-1,h,4,"nut")
  row(w,h-2,2,"amber")
  row(w,h-1,2,"amber")
  line(w+1,h-2,w+2,top,"amber")
  dot(w+4,top,"amber")
  row(w+2,top+1,2,"clay")
  dot(w+3,top,"honey")
  dot(w+2,top,"cream")
  dot(w+5,top+1,"honey")
  local under=k.snap and h or h+2
  line(w,k.snap and h or h+1,w+2,under,"clay")
  row(w+2,under,2,"amber")
  dot(w+4,under,"honey")
  if k.snap then
    row(w+2,under-1,4,"clay")
    row(w+1,under-2,4,"honey")
    dot(w+5,under-1,"honey")
  end
  c:outline(ink)
end

-- Keys hold shell displacement and wrist position relative to the anchor.
local function scuttle(fast)
  local poses={}
  for i=1,8 do
    local rise=({0,-1,-1,0,0,-1,-2,-1})[i]
    local swing=({-1,0,1,1,0,-1,0,1})[i]
    poses[i]={fast and 1 or 0,rise,(fast and 5 or 3)+swing,
      -5+math.min(0,rise+swing),step=i-1,tip=swing-(fast and 2 or 1),
      pool=rise==0 and 1 or 0,look=fast and 1 or 0,lid=fast and 1 or 0}
  end
  return poses
end
local clips={
  {"idle",150,{
    {0,0,3,-5},{0,0,3,-5,peek=-1,tip=1},
    {0,-1,3,-6,peek=-1,look=1,tip=1},{0,-1,4,-6,look=1,pool=-1},
    {0,-1,4,-5,look=1,tip=-1},{0,0,3,-5,shut=true,lid=2,pool=1,tip=-1},
    {0,0,3,-5,tip=-2,pool=1},{0,0,3,-5,tip=-1},
  }},
  {"patrol",100,scuttle(false)},
  {"turn",100,{
    {0,0,3,-5},{0,0,2,-5,turn=1,tip=1,look=-1},
    {1,-1,0,-5,turn=2,tip=2,look=-1,shut=true},
    {1,-1,0,-5,turn=2,tip=-2,look=-1,shut=true},
    {0,0,2,-5,turn=1,tip=-1,pool=1},{0,0,3,-5},
  }},
  {"pursuit",50,scuttle(true)},
  {"hurt",50,{
    {-1,1,3,-5,shut=true,pool=3,lid=2,splay=1},
    {-3,-1,1,-7,shut=true,pool=2,lid=1},
    {-2,-2,1,-8,shut=true,pool=1,tip=2},
    {-1,0,2,-5,tip=-2,pool=1,lid=1},{0,0,3,-5,tip=-1},
  }},
  {"defeat",100,{
    {-1,1,2,-5,shut=true,pool=2,lid=2},
    {-2,-1,2,-7,shut=true,tip=2},
    {-3,-3,1,-9,shut=true,tip=1,pool=-1},
    {-2,-1,2,-6,shut=true,tip=-2,splay=2},
    {-1,3,3,-3,shut=true,pool=3,lid=3,splay=3,snap=true},
    {-1,1,3,-5,shut=true,pool=1,lid=2,splay=2},
    {-1,2,3,-3,shut=true,pool=2,lid=3,splay=3,snap=true},
    {-1,3,3,-3,shut=true,pool=3,lid=3,splay=3,snap=true},
  }},
  -- Bubble Nip. Open, load, then click low on pose 8 (700 ms).
  -- The host advances the anchor 8 px and returns it on recovery.
  {"attack",100,{
    {0,-1,4,-6,look=1,peek=-1,tip=-1},
    {1,-1,5,-6,look=1,gap=1,tip=-2},
    {0,0,4,-5,look=1,gap=1,tip=1},
    {-1,0,2,-5,look=0,gap=1,tip=2,pool=1},
    {-2,1,1,-5,look=0,gap=1,pool=2,splay=1},
    {-3,1,0,-5,look=0,gap=1,pool=3,splay=1},
    {-1,0,4,-5,look=2,gap=2,tip=-1,pool=2,splay=1},
    {3,1,12,-4,look=1,tip=-3,snap=true,splay=2,plant=3},
    {3,0,11,-4,look=1,tip=-2,snap=true,splay=2,plant=3},
    {1,-2,7,-7,tip=2,pool=-1,peek=-1,plant=1},
    {0,-1,4,-6,tip=2},{0,0,3,-5,pool=1},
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
