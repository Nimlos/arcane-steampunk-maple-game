-- Sodwheel, a turf cutter on Windward cape. Side study, 112 x 86.
-- The tread rides y75. The host moves (56,76) and throws the sod.
local palette=require("palette")
for _,pair in ipairs({
  {"coal","#30273a"},{"slate","#49415a"},{"steel","#746e80"},{"tin","#a2a3a2"},
  {"peat","#573041"},{"clay","#955033"},{"ochre","#d58038"},{"gold","#ffc360"},
  {"shine","#fff2b0"},{"fir","#203634"},{"moss","#425737"},{"olive","#798732"},
  {"spring","#b6be48"},{"lime","#eff587"},{"red","#bf321c"},{"flare","#ff6819"},
  {"beam","#ffdb37"},{"depth","#39115f"},{"juice","#6722aa"},{"foam","#c05bff"},
  {"glass","#83ced6"},{"white","#ffffec"}
}) do palette[#palette+1]=pair end
local s=px.sprite{w=112,h=86,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,face,k)
  local scale=k.scale or 1
  local dx,dy,tilt=k[1],k[2],k[3]
  local function X(x) return 56+round((x-56)*scale) end
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do pts[#pts+1]={X(a[i]),round(a[i+1])} end
    return pts
  end
  local function line(t,...) c:path(points(...),t) end
  local function poly(t,...) c:poly(points(...),t) end
  local function disc(t,x,y,r) c:ellipse(X(x),round(y),round(r*scale),r,t,true) end
  local function bolt(x,y)
    disc("peat",x,y,2)
    disc("ochre",x,y,1)
    line("shine",x-1,y,x,y-1)
  end

  -- Continuous chain. The bottom shoes counter the host's horizontal travel.
  poly("outline",10,62,18,53,57,53,66,61,66,67,59,74,17,74,10,68)
  poly("slate",12,62,19,55,57,55,64,61,64,67,58,72,18,72,12,67)
  poly("coal",12,66,20,60,61,60,61,67,57,71,18,71)
  for i=0,39 do
    local x=18+i
    local phase=(i+(k.track or 0))%8
    line(phase==0 and "outline" or phase<3 and "iron" or "iron_d",x,72,x,74)
  end
  for _,x in ipairs({21,38,55}) do
    disc("outline",x,64,8)
    disc("steel",x,64,7)
    disc("slate",x+1,65,6)
    disc("coal",x,64,5)
    disc("clay",x,64,4)
    disc("ochre",x-1,63,3)
    for i=0,2 do
      local a=i*math.pi*2/3+(k.track or 0)*math.pi/24
      line("gold",x+math.cos(a),64+math.sin(a),x+4*math.cos(a),64+4*math.sin(a))
    end
    disc("peat",x,64,2)
    disc("tin",x,64,1)
  end
  for i=0,2 do
    line("steel",11+i*2,63-i*3,13+i*2,64-i*3)
    line("steel",11+i*2,67+i*2,13+i*2,66+i*2)
  end

  -- Suspension pitches about the aft bearing.
  local function body(...)
    local a={...}
    for i=1,#a,2 do
      a[i+1]=a[i+1]+dy+(a[i]-35)*tilt/38
      a[i]=a[i]+dx
    end
    return table.unpack(a)
  end
  local function p(t,...) poly(t,body(...)) end
  local function l(t,...) line(t,body(...)) end
  local function stack(x,y)
    y=y+(k.valve or 0)
    local u=x+(k.bend or 0)
    p("outline",x-5,40,x-4,y+2,u-6,y-2,u+4,y-2,u+4,y+4,x+5,38)
    p("steel",x-4,38,u-3,y,u+3,y,x+4,35)
    p("coal",x-1,36,u,y+1,u+3,y+1,x+4,35)
    l("tin",u-2,y+2,x-3,29)
    for _,h in ipairs({y,y+7}) do
      local v=h==y and u or x
      p("peat",v-5,h-1,v+4,h-1,v+4,h+3,v-4,h+3)
      p("ochre",v-4,h,v+3,h,v+3,h+2,v-4,h+2)
      l("gold",v-4,h,v+2,h)
      l("shine",v-3,h,v-2,h)
      l("clay",v+2,h+1,v+2,h+2)
    end
  end
  stack(32,9)
  stack(19,15)

  -- Beetle green castings and a swept brass brow.
  p("coal",10,43,16,30,39,22,57,24,76,39,70,56,15,58)
  p("fir",11,44,16,30,38,23,48,20,61,20,70,23,79,31,76,39,61,52,15,53)
  p("moss",12,43,17,30,37,23,49,20,60,20,69,23,77,30,53,40,47,50,12,48)
  p("olive",12,39,17,30,39,23,49,20,60,20,69,23,76,29,53,34,41,43,12,44)
  p("spring",15,34,17,30,37,24,49,20,61,20,67,22,49,23,40,27,19,32)
  l("lime",18,30,28,27,34,26)
  p("outline",48,33,57,28,76,29,79,32,77,39,65,44,54,43)
  if not k.off then
    local t=k.blink or 0
    p("red",53,32,76,30,76,35-t,69,39-t,59,38-t)
    p("flare",55,32,76,31,73,35-t,64,37-t,60,36-t)
    l("beam",60,33,73,32)
    l("white",62,33,66,33)
  end
  p("clay",46,28,56,22,68,22,80,30,78,32,56,32,49,35)
  p("gold",46,28,58,21,68,23,79,30,56,30,49,33)
  p("olive",47,27,54,21,62,20,70,22,78,29,56,29,48,32)
  p("spring",47,28,54,21,62,20,70,22,58,23,54,26)
  l("lime",52,23,57,21,63,21)
  l("shine",49,33,56,30,61,30)
  for x=17,23,3 do l("fir",x,37,x-2,42) end
  l("spring",16,35,23,33)
  p("peat",8,53,15,47,54,47,63,54,60,58,9,58)
  p("ochre",9,53,16,48,53,48,60,53,9,54)
  l("gold",10,53,16,48,51,48)
  l("shine",11,52,16,48,21,48)
  p("moss",11,55,59,54,60,57,10,57)
  for _,x in ipairs({18,28,38,48}) do l("clay",x,52,x+2,49) end

  -- A round sight glass with a tilting meniscus.
  local tx,ty=body(36,38)
  disc("outline",tx,ty,13)
  disc("clay",tx,ty,12)
  disc("gold",tx-1,ty-1,11)
  disc("peat",tx,ty,10)
  disc("fir",tx,ty,9)
  disc("glass",tx,ty,8)
  disc("rune_d",tx+1,ty+1,7)
  local q=k.slosh or 0
  for i=-8,8 do
    local h=math.floor(math.sqrt(64-i*i))
    local top=math.max(-h,math.min(h,round(-1+i*q/8-i*i/32)))
    line("depth",tx+i,ty+top,tx+i,ty+h)
    line("juice",tx+i,ty+top,tx+i,ty+math.min(h,top+3))
    line("foam",tx+i,ty+top,tx+i,ty+top)
  end
  line("white",tx-6,ty-2,tx-5,ty-5,tx-3,ty-6)
  line("glass",tx-6,ty,tx-6,ty+2)
  disc("foam",tx+2,ty+3,1)
  line("shine",tx-10,ty-5,tx-6,ty-10)
  bolt(body(51,27))

  -- Ram and toothed cutter, free to rise clear of the track.
  local x,y,a=k[4],k[5],math.rad(k[6])
  local hx,hy=body(53,47)
  poly("outline",hx,hy-7,x,y-5,x,y+5,hx,hy+8)
  poly("steel",hx,hy-5,x,y-4,x,y+3,hx,hy+5)
  line("shine",hx,hy-4,x,y-3)
  disc("outline",hx,hy,7)
  disc("moss",hx,hy,6)
  disc("olive",hx-1,hy-1,5)
  bolt(hx,hy)
  local function radial(t,...)
    local b={...}
    for i=1,#b,2 do
      local r,d=b[i],b[i+1]
      b[i]=x+r*math.cos(t)-d*math.sin(t)
      b[i+1]=y+r*math.sin(t)+d*math.cos(t)
    end
    return table.unpack(b)
  end
  disc("peat",x,y,16)
  for i=0,11 do
    local t=a+i*math.pi/6
    poly("peat",radial(t,13,-4,19,-2,19,4,15,2,13,3))
    poly("ochre",radial(t,14,-3,19,-2,19,3,14,1))
    poly("gold",radial(t,15,-3,19,-2,19,1,16,0))
    line("shine",radial(t,19,-2,19,0))
  end
  disc("gold",x,y,15)
  disc("clay",x+1,y+1,14)
  disc("peat",x,y,12)
  disc("coal",x,y,11)
  for i=0,5 do
    local t=a+i*math.pi/3
    poly("clay",radial(t,3,-4,12,0,12,4,4,2))
    poly("ochre",radial(t,4,-4,12,0,11,2,4,0))
    line("gold",radial(t,4,-4,12,0))
  end
  disc("outline",x,y,7)
  disc("clay",x,y,6)
  disc("gold",x-1,y-1,5)
  disc("peat",x,y,4)
  disc("steel",x,y,3)
  line("shine",radial(a,3,0,-3,0))
  c:outline("outline")
  -- Reflect after rasterising to keep each tooth identical across facings.
  if face<0 then
    for y=0,85 do
      for u=0,55 do
        local v=111-u
        local left,right=c:get(u,y),c:get(v,y)
        c:px(u,y,right)
        c:px(v,y,left)
      end
    end
  end
end

-- Keys give suspension x, y, pitch, blade hub x, y and rotation in degrees.
-- Stack valves kick at pressure peaks. The fluid follows one beat later.
local clips={
  {"idle",150,{
    {0,0,0,79,54,0},
    {0,-1,0,79,53,2,slosh=1},
    {0,-2,-1,79,52,5,valve=-1,slosh=1},
    {0,-2,-1,79,52,6,valve=-2},
    {0,-1,0,79,53,4,valve=-1,slosh=-1},
    {0,1,1,79,54,1,valve=1,slosh=-2,blink=2},
    {0,1,1,79,54,-2,valve=1,slosh=-1},
    {0,0,0,79,54,-1},
  }},
  {"patrol",100,{
    {0,1,1,80,54,0,track=0,slosh=1},
    {0,0,1,80,54,15,track=4,slosh=2,valve=1},
    {0,-1,0,80,53,30,track=8,slosh=1},
    {0,0,-1,80,53,45,track=12,valve=-1},
    {0,1,1,80,54,60,track=16,slosh=-1},
    {0,0,1,80,54,75,track=20,slosh=-2,valve=1},
    {0,-1,0,80,53,90,track=24,slosh=-1},
    {0,0,-1,80,53,105,track=28,valve=-1},
  }},
  {"turn",100,{
    {0,1,1,79,54,0},
    {-2,-1,-2,77,52,14,scale=.84,slosh=-2,bend=2},
    {-3,-2,-4,76,49,21,scale=.59,slosh=-3,bend=3},
    {2,-2,-3,77,49,24,scale=.59,slosh=3,bend=-3},
    {1,1,1,79,53,32,scale=.84,slosh=2,bend=-2},
    {0,1,1,79,54,42,slosh=1},
  }},
  {"pursuit",50,{
    {2,1,3,83,54,0,track=0,bend=-2,slosh=2},
    {3,0,3,84,54,22,track=4,bend=-3,slosh=3,valve=2},
    {3,-2,2,85,53,45,track=8,bend=-3,slosh=2},
    {2,-1,1,84,52,67,track=12,bend=-2,slosh=1,valve=-2},
    {2,1,3,83,54,90,track=16,bend=-2},
    {3,0,3,84,54,112,track=20,bend=-3,slosh=-1,valve=2},
    {3,-2,2,85,53,135,track=24,bend=-3},
    {2,-1,1,84,52,157,track=28,bend=-2,slosh=1,valve=-2},
  }},
  {"hurt",50,{
    {-3,1,-2,76,53,-9,blink=2,bend=2},
    {-6,-2,-6,72,48,-17,off=true,bend=5,slosh=-3},
    {-5,-3,-5,73,46,-22,off=true,bend=3,slosh=-4},
    {-2,0,-1,77,51,-19,bend=-2,slosh=1},
    {0,2,1,79,54,-12,bend=-1,slosh=3},
  }},
  {"defeat",100,{
    {-4,-1,-4,76,50,-10,slosh=-1,bend=3},
    {-5,-3,-6,73,45,-23,slosh=-4,bend=5,blink=2},
    {-3,-2,-5,74,46,-31,slosh=-3,bend=2,off=true},
    {0,3,3,79,53,-26,slosh=2,valve=4,bend=-4},
    {3,10,5,84,54,-13,slosh=4,valve=8,bend=-7,off=true},
    {2,7,3,83,52,-6,slosh=2,valve=7,bend=-6,off=true},
    {2,9,5,83,54,-3,slosh=-2,valve=10,bend=-7,off=true},
    {2,9,5,83,54,-2,valve=10,bend=-7,off=true},
  }},
  -- Furrow Break. Lift the cutter, bury its teeth, extend the hydraulic
  -- arm on pose eight. The host lunges 27 px on that same contact.
  {"attack",100,{
    {0,0,0,79,54,0},
    {-2,-1,-2,77,51,5,slosh=-1,bend=1},
    {-4,-2,-4,74,48,13,valve=-1,slosh=-2,bend=3},
    {-6,-2,-5,72,45,23,valve=-2,slosh=-3,bend=4},
    {-6,-1,-5,72,44,37,valve=-2,slosh=-1,bend=3},
    {-5,0,1,74,49,53,slosh=2,bend=-1},
    {-4,2,5,77,54,71,valve=2,slosh=3,bend=-3},
    {5,2,5,90,54,95,valve=3,slosh=4,bend=-6,track=27},
    {4,1,4,89,54,115,valve=1,slosh=-1,bend=-3},
    {2,-1,-1,86,51,133,slosh=-4,bend=3},
    {0,-1,-2,81,50,148,valve=-1,slosh=-2,bend=1},
    {0,1,0,79,53,157,slosh=1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local start=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      local face=name=="turn" and i>3 and -dir or dir
      draw(s:cel("cutter",frame),face,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),start,frame)
  end
end
return s
