-- Spindrift, N05. Host translates (62,74), including all lift and dive.
local palette = require("palette")
for _,swatch in ipairs({
  {"night","#222048"},{"slate","#383478"},{"iris","#5358b5"},{"sky","#839bfa"},
  {"ice","#92ecff"},{"milk","#fff6d5"},{"pearl","#d3cee4"},{"mist","#928abb"},
  {"wine","#732537"},{"brick","#c84327"},{"flame","#ff7722"},{"honey","#ffc342"},
}) do palette[#palette+1]=swatch end
local s = px.sprite{w=124,h=84,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,face,k)
  local angle,span,bob,fork,sway = table.unpack(k)
  local function pen(map)
    local function points(...)
      local a,pts={...},{}
      for i=1,#a,2 do
        local x,y=map(a[i],a[i+1])
        pts[#pts+1]={62+face*round(x+(k.x or 0)),59+round(y+bob)}
      end
      return pts
    end
    return function(col,...) c:poly(points(...),col) end,
           function(col,...) c:path(points(...),col) end
  end
  local p,l=pen(function(x,y) return x*(k.yaw or 1),y+x*(k.pitch or 0) end)
  -- A fork of two long, hooked outer rectrices with pale eye marks.
  for _,side in ipairs({-1,1}) do
    local q,r=pen(function(x,y)
      local t=x/40
      return (-15-x)*(k.yaw or 1),y+sway*t+side*fork*t*t
    end)
    q("night",0,-6,16,-3,31,-3,40,-side*3,34,2,15,4,0,6)
    q("slate",1,-5,18,-2,32,-2,37,-side*2,28,1,16,2,3,3)
    r("sky",7,-4,18,-2,28,-2)
    q("ice",23,0,29,-2,34,-1,28,1)
  end
  local function wing(far)
    local rad=math.rad(far and (k.far or angle-43) or angle)
    local sin,cos=math.sin(rad),math.cos(rad)
    local w,h=far and -.83 or 1,far and (k.back or span)*.82 or span
    local a,b=pen(function(x,y)
      x,y=x*w,y*h
      return x*cos+y*sin+(far and 3 or -1),y*cos-x*sin-2
    end)
    local dark,mid,top=far and "night" or "wine",far and "slate" or "brick",far and "iris" or "flame"
    a("night",3,2,6,-14,2,-33,-10,-20,-15,-9,-10,2)
    -- Sharp outer blade and a row of shorter notched feathers.
    for i=5,0,-1 do
      local x,y=5-i*4,-47+i*5
      local root=3-i*2.6
      a("night",root+2,-9,x+2,y+9,x,y,x-5,y+7,root-5,-9)
      a(dark,root+1,-9,x+1,y+9,x,y+3,x-4,y+9,root-4,-9)
      a(mid,root+1,-12,x+1,y+9,x,y+4,x-2,y+10,root-3,-12)
      a(top,root,-12,x,y+5,x-1,y+12,root-2,-12)
      b(far and "sky" or "honey",x,y+5,x-1,y+9)
      b(far and "iris" or "honey",x-3,y+11,x-1,y+13,x+1,y+11)
    end
    a(dark,4,1,7,-13,5,-29,-1,-21,-4,-23,-10,-14,-13,-15,-14,-5,-9,2)
    a(mid,3,0,6,-13,5,-25,0,-16,-4,-19,-6,-11,-10,-12,-12,-5,-6,1)
    a(top,4,-4,6,-14,5,-22,2,-14,0,-15,0,-10,-4,-12,-6,-7)
    b(far and "sky" or "honey",5,-9,6,-17,5,-24)
    a("night",4,2,6,-7,3,-12,-2,-8,-6,-10,-8,-6,-14,-5,-10,1,-5,4)
    a("iris",3,1,5,-6,3,-10,0,-6,-4,-8,-6,-4,-11,-4,-5,1)
    b("sky",-7,-3,-5,-3,-3,-5,-1,-3,3,-6)
    b("ice",2,-8,3,-9,4,-7)
  end
  wing(true)
  p("night",-29,-3,-11,-9,7,-10,18,-4,17,5,11,11,3,12,-10,9,-21,5,-27,6,-23,2)
  p("iris",-25,-3,-10,-8,5,-8,-6,0,-19,2)
  l("sky",-23,-3,-12,-7,-7,-7)
  p("mist",-14,5,-7,5,5,-4,17,-4,16,5,10,10,3,11,-7,8)
  p("pearl",-5,6,9,-3,17,-5,15,5,9,9,2,9)
  p("milk",0,6,9,-3,17,-5,14,4,8,7)
  l("night",-8,9,-12,11,-9,12,-6,10)
  l("honey",-10,11,-8,11)
  -- Head turns toward the quarry independently of the breast.
  local nh=k.nod or 0
  local q,r=pen(function(x,y) return x*(k.yaw or 1)+(k.neck or 0),y+nh end)
  q("night",3,-7,7,-15,0,-21,12,-19,18,-17,22,-12,22,-6,17,-1,9,1)
  q("slate",4,-10,9,-15,2,-20,13,-18,18,-16,21,-12,13,-9)
  q("iris",6,-17,13,-17,18,-15,20,-12,10,-13,5,-11,8,-14)
  r("sky",4,-19,12,-18,16,-16,10,-16)
  q("milk",6,-6,12,-5,20,-7,19,-2,12,2,7,1,10,-2)
  q("flame",7,-5,12,-3,10,0,6,-1,9,-2)
  q("wine",20,-9,26,-6,25,-3,20,-5,18,-5)
  q("honey",21,-9,25,-6,25,-5,23,-6,20,-6)
  r("milk",21,-8,23,-7)
  q("outline",10,-11,14,-14,20,-12,20,-7,16,-5,12,-7)
  if k.shut then
    r("pearl",13,-8,16,-10,19,-9)
  else
    q("honey",13,-11,17,-12,19,-10,18,-7,14,-7)
    q("outline",15,-11,18,-11,18,-8,16,-8)
    r("milk",15,-11,16,-11,15,-10)
  end
  r("ice",8,-13,12,-14,19,-12)
  wing(false)
  c:outline("outline")
end
local clips={
  -- Each key sets wing angle, projected span, heave, fork opening and tail drift.
  {"idle",150,{
    {23,1,0,15,2},{30,.96,1,15,3},{39,.92,1,14,4,nod=1},
    {48,.89,0,13,5,nod=2},{51,.87,-1,12,4,nod=2},
    {42,.88,-2,13,2,nod=1,shut=true},{32,.92,-2,14,0},{25,.98,-1,15,1},
  }},
  {"patrol",100,{
    {15,1,1,14,2},{32,.97,2,13,1},{64,.92,1,12,0,far=19},
    {94,.84,-1,11,1,far=58},{108,.7,-3,10,3,far=81},
    {95,.58,-3,11,5,far=71},{63,.63,-2,13,6},{31,.85,0,14,4},
  }},
  {"turn",100,{
    {45,.91,0,15,1},{30,.96,1,16,2,yaw=.78,far=-30},
    {51,.92,2,17,5,yaw=.51,far=-52},{65,.9,2,16,6,yaw=.51,far=-58},
    {56,.84,1,15,5,yaw=.78,far=-21},{37,.92,0,14,3},
  }},
  {"pursuit",50,{
    {17,1,1,8,-4},{33,1,2,7,-5},{68,.98,0,6,-6,far=32},
    {103,.9,-2,5,-4,far=87},{112,.74,-4,5,-1,far=98},
    {97,.65,-3,6,1,far=89},{77,.69,-2,7,0,far=57},{43,.86,0,8,-2},
  }},
  {"hurt",50,{
    {52,.84,0,15,3,x=-2,neck=-2,shut=true},
    {15,.91,-2,18,4,x=-3,neck=-3,shut=true,nod=-3},
    {4,.97,-4,19,3,x=-3,neck=-3,shut=true,nod=-4},
    {20,.98,-3,16,2,x=-2,nod=-2},{40,.93,-1,14,0},
  }},
  -- The host lowers the bird. The two final poses rest on row 73.
  {"defeat",100,{
    {28,.98,-2,16,2,neck=-2,nod=-3},{11,1,-3,17,-2,nod=-4},
    {18,.97,-1,13,-8},{31,.9,0,9,-14,nod=2},
    {55,.85,1,5,-13,nod=4},{65,.74,1,3,-4,nod=8},
    {69,.69,0,2,4,nod=9,far=70},{69,.69,0,2,4,nod=9,far=70},
  }},
  -- Banking Cut. Close the fork before throwing the near wing forward.
  -- On the eighth pose the longest primary reaches 38 px in front.
  {"attack",100,{
    {47,.92,0,16,2,nod=2},{32,.97,-1,13,1,nod=3},
    {15,1,-2,7,-2,nod=4},{3,1,-3,2,-4,nod=5,far=42},
    {-11,1,-3,1,-6,nod=6,far=53},{-32,.99,-2,1,-10,nod=7,far=62},
    {-63,.82,0,1,-15,nod=8,far=73},{-113,.93,0,2,-17,nod=7,far=65},
    {-135,.66,-2,5,-11,nod=5,far=43},{-159,.33,-2,9,-4,nod=3,far=24},
    {91,.45,-1,13,1,nod=2,far=2},{57,.83,0,15,3,nod=1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      local face=name=="turn" and i>3 and -dir or dir
      if name=="defeat" then k.shut=true end
      if name=="pursuit" then k.neck,k.nod,k.pitch=2,3,.12 end
      frame=frame+1
      draw(s:cel("bird",frame),face,k)
      s:duration(frame,hold)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
