-- Sleet Tetherkite • Cloud shelves, N05. Storm silk over folding spars.
-- Side view, 112 × 86. Suspend (56,68) at 25 px lift. The pin rides
-- on a sprung arm, winding horizontally under the keel before release.
local palette = require("palette")
for _,swatch in ipairs({
  {"night","#152535"},{"deep","#134459"},{"sea","#13727b"},{"jade","#26ac9f"},
  {"foam","#7de6c6"},{"glint","#fffee0"},{"butter","#ffe786"},{"sun","#ffb33b"},
  {"ochre","#db7328"},{"bronze","#974227"},{"copper","#60273a"},
  {"red","#a82e3d"},{"silk","#fe5724"},{"peach","#ffa057"},
  {"indigo","#1b2f6d"},{"blue","#1853aa"},{"sky","#268de4"},
  {"ice","#85e6ff"},{"snow","#e2fffd"},
  {"glass","#414581"},{"depth","#401566"},{"mana","#752bb3"},{"gleam","#d788fa"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=112,h=86,palette=palette}
local round=function(x) return math.floor(x+.5) end

local function draw(c,k)
  local X,Y=56+(k.x or 0),34+(k.y or 0)
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do pts[#pts+1]={X+round(a[i]),Y+round(a[i+1])} end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function dot(col,x,y) c:px(X+round(x),Y+round(y),col) end
  local function e(col,x,y,w,h) c:ellipse(X+round(x),Y+round(y),w,h or w,col,true) end

  -- Two forked pennants pulled aft from the tail of the kite.
  local wave=k.wave or 0
  for j=1,2 do
    local x,y=-10,6
    local reach=k.ribbon or 38
    for i=1,reach do
      local t=i/reach
      local u=x-1
      local v=round(6+t*(j*11-10+(k.drag or 0))+4*t*math.sin(6*t-wave+j*.55))
      local w=(i>=reach-6 and 3 or 2)
      if k.land then v=math.min(v,62-Y) end
      p(j==1 and "copper" or "red",x,y-1,u,v-1,u,v+w,x,y+w)
      l(j==1 and "silk" or "sun",x,y-1,u,v-1)
      if i>=reach-9 and i<=reach-7 then l("butter",u,v-1,u,v+w) end
      if i>=reach-3 then
        l("silk",u,v,u,v+2)
        if i>=reach-1 then c:px(X+u,Y+v+1,nil) end
      end
      x,y=u,v
    end
  end

  -- Four stretched panels. Each half pivots at the spine, with a
  -- pointed, inlaid spar cap and a lozenge embroidered into the sail.
  local a,b=-3+(k.lean or 0),-24+(k.fold or 0)
  local h=-8-(k.lean or 0)*.4
  local keel=k.keel or 19
  for _,side in ipairs({1,-1}) do
    local left=side==-1
    local x=(left and -39 or 35)*(k.span or 1)
    local y=-6+(k.bank or 0)*side+(k.tip or 0)
    local m,n=.6*x+.4*a,.6*y+.4*b
    -- Raised stabilisers stand proud of the cloth in a crosswind.
    local r=x-4*side
    p("night",r,y+3,x+4*side,y-10,x-8*side,y-4,x-10*side,y+1)
    p("sky",r,y+2,x+2*side,y-8,x-7*side,y-3)
    l("snow",x-5*side,y-5,x+2*side,y-8)
    p("night",a,b,x,y,h,keel,-2,-1)
    p("indigo",x,y,h,keel-2,-2,-1)
    p(left and "blue" or "indigo",x,y,h,keel-7,-2,-1)
    p(left and "sky" or "blue",a,b,x,y,-2,-1)
    p(left and "ice" or "sky",a,b,x,y,m,n+3)
    p(left and "blue" or "indigo",a,b,m,n,-2,-1)
    p(left and "sky" or "blue",a,b,m,n,m*.76,n*.66)
    l("ice",x*.83+a*.17,y*.83+b*.17,x*.69+h*.31,y*.69+5)
    l("deep",m,n,-2,-1)
    l("snow",a,b,m,n)
    l("night",x,y,-2,-1)
    l("sun",x,y-1,-2,-2)
    local u,v=x*.68-1,y*.68-1
    p("indigo",u-7,v,u,v-6,u+7,v,u,v+6)
    p("snow",u-6,v,u-2,v-1,u,v-6,u+2,v-1,u+6,v,u+2,v+1,u,v+5,u-2,v+1)
    e("sky",u,v,2)
    dot("glint",u,v)
    e("bronze",x,y,2)
    e("sun",x-1,y-1,1)
    dot("glint",x-1,y-2)
  end
  l("deep",a,b,0,0,h,keel-1)
  l("butter",a-1,b,-1,0,h-1,keel-1)
  p("bronze",a,b-4,a+3,b,a,b+4,a-3,b)
  p("butter",a,b-4,a,b+1,a-3,b)
  dot("glint",a-1,b-1)

  -- Struts and a slotted firing rail. Fold flat against the hull on impact.
  local rail=k.rail or 16
  for _,x in ipairs({-4,9}) do
    l("night",x,5,x,rail)
    l("ochre",x-1,5,x-1,rail)
  end
  p("night",-9,rail-2,15,rail-2,17,rail+1,-9,rail+1)
  l("sun",-7,rail-1,13,rail-1)
  l("sea",-7,rail,13,rail)
  for i=0,3 do l("glint",11-i*3,rail-1,10-i*3,rail) end
  e("night",15,rail,2)
  dot("butter",15,rail-1)
  if not k.cast then
    -- Rotate the whole pin about the capstan, including its two barbs.
    local angle=k.angle or (1.32-(k.weight or -3)*.035)
    local cs,sn=math.cos(angle),math.sin(angle)
    local function pin(col,...)
      local t={...}
      for j=1,#t,2 do
        local x,y=t[j],t[j+1]
        t[j],t[j+1]=x*cs-y*sn,rail+3+x*sn+y*cs
      end
      p(col,table.unpack(t))
    end
    pin("night",-1,-2,10,-2,10,2,-1,2)
    pin("sun",0,-1,9,-1,9,0,0,0)
    pin("bronze",5,-5,15,0,5,5,7,0)
    pin("sun",5,-5,15,0,7,0)
    pin("butter",5,-5,12,-1,7,-2)
    pin("ochre",7,1,13,0,6,4)
  end
  e("night",0,rail+1,4,3)
  e("ochre",0,rail+1,3,2)
  e("butter",-1,rail,2,1)
  dot("night",0,rail+1)
  -- Drum and the exposed cord windings.
  e("night",-5,0,14,12)
  e("deep",-7,-1,11,10)
  e("sea",-8,-4,9,6)
  l("foam",-16,-6,-12,-9,-8,-9)
  for i=-6,6,3 do
    l("night",-12,i-2,-18,i-2,-19,i,-14,i)
    l(i<2 and "sun" or "ochre",-18,i-1,-13,i-1)
  end
  -- Rotating bezel surrounding a stationary glass mana window.
  local u=-3
  e("night",u,0,12)
  e("bronze",u,0,11)
  e("sun",u,-1,10)
  e("butter",u-1,-2,9)
  e("deep",u,0,9)
  e("sea",u-1,-1,8)
  for j=1,6 do
    local angle=j*math.pi/3+(k.spin or 0)
    local x,y=u+8.8*math.cos(angle),8.8*math.sin(angle)
    e("bronze",x,y,1)
    dot(y<0 and "glint" or "sun",x,y)
    if j==1 or j==4 then
      l("glint",x,y,u+7*math.cos(angle),7*math.sin(angle))
    end
  end
  e("night",u,0,7)
  e("glass",u,0,6)
  e("depth",u,1,5)
  local slosh=k.slosh or 0
  p("mana",u-5,-1+slosh,u,0,u+5,-1-slosh,u+4,2,u,4,u-4,3)
  l("gleam",u-5,-1+slosh,u-2,0,u+2,0,u+5,-1-slosh)
  l("rune_l",u-5,-2,u-3,-4,u-2,-4)
  dot("glint",u-4,-2)
  dot("gleam",u+2,2)
  -- Single wide lens under an enamel hood.
  local f,g=11+(k.look or 0),k.pitch or 0
  e("night",f-1,g,10,10)
  e("sea",f-1,g-2,9,7)
  e("jade",f-2,g-4,8,4)
  l("foam",f-8,g-5,f-4,g-8,f,g-8)
  e("bronze",f+2,g,8,9)
  e("sun",f+2,g-1,8,8)
  e("butter",f+1,g-2,7)
  e("night",f+3,g,7,8)
  if not k.shut then
    e("jade",f+4,g,5,6)
    e("foam",f+4,g-1,5,5)
    e("glint",f+4,g-2,4,4)
    e("night",f+6,g,3,5)
    l("glint",f+5,g-3,f+6,g-3,f+5,g-2)
    dot("rune_l",f+7,g+2)
  else
    l("jade",f-1,g,f+2,g+2,f+7,g)
  end
  -- Red storm visor.
  p("night",f-8,g-5,f-3,g-11,f+5,g-11,f+13,g-6,f+3,g-6)
  p("red",f-7,g-5,f-3,g-10,f+5,g-10,f+12,g-6,f+3,g-7)
  l("peach",f-6,g-7,f-3,g-10,f+5,g-10,f+9,g-8)
  l("glint",f-4,g-9,f-2,g-10,f,g-10)
  e("night",f-5,g,2)
  e("sun",f-5,g,1)
  dot("glint",f-6,g)
  c:outline("outline")
end

-- The keel leads the bank. Pennants and pin follow a beat later.
local clips={
  {"idle",150,{
    {},{y=-1,bank=-1,tip=1,weight=-4},{y=-2,bank=-2,tip=2,weight=-3},
    {y=-1,bank=-1,tip=1,weight=-1},{weight=1,pitch=1},
    {y=1,bank=1,tip=-1,weight=2,pitch=2},{y=2,bank=2,tip=-2,weight=1,shut=true},
    {y=1,bank=1,tip=-1,weight=-1},
  }},
  {"patrol",100,{
    {bank=3},{y=-1,bank=4,tip=2},{y=-2,bank=5,tip=4},
    {y=-1,bank=4,tip=3},{bank=3,tip=1},{y=1,bank=2,tip=-1},
    {y=2,bank=1,tip=-3},{y=1,bank=2,tip=-2},
  }},
  {"turn",100,{
    {bank=5,lean=3,weight=-10},{bank=7,lean=5,span=.86,weight=-4,y=-1},
    {bank=5,span=.63,look=-6,weight=4,ribbon=18,y=-2},
    {bank=-5,span=.63,look=-6,weight=-10,ribbon=14,y=-2},
    {bank=-6,span=.84,weight=-12,ribbon=26,y=-1},{bank=-2,weight=-8,ribbon=35},
  }},
  {"pursuit",50,{
    {bank=9,tip=1},{bank=10,tip=4,y=-1},{bank=12,tip=7,y=-1},
    {bank=13,tip=4},{bank=12,tip=1,y=1},{bank=10,tip=-4,y=2},
    {bank=8,tip=-7,y=2},{bank=7,tip=-4,y=1},
  }},
  {"hurt",50,{
    {x=-3,bank=-6,shut=true,weight=1,slosh=2},
    {x=-6,y=-2,lean=-7,bank=-12,shut=true,weight=8,slosh=2,fold=6},
    {x=-5,y=-2,lean=-6,bank=-10,tip=5,shut=true,weight=12,fold=7},
    {x=-2,bank=-4,weight=9,slosh=-2},{y=1,bank=2,weight=3,slosh=-1},
  }},
  -- Host lowers the 25 px lift by pose 5. The rail folds up under
  -- the drum on impact. Its capstan touches row 67 after one bounce.
  {"defeat",100,{
    {bank=-8,lean=-7,angle=1.1},{bank=-11,tip=-4,angle=.7,y=1,fold=3},
    {bank=-5,tip=-7,angle=.3,y=5,rail=14,keel=16},
    {bank=3,tip=-10,cast=true,y=11,rail=12,keel=15,fold=5},
    {bank=4,tip=7,cast=true,y=18,rail=10,keel=14,fold=15,land=true},
    {bank=2,tip=2,cast=true,y=15,rail=11,keel=14,fold=11,land=true},
    {bank=1,tip=10,cast=true,y=18,rail=10,keel=14,fold=17,land=true},
    {bank=1,tip=10,cast=true,y=18,rail=10,keel=14,fold=17,land=true},
  }},
  -- Arm the guide, pause level, fire at 700 ms. Host takes the dart
  -- at (72,53), 16 forward and 15 above the suspended anchor.
  {"attack",100,{
    {bank=-2,look=1,pitch=2,spin=.1,angle=1.5},
    {bank=-4,look=1,pitch=3,spin=.4,angle=1.2,y=-1},
    {bank=-6,lean=-3,pitch=4,spin=.8,angle=.9,y=-2,slosh=1},
    {bank=-8,lean=-5,pitch=4,spin=1.4,angle=.56,y=-2,slosh=1},
    {bank=-10,lean=-7,pitch=5,spin=2,angle=.3,y=-1,slosh=2},
    {bank=-6,lean=-4,pitch=4,spin=2.7,angle=0,slosh=1},
    {bank=-4,lean=-2,pitch=4,look=2,spin=3,angle=0},
    {cast=true,bank=6,lean=5,tip=3,pitch=4,look=3,spin=4.1,slosh=-2},
    {cast=true,x=-4,y=-2,bank=11,lean=9,tip=5,shut=true,spin=4.6,slosh=-2},
    {cast=true,x=-3,y=-2,bank=6,lean=5,tip=2,pitch=2,spin=4.1,slosh=-1},
    {angle=2.3,x=-1,y=-1,bank=2,lean=2,tip=-3,pitch=1,spin=3.6,slosh=1},
    {angle=1.8,bank=-2,tip=-1,pitch=1,spin=3.2},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      local c=s:cel("kite",frame)
      k.wave=(i-1)*math.pi/4
      if name=="defeat" then k.shut=true k.wave=math.min(i,7)*.7 end
      if name=="patrol" or name=="pursuit" then
        local fast=name=="pursuit"
        k.lean=fast and 9 or 4
        k.pitch=fast and 4 or 1
        k.slosh=-1
        k.drag=fast and -16 or -6
        k.weight=round((fast and -18 or -10)+3*math.sin(k.wave))
        k.spin=k.wave / 3
      end
      draw(c,k)
      local face=name=="turn" and i>3 and -dir or dir
      if face<0 then
        for y=0,85 do
          for x=0,55 do
            local col=c:get(x,y)
            c:px(x,y,c:get(111-x,y))
            c:px(111-x,y,col)
          end
        end
      end
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
