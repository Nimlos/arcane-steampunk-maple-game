-- Lagoon Reedfin, N15 reef nurseries. Proposal, right profile.
-- Waterline (46,64) on a 92 x 78 cel. Coral ribbon raises for Bubble Dart.
local palette=require("palette")
for _,sw in ipairs({
  {"ink","#172348"},{"cobalt","#2148b3"},{"sky","#2585ed"},{"foam","#9df8f0"},
  {"kelp","#104459"},{"wine","#83204e"},{"coral","#ee3749"},{"peach","#ff9168"},{"lagoon","#12b9bc"},
  {"lemon","#ffea47"},{"amber","#fc9326"},{"milk","#fffde2"},{"silver","#c5e1ed"},
  {"slate","#728dbc"},{"aqua","#45dcca"},
}) do palette[#palette+1]=sw end
local s=px.sprite{w=92,h=78,palette=palette}
local function round(x) return math.floor(.5+x) end
local function draw(c,face,k)
  local bob,pitch,sweep,rise,phase,wing=table.unpack(k)
  local yaw=k.yaw or 1
  local erect=k.erect or 0
  local ca,sa=math.cos(pitch),math.sin(pitch)
  local function at(x,y)
    return 46+round(yaw*(x*ca-y*sa)),51+bob+round(x*sa+y*ca)
  end
  local function pts(...)
    local a,t={...},{}
    for i=1,#a,2 do t[#t+1]={at(a[i],a[i+1])} end
    return t
  end
  local function p(col,...) c:poly(pts(...),col) end
  local function l(col,...) c:path(pts(...),col) end
  local function e(col,x,y,w,h)
    local u,v=at(x,y)
    c:ellipse(u,v,math.max(1,round(w*yaw)),h,col,true)
  end

  -- A raised spine leads the ribbon. Its trailing hem ripples in the current.
  local function blade(t,r)
    local wave=math.sin(t*7-phase)*t
    local width=(2+4*math.sin(math.pi*t)+2*t^2)*(.24+.76*rise)
    local x=6-(36-30*erect)*t+erect*(5*wave-r*width)
    local y=-8-rise*(19*math.sin(t*2.16)+3*wave)*(1-erect)-36*t*erect
    return x,y+(1-erect)*r*width+math.abs(r)*t^7*3*(1-2*erect)
  end
  for _,band in ipairs({{1,"wine"},{.66,"coral"},{-.12,"peach"},{-.72,"lemon"}}) do
    local poly={}
    for i=0,30 do poly[#poly+1]={at(blade(i/30,-1))} end
    for i=30,0,-1 do poly[#poly+1]={at(blade(i/30,band[1]))} end
    c:poly(poly,band[2])
  end
  for i=1,4 do
    local x,y=blade(.13+.19*i,.23)
    e("milk",x,y,1,1)
  end
  local tx,ty=-21,sweep*.34
  local theta=-sweep*.035
  local ct,st=math.cos(theta),math.sin(theta)
  local function tail()
    for _,side in ipairs({1,-1}) do
      local function rays(...)
        local a={...}
        for i=1,#a,2 do
          local x,y=a[i]*(1-.13*math.abs(sweep)/8),a[i+1]*side
          a[i],a[i+1]=tx+x*ct-y*st,ty+(x*st+y*ct)
        end
        return table.unpack(a)
      end
      p("wine",rays(1,-1,-7,7,-14,12,-20,13,-15,7,-17,6,-11,2,-12,0,2,0))
      p("coral",rays(1,0,-7,7,-14,12,-19,13,-13,7,-15,6,-10,3,-10,1))
      p("peach",rays(-3,2,-7,7,-9,8,-8,3,-7,1))
      p("lemon",rays(-12,10,-16,12,-13,7,-15,6,-11,4))
      l("milk",rays(-18,12,-13,11,-7,7))
      l("peach",rays(-9,2,-4,1,-1,0))
    end
  end
  tail()
  p("kelp",tx-2,ty-3,-9,-6,-2,2,-8,7,tx-2,ty+3)
  p("lagoon",tx-2,ty-2,-8,-6,-4,0,-12,3,tx-1,ty+1)
  l("lemon",tx-2,ty,-9,-2)
  -- Tapered silver flank, shadow line and turquoise back.
  p("ink",tx,ty-2,-11,-7,-3,-10,6,-11,13,-10,19,-7,26,-1,25,2,16,7,7,10,-3,9,-12,5,tx,ty+2)
  p("slate",tx,ty,-12,-4,9,-9,25,0,18,5,7,9,-3,8,-10,5)
  p("silver",tx,ty,-9,-6,9,-7,25,0,13,6,4,8,-8,5)
  p("milk",-13,0,10,-4,13,3,1,6,-9,3)
  p("kelp",tx,ty,-11,-7,-3,-10,6,-11,13,-10,19,-7,25,-2,7,-3,-4,-1)
  p("lagoon",-15,-4,-3,-10,5,-11,14,-9,19,-6,9,-7,-1,-4)
  l("foam",-11,-6,-3,-10,5,-11,10,-10)
  l("milk",-5,-9,-1,-10,3,-10)
  for i=-3,1 do
    local x,y=i*4,-3+math.floor(i*i*.35)
    p("aqua",x-2,y,x,y-2,x+2,y,x,y+1)
    l("foam",x-1,y,x,y-1,x+1,y)
    l("slate",x,y+2,x+2,y+4,x+4,y+2)
    l("silver",x,y+1,x+2,y+3,x+4,y+1)
  end
  for x=-11,1,6 do
    local y=math.floor(-8+x*x*.025)
    p("cobalt",x,y,x+3,y-1,x+1,y+7,x-1,y+6)
    l("foam",x+2,y+2,x+1,y+5)
  end
  l("lemon",tx,ty,-10,-1,0,-4,8,-5)
  -- Cobalt gill crescent and a pointed gold snout.
  p("ink",11,-8,7,-4,6,1,9,6,14,7,19,4,24,1,21,-4)
  p("cobalt",11,-7,8,-4,7,1,10,5,15,6,20,3,24,1,19,-5)
  p("sky",10,-5,8,0,11,4,16,5,12,1)
  l("foam",10,-3,9,0,11,2)
  l("aqua",11,4,15,5,19,3)
  local jaw=k.jaw or 0
  p("amber",18,-4,22,-4,26,-1,23,0,18,1)
  p("silver",17,4,25,1+jaw,23,3+jaw,15,6)
  l("milk",19,4,25,1+jaw)
  l("lemon",19,-5,23,-3,25,-1)
  if k.shut then
    l("ink",13,-3,15,-1,19,-3)
  else
    e("ink",16,-3,5,5)
    e("amber",16,-3,4,4)
    e("lemon",16,-4,4,3)
    e("outline",17,-3,3,3)
    e("milk",16,-5,1,1)
    l("aqua",18,-1,19,-2)
  end
  -- Paired ventral fins scull slowly against the gills.
  local h=6+wing
  p("ink",6,1,5,6,-4,h,-15,h+2,-9,h-3,-12,h-4,-3,2)
  p("wine",5,2,4,5,-4,h-1,-12,h+1,-7,h-3,-10,h-4)
  p("coral",4,2,-3,h-2,-11,h+1,-6,h-3)
  l("peach",3,3,-5,h-3,-9,h-3)
  l("lemon",5,2,5,4,3,6)
  -- Only the attached bubble is drawn here. Leave the middle transparent.
  if k.bubble then
    local r=k.bubble
    local x,y=at(25+r,0)
    c:circle(x,y,r,"aqua",false)
    c:circle(x,y,r-1,"foam",false)
    c:line(x-r+2,y-1,x-1,y-r+2,"milk")
    c:px(x+1,y-r+1,"milk")
    if r>4 then
      c:line(x+1,y+r-2,x+4,y+r-4,"sky")
      c:px(x+3,y+r-4,"milk")
      c:px(x-3,y-1,"milk")
    end
  end
  c:outline("outline")
  if face<0 then c:map(function(x,y) return c:get(91-x,y) or false end) end
end

-- Bob, pitch, tail sweep, sail spread, travelling wave and pectoral drop.
local clips={
  {"idle",150,{
    {0,0,0,1,0,6},{-1,-.03,2,1,.785,7},{-2,-.04,3,.94,1.57,6,jaw=1},
    {-2,-.02,2,.87,2.36,5,jaw=1},{-1,.02,0,.81,3.14,3},
    {0,.04,-2,.83,3.93,2,shut=true},{1,.04,-3,.89,4.71,3},{1,.02,-2,.96,5.5,4},
  }},
  {"patrol",100,{
    {0,0,0,.69,0,4},{-1,-.04,4,.64,.785,3},{-1,-.05,6,.58,1.57,2},
    {-1,-.03,4,.55,2.36,1},{0,0,0,.57,3.14,2},
    {1,.04,-4,.64,3.93,4},{1,.05,-6,.72,4.71,6},{1,.03,-4,.75,5.5,5},
  }},
  {"turn",100,{
    {0,0,-1,.69,0,4},{-1,.04,-5,.81,1,7,yaw=.8},
    {-3,.1,-8,.9,2,10,yaw=.43},{-3,.07,-7,.98,3,10,yaw=.43},
    {-1,0,-2,.89,4,8,yaw=.8},{0,-.04,2,.76,5,5},
  }},
  {"pursuit",50,{
    {0,-.04,0,.31,0,1},{0,.01,6,.28,.785,2},{1,.06,9,.26,1.57,2},
    {1,.1,6,.28,2.36,1},{0,.05,0,.31,3.14,1},
    {-1,.01,-6,.35,3.93,2},{-1,-.06,-9,.38,4.71,3},{-1,-.07,-6,.36,5.5,2},
  }},
  {"hurt",50,{
    {-1,-.07,-3,.78,0,6,shut=true},{-4,-.17,-6,1,1,10,shut=true,jaw=3,yaw=.89},
    {-5,-.15,-3,1,2,9,shut=true,jaw=2,yaw=.93},{-3,-.08,1,.91,3,6,jaw=1},
    {-1,0,3,.78,4,4},
  }},
  {"defeat",100,{
    {-2,-.09,1,.81,0,7,jaw=2},{-5,-.22,-3,.96,1,10,jaw=3,yaw=.86},
    {-5,-.13,-6,.93,2,9,jaw=2,yaw=.94},{-2,.11,-7,.74,3,6,jaw=1},
    {2,.24,-5,.56,4,3},{5,.31,-3,.32,5,2},{6,.22,0,.14,6,1},{6,.22,0,.14,6,1},
  }},
  -- Bubble Dart. The sail rises as the fish brakes, the bubble grows at
  -- the lips, then the host launches it at 700 ms from (+33,-13).
  {"attack",100,{
    {0,.04,-2,.78,0,6},{1,.05,-4,.91,1,7,erect=.12,jaw=1},
    {2,.05,-5,1,2,8,erect=.4,jaw=2,bubble=2},
    {2,.02,-4,1,3,9,erect=.72,jaw=2,bubble=3},
    {1,0,-1,1,4,10,erect=.91,jaw=2,bubble=5},
    {0,0,2,1,5,9,erect=1,jaw=1,bubble=7},
    {0,0,4,1,6,7,erect=1,jaw=1,bubble=8},
    {0,0,5,.96,7,3,erect=.92,jaw=3},
    {-2,-.12,2,.81,8,2,erect=.62,jaw=2,shut=true},
    {-2,-.08,-2,.66,9,3,erect=.27,jaw=1},
    {-1,-.01,-4,.71,10,5,erect=.06},{0,.02,-2,.9,11,6},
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
      draw(s:cel("fish",frame),name=="turn" and i>3 and -dir or dir,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
