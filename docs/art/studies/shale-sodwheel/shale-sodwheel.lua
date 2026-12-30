-- Shale Sodwheel, a dry aqueduct tamper. Side study, 112 x 86.
-- The tread rides y75. Host anchors (56,76) and supplies dust at contact.
local palette=require("palette")
for _,pair in ipairs({
  {"coal","#30273a"},{"slate","#49415a"},{"steel","#746e80"},{"tin","#a2a3a2"},
  {"peat","#573041"},{"clay","#955033"},{"ochre","#d58038"},{"gold","#ffc360"},
  {"shine","#fff2b0"},{"navy","#202449"},{"saffron","#c37719"},{"sunflower","#f8bd16"},
  {"lemon","#ffe352"},{"glint","#fff7af"},{"red","#bf321c"},{"flare","#ff6819"},
  {"beam","#ffdb37"},{"depth","#39115f"},{"juice","#6722aa"},{"foam","#c05bff"},
  {"glass","#83ced6"},{"white","#ffffec"},{"indigo","#393a78"},{"lapis","#6365ac"}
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

  -- Sunflower yellow castings and a swept brass brow.
  p("coal",10,43,16,30,39,22,57,24,76,39,70,56,15,58)
  p("navy",11,44,16,30,38,23,48,20,61,20,70,23,79,31,76,39,61,52,15,53)
  p("saffron",12,43,17,30,37,23,49,20,60,20,69,23,77,30,53,40,47,50,12,48)
  p("sunflower",12,39,17,30,39,23,49,20,60,20,69,23,76,29,53,34,41,43,12,44)
  p("lemon",15,34,17,30,37,24,49,20,61,20,67,22,49,23,40,27,19,32)
  l("glint",18,30,28,27,34,26)
  p("navy",12,44,14,39,53,32,55,43,17,48,12,48)
  p("indigo",13,42,15,39,53,32,53,39,13,46)
  l("lapis",15,39,22,38)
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
  p("sunflower",47,27,54,21,62,20,70,22,78,29,56,29,48,32)
  p("lemon",47,28,54,21,62,20,70,22,58,23,54,26)
  l("glint",52,23,57,21,63,21)
  l("shine",49,33,56,30,61,30)
  for x=17,23,3 do l("navy",x,37,x-2,42) end
  l("lemon",16,35,23,33)
  p("peat",8,53,15,47,54,47,63,54,60,58,9,58)
  p("ochre",9,53,16,48,53,48,60,53,9,54)
  l("gold",10,53,16,48,51,48)
  l("shine",11,52,16,48,21,48)
  p("saffron",11,55,59,54,60,57,10,57)
  for _,x in ipairs({18,28,38,48}) do l("clay",x,52,x+2,49) end

  -- A round sight glass with a tilting meniscus.
  local tx,ty=body(36,38)
  disc("outline",tx,ty,13)
  disc("clay",tx,ty,12)
  disc("gold",tx-1,ty-1,11)
  disc("peat",tx,ty,10)
  disc("navy",tx,ty,9)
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
  disc("saffron",hx,hy,6)
  disc("sunflower",hx-1,hy-1,5)
  bolt(hx,hy)
  local function radial(t,...)
    local b={...}
    for i=1,#b,2 do
      local r,d=b[i]*.76,b[i+1]*.76
      b[i]=x+r*math.cos(t)-d*math.sin(t)
      b[i+1]=y+r*math.sin(t)+d*math.cos(t)
    end
    return table.unpack(b)
  end
  disc("peat",x,y,12)
  for i=0,11 do
    local t=a+i*math.pi/6
    poly("peat",radial(t,13,-4,19,-2,19,4,15,2,13,3))
    poly("ochre",radial(t,14,-3,19,-2,19,3,14,1))
    poly("gold",radial(t,15,-3,19,-2,19,1,16,0))
    line("shine",radial(t,19,-2,19,0))
  end
  disc("gold",x,y,11)
  disc("clay",x+1,y+1,10)
  disc("peat",x,y,9)
  disc("coal",x,y,8)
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

  -- The upper arm carries the slide. Two bronze joints steady it while
  -- the vertical rod travels freely down through the guide.
  local rx=96
  local base=k.sole or (51+dy+tilt)
  local axle=k.arm or (22+dy+tilt)
  local bx,by=body(49,23)
  local ex,ey=bx+18,math.max(8,round((by+axle)*.5)-10)
  poly("outline",bx-4,by-4,ex-2,ey-6,rx,axle-5,rx,axle+6,ex,ey+6,bx+4,by+5)
  poly("indigo",bx-3,by-3,ex-2,ey-5,rx,axle-4,rx,axle+4,ex,ey+5,bx+3,by+4)
  poly("sunflower",bx-3,by-3,ex-2,ey-5,rx,axle-4,rx,axle,ex,ey,bx+1,by+3)
  line("glint",bx-2,by-3,ex-2,ey-5,rx,axle-4)
  line("lapis",ex+4,ey+3,rx-4,axle+2)
  for _,joint in ipairs({{bx,by},{ex,ey}}) do
    local j,v=table.unpack(joint)
    disc("outline",j,v,6)
    disc("clay",j,v,5)
    disc("gold",j-1,v-1,4)
    disc("navy",j,v,3)
    bolt(j,v)
  end

  local function plate(t,left,top,right,bottom)
    poly(t,rx+left,top,rx+right,top,rx+right,bottom,rx+left,bottom)
  end
  plate("outline",-5,axle-8,5,base-15)
  plate("steel",-4,axle-7,4,base-14)
  plate("iron_l",-3,axle-7,0,base-14)
  plate("white",-3,axle-6,-3,base-15)
  plate("slate",3,axle-6,4,base-15)
  plate("outline",-8,axle-5,8,axle+5)
  plate("clay",-7,axle-4,7,axle+4)
  plate("sunflower",-7,axle-4,5,axle+2)
  plate("glint",-6,axle-4,3,axle-3)
  plate("navy",-7,axle+1,7,axle+3)
  -- A red safety catch folds up and out before the rod releases.
  local t=math.rad(k.latch or -68)
  local ux,uy=rx+3+6*math.cos(t),axle+6*math.sin(t)
  for i=-2,2 do
    line("outline",rx+3+i,axle,ux+i,uy)
    line("outline",rx+3,axle+i,ux,uy+i)
  end
  line("flare",rx+3,axle,ux,uy)
  disc("outline",ux,uy,3)
  disc("red",ux,uy,2)
  line("shine",ux-1,uy-1,ux,uy-1)
  bolt(rx+3,axle)

  -- Blued iron shoe with a replaceable scarred sole.
  plate("outline",-7,base-20,7,base-15)
  plate("ochre",-6,base-19,6,base-16)
  plate("gold",-6,base-19,3,base-18)
  plate("outline",-11,base-16,11,base)
  plate("slate",-10,base-15,10,base-1)
  plate("steel",-10,base-15,7,base-6)
  plate("tin",-10,base-15,6,base-14)
  plate("white",-9,base-15,-5,base-15)
  plate("navy",-10,base-12,9,base-6)
  for i=-10,5,7 do
    poly("sunflower",rx+i,base-7,rx+i+3,base-12,rx+i+6,base-12,rx+i+3,base-7)
  end
  plate("coal",-10,base-5,10,base-3)
  plate("iron_l",-10,base-2,6,base-1)
  line("white",rx-10,base-2,rx-6,base-2)
  line("slate",rx-5,base-1,rx-4,base-2)
  line("steel",rx+4,base-1,rx+5,base-2)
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
    {0,0,0,70,59,0},
    {0,-1,0,70,58,2,slosh=1},
    {0,-2,-1,70,57,5,valve=-1,slosh=1},
    {0,-2,-1,70,57,6,valve=-2},
    {0,-1,0,70,58,4,valve=-1,slosh=-1},
    {0,1,1,70,59,1,valve=1,slosh=-2,blink=2},
    {0,1,1,70,59,-2,valve=1,slosh=-1},
    {0,0,0,70,59,-1},
  }},
  {"patrol",100,{
    {0,1,1,71,59,0,track=0,slosh=1},
    {0,0,1,71,59,15,track=4,slosh=2,valve=1},
    {0,-1,0,71,58,30,track=8,slosh=1},
    {0,0,-1,71,58,45,track=12,valve=-1},
    {0,1,1,71,59,60,track=16,slosh=-1},
    {0,0,1,71,59,75,track=20,slosh=-2,valve=1},
    {0,-1,0,71,58,90,track=24,slosh=-1},
    {0,0,-1,71,58,105,track=28,valve=-1},
  }},
  {"turn",100,{
    {0,1,1,70,59,0},
    {-2,-1,-2,69,57,14,scale=.84,slosh=-2,bend=2},
    {-3,-2,-4,69,54,21,scale=.59,slosh=-3,bend=3},
    {2,-2,-3,69,54,24,scale=.59,slosh=3,bend=-3},
    {1,1,1,70,58,32,scale=.84,slosh=2,bend=-2},
    {0,1,1,70,59,42,slosh=1},
  }},
  {"pursuit",50,{
    {2,1,3,72,59,0,track=0,bend=-2,slosh=2},
    {3,0,3,73,59,22,track=4,bend=-3,slosh=3,valve=2},
    {3,-2,2,73,58,45,track=8,bend=-3,slosh=2},
    {2,-1,1,73,57,67,track=12,bend=-2,slosh=1,valve=-2},
    {2,1,3,72,59,90,track=16,bend=-2},
    {3,0,3,73,59,112,track=20,bend=-3,slosh=-1,valve=2},
    {3,-2,2,73,58,135,track=24,bend=-3},
    {2,-1,1,73,57,157,track=28,bend=-2,slosh=1,valve=-2},
  }},
  {"hurt",50,{
    {-3,1,-2,69,58,-9,blink=2,bend=2},
    {-6,-2,-6,67,53,-17,off=true,bend=5,slosh=-3},
    {-5,-3,-5,67,51,-22,off=true,bend=3,slosh=-4},
    {-2,0,-1,69,56,-19,bend=-2,slosh=1},
    {0,2,1,70,59,-12,bend=-1,slosh=3},
  }},
  {"defeat",100,{
    {-4,-1,-4,69,55,-10,slosh=-1,bend=3},
    {-5,-3,-6,67,50,-23,slosh=-4,bend=5,blink=2},
    {-3,-2,-5,68,51,-31,slosh=-3,bend=2,off=true},
    {0,3,3,70,58,-26,slosh=2,valve=4,bend=-4},
    {3,10,5,73,59,-13,slosh=4,valve=8,bend=-7,arm=42,sole=74,latch=20,off=true},
    {2,7,3,72,57,-6,slosh=2,valve=7,bend=-6,arm=38,sole=70,latch=40,off=true},
    {2,9,5,72,59,-3,slosh=-2,valve=10,bend=-7,arm=43,sole=74,latch=66,off=true},
    {2,9,5,72,59,-2,valve=10,bend=-7,arm=43,sole=74,latch=66,off=true},
  }},
  -- Tamper Drop. The ratchet catches on poses 3 and 5, then releases.
  -- Shoe strikes at (96,75) on pose 8. Keep the track still throughout.
  {"attack",100,{
    {0,0,0,70,59,0},
    {-1,1,-1,69,58,-6,arm=20,sole=46,latch=-72,slosh=-1},
    {-3,0,-3,67,56,-12,arm=15,sole=37,latch=-55,slosh=-2,bend=2},
    {-3,1,-2,67,56,-11,arm=16,sole=38,latch=-30,slosh=-1,bend=1},
    {-5,-1,-4,65,54,-16,arm=11,sole=31,latch=6,slosh=-3,bend=3,valve=-1},
    {-4,-1,-3,65,54,-16,arm=11,sole=31,latch=45,slosh=1,bend=2},
    {-1,1,1,68,57,-8,arm=21,sole=45,latch=59,slosh=3,bend=-2},
    {3,4,6,69,59,-1,arm=39,sole=74,latch=53,slosh=4,bend=-5,valve=4,blink=2},
    {1,-2,-1,69,57,4,arm=31,sole=74,latch=30,slosh=-4,bend=3,valve=1},
    {0,2,2,70,59,7,arm=30,sole=69,latch=18,slosh=-2,bend=2,valve=3},
    {0,0,-1,70,58,4,arm=23,sole=55,latch=-40,slosh=2,bend=-1},
    {0,-1,0,70,58,1,arm=21,sole=49,latch=-72,slosh=1},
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
