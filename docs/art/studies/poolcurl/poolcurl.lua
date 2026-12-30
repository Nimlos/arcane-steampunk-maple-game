-- Poolcurl • waterfall forest, side view. Draft walking fern, 88 × 80.
-- Host carries the anchor (44,70) along the ground. Both coils hold dew.
local palette = require("palette")
for _,swatch in ipairs({
  {"midnight","#182242"},{"deep","#154264"},{"teal","#087882"},
  {"pool","#11b6ae"},{"spray","#50e2c7"},{"ice","#befff0"},
  {"pine","#164640"},{"fern","#207849"},{"bud","#60b337"},
  {"lime","#b5de37"},{"lemon","#ffef76"},{"shine","#fffcd7"},
  {"berry","#a32d4b"},{"coral","#ff5d43"},{"peach","#ffb14f"},
  {"bark","#6a3539"},{"root","#c3703a"},{"honey","#ffcb70"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=88,h=80,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,face,k)
  local dx,dy,sway,lag=table.unpack(k)
  local x,y=44+dx,51+dy
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do
      pts[#pts+1]={x+round(a[i]),y+round(a[i+1])}
    end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function dot(col,u,v) c:px(x+u,y+v,col) end
  local function oval(col,u,v,w,h) c:ellipse(x+u,y+v,w,h,col,true) end

  -- A forked toe hooks the rock. The smaller root takes weight in shadow.
  local function leg(d,foot,lift)
    local ax,ay=foot-dx,16-dy-lift
    local hx,hy=d*6,7
    local jx,jy=round((hx+ax)/2)+d*3,round((hy+ay)/2)
    l("bark",hx,hy,jx,jy,ax,ay,ax+2,ay+1,ax+4,ay+1)
    l("bark",ax,ay,ax-2,ay+1,ax-3,ay+1)
    l("root",hx-1,hy,jx-1,jy,ax-1,ay)
    if d<0 then
      l("honey",jx-1,jy,ax-1,ay)
      l("root",ax,ay,ax+2,ay,ax+3,ay+1)
      dot("honey",ax-2,ay+1)
    end
  end
  leg(1,k.front or 7,k.flift or 0)
  leg(-1,k.back or -8,k.blift or 0)

  local function spore(u,v)
    oval("berry",u,v,2,2)
    oval("coral",u,v-1,1,1)
    l("peach",u-1,v-1,u,v-2)
    dot("shine",u-1,v-1)
  end

  -- The croziers face outwards. A dark inner fold keeps the spiral open
  -- even against pale waterfall mist.
  local function curl(u,v,d)
    local far=d<0
    local left=u-5*d
    local bow=round((left-2*d)/2)-2*d
    local h=round((v-10)/2)
    p("pine",-2,-10,bow-2,h,left-2,v,left+2,v,bow+2,h,2,-10)
    p("bud",-1,-10,bow-1,h,left-1,v,left+1,v,bow+1,h,1,-10)
    l("lime",-1,-12,bow-1,h,left-1,v)
    oval("pine",u,v,6,6)
    local function spiral(col,...)
      local a={...}
      for i=1,#a,2 do a[i],a[i+1]=u+d*a[i],v+a[i+1] end
      l(col,table.unpack(a))
    end
    for i=-1,1 do
      spiral(i==-1 and "lime" or "bud",-5,-1+i,-4,-3+i,-2,-5+i,
        2,-5+i,4,-3+i,5,-1+i,5,1+i,3,4+i,-1,4+i,-2,3+i,-2,i,0,-1+i,1,i)
    end
    spiral("lime",-5,1,-5,-2,-2,-5,2,-5,4,-3,5,-1,5,1,2,4,0,4,-2,2,-2,0,0,-1,1,0,1,1)
    spiral("lemon",-5,-2,-2,-5,1,-5)
    spiral("lime",-2,1,-1,3,2,3,3,2)
    spiral("lemon",-2,1,-2,0,0,-1,1,0)
    dot("shine",u-3*d,v-4)
    spore(u+4*d,v-4)
    if not far then
      spore(u-3,v-6)
      if k.tight then
        spiral("lemon",-2,1,-1,2,1,2,2,1,2,-1,1,-2,-1,-2,-3,0,-3,2,-1,4,2,4,4,2)
        spiral("shine",-2,0,-1,-1,1,-1,1,1)
        dot("peach",u+4,v-4)
        dot("peach",u-3,v-6)
      end
    end
  end
  curl(-14+lag,-17+(k.droop or math.abs(lag)//2),-1)
  if k.whip then
    -- The rising stem opens from its base outwards, retaining both spores
    -- as landmarks as the bend travels to the tip.
    local path=k.whip
    for i=1,#path-1 do
      local a,b=path[i],path[i+1]
      local u,v,m,n=a[1],a[2],b[1],b[2]
      p("pine",u,v-1,m,n-1,m,n+2,u,v+2)
      p("bud",u,v-1,m,n-1,m,n+1,u,v+1)
      l("lime",u,v,m,n)
      l("lemon",u,v-1,m,n-1)
    end
    for _,i in ipairs({4,6}) do
      spore(path[i][1],path[i][2]-1)
    end
  else
    curl(6+sway,-23+(k.bend or 0),1)
  end

  -- Blue skin stretches around a low pocket of rainwater.
  p("midnight",-10,-8,8,-9,12,-6,14,-1,14,4,11,8,7,10,-6,10,
    -11,8,-14,4,-14,-2)
  p("deep",-12,-5,-6,-8,8,-8,12,-4,13,1,12,5,8,8,3,9,-7,8,-12,6,-14,3,-14,0)
  p("teal",-12,-3,-5,-5,5,-2,7,4,3,7,-4,8,-10,7,-13,4,-14,0)
  p("pool",-14,-1,-10,-4,-6,-1,-8,3,-5,6,1,7,-6,7,-11,6,-14,3)
  l("spray",-13,0,-13,3,-11,5,-9,6)
  l("ice",-13,1,-13,2)
  local wave=k.wave or 0
  l("spray",-7,7-wave,-2,7,1,6+wave,4,6+wave)
  l("pool",1,7,4,7,7,6,10,6)
  l("teal",10,7,12,5,13,3)
  dot("ice",-8,4)
  dot("spray",-5,5)

  -- Eyes sit under a dark leaf awning.
  local gaze=k.gaze or 4
  p("midnight",gaze-8,-5,gaze+8,-5,gaze+9,-2,gaze+9,3,
    gaze+7,5,gaze-5,5,gaze-8,3,gaze-9,-1)
  local function eye(u,w)
    if k.shut then
      l("lime",u-w,1,u,2,u+w,1)
    else
      oval("peach",u,1,w,3)
      oval("lemon",u,0,w,2)
      l("shine",u,1,u,-2)
      dot("shine",u-1,-1)
      if k.focus then p("midnight",u-2,-3,u+2,-3,u+2,0,u-2,-1) end
    end
  end
  eye(gaze-4,2)
  eye(gaze+6,gaze==4 and 1 or 2)
  l("teal",gaze,3,gaze+1,4,gaze+2,3)
  l("coral",gaze-8,3,gaze-7,3)
  dot("peach",gaze-8,3)

  -- Shingled leaves. Draw the darker undersides before the sunlit folds.
  local tip=k.tip or 0
  p("pine",-3,-11,6,-12,12,-10,18,-4+tip,14,-4+tip,15,-1+tip,
    9,-3,6,-6,5,-3,2,-5,-3,-4,-9,1,-10,-3,-15,2-tip,-15,-2,-19,-1-tip,-15,-7)
  p("fern",-5,-10,5,-12,12,-9,17,-5+tip,12,-6,14,-3+tip,7,-6,4,-5,-4,-6,-8,-2,-9,-5,-14,0-tip,-14,-4,-18,-2-tip,-12,-8)
  p("bud",1,-12,10,-11,17,-5+tip,11,-7,8,-7,4,-9)
  p("lime",3,-12,9,-11,14,-8+tip,10,-9,8,-8,7,-10)
  p("bud",1,-12,8,-9,11,-4+tip,6,-6,5,-4,1,-7,-4,-6)
  p("lime",1,-12,6,-9,8,-6,3,-9,4,-6)
  p("bud",-1,-13,-5,-7,-9,-3,-9,-6,-14,-2-tip,-13,-5,-18,-3-tip,-13,-8,-7,-10)
  p("lime",-2,-13,-9,-10,-13,-9,-18,-3-tip,-12,-7,-13,-5,-6,-9,-8,-6)
  l("lemon",-15,-7,-13,-9,-9,-10)
  p("fern",2,-12,0,-7,-5,-3,-5,-6,-10,-5,-7,-9,-1,-12)
  p("lime",0,-12,-1,-9,-4,-6,-4,-8,-8,-7,-6,-10)
  l("lemon",-7,-8,-4,-10,-1,-11)
  spore(-8,-11)
  spore(-4,-13)
  dot("ice",-14,-4-tip)
  dot("ice",8,-7)
  c:outline("outline")
  -- Reflect the raster so both facings agree even along polygon edges.
  if face==-1 then
    for v=0,79 do
      for u=0,43 do
        local a,b=c:get(u,v),c:get(87-u,v)
        if a~=b then
          c:px(u,v,b)
          c:px(87-u,v,a)
        end
      end
    end
  end
end

-- Keys begin with bulb x and y, tall frond sway, shorter frond sway.
-- Toe positions are relative to the anchor, independent of bulb recoil.
local idle={
  {0,0,0,0}, {0,-1,1,0,tip=1}, {0,-2,2,1,tip=1,wave=1},
  {0,-2,3,2,tip=-1}, {0,-1,2,2,bend=-1}, {0,0,0,1,tip=-1,shut=true},
  {0,1,-1,0,bend=1,wave=-1}, {0,1,-1,-1,tip=1,bend=1},
}

-- Two small bounds. Over 4 px/pose of travel, landing and push-off use
-- the same rock. The second bound is higher and leads with the near root.
local patrol={
  {0,1,3,1,front=9,back=-6,tip=-1,wave=1},
  {0,2,1,0,front=5,back=-10,bend=2,tip=1},
  {0,-3,-3,-2,front=6,back=-11,flift=5,blift=2,bend=2,tip=2},
  {0,-2,-2,-2,front=10,back=-7,flift=2,blift=4,bend=-1,tip=-1,wave=-1},
  {0,1,2,1,front=8,back=-4,tip=-2,wave=1},
  {0,2,3,2,front=4,back=-8,bend=2,tip=1},
  {0,-5,-2,0,front=4,back=-11,flift=7,blift=3,bend=3,tip=2},
  {0,-3,-3,-2,front=10,back=-8,flift=3,blift=6,bend=-1,tip=-1,wave=-1},
}
local turn={
  {0,0,0,0},
  {1,1,3,3,gaze=2,front=7,back=-7,blift=1},
  {0,-1,4,4,gaze=0,front=7,back=-8,bend=2,blift=2},
  {0,-2,3,4,gaze=0,front=8,back=-7,bend=3,flift=2},
  {1,1,0,2,gaze=2,tip=-1,bend=1},
  {0,0,-1,0},
}
local pursuit={
  {2,2,0,-3,front=9,back=-6,tip=-2,wave=1},
  {3,-2,-3,-5,front=5,back=-10,bend=3,tip=2},
  {3,-7,-6,-6,front=6,back=-10,flift=9,blift=6,bend=3,tip=2},
  {3,-4,-5,-5,front=11,back=-6,flift=3,blift=6,tip=-2,wave=-1},
  {2,2,1,-2,front=8,back=-4,tip=-2,wave=1},
  {3,-2,-2,-4,front=4,back=-8,bend=3,tip=2},
  {3,-8,-6,-6,front=5,back=-11,flift=10,blift=6,bend=4,tip=2},
  {3,-5,-5,-6,front=11,back=-6,flift=4,blift=7,tip=-1,wave=-1},
}
local hurt={
  {-3,-1,6,3,shut=true,tip=-2},
  {-6,-3,9,5,shut=true,flift=4,tip=2,wave=-1},
  {-5,-2,3,3,shut=true,flift=3,tip=1},
  {-2,2,-4,-3,shut=true,tip=-2,bend=2},
  {0,1,-2,-1,bend=1},
}
local defeat={
  hurt[1],hurt[2],
  {-5,0,0,-2,flift=4,bend=2},
  {-4,5,-2,-5,flift=2,bend=5,droop=4},
  {-3,7,4,-8,back=-15,front=14,bend=8,droop=7,tip=-2},
  {-2,6,11,-11,back=-16,front=15,bend=13,droop=12,tip=2},
  {-2,7,17,-12,back=-16,front=15,bend=21,droop=18,tip=2},
  {-2,7,18,-12,back=-16,front=15,bend=26,droop=21,tip=2},
}
-- Frond Whip. The tell lowers and draws the coil back. At 500 ms it
-- springs up. The eighth pose reaches (84,47) at tick 42 for the dew cast.
local attack={
  {-1,1,-1,-2,focus=true},
  {-2,2,-4,-4,focus=true,bend=1},
  {-4,3,-7,-6,focus=true,tight=true,bend=3,tip=1},
  {-5,4,-10,-9,focus=true,tight=true,bend=4,tip=2,wave=-1},
  {-5,4,-11,-10,focus=true,tight=true,bend=5,tip=2,wave=-1},
  {-2,-2,-7,-9,focus=true,tight=true,bend=-4,tip=2},
  {2,-3,0,-6,focus=true,tip=2,
    whip={{0,-11},{4,-20},{9,-26},{15,-28},{21,-26},{25,-21},{23,-17}}},
  {5,2,0,-5,focus=true,tip=-2,wave=1,
    whip={{0,-11},{8,-16},{15,-17},{21,-16},{27,-13},{32,-9},{35,-6}}},
  {4,3,0,-1,shut=true,tip=-1,wave=1,
    whip={{0,-11},{8,-13},{15,-12},{22,-8},{27,-2},{30,3},{34,4}}},
  {2,2,18,3,bend=12,tip=2},
  {0,-1,10,2,bend=3,tip=1},
  {0,0,2,0,bend=-1},
}

local frame=0
for _,clip in ipairs({
  {"idle",idle,150},{"patrol",patrol,100},{"turn",turn,100},
  {"pursuit",pursuit,50},{"hurt",hurt,50},{"defeat",defeat,100},
  {"attack",attack,100},
}) do
  local name,keys,ms=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      local face=name=="turn" and i>3 and -dir or dir
      if name=="defeat" then k.shut=true end
      if name=="pursuit" then k.focus=true end
      frame=frame+1
      draw(s:cel("Poolcurl",frame),face,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
