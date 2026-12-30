-- Glasswing • basalt shore. A turquoise cicada locks four amber windows
-- into one blade. Side view. The host lifts (58,72) and carries the dive.
local palette=require("palette")
for _,sw in ipairs({
  {"deep","#153251"},{"reef","#135779"},{"tide","#078d99"},{"wave","#14caba"},
  {"foam","#83fbd9"},{"pearl","#fffcd9"},{"wine","#6a2941"},{"ruby","#c93747"},
  {"blaze","#ff7242"},{"vein","#aa5229"},{"honey","#f59635"},{"dawn","#ffcf50"},
  {"sun","#fff496"},{"shade","#c57346"}
}) do palette[#palette+1]=sw end
local s=px.sprite{w=116,h=82,palette=palette}
local function round(x) return math.floor(x+.5) end

-- Pose keys give outer wing angle, fan spacing, heave, pitch, and leg sweep.
local function draw(c,f,k)
  local base,spread,heave,pitch,sweep=table.unpack(k)
  local roll=math.rad(pitch)
  local co,si=math.cos(roll),math.sin(roll)
  local bank=k.bank or 1
  local function at(x,y)
    return 58+f*round((k.dx or 0)+bank*x*co-y*si),
           60+heave+round(y*co+x*si)
  end
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do pts[#pts+1]={at(a[i],a[i+1])} end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function e(col,x,y,w,h)
    local u,v=at(x,y)
    c:ellipse(u,v,w,h,col,true)
  end

  -- A dark costa, two radial veins and a split tip carry mineral reflections.
  -- Each pair sweeps with a separate phase until the locking stroke.
  local function pane(i)
    local far=i<2
    local x,y=at((i%2==0 and 1 or -3)*(k.lock and 0 or 1),-5)
    local rad=math.rad(base+i*spread)
    local length=k.length or (44-3*(i%2))
    local ux,uy=math.cos(rad),-math.sin(rad)
    local width=k.width or (far and .88 or 1)
    local function fac(col,...)
      local t,pts={...},{}
      for j=1,#t,2 do
        local u,v=t[j]*length/44,t[j+1]*width
        pts[#pts+1]={x+f*round(ux*u-uy*v),y+round(uy*u+ux*v)}
      end
      c:poly(pts,col)
      c:path(pts,col,true)
    end
    local trim=far and "wine" or "deep"
    local low=far and "shade" or "honey"
    local mid=far and "honey" or "dawn"
    local light=far and "dawn" or "sun"
    if k.lock then low,mid,light="dawn","sun","pearl" end
    fac(trim,0,-1,18,-6,32,-7,40,-4,44,0,34,6,24,7,9,4,0,1)
    fac(low,4,0,19,-5,31,-6,41,0,33,5,24,6,12,4)
    fac(mid,9,0,23,-4,31,-5,37,-3,40,0,25,4)
    fac(light,16,2,25,3,33,2,31,4,25,5)
    fac(trim,3,0,23,-1,31,-5,24,0)
    fac("vein",23,0,29,3,35,3,28,4)
    fac("vein",27,-3,34,-1,39,-2,34,0)
    fac(light,24,-2,21,-4,28,-5)
    fac("pearl",31,1,34,1,36,0,34,2)
    fac(far and "tide" or "foam",37,3,42,0,40,2)
    fac("pearl",14,-3,20,-5,17,-3)
  end
  for i=0,3 do pane(i) end

  local function leg(a,b,far)
    local knee=a+b*4-sweep
    local tip=knee-5-sweep
    local bend=far and 6 or 8
    local endY=bend+3-math.abs(sweep)*.45
    l("outline",a,3,knee,bend,tip,endY,tip-1,endY-2)
    l(far and "deep" or "tide",a,2,knee,bend-1,tip,endY-1)
    if not far then e("dawn",knee,bend-1,1,1) end
  end
  for i=-1,1 do leg(i*6+3,i,true) end
  -- The narrow end of the abdomen trails through reversals.
  for i=5,1,-1 do
    local x,y=-5-3*i,1+(k.tail or 0)*i*i/25
    local r=7-i
    e("outline",x,y,r+1,r)
    e("reef",x-1,y-1,r,r-1)
    e("wave",x-1,y-2,r-1,r-2)
    l("foam",x-2,y-r+1,x,y-r+1)
    l("dawn",x-2,y+1,x-1,y+1)
  end
  e("deep",-1,0,10,9)
  e("tide",-2,-2,9,6)
  p("wave",-11,-3,-5,-9,3,-8,3,-5,-4,-1)
  p("foam",-9,-5,-5,-8,1,-8,-4,-6)
  p("reef",-10,-3,-3,-1,3,-4,2,0,-4,3)
  l("dawn",-10,-2,-4,0,1,-3)
  for i=-1,1 do leg(i*6,i,false) end

  -- Wide cicada face, short sensing bristles and a polished garnet eye.
  local feel=k.feel or 0
  l("deep",13,-6,17,-11,21,-12+feel)
  l("outline",10,-7,12,-14,18,-16+feel)
  e("dawn",18,-16+feel,1,1)
  e("deep",10,-2,9,9)
  e("wave",11,-3,8,7)
  p("tide",5,-3,17,-4,19,0,16,4,11,6,6,3)
  p("foam",4,-6,7,-10,13,-10,16,-7,9,-7)
  p("deep",15,0,20,0,18,4,13,7,13,4)
  l("sun",15,1,18,0,17,2,14,3)
  e("deep",10,-2,6,6)
  if k.shut then
    e("tide",10,-2,5,5)
    l("outline",6,-2,10,0,14,-2)
    l("foam",8,0,11,1,13,0)
  else
    e("wine",10,-2,5,5)
    e("ruby",11,-3,4,4)
    e("blaze",11,-4,3,3)
    e("outline",12,-2,2,3)
    e("pearl",9,-5,2,1)
    l("dawn",9,1,11,1)
    if k.lock then p("deep",5,-8,14,-8,16,-4,14,-4) end
  end
  c:outline("outline")
end
local clips={
  {"idle",150,{
    {73,30,0,0,0,tail=3},{87,29,-1,-2,0,tail=2,feel=-2},
    {128,21,-3,-3,1,tail=1,length=40},{160,12,-4,-1,1,tail=-1,width=.75},
    {142,16,-3,1,2,tail=-2,length=37,width=.85},{112,21,-2,3,2,tail=-1},
    {80,27,0,2,1,tail=1,feel=2},{63,31,1,1,0,tail=3,feel=1},
  }},
  {"patrol",100,{
    {83,28,0,4,1,tail=1},{110,23,-2,5,2,tail=1},
    {150,15,-3,6,2,length=41},{174,10,-4,5,3,width=.7},
    {149,12,-3,4,3,length=37,tail=-2},{107,22,-1,3,2,tail=-2},
    {75,30,0,2,1,tail=-1},{65,32,1,3,1,tail=1},
  }},
  {"turn",100,{
    {98,25,-1,1,0},{66,32,-2,-6,-2,bank=.8,tail=3},
    {28,40,-3,-10,-2,bank=.42,length=38,tail=5},
    {23,43,-3,-6,-1,bank=.43,length=40,tail=5},
    {58,34,-1,0,0,bank=.77,tail=3},{84,29,0,3,1,tail=1},
  }},
  {"pursuit",50,{
    {103,24,-1,9,3,feel=3},{153,14,-3,11,4,feel=4},
    {177,9,-4,12,4,width=.7,tail=-1,feel=5},{127,21,-3,11,3,tail=-2},
    {84,28,-1,8,2,tail=-2},{116,22,-2,10,3,tail=-1},
    {165,13,-3,12,4,width=.8,feel=4},{139,17,-2,11,4,feel=4},
  }},
  {"hurt",50,{
    {120,22,-2,-6,-1,dx=-3,shut=true},
    {158,13,-4,-14,-2,dx=-5,shut=true,feel=5,tail=-6},
    {113,24,-5,-11,-3,dx=-4,shut=true,tail=-7},
    {61,30,-4,-3,-2,dx=-2,feel=-3,tail=-4},{66,31,-1,2,0,tail=1},
  }},
  -- The host lowers the anchor to the floor as the fan crumples.
  {"defeat",100,{
    {91,29,-3,-9,-2,shut=true},{54,32,-4,-14,-3,tail=-5,shut=true},
    {70,26,-2,1,0,tail=-6,shut=true},{100,21,-1,12,2,shut=true},
    {118,18,0,15,2,tail=5,shut=true},{134,14,-2,7,0,tail=6,shut=true},
    {151,10,-1,2,0,tail=4,shut=true},{160,7,-1,0,0,tail=5,feel=6,shut=true},
  }},
  -- Spread for the warning, focus all four tips, cut, then fan out to brake.
  {"attack",100,{
    {49,39,-1,-3,-1,tail=3},{47,32,-3,-8,-2,tail=3,feel=-2},
    {50,22,-4,-10,-1,tail=2},{53,10,-5,-8,0,length=44},
    {54,0,-5,-4,2,lock=true,length=44,width=.88},
    {41,0,-4,4,3,lock=true,length=43,width=.75},
    {23,0,-2,12,4,lock=true,length=40,width=.69,tail=-2},
    {-7,0,0,16,5,lock=true,length=35,width=.65,tail=-3},
    {-12,9,1,13,4,length=37,width=.8,tail=-4},
    {12,25,0,6,1,tail=-4,feel=5},{40,37,-3,-5,-2,tail=-2},
    {64,33,-2,-3,-1,tail=2},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      draw(s:cel("cicada",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
