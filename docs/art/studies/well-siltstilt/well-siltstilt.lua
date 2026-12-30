-- Well Siltstilt, N06 aqueduct pressure tester. Proposal, side view 112 x 96.
-- Ground anchor (56,86). Host supplies movement at four pixels per stride pose.
local palette = require("palette")
for _,swatch in ipairs({
  {"blue","#163143"},{"teal","#265469"},{"green","#40858b"},
  {"wine","#632036"},{"red","#b72c31"},{"vermilion","#ed4b29"},
  {"peach","#ff9160"},{"milk","#fffadb"},{"sun","#ffdd78"},
  {"gold","#e7a03a"},{"copper","#ac5227"},{"oxide","#633237"},
  {"deep","#36165b"},{"mana","#7222b1"},{"wave","#b266ff"},
  {"enamel","#4b88b8"},{"powder","#93d4f7"},{"glaze","#d9f9ff"},
  {"cyan","#1de9ea"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=112,h=96,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,left,key)
  local function points(...)
    local a,ps={...},{}
    for i=1,#a,2 do ps[#ps+1]={round(a[i]),round(a[i+1])} end
    return ps
  end
  local function l(col,...) c:path(points(...),col) end
  local function p(col,...) c:poly(points(...),col) end
  local function dot(col,x,y) c:px(round(x),round(y),col) end
  local function oval(col,x,y,r,h) c:ellipse(round(x),round(y),r,h or r,col,true) end
  local function pin(x,y,far)
    oval("outline",x,y,3)
    oval(far and "leather" or "copper",x,y,2)
    l(far and "brass" or "sun",x-2,y,x-1,y-2,x+1,y-2)
    oval("blue",x,y,1)
    dot(far and "gold" or "milk",x,y)
  end
  local x,y,h,v,angle,extension=table.unpack(key)
  local function leg(far,k)
    local ax,ay,kx,ky=table.unpack(k)
    local hx,hy=x+(far and 6 or 0),y+9
    local low,mid,hi="copper","gold","sun"
    if far then low,mid,hi="oxide","leather_l","brass_l" end
    -- The high backwards hinge gives the foot room to clear the rushes.
    for i=-2,2 do
      l(i==-2 and "blue" or i==-1 and hi or i==0 and mid or "oxide",
        hx+i,hy,kx+i,ky)
    end
    for i=-1,1 do l(i==-1 and hi or i==0 and mid or low,kx+i,ky,ax+i,ay) end
    l("blue",kx,ky+2,round((ax+kx)/2),round((ay+ky)/2))
    pin(kx,ky,far)
    p("blue",ax-2,ay-3,ax+1,ay-3,ax+2,ay+1,ax+8,ay+3,ax-5,ay+3,ax-1,ay+1)
    l(low,ax-5,ay+3,ax,ay+1,ax+6,ay+2)
    l(hi,ax,ay+1,ax+3,ay+1,ax+6,ay+2)
    l(mid,ax-2,ay-2,ax+1,ay-2)
  end
  leg(true,key[8])
  leg(false,key[7])

  -- Three linked sections of a folding neck with a narrow return pipe.
  local function bar(a,b,u,w)
    local dx,dy=u-a,w-b
    local len=math.max(1,math.sqrt(dx*dx+dy*dy))
    local nx,ny=dy/len,-dx/len
    if nx+ny>0 then nx,ny=-nx,-ny end
    p("blue",a-3*nx,b-3*ny,u-3*nx,w-3*ny,u+2*nx,w+2*ny,a+2*nx,b+2*ny)
    for i=-3,2 do
      l(i==-3 and "outline" or i==-2 and "blue" or i==-1 and "green" or
        i==0 and "copper" or i==1 and "gold" or "sun",
        a+i*nx,b+i*ny,u+i*nx,w+i*ny)
    end
  end
  local a,b,u,w=table.unpack(key[9])
  bar(x+10,y,a,b)
  bar(a,b,u,w)
  bar(u,w,h,v)
  pin(a,b)
  pin(u,w)

  -- Two swept counterweights under the pressure tank.
  local tail=x-30+(key.tuck or 0)
  local ty=y-7+(key.tail or 0)
  p("blue",x-9,y-3,tail,ty,tail+6,ty+7,tail+2,ty+8,x-8,y+7)
  p("teal",x-14,y-3,tail+1,ty+1,tail+9,ty+7)
  l("gold",tail+3,ty+8,x-14,y+3)
  p("enamel",x-13,y-6,tail+2,ty-4,tail+6,ty,x-15,y-2)
  l("glaze",tail+2,ty-4,x-14,y-6)
  local function shell(col, ...)
    local t={...}
    for i=1,#t,2 do t[i],t[i+1]=x+t[i],y+t[i+1] end
    p(col,table.unpack(t))
  end
  shell("blue",-16,-5,14,-4,12,6,6,12,-5,12,-12,8)
  shell("copper",-16,-6,16,-6,14,4,8,10,-7,10,-14,4)
  shell("blue",-18,-9,16,-9,14,3,8,8,-8,8,-15,2)
  shell("enamel",-18,-9,15,-9,13,0,9,5,-10,5,-15,1)
  shell("powder",-17,-8,12,-8,7,-4,-10,2,-15,0)
  shell("glaze",-15,-7,0,-7,-13,-5)
  shell("oxide",-20,-11,-17,-13,13,-13,17,-11,17,-8,-18,-8)
  l("gold",x-19,y-11,x+16,y-11,x+16,y-10,x-19,y-10)
  l("milk",x-17,y-12,x-8,y-12)
  l("sun",x-7,y-12,x+11,y-12)
  for _,i in ipairs({-1,1}) do
    l("gold",x+i*16,y-8,x+i*13,y,x+i*9,y+3)
    l("sun",x+i*15,y-8,x+i*13,y-3)
    dot("milk",x+i*11,y-4)
    dot("gold",x+i*9,y+5)
  end
  -- A red lever key swings upright as pressure builds in the well.
  local lever=math.rad(key.lever or 14)
  local function keyPoint(i,j)
    return x-9-i*math.cos(lever)+j*math.sin(lever),y-13-i*math.sin(lever)-j*math.cos(lever)
  end
  local sx,sy=keyPoint(0,0)
  local tx,ty=keyPoint(16,0)
  for j=-2,2 do
    local ix,iy=keyPoint(0,j)
    local jx,jy=keyPoint(16,j)
    l(j==-2 and "wine" or j==-1 and "red" or j==2 and "peach" or "vermilion",ix,iy,jx,jy)
  end
  oval("wine",tx,ty,4)
  oval("vermilion",tx,ty-1,3)
  l("peach",tx-2,ty-2,tx-1,ty-3,tx+1,ty-3)
  dot("milk",tx-2,ty-2)
  pin(sx,sy)
  -- Brass pressure dial with a moving needle.
  local dx,dy=x-12,y-2
  oval("outline",dx,dy,7)
  oval("copper",dx,dy,6)
  oval("sun",dx-1,dy-1,5)
  oval("milk",dx,dy,4)
  for i=-1,1 do dot("teal",dx+3*i,dy-4+2*i*i) end
  local needle=math.rad(key.needle or -32)
  l("red",dx,dy+1,dx+3*math.sin(needle),dy-3*math.cos(needle))
  dot("blue",dx,dy+1)
  -- Gilt reed sprig on the front plate.
  l("gold",x+6,y+5,x+11,y-1,x+13,y-5)
  l("sun",x+9,y,x+9,y+1,x+12,y)
  l("sun",x+11,y-4,x+11,y-2,x+14,y-3)
  pin(x,y+10)
  -- A sloshing meniscus below the unfilled top of the sight glass.
  local f,g=x+2,y-1
  oval("wine",f,g,9)
  oval("copper",f,g,8)
  oval("sun",f-1,g-1,7)
  oval("blue",f,g,6)
  oval("teal",f,g,5)
  l("green",f-4,g-2,f-2,g-4,f+2,g-4)
  local tilt=key.tilt or 0
  for i=-5,5 do
    local top=round(g-1+tilt*i/5-i*i/24)
    local bottom=g+math.floor(math.sqrt(27-i*i))
    l("deep",f+i,top,f+i,bottom)
    l("mana",f+i,top,f+i,math.min(top+2,bottom))
    dot("wave",f+i,top)
  end
  l("milk",f-4,g,f-4,g-2,f-2,g-4)
  dot("rune_l",f,g-4)
  l("wave",f+2,g+4,f+4,g+2)
  dot("skin_l",f-1,g+1)

  -- Nested brass tubes and a dark rim on the cap.
  local r=math.rad(angle)
  local function bill(fn,col,...)
    local t={...}
    for i=1,#t,2 do
      local q,z=t[i],t[i+1]
      t[i]=h+q*math.cos(r)-z*math.sin(r)
      t[i+1]=v+q*math.sin(r)+z*math.cos(r)
    end
    fn(col,table.unpack(t))
  end
  local d=extension
  local function tube(start,finish,radius)
    bill(p,"oxide",start,-radius,finish,-radius,finish,radius,start,radius)
    bill(p,"gold",start,1-radius,finish-1,1-radius,finish-1,radius-1,start,radius-1)
    bill(l,"sun",start,1-radius,finish-1,1-radius)
    bill(l,"copper",start,radius-1,finish-1,radius-1)
  end
  tube(6,d,2)
  tube(5,math.max(8,round(d*.67)),3)
  tube(3,10,4)
  bill(l,"milk",6,-3,9,-3)
  tube(d-3,d+1,4)
  bill(l,"blue",d,-3,d,3)
  bill(l,"teal",d+1,-2,d+1,2)
  bill(l,"milk",d-3,-3,d-2,-3)

  -- Swept crest and shuttered rangefinder.
  local tip=h-19+(key.tuck or 0)
  local z=v-6+(key.plume or 0)
  p("blue",h-3,v-5,tip,z,tip+6,z+4,h-4,v)
  l("green",tip+2,z+1,h-6,v-4)
  p("teal",h-3,v-2,tip+3,z+6,tip+9,z+8,h-4,v+2)
  l("gold",tip+3,z+6,h-5,v-2)
  oval("enamel",h-1,v,8,6)
  p("powder",h-8,v-1,h-5,v-6,h+2,v-6,h+7,v-2,h,v,h-6,v+1)
  l("glaze",h-7,v-3,h-5,v-5,h-2,v-5)
  l("milk",h-5,v-5,h-4,v-5)
  l("gold",h-7,v+1,h-4,v+4,h+1,v+5)
  oval("gold",h+1,v,5)
  oval("blue",h+1,v,4)
  local open=key.eye or 3
  if open>0 then
    oval("rune_d",h+1,v,3,open)
    oval("cyan",h+2,v,2,math.min(open,2))
    dot("milk",h+1,v-1)
    dot("rune_l",h+2,v-1)
  else
    l("iron",h-2,v,h+4,v)
  end
  c:outline("outline")
  -- Reflect the raster so both sides keep exactly the same nozzle edges.
  if left then
    for row=0,95 do
      for i=0,55 do
        local a,b=c:get(i,row),c:get(111-i,row)
        if a~=b then
          c:px(i,row,b)
          c:px(111-i,row,a)
        end
      end
    end
  end
end
local rest={50,43,77,19,8,22,{47,81,39,65},{63,81,51,65},{73,35,64,25}}
-- Planted poses use the same feet. Let the hocks take up the weight as
-- the tank moves, then unfurl the separate elbow and wrist of the neck.
local function planted(x,y,h,v,angle,extension,a,b,u,w,options)
  local k={x,y,h,v,angle,extension,
    {47,81,39+x-50,65+round((y-43)/2)},
    {63,81,51+x-50,65+round((y-43)/2)},{a,b,u,w}}
  for name,value in pairs(options or {}) do k[name]=value end
  return k
end
local idle={
  rest,
  planted(50,43,78,19,10,22,73,35,65,25,{plume=-1}),
  planted(50,44,79,20,13,22,73,36,66,26,{tail=-1,tilt=1}),
  planted(50,45,79,22,14,22,73,37,66,28,{tail=-2,plume=-1}),
  planted(50,44,78,22,13,22,73,36,65,27,{tail=-1,eye=1}),
  planted(50,43,77,21,10,22,73,35,64,26,{plume=1,tilt=-1}),
  planted(50,42,76,19,7,22,72,34,63,24,{tail=1,plume=1}),
  planted(50,42,76,18,6,22,72,34,63,24,{tail=1}),
}
-- Stance lasts through the next heel strike. On the way forward the
-- swing foot rises in a high arc to clear the water and the reeds.
local function stride(run)
  local poses={}
  local ankles={64,60,56,52,48,45,51,61}
  local function foot(i,x,y)
    local ax=ankles[i]
    local ay=81-({0,0,0,0,0,6,11,7})[i]
    if run and i>=6 then ax,ay=ax+({-3,1,5})[i-5],ay-3 end
    local dx,dy=ax-x,ay-y
    local distance=math.sqrt(dx*dx+dy*dy)
    local bend=math.sqrt(math.max(5,17*17-distance*distance/4))
    return {ax,ay,round((x+ax)/2-bend*dy/distance),round((y+ay)/2+bend*dx/distance)}
  end
  for i=1,8 do
    local j=(i-1)%4+1
    local x=run and 54 or 51
    local y=run and ({46,49,46,43})[j] or ({44,45,42,41})[j]
    local v=run and ({32,34,35,31})[j] or ({22,23,22,20,18,17,18,20})[i]
    local h=run and ({82,82,81,80})[j] or ({78,78,77,76})[j]
    local angle=run and ({4,8,7,3})[j] or ({14,16,13,7,3,0,3,8})[i]
    poses[i]={x,y,h,v,angle,22,foot(i,x,y+9),foot((i+3)%8+1,x+6,y+9),
      {x+22,y-(run and 2 or 8),h-(run and 12 or 13),v+(run and 0 or 6)},
      lever=({14,21,16,10})[j],needle=({-30,-6,-20,-42})[j],
      tail=({0,-2,0,2})[j],tilt=({0,1,0,-1})[j],plume=({1,-1,-1,1})[j]}
  end
  return poses
end
local pivot=planted(55,46,59,23,18,13,67,35,54,30,{tuck=11,eye=2})
local glance=planted(52,45,69,18,1,18,72,36,59,28,{tuck=6})
local turn={rest,glance,pivot,pivot,glance,rest}
local hurt={
  planted(47,45,72,20,-7,22,70,37,60,25,{eye=1,tail=-3,tilt=-1}),
  planted(44,48,66,18,-16,22,67,38,55,28,{eye=0,tail=-5,tilt=-2}),
  planted(45,48,67,19,-13,22,68,39,56,29,{eye=1,tail=-3,tilt=1}),
  planted(48,45,72,20,1,22,71,36,60,27,{eye=2,tail=1,tilt=1}),
  rest,
}
local down={49,71,77,71,0,22,{40,81,30,78},{66,81,73,77},{70,61,73,70},
  eye=0,tail=10,plume=5,tilt=0,lever=-15,needle=-70}
local defeat={
  hurt[2],hurt[3],
  {46,55,70,33,8,22,{47,81,34,68},{63,81,48,67},{69,48,58,39},
    eye=1,tail=-4,plume=-2,tilt=2},
  {48,65,76,49,24,22,{46,81,31,75},{64,81,68,72},{71,58,62,50},
    eye=0,tail=-2,plume=-3,tilt=1},
  {49,71,80,68,8,22,{42,81,30,79},{65,81,73,79},{72,62,73,70},
    eye=0,lever=-20,needle=-65,tail=5,plume=-4,tilt=-2},
  {49,68,79,64,6,22,{41,81,30,76},{66,81,72,76},{71,59,72,66},
    eye=0,lever=10,needle=-55,tail=13,plume=3,tilt=2},
  down,down,
}
-- Spout Test. Prime, aim and release at 700 ms. The host jet attaches to
-- (105,56) on poses 8–10. Let the barrel extend against the initial recoil.
local attack={
  rest,
  planted(49,44,74,17,3,20,72,36,61,24,{lever=34,needle=-15,plume=2,tail=-1}),
  planted(47,45,71,16,-2,16,70,36,59,25,{lever=58,needle=10,plume=3,tail=-2,tilt=-1}),
  planted(46,46,68,16,-5,13,69,37,56,25,{lever=82,needle=40,plume=3,tail=-3,eye=2}),
  planted(46,47,67,17,-6,12,69,38,55,26,{lever=90,needle=62,plume=2,tail=-4,eye=1}),
  planted(50,47,76,29,18,12,73,39,63,32,{lever=90,needle=70,plume=-2,tail=-4,tilt=1}),
  planted(54,50,83,48,8,14,73,40,78,53,{lever=90,needle=78,plume=-5,tail=-6,tilt=2}),
  planted(55,53,85,56,0,19,75,44,75,58,{lever=68,needle=52,plume=-6,tail=-7,tilt=1}),
  planted(51,54,80,56,0,24,71,43,70,58,{lever=46,needle=26,plume=-2,tail=-5,tilt=-2}),
  planted(49,51,81,56,0,23,70,41,71,56,{lever=22,needle=-2,plume=1,tail=-1,tilt=-1}),
  planted(48,46,79,38,18,21,70,35,67,44,{lever=8,needle=-52,plume=4,tail=2,tilt=1}),
  planted(50,43,77,22,12,22,73,35,64,27,{lever=17,needle=-40,plume=2,tail=1}),
}
local frame=0
local function clip(name,ms,poses)
  for _,dir in ipairs({"right","left"}) do
    local start=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      local reverse=name=="turn" and i>3
      draw(s:cel("Well Siltstilt",frame),(dir=="left")~=reverse,k)
      s:duration(frame,ms)
    end
    s:tag(name.."_"..dir,start,frame)
  end
end
clip("idle",150,idle)
clip("patrol",100,stride(false))
clip("turn",100,turn)
clip("pursuit",50,stride(true))
clip("hurt",50,hurt)
clip("defeat",100,defeat)
clip("attack",100,attack)
return s
