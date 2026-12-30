-- Scarp Vanehoof, a cinnamon flood-line grazer with a white mantle.
-- Grounded 104 x 86 side study. Anchor (52,74). Host draws the clay wave.
local palette=require("palette")
for _,swatch in ipairs({
  {"berry","#562633"},{"red","#90312b"},{"fur","#c8522c"},{"sun","#f99042"},
  {"butter","#ffdb87"},{"milk","#fff9d8"},{"sand","#eebd83"},{"clay","#bf795a"},
  {"ivory","#fffef4"},{"wool","#ebdbc5"},{"felt","#ba9e97"},{"coal","#302437"},
  {"night","#232034"},{"slate","#494359"},{"gleam","#9287a0"}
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
    local knee=foot[3] or round(x*.55+u*.45)+(fore and 1 or -5)
    local h=foot[4] or round((v+y)*.5)-1
    local low=near and "red" or "berry"
    p(low,x-6,y-2,x+6,y-3,x+4,y+6,knee+2,h+2,knee-2,h+1,x-5,y+5)
    p(near and "sand" or "clay",x-3,y+3,x+3,y+5,knee+2,h+2,knee-1,h+3,knee-2,h)
    p("night",knee-3,h,knee+2,h+1,u+2,v-5,u+6,v-3,u+7,v,u-3,v,u-3,v-4)
    if near then
      l("milk",x-2,y+4,knee-1,h)
      p("slate",knee-2,h+2,knee,h+3,u+1,v-5,u+5,v-4,u,v-2,u-2,v-3)
      l("gleam",u-2,v-4,u+1,v-5,u+4,v-4)
      l("outline",u+4,v-3,u+3,v)
      l("butter",u-2,v-5,u,v-6)
    else
      l("slate",u-2,v-4,u+1,v-5,u+4,v-4)
      l("outline",u+4,v-3,u+3,v)
    end
  end
  local feet=k.feet or {{46,0},{73,0},{31,0},{58,0}}
  leg(false,false,feet[1])
  leg(false,true,feet[2])
  -- A split black vane. Rotate it from the root, letting its tips lag.
  local flag=k.flag or .17
  local dock=round(4*math.max(0,flag-.3))
  local tail,edge=plane(36-dock,42+rise,flag)
  local curl=round((k.wave or 4)*math.sin(wind)+(k.snap or 0))
  tail("night",0,6,-6,3,-12,-2,-20,1,-29,curl-1,-23,curl-2,
       -31,curl-9,-22,curl-8,-18,curl-10,-9,-8,-4,-4,1,-2)
  tail("slate",-2,0,-12,-5,-19,curl-4,-28,curl-8,-20,curl-7,-16,curl-9,-9,-7)
  edge("gleam",-24,curl-7,-18,curl-6,-13,-7,-9,-6)
  edge("sun",-21,curl-1,-17,curl-2,-15,-2)
  edge("coal",-20,curl-4,-9,-4,-2,2)
  local b,d=plane(0,rise)
  b("berry",31,45,34,39,41,36,55,38,66,34,72+front,40,74+front,50,68+front,57,51,55,37,57,32,53)
  b("sand",32,47,38,39,64,43,72+front,51,68+front,56,52,54,38,55)
  b("milk",32,43,46,41,60,45,64,52,54,53,43,51,34,53)
  b("red",31,46,34,39,41,36,56,38,63,36,66,46,59,51,47,48,38,49,33,51)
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
  local tuft=29+rise+a+math.max(0,(k.nod or 0)-5)*.49
  -- Dense sunlit ruff with a deep fold under the jaw.
  p("coal",x,y,x+2,y+5,78+front,48+rise,74+front,56+rise,69+front,58+rise,58,51+rise,50,37+rise)
  p("felt",x,y-6,x-13,y-8,43,tuft,50,tuft+1,41,34+rise+a,46,36+rise,
    42,41+rise,48,41+rise,46,46+rise,53,45+rise,63,54+rise,
    67+front,52+rise,71+front,57+rise,76+front,50+rise,74+front,36+rise)
  p("wool",x,y-4,x-12,y-8,43,tuft,51,tuft+1,42,34+rise+a,51,34+rise,
    44,40+rise,52,38+rise,48,44+rise,58,41+rise,67+front,49+rise,
    73+front,54+rise,73+front,48+rise,75+front,50+rise,72+front,38+rise)
  p("ivory",x-2,y-6,x-14,y-7,44,tuft,53,tuft,43,34+rise+a,57,32+rise,49,38+rise,
    58,35+rise,55,40+rise,62,37+rise,70+front,45+rise,68+front,37+rise)
  l("milk",49,tuft,57,tuft-3,x-11,y-6)
  leg(true,true,feet[4])
  b("berry",55+front,43,61+front,39,68+front,44,69+front,51,64+front,56,59+front,53)
  b("fur",55+front,43,61+front,39,66+front,43,66+front,48,62+front,53,57+front,49)
  b("sun",56+front,44,60+front,40,63+front,41,59+front,44,58+front,48)
  b("wool",52,37,63+front,34,68+front,40,67+front,46,62+front,42,57+front,46,58+front,42,52,45)
  b("ivory",53,37,62+front,35,66+front,42,62+front,40,58+front,43,59+front,39,53,42)
  local f,g=plane(x,y,k.angle)
  local function horn(dx,dy)
    local q,r=plane(x+dx,y+dy,k.angle)
    q("night",0,1,-7,-4,-10,-10,-18,-12,-23,-17,-27,-18,-19,-17,-10,-16,-5,-12,-2,-7,4,-3)
    q("slate",-2,-3,-7,-7,-9,-12,-17,-14,-21,-17,-12,-16,-6,-12)
    r("gleam",-18,-16,-14,-16,-11,-15)
    r("outline",-15,-12,-13,-13,-12,-16)
    r("outline",-10,-9,-7,-10,-6,-13)
    r("outline",-6,-4,-3,-6,-3,-8)
    r("gleam",-7,-9,-5,-10)
    r("gleam",-3,-5,-1,-6)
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
      part(v,"red",8,-2,14,-5,11,-2)
    end
    u("berry",-16,-5,0,-8,16,-5,13,5,6,11,-6,11,-13,5)
    u("fur",-15,-4,0,-7,15,-4,11,4,0,9,-11,4)
    u("milk",0,-6,5,2,11,5,6,10,-6,10,-11,5,-5,2)
    u("night",-6,6,6,6,2,8,-2,8)
    for _,side in ipairs({-1,1}) do
      v("milk",4*side,-2,10*side,-3,13*side,-2)
      u("outline",5*side,0,12*side,-1,11*side,3,7*side,3)
      v("milk",7*side,0,8*side,0)
      v("sun",8*side,2,9*side,2)
    end
    u("night",-15,-5,-5,-10,8,-9,16,-5,6,-6,-2,-3,-5,-6)
    v("gleam",-13,-6,-5,-9,6,-9)
    c:outline("outline")
    return
  end
  horn(7,-4)
  horn(-4,-2)
  f("berry",-7,-4,-17,-8,-16,-3,-10,2,-5,2)
  f("butter",-5,-4,-17,-8,-13,-2,-8,0)
  f("red",-7,-3,-14,-6,-11,-2,-8,-1)
  f("berry",-8,-4,0,-8,7,-4,10,1,16,5,14,10,7,11,3,9,-4,9,-8,5)
  f("sand",-6,-4,0,-7,7,-3,9,2,15,5,13,9,7,10,1,7,-6,8)
  f("milk",-6,-3,3,-7,8,-2,9,3,13,5,12,8,7,8,2,5,-4,7)
  f("fur",-6,-4,-2,-7,3,-6,6,-3,8,2,10,4,5,4,1,2,-3,5,-7,3)
  f("night",-6,1,3,-2,5,2,2,4,-2,6)
  f("night",12,4,16,5,15,8,12,7,11,5)
  g("gleam",12,5,14,5)
  g("berry",9,8,12,8,13,7)
  f("night",-9,-3,-5,-8,0,-10,6,-8,8,-5,3,-6,0,-4,-2,-5,-6,-1)
  f("slate",-9,-4,-5,-8,0,-10,5,-8,-1,-8,-4,-5)
  g("gleam",-6,-7,-1,-10,2,-9)
  g("milk",-3,-1,0,-3,4,-3)
  if k.shut then g("outline",-2,0,1,2,4,1) g("clay",-2,1,1,3,4,2)
  else
    f("outline",-2,0,0,-1,4,-1,4,2,2,4,0,3)
    g("sun",2,1,1,2,2,3,3,2,3,1)
    g("butter",2,2,3,2)
    g("milk",0,0,1,0)
  end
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
    {reach=-8,shut=true,y=-2,nod=-2,angle=-.3,wind=1,flag=-.3,snap=0,feet={{43,0},{65,5},{34,0},{57,7}}},
    {reach=-7,shut=true,y=-1,angle=-.22,wind=2,flag=-.12,snap=1,feet={{43,0},{66,3},{34,0},{58,5}}},
    {reach=-4,y=2,nod=2,wind=3,snap=4},{y=1,wind=4},
  }},
  {"defeat",100,{
    {reach=-5,shut=true,angle=-.1},
    {reach=-6,y=-1,nod=-2,angle=-.25,wind=1,feet={{43,0},{65,4},{34,0},{57,6}}},
    {y=3,nod=6,angle=.18,wind=2,feet={{43,0},{72,0},{34,0},{64,0}}},
    {y=8,nod=10,angle=.32,wind=3,feet={{40,0},{79,0},{29,0},{68,0}}},
    {y=14,nod=13,angle=.27,wind=4,flag=.48,feet={{36,0},{84,0},{24,0},{74,0}}},
    {y=12,nod=13,angle=.24,wind=5,flag=.04,feet={{35,0},{84,0},{23,0},{75,0}}},
    {y=14,nod=15,angle=.23,wind=6,flag=-.34,wave=3,feet={{35,0},{84,0},{23,0},{75,0}}},
    {y=14,nod=15,angle=.23,wind=6,flag=-.49,wave=1,feet={{35,0},{84,0},{23,0},{75,0}}},
  }},
  -- Scarp Stamp. Test the ground, raise the split vane and fold the wrist.
  -- All three supports stay planted. The near forefoot lands at +30 at 700 ms.
  {"attack",100,{
    {wind=.4,flag=.25,nod=3,angle=.09,feet={{45,0},{72,0},{32,0},{65,5,69,59}}},
    {wind=1,flag=.58,y=2,nod=6,angle=.15,feet={{45,0},{72,0},{32,0},{63,0}}},
    {wind=2,flag=1.02,y=1,nod=3,reach=-1,feet={{45,0},{72,0},{32,0},{63,0}}},
    {wind=3,flag=1.32,wave=2,reach=-3,angle=-.12,feet={{45,0},{72,0},{32,0},{66,6,71,57}}},
    {wind=4,flag=1.31,wave=1,y=-2,nod=-1,reach=-2,angle=-.21,feet={{45,0},{72,0},{32,0},{75,11,76,51}}},
    {wind=4.4,flag=1.3,wave=0,y=-3,nod=-1,reach=-1,angle=-.26,feet={{45,0},{72,0},{32,0},{80,16,80,47}}},
    {wind=4.8,flag=1.3,wave=0,y=-2,nod=2,reach=-1,angle=-.12,front=2,feet={{45,0},{72,0},{32,0},{84,12,79,51}}},
    {wind=5,flag=1.32,wave=0,y=6,nod=11,reach=5,angle=.31,front=7,shut=true,feet={{45,0},{72,0},{32,0},{80,0,77,62}}},
    {wind=5.8,flag=1.23,wave=1,y=5,nod=13,reach=6,angle=.28,front=6,feet={{45,0},{72,0},{32,0},{80,0,77,62}}},
    {wind=6.3,flag=.76,y=3,nod=7,reach=4,angle=.17,front=4,feet={{45,0},{72,0},{32,0},{80,0,77,61}}},
    {wind=6.8,flag=.32,y=1,nod=2,reach=1,feet={{45,0},{72,0},{32,0},{69,6,71,58}}},
    {wind=7,flag=.1,nod=-1,feet={{45,0},{72,0},{32,0},{59,0}}},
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
