-- Silk Vanehoof, a vanilla and periwinkle grazer under the sailcloth at N13.
-- Study adapted from Vanehoof. Ground anchor (52,74). Host handles travel and shadow.
local palette=require("palette")
for _,swatch in ipairs({
  {"dusk","#62537c"},{"silver","#aba7c1"},{"fur","#f6e5bb"},{"sun","#fff5d4"},
  {"butter","#ffca65"},{"milk","#fffef1"},{"mist","#d2cddd"},{"shadow","#8887a7"},
  {"deep","#373466"},{"iris","#5557aa"},{"silk","#9491f5"},{"lilac","#edcaff"},
  {"night","#27203c"},{"slate","#49456b"},{"gleam","#afa7ea"},{"azure","#72d9ff"}
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=104,h=86,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,k)
  local scale=k.scale or 1
  local rise=k.y or 0
  local wind=k.wind or 0
  local front=k.front or 0
  local function plane(x,y,angle)
    local co,si=math.cos(angle or 0),math.sin(angle or 0)
    local function pts(...)
      local a,t={...},{}
      for i=1,#a,2 do
        t[#t+1]={round(52+scale*(x+a[i]*co-a[i+1]*si-52)),round(y+a[i]*si+a[i+1]*co)}
      end
      return t
    end
    return function(col,...) c:poly(pts(...),col) end,
      function(col,...) c:path(pts(...),col) end
  end
  local p,l=plane(0,0)
  local function leg(near,fore,foot)
    local x=(fore and 65+front or 40)+(near and -2 or 3)
    local y=49+rise
    local u,v=foot[1],72-foot[2]
    local knee=round(x*.55+u*.45)+(fore and 1 or -5)
    local h=round((v+y)*.5)-1
    local low=near and "silver" or "dusk"
    p(low,x-6,y-2,x+6,y-3,x+4,y+6,knee+2,h+2,knee-2,h+1,x-5,y+5)
    p(near and "mist" or "shadow",x-3,y+3,x+3,y+5,knee+2,h+2,knee-1,h+3,knee-2,h)
    p("night",knee-2,h,knee+2,h+2,u+1,v-2,u+4,v-1,u+4,v,u-2,v,u-2,v-3)
    if near then
      l("milk",x-2,y+4,knee-1,h)
      l("slate",knee-1,h+2,u-1,v-3)
      l("gleam",u-1,v-2,u+1,v-2)
      l("outline",u+2,v-1,u+2,v)
    end
  end
  local feet=k.feet or {{43,0},{69,0},{34,0},{61,0}}
  leg(false,false,feet[1])
  leg(false,true,feet[2])
  -- One broad ribbon twisting in the lee. Its last knot carries the silk fan.
  local function ribbon()
    local drift=math.sin(wind)
    local sway=math.cos(wind)
    local drop=rise+(k.snap or 0)
    local rest=k.rest
    local knots=k.lash or rest and {
      {36,42+rise},{23,42+rise},{11,47+rise},
      {10,52+rise},{16,rest},{22,rest}} or {
      {36,42+rise},{23,31+rise+drift*2},{10,33+drop+sway*3},
      {8,42+drop+sway*2},{16+drift*2,48+drop},{22+drift*2,54+drop}}
    local function point(j,t)
      local function axis(i)
        local a,b=knots[math.max(1,j-1)][i],knots[j][i]
        local d,e=knots[j+1][i],knots[math.min(#knots,j+2)][i]
        return b+.5*t*(d-a+t*(2*a-5*b+4*d-e+t*(3*(b-d)+e-a)))
      end
      return axis(1),axis(2)
    end
    for j=1,#knots-1 do
      local last
      for i=0,12 do
        local t=i/12
        local x,y=point(j,t)
        local nx,ny=point(j,t+.01)
        local theta=math.atan(ny-y,nx-x)
        local w=1.2+1.6*math.cos((j+t)*1.25-.3*drift)^2
        local dx,dy=-w*math.sin(theta),w*math.cos(theta)
        if last then
          local a,b,u,v=table.unpack(last)
          p("deep",a-u,b-v,x-dx,y-dy,x+dx,y+dy,a+u,b+v)
          p("iris",a-u*.5,b-v*.5,x-dx*.5,y-dy*.5,x+dx,y+dy,a+u,b+v)
          l("silk",a,b,x,y)
          l(w>2.3 and "milk" or "lilac",a+u,b+v,x+dx,y+dy)
        end
        last={x,y,dx,dy}
      end
    end
    local x,y=table.unpack(knots[#knots])
    local tip,edge=plane(x,y,k.fan or (2.12+.32*sway))
    tip("deep",-3,-2,4,-5,9,-4,14,-1,9,0,16,4,8,4,11,7,3,5,-2,2)
    tip("iris",-2,-2,4,-4,10,-3,6,0,12,3,5,3,8,5,2,4)
    tip("silk",0,-2,5,-4,11,-2,5,-2,12,2,5,1,7,4,3,3)
    edge("lilac",0,0,4,0,9,2)
    edge("azure",2,3,5,4)
    tip("dusk",-3,-3,1,-3,1,3,-3,3)
    edge("butter",-1,-3,-1,2)
    edge("milk",-2,0,-2,2)
  end
  if not k.lash then ribbon() end
  local b,d=plane(0,rise)
  b("dusk",31,45,34,39,41,36,55,38,66,34,72+front,40,74+front,50,68+front,57,51,55,37,57,32,53)
  b("mist",32,47,38,39,64,43,72+front,51,68+front,56,52,54,38,55)
  b("milk",32,43,46,41,60,45,64,52,54,53,43,51,34,53)
  b("silver",31,46,34,39,41,36,56,38,63,36,66,46,59,51,47,48,38,49,33,51)
  b("fur",31,45,35,39,41,36,56,38,61,44,54,48,42,45,32,49)
  b("sun",32,42,37,38,42,37,54,39,49,42,40,40,33,45)
  d("milk",34,40,39,37,43,37)
  d("butter",41,42,43,42,44,41)
  d("milk",47,43,48,43)
  d("butter",51,42,53,42)
  leg(true,false,feet[3])
  b("fur",32,47,37,43,43,45,44,49,41,53,37,55,34,53)
  d("milk",36,46,38,45)
  d("butter",41,47,42,47)
  b("sun",33,47,36,44,40,44,35,48,34,51)
  local x,y=75+(k.reach or 0),29+rise+(k.nod or 0)
  local a=math.sin(wind)*2
  local tuft=29+rise+a
  -- Swept crest and heavy pale brisket.
  p("deep",x,y-6,x-13,y-8,43,tuft,52,tuft+1,39,33+rise+a,50,34+rise,
    45,39+rise,53,38+rise,49,43+rise,65+front,46+rise)
  p("iris",x-3,y-5,x-15,y-6,46,tuft,56,tuft,44,32+rise+a,54,32+rise,49,37+rise,65,41+rise)
  p("silk",x-5,y-6,x-13,y-7,45,tuft,60,tuft-2,46,32+rise+a,55,32+rise,61,36+rise)
  l("lilac",x-8,y-7,x-14,y-7,46,tuft)
  l("lilac",49,32+rise+a,60,28+rise)
  p("shadow",x-9,y-1,x+1,y+4,76+front,47+rise,74+front,54+rise,69+front,58+rise,60,51+rise,55,41+rise)
  p("mist",x-9,y-2,x,y+4,74+front,48+rise,70+front,55+rise,61,51+rise,55,41+rise)
  p("milk",x-9,y-2,x-1,y+6,72+front,44+rise,73+front,48+rise,67+front,45+rise,
     68+front,51+rise,59,47+rise,54,40+rise,59,41+rise)
  leg(true,true,feet[4])
  b("silver",56+front,43,61+front,39,68+front,44,68+front,51,64+front,55,60+front,52)
  b("fur",56+front,43,61+front,39,66+front,43,65+front,48,62+front,51,57+front,49)
  b("sun",56+front,44,60+front,40,63+front,41,59+front,44,58+front,48)
  d("butter",57+front,43,60+front,40)
  -- Two curled locks sweep below the crest.
  p("deep",62,31+rise,55,42+rise+a,44,47+rise+a,48,42+rise+a,39,43+rise+a,50,37+rise)
  p("iris",60,32+rise,53,41+rise+a,47,44+rise+a,51,40+rise+a,42,42+rise+a,53,36+rise)
  l("silk",43,41+rise+a,52,38+rise,57,34+rise)
  l("lilac",49,41+rise+a,53,39+rise)
  local f,g=plane(x,y,k.angle)
  local function horn(dx,dy)
    local q,r=plane(x+dx,y+dy,k.angle)
    q("night",0,1,-7,-4,-10,-10,-18,-12,-23,-17,-27,-18,-19,-17,-10,-16,-5,-12,-2,-7,4,-3)
    q("slate",-2,-3,-7,-7,-9,-12,-17,-14,-21,-17,-12,-16,-6,-12)
    r("butter",-18,-16,-14,-16,-11,-15)
    r("outline",-15,-12,-13,-13,-12,-16)
    r("outline",-10,-9,-7,-10,-6,-13)
    r("outline",-6,-4,-3,-6,-3,-8)
    r("butter",-7,-9,-5,-10)
    r("butter",-3,-5,-1,-6)
  end
  if k.pivot then
    -- The breeze parts the forelock as both horns cross the camera.
    local u,v=plane(52,30+rise)
    for _,side in ipairs({-1,1}) do
      local function part(fn,color,...)
        local a={...}
        for i=1,#a,2 do a[i]=a[i]*side/scale end
        fn(color,table.unpack(a))
      end
      part(u,"night",2,-4,4,-13,10,-16,15,-23,14,-16,9,-11,7,-4)
      part(v,"slate",4,-8,6,-13,11,-16,14,-20)
      part(v,"gleam",5,-11,8,-10)
      part(v,"gleam",9,-15,11,-14)
      part(u,"butter",6,-4,16,-7,14,-2,7,1)
      part(v,"silver",8,-2,14,-5,11,-2)
    end
    u("dusk",-16,-5,0,-8,16,-5,13,5,6,11,-6,11,-13,5)
    u("fur",-15,-4,0,-7,15,-4,11,4,0,9,-11,4)
    u("milk",0,-6,5,2,11,5,6,10,-6,10,-11,5,-5,2)
    u("night",-6,6,6,6,2,8,-2,8)
    for _,side in ipairs({-1,1}) do
      v("milk",4*side,-2,10*side,-3,13*side,-2)
      u("outline",5*side,0,12*side,-1,11*side,3,7*side,3)
      v("milk",7*side,0,8*side,0)
      v("azure",8*side,2,9*side,2)
    end
    u("iris",-15,-5,-5,-10,8,-9,16,-5,6,-6,-2,-3,-5,-6)
    v("lilac",-13,-6,-5,-9,6,-9)
    c:outline("outline")
    return
  end
  horn(7,-4)
  horn(-4,-2)
  f("dusk",-7,-4,-17,-8,-16,-3,-10,2,-5,2)
  f("butter",-5,-4,-17,-8,-13,-2,-8,0)
  f("silver",-7,-3,-14,-6,-11,-2,-8,-1)
  f("dusk",-8,-4,0,-8,7,-4,10,1,16,5,14,10,7,11,3,9,-4,9,-8,5)
  f("mist",-6,-4,0,-7,7,-3,9,2,15,5,13,9,7,10,1,7,-6,8)
  f("milk",-6,-3,3,-7,8,-2,9,3,13,5,12,8,7,8,2,5,-4,7)
  f("fur",-6,-4,-2,-7,3,-6,6,-3,8,2,10,4,5,4,1,2,-3,5,-7,3)
  f("silver",-6,1,3,-2,5,2,2,4,-2,6)
  f("night",12,4,16,5,15,8,12,7,11,5)
  g("gleam",12,5,14,5)
  g("dusk",9,8,12,8,13,7)
  f("iris",-9,-3,-5,-8,0,-10,6,-8,8,-5,3,-6,0,-4,-2,-5,-6,-1)
  f("silk",-9,-4,-5,-8,0,-10,5,-8,-1,-8,-4,-5)
  g("lilac",-6,-7,-1,-10,2,-9)
  g("milk",-3,-1,0,-3,4,-3)
  if k.shut then g("outline",-2,0,1,2,4,1)
  else
    f("outline",-2,0,0,-1,4,-1,4,2,2,4,0,3)
    g("azure",1,2,2,3,3,2)
    g("milk",0,0,1,0)
  end
  if k.lash then ribbon() end
  c:outline("outline")
end

-- Each stance hoof moves four pixels back per cel in both gaits.
local function stride(run,i)
  local steps=run and {{8,0},{4,0},{0,0},{-4,2},{-8,6},{-4,10},{3,8},{10,4}}
                   or {{8,0},{4,0},{0,0},{-4,0},{-8,0},{-6,4},{0,6},{6,4}}
  local function foot(base,offset)
    local f=steps[(i-1+offset)%8+1]
    return {base+f[1],f[2]}
  end
  local h=run and {0,2,1,-2} or {0,1,0,-1}
  return {y=h[(i-1)%4+1],wind=(i-1)*math.pi/4,nod=run and 5 or 1,
    reach=run and 4 or 0,angle=run and .12 or 0,snap=run and -4 or 0,
    feet={foot(39,0),foot(65,4),foot(39,4),foot(65,0)}}
end
local idle,walk,run={},{},{}
for i=1,8 do
  idle[i]={y=({0,0,1,1,1,0,-1,-1})[i],wind=(i-1)*math.pi/4,
    nod=({0,1,2,1,0,0,-1,-1})[i],shut=i==4}
  walk[i],run[i]=stride(false,i),stride(true,i)
end
local clips={
  {"idle",150,idle},
  {"patrol",100,walk},
  {"turn",100,{
    {},{scale=.83,y=1,reach=-3,wind=.75,feet={{43,0},{69,0},{36,2},{59,4}}},
    {scale=.59,pivot=true,y=2,reach=-8,nod=2,wind=1.5,feet={{42,0},{68,0},{33,0},{57,3}}},
    {scale=.59,pivot=true,y=2,reach=-7,nod=1,wind=2.3,feet={{42,2},{70,0},{33,0},{56,0}}},
    {scale=.86,y=1,reach=-3,wind=3,feet={{44,4},{68,0},{34,0},{61,0}}},{wind=4},
  }},
  {"pursuit",50,run},
  {"hurt",50,{
    {reach=-4,shut=true,nod=-1,angle=-.12},
    {reach=-8,shut=true,y=-2,nod=-2,angle=-.3,wind=1,snap=6,feet={{43,0},{65,5},{34,0},{57,7}}},
    {reach=-7,shut=true,y=-1,angle=-.22,wind=2,snap=5,feet={{43,0},{66,3},{34,0},{58,5}}},
    {reach=-4,y=2,nod=2,wind=3,snap=0},{y=1,wind=4},
  }},
  {"defeat",100,{
    {reach=-5,shut=true,angle=-.1},
    {reach=-6,y=-1,nod=-2,angle=-.25,wind=1,feet={{43,0},{65,4},{34,0},{57,6}}},
    {y=3,nod=6,angle=.18,wind=2,feet={{43,0},{72,0},{34,0},{64,0}}},
    {y=8,nod=10,angle=.32,wind=3,snap=-6,feet={{40,0},{79,0},{29,0},{68,0}}},
    {y=14,nod=13,angle=.27,wind=4,rest=60,fan=2.75,feet={{36,0},{84,0},{24,0},{74,0}}},
    {y=12,nod=13,angle=.24,wind=5,rest=63,fan=2.83,feet={{35,0},{84,0},{23,0},{75,0}}},
    {y=14,nod=15,angle=.23,wind=6,rest=65,fan=2.97,feet={{35,0},{84,0},{23,0},{75,0}}},
    {y=14,nod=15,angle=.23,wind=6,rest=67,fan=3.12,feet={{35,0},{84,0},{23,0},{75,0}}},
  }},
  -- Ribbon Lash. Braced hooves through the full action. The tassel coils
  -- above the loins, flies clear of the horns, then snaps down at 700 ms.
  {"attack",100,{
    {wind=.6,reach=-1,nod=-1,snap=-3,fan=2.1},
    {wind=1.2,reach=-2,nod=-2,angle=-.12,fan=2.8,
      lash={{36,41},{25,27},{11,25},{10,37},{21,41},{23,45}}},
    {wind=1.7,reach=-4,y=1,nod=2,fan=3.45,
      lash={{36,42},{17,33},{14,18},{29,15},{34,27},{24,34}}},
    {wind=2.2,reach=-4,y=3,nod=5,angle=.1,fan=3.92,
      lash={{36,44},{22,32},{20,16},{33,10},{42,20},{35,29},{24,27}}},
    {wind=2.7,reach=-4,y=4,nod=8,angle=.16,fan=4.75,
      lash={{36,45},{26,33},{23,18},{36,8},{46,18},{41,28},{28,29}}},
    {wind=3,reach=-3,y=5,nod=10,angle=.2,fan=5.8,
      lash={{36,46},{33,33},{25,19},{36,9},{52,18},{46,30},{34,25},{35,16}}},
    {wind=3.4,reach=-2,y=5,nod=12,angle=.19,fan=-.29,
      lash={{36,46},{36,27},{46,12},{58,9},{63,15},{58,21},{52,17},{60,11}}},
    {wind=4,reach=0,y=4,nod=13,angle=.18,fan=.31,
      lash={{36,45},{41,29},{54,20},{68,20},{85,26}}},
    {wind=4.6,reach=2,y=5,nod=10,angle=.16,fan=1.0,
      lash={{36,46},{37,33},{49,20},{64,14},{78,17},{85,24}}},
    {wind=5,reach=1,y=4,nod=6,angle=.12,fan=-.04,
      lash={{36,45},{24,29},{30,12},{44,9},{56,12},{55,17}}},
    {wind=5.6,reach=-1,y=2,nod=3,fan=1.65,
      lash={{36,43},{22,27},{10,26},{9,36},{19,39},{24,45}}},
    {wind=6,y=1,nod=1,fan=2.28,snap=-1},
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
      local c=s:cel("grazer",frame)
      draw(c,k)
      if (name=="turn" and i>3 and -dir or dir)<0 then
        for y=0,85 do
          for x=0,51 do
            local opposite=103-x
            local col=c:get(x,y)
            c:px(x,y,c:get(opposite,y))
            c:px(opposite,y,col)
          end
        end
      end
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
