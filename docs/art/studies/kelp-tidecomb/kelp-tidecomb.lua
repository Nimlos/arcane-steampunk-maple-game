-- Kelp Tidecomb. Proposed N15 grass-channel harvester, starboard profile.
-- 112 x 86, track contact just above (56,76). The host supplies the rolling kelp at 700 ms.
local palette = require("palette")
for _,swatch in ipairs({
  {"navy","#25233b"},{"blue","#394765"},{"slate","#647b91"},{"sky","#bddde4"},
  {"wine","#761e38"},{"rust","#ad2933"},{"red","#e53c2b"},{"coral","#ff7347"},
  {"cream","#fff2cb"},{"white","#fffde9"},{"ochre","#975129"},{"honey","#df8a30"},
  {"gold","#ffce55"},{"light","#ffed90"},{"sea","#0c4944"},{"kelp","#158455"},
  {"mint","#59cf71"},{"lime","#ccf275"},{"grape","#331552"},{"mana","#6c24ab"},
  {"lilac","#c987f9"},{"leaf","#84bb34"},{"edge","#ebff9c"},{"moss","#406a20"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=112,h=86,palette=palette}
local function round(x) return math.floor(x+.5) end
local ink="outline"
local function draw(c,k)
  local dx,dy=0,0
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do pts[#pts+1]={round(dx+a[i]),round(dy+a[i+1])} end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function b(col,x,y,w,h) c:fill(x+dx,y+dy,w,h,col) end
  local function o(col,x,y,r,h) c:ellipse(dx+x,dy+y,r,h or r,col,true) end
  local function cap(x,y)
    o(ink,x,y,2)
    o("honey",x,y,1)
    b("cream",x-1,y-1,2,1)
  end

  -- Continuous belt. Return shoes travel forward, contact shoes backward.
  local phase=k.roll or 0
  b("navy",23,57,41,17)
  for _,x in ipairs({23,64}) do o("navy",x,66,8) end
  for i=0,39,8 do
    b("slate",21+i+phase%8,58,6,2)
    b("blue",21+i+(-phase)%8,72,6,3)
    b("slate",21+i+(-phase)%8,72,5,1)
  end
  for _,x in ipairs({23,37,50,64}) do
    o(ink,x,66,6)
    o("slate",x,66,5)
    o("blue",x,67,4)
    for i=0,3 do
      local a=i*math.pi/2+phase*math.pi/16
      l("navy",x,66,x+4*math.cos(a),66+4*math.sin(a))
    end
    cap(x,66)
  end
  for _,x in ipairs({15,71}) do
    b("slate",x,63,2,4)
    b("blue",x,69,2,2)
  end
  dx,dy=k.shift or 0,k.bob or 0
  -- Shell plates sweep over a brass-collared exhaust.
  b("navy",32,18,10,19)
  b("slate",33,19,3,13)
  b("ochre",30,16,14,5)
  b("gold",30,16,11,3)
  b("light",31,16,5,2)
  l(ink,31,20,42,20)
  p("navy",12,49,26,40,66,39,75,47,70,59,15,59)
  p("sea",20,46,26,32,38,23,56,21,68,25,74,34,72,48,66,54,24,54)
  p("kelp",23,43,27,32,39,23,56,21,65,24,71,29,60,44,27,48)
  p("mint",28,34,34,27,41,23,55,21,65,24,50,25,37,30)
  l("cream",36,26,41,24,47,23)
  p("linen",35,44,41,30,51,22,57,22,49,30,43,45)
  p("cream",38,37,41,30,51,22,57,22,49,30,46,37)
  l("white",49,24,52,23,55,23)
  l("sea",53,37,57,29,62,24)
  for y=32,40,4 do l("sea",36,y,32,y+2) end
  p(ink,8,51,15,46,38,46,43,54,69,54,72,59,11,59)
  p("rust",9,51,15,47,37,47,40,54,13,57)
  l("mint",9,51,16,48,36,48)
  p("cream",19,49,24,49,20,56,15,56)
  l("honey",12,57,34,56)
  -- A fork of cut wrack rides behind the stack. The ends trail the chassis.
  local tip=round(math.sin(k.wave)*1.5+k.drag/3)
  p("sea",31,25,24,16,15,12+tip,14,9+tip,23,10+tip,30,16)
  p("leaf",29,21,24,16,16,13+tip,14,9+tip,21,11+tip,26,15)
  l("lime",15,10+tip,21,11+tip,25,14)
  p("sea",30,25,15,24,8,19+tip,14,16+tip,22,17+tip,28,21)
  p("kelp",28,23,17,22,8,19+tip,14,16+tip,22,18+tip)
  l("mint",10,19+tip,15,17+tip,22,19+tip)
  b("honey",24,21,3,5)
  b("light",24,21,1,3)
  -- Pump line passes behind the rear glass and into the drive housing.
  l("sea",31,41,38,41,42,38)
  l("ochre",31,40,38,40,42,37)
  l("light",31,39,38,39,42,36)
  b("honey",33,38,3,4)
  b("cream",33,38,2,2)
  -- Side reservoir. The meniscus rolls under the glass.
  b("navy",12,26,19,22)
  b("sky",14,27,15,17)
  b("slate",17,27,12,16)
  for x=14,28 do
    local h=33+round(1.3*math.sin(x*.32+k.wave))
    b("grape",x,h,1,44-h)
    b("mana",x,h,1,4)
    b("lilac",x,h,1,1)
  end
  b("rune_l",15,29,2,8)
  b("lilac",15,38,1,3)
  b("white",17,29,2,2)
  b("lilac",24,38,2,2)
  for _,y in ipairs({24,44}) do
    b(ink,11,y,21,5)
    b("ochre",12,y+1,19,3)
    b("honey",12,y+1,15,2)
    b("light",14,y+1,5,2)
  end

  -- Cyclops aperture inset into the shell under the red visor.
  local eye=k.eye or 6
  o(ink,65,37,12,13)
  o("ochre",65,36,11)
  o("gold",64,35,10)
  o("navy",66,36,9,10)
  o(ink,67,36,8)
  if eye>0 then
    o("honey",68,36,6,eye)
    o("gold",69,35,5,math.max(1,eye-1))
    o("light",70,35,3,math.max(1,eye-2))
    b("white",66,35-eye//2,3,2)
  else
    l("blue",61,37,72,37)
  end
  p("wine",52,30,58,24,68,24,75,28,77,32,69,30,55,31)
  p("red",54,29,59,24,67,24,74,27,76,30,67,28)
  l("coral",57,27,60,25,67,25,71,26)

  -- A chain hangs below the lifting spar and winds into the side drum.
  local x,y=k.x-dx,k.y-dy
  local ex,ey=74,round(50+(y-50)*.24)
  local function link(t)
    return 47+(ex-47)*t,53+(ey-53)*t+4*t*(1-t)*k.sag
  end
  for i=1,8 do
    local ax,ay=link((i-1)/8)
    local bx,by=link(i/8)
    for j=-1,1 do l(ink,ax,ay+j,bx,by+j) end
    l(i%2==0 and "gold" or "ochre",ax,ay,bx,by)
    if i%2==0 then l("light",ax,ay-1,bx,by-1) end
  end
  -- The outer hydraulic rod extends as the elbow folds back.
  local function spar(ax,ay,bx,by,col,r,offset)
    local h=math.sqrt((bx-ax)^2+(by-ay)^2)
    local a,b=(ay-by)/h,(bx-ax)/h
    local u,v=ax+a*offset,ay+b*offset
    local m,n=bx+a*offset,by+b*offset
    p(col,u-a*r,v-b*r,m-a*r,n-b*r,m+a*r,n+b*r,u+a*r,v+b*r)
  end
  spar(ex,ey,x,y,ink,4,0)
  spar(ex,ey,x,y,"slate",3,0)
  spar(ex,ey,x,y,"sky",1,-2)
  spar(ex,ey,x,y,"blue",1,2)
  spar(47,50,ex,ey,ink,5,0)
  spar(47,50,ex,ey,"rust",4,0)
  spar(47,50,ex,ey,"red",2,-1)
  spar(47,50,ex,ey,"coral",.5,-3)
  o(ink,ex,ey,5)
  o("ochre",ex,ey,4)
  o("gold",ex-1,ey-1,3)
  cap(ex,ey)
  o(ink,46,50,11)
  o("ochre",46,50,10)
  o("gold",45,49,9)
  o("navy",46,50,8)
  for i=0,5 do
    local a=i*math.pi/3+y*.17
    l("honey",46,50,46+7*math.cos(a),50+7*math.sin(a))
  end
  o("ochre",46,50,5)
  o("gold",45,49,4)
  cap(46,50)

  -- Four brass teeth rake the grass into a six-paddle wheel.
  dx,dy=k.x,k.y
  for i=-10,11,7 do
    p(ink,i-2,2,i+3,2,i+3,15,i,20,i-3,20,i-2,15)
    p("ochre",i-1,4,i+2,4,i+2,15,i,19,i-2,19,i-1,16)
    l("gold",i,8,i,15,i-2,19)
    l("cream",i-1,13,i-1,15,i-2,17)
  end
  local spin=k.angle or (phase*math.pi/48+.1*math.sin(k.wave))
  o(ink,0,0,14)
  o("sea",0,0,13)
  o("kelp",-1,-1,12)
  o(ink,0,0,10)
  for i=0,5 do
    local a=i*math.pi/3+spin
    local function fan(r,t) return {r*math.cos(a+t),r*math.sin(a+t)} end
    local function blade(color,...)
      local path={}
      for _,v in ipairs({...}) do
        path[#path+1]={round(dx+v[1]),round(dy+v[2])}
      end
      c:poly(path,color)
    end
    blade("sea",fan(4,0),fan(10,-.1),fan(16,.05),fan(16,.64),fan(9,.47),fan(4,.86))
    blade("mint",fan(5,0),fan(10,-.1),fan(16,.05),fan(16,.48),fan(10,.27))
    blade("kelp",fan(5,0),fan(10,.2),fan(15,.4),fan(9,.42),fan(5,.64))
    blade("lime",fan(10,-.1),fan(16,.05),fan(16,.25))
  end
  -- Every second paddle carries a brass pin. The spacing matches
  -- the two-paddle turn made by the drum over one patrol loop.
  for i=0,2 do
    local a=spin+i*math.pi*2/3+.23
    local mx,my=round(12*math.cos(a)),round(12*math.sin(a))
    b("ochre",mx-1,my-1,3,3)
    b("gold",mx-1,my-1,2,2)
    b("cream",mx-1,my-1,1,1)
  end
  o(ink,0,0,7)
  o("ochre",0,0,6)
  o("gold",-1,-1,5)
  l("cream",-5,-2,-3,-5,0,-5)
  cap(0,0)
  -- Each pass winds a larger coil. Show it under the hub, then carry
  -- it forward until the host takes over its independent ground roll.
  if k.load then
    local x,y,r=table.unpack(k.load)
    dx,dy=dx+x,dy+y
    o(ink,0,0,r)
    o("moss",0,0,r-1)
    o("leaf",-1,-1,r-2)
    for i=0,4 do
      local a=spin+i*math.pi*.4
      local u,v=math.cos(a),math.sin(a)
      local x1,y1=u*r*.7,v*r*.7
      local x2,y2=u*r+v*3,v*r-u*3
      p("kelp",x1-v*2,y1+u*2,x2,y2,x2-v*4,y2+u*4,x1,y1)
      l("lime",x1,y1,x2,y2)
    end
    for i=0,25 do
      local a=spin+i*.4
      local r1=r*(.08+i*.031)
      local x1,y1=round(r1*math.cos(a)),round(r1*math.sin(a))
      b("sea",x1-1,y1-1,3,3)
      b("mint",x1-1,y1-1,2,2)
    end
    l("edge",-r+2,0,-r+3,-3,-r+5,-5)
  end
  c:outline(ink)
end

-- Comb pivot, chain slack, trailing weed, suspension, recoil and shutter.
local function key(x,y,sag,drag,bob,shift,eye,width)
  return {x=x,y=y,sag=sag,drag=drag,bob=bob,shift=shift,eye=eye,width=width}
end
local clips={
  {"idle",150,{
    key(93,45,14,-2,0),key(93,44,13,-1,0),key(92,43,13,0,-1),
    key(92,43,14,1,-1),key(92,44,15,2,0),key(93,46,15,1,1,0,2),
    key(93,47,14,0,1),key(93,46,14,-1,1),
  }},
  {"patrol",100,{
    key(93,47,13,-4,1),key(93,46,14,-5,0),key(92,44,15,-5,-1),
    key(92,44,14,-4,0),key(93,46,13,-3,1),key(93,47,13,-3,0),
    key(93,45,14,-4,-1),key(93,44,14,-5,0),
  }},
  {"turn",100,{
    key(93,45,14,-2,0),key(90,40,13,2,1,0,5,.85),key(85,36,11,5,2,1,3,.56),
    key(85,36,11,-5,2,1,3,.56),key(91,41,12,-5,-1,0,5,.85),key(93,46,14,-3,0),
  }},
  {"pursuit",50,{
    key(93,52,10,-8,2,2,4),key(93,50,12,-9,0,2,4),key(93,47,13,-10,-1,2,4),
    key(93,48,13,-9,0,2,4),key(93,51,12,-8,2,2,4),key(93,52,10,-7,1,2,4),
    key(93,49,12,-7,-1,2,4),key(93,48,13,-8,0,2,4),
  }},
  {"hurt",50,{
    key(90,39,12,2,-1,-3,1),key(86,32,8,6,-3,-5,0),key(87,34,10,7,-2,-4,0),
    key(91,44,14,4,0,-2,2),key(93,49,14,0,2,0,4),
  }},
  {"defeat",100,{
    key(90,37,11,3,-2,-3,2),key(86,32,9,6,-3,-5,0),key(86,41,11,4,2,-5,2),
    key(87,54,9,-2,8,-3,0),key(88,50,10,-5,5,-2,0),key(87,54,9,-3,9,-3,0),
    key(87,54,9,-1,10,-3,0),key(87,54,9,0,10,-3,0),
  }},
  -- Dip to gather, draw taut, lock for two poses and sling downwards.
  {"attack",100,{
    key(91,53,12,-5,2),key(88,49,10,-1,1,-1),key(87,39,8,2,0,-2),
    key(88,29,6,4,-1,-3,5),key(89,22,4,6,-2,-4,4),key(89,22,4,4,-2,-4,3),
    key(89,36,5,2,1,-2,2),key(93,54,6,-5,4,2,1),key(92,50,10,-7,2,1,3),
    key(90,41,12,-3,-1,0,5),key(91,40,14,2,-1),key(93,44,14,0,0),
  }},
}
-- Clockwise drum rotations in radians. A lifted coil on pose 7 is
-- released at (99,65), 43 px forward and 11 above the track baseline.
local wind={0,.25,.58,1.02,1.3,1.3,1.7,2.1,2.35,2.24,2.14,2.1}
local coils={{1,16,5},{3,16,7},{6,15,9},{7,15,10},{8,14,11},{8,14,11},{9,17,11}}
local collapse={-.1,-.28,-.48,-.77,-.88,-.95,-.97,-.97}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      k.wave=(i-1)*math.pi/4
      if name=="patrol" or name=="pursuit" then k.roll=(i-1)*4 end
      if name=="attack" then k.angle,k.load=wind[i],coils[i] end
      if name=="defeat" then k.angle=collapse[i] end
      local face=name=="turn" and i>3 and -dir or dir
      local c=s:cel("crawler",frame)
      draw(c,k)
      if face<0 or k.width then
        c:map(function(x,y)
          local src=56+round((x-56)*face/(k.width or 1))
          return c:get(src,y) or false
        end)
      end
      s:duration(frame,hold)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
