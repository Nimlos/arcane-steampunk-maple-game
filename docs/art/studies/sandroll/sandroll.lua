-- Sandroll, an ochre gully burrower. 100x82 side study. The host moves
-- (50,70) along the ground, including the 28 px rush of Band Roll.
local palette = require("palette")
for _,swatch in ipairs({
  {"coal","#24203d"},{"slate","#313961"},{"blue","#49638b"},
  {"pearl","#8db7cd"},{"silver","#d0eef0"},{"milk","#fff9d6"},
  {"bark","#592838"},{"clay","#933d32"},{"fox","#cf612b"},
  {"honey","#f5983e"},{"wheat","#ffcf6a"},{"sand","#ffe5a0"},
  {"blush","#fc8871"},{"bronze","#a9693b"},{"dusk","#64506b"}
}) do palette[#palette+1]=swatch end
local s = px.sprite{w=100,h=82,palette=palette}
local function round(x) return math.floor(x+.5) end
local function draw(c,dir,k)
  local x,y=44+(k.x or 0),48+(k.y or 0)
  local width=k.width or 1
  local function at(u,v)
    local function points(...)
      local a,t={...},{}
      for i=1,#a,2 do
        t[#t+1]={50+dir*round(u-50+a[i]),round(v+a[i+1])}
      end
      return t
    end
    return function(col,...) c:poly(points(...),col) end,
           function(col,...) c:path(points(...),col) end
  end
  local function foot(side,far)
    local base=x+side*14*width+(far and 5 or -3)
    local phase=(k.phase or 0)+((side<0)~=far and 4 or 0)
    local step=k.gait and k.gait[phase%8+1] or {side*(k.spread or 0),0}
    local dx=step[1]
    local h=68-step[2]-y
    local p,l=at(base,y)
    local joint=side*3+dx/2
    p("coal",-6,1,6,0,joint+5,9,dx+3,h-5,dx+5,h-2,dx+4,h,dx-4,h,dx-4,h-4,joint-5,9)
    p(far and "bark" or "clay",-5,2,5,2,joint+4,9,dx+1,h-5,dx-3,h-3,joint-4,9)
    if not far then
      p("fox",-4,5,3,6,joint+2,9,dx-2,h-5,joint-3,10)
      l("honey",joint-3,9,joint-1,10,joint,10)
    end
    for i=2,0,-1 do
      local a=dx+i*3-3
      p("coal",a-1,h-4,a+2,h-5,a+5,h-1,a+5,h,a,h)
      p(far and "dusk" or "pearl",a,h-3,a+1,h-4,a+3,h-3,a+4,h,a+1,h-1)
      if not far then l("milk",a,h-3,a+2,h-3,a+3,h-2) end
    end
  end
  local function shell()
    local p,l=at(x,y)
    local function band(col,...)
      local a={...}
      for i=1,#a,2 do
        a[i]=a[i]*width
        a[i+1]=a[i+1]*(k.height or 1)
      end
      p(col,table.unpack(a))
    end
    band("coal",-27,3,-26,-9,-22,-16,-15,-22,-5,-25,7,-24,16,-20,
         23,-12,26,-2,24,5,12,9,-7,11,-22,8)
    -- Sweep overlapping scutes around the barrel. Each casts a slim
    -- shadow on the next and ends in a polished, diamond-shaped tip.
    for j=3,-3,-1 do
      local a=7*j
      local t=-25+1.23*j*j
      local b=9-.45*j*j
      local u=a*.86
      local v=a*1.08
      local light=j%2==0
      band("outline",u-4,t+2,u+1,t,u+6,t+1,v+6,-4,a+4,b-1,a,b+2,a-4,b,v-5,-5)
      band(light and "bronze" or "slate",u-3,t+2,u+1,t,u+5,t+1,v+5,-4,a+3,b-1,a,b+1,a-3,b,v-4,-5)
      band(light and "honey" or "blue",u-3,t+3,u+1,t,u+4,t+1,v+3,-6,a-1,b-5,a-3,b-3,v-4,-7)
      band(light and "wheat" or "pearl",u-3,t+3,u+1,t,u+4,t+1,u+4,t+5,v-2,-6,v-3,-8)
      band(light and "sand" or "silver",u-2,t+3,u+1,t,u+4,t+1,u+1,t+3,v-2,t+6)
      band("milk",u,t+1,u+2,t+1,u,t+2)
      band(light and "sand" or "pearl",a-2,b-3,a,b-5,a+2,b-3,a,b-1)
      band(light and "milk" or "silver",a-1,b-3,a,b-4,a,b-3)
    end
  end
  local function head()
    local p,l=at(x+(k.neck or 25),y+(k.nod or 0))
    local ear=k.ear or 0
    p("coal",0,-6,3,-16,6,-17,8,-14,6,-5)
    l("blue",3,-12,5,-15,6,-13,5,-10)
    p("bark",-11,-6,-5,-11,5,-10,10,-4,14,1,21,5,18,9,11,11,5,14,-4,14,-11,9)
    p("fox",-10,-6,-5,-10,5,-9,10,-3,14,2,19,5,16,8,7,9,1,12,-7,9)
    p("honey",-8,-4,-1,-10,6,-8,10,-2,13,2,19,5,15,6,10,4,0,6,-5,2)
    p("wheat",-8,5,-4,6,-5,3,2,5,8,4,13,4,18,6,16,9,10,10,6,12,-3,11,-1,9)
    p("milk",-6,6,0,7,6,5,11,4,16,6,11,6,5,9,-1,8)
    p("coal",-7,-7,-5,-11,1,-12,6,-10,10,-6,11,-3,6,-5,0,-5,-5,-2)
    p("blue",-5,-8,-2,-11,4,-10,8,-7,3,-8,-3,-5)
    l("silver",-4,-9,0,-11,3,-10)
    l("wheat",2,-4,5,-5,8,-4)
    p("bark",-7,0,-13+ear,-11,-13+ear,-15,-10+ear,-17,-6+ear,-16,-1,-10,-1,-4)
    p("honey",-8,-3,-12+ear,-12,-11+ear,-15,-7+ear,-15,-2,-9,-3,-5)
    p("clay",-7,-4,-10+ear,-12,-9+ear,-14,-6+ear,-12,-3,-6)
    l("blush",-7,-6,-8+ear,-11,-6+ear,-9)
    l("sand",-12+ear,-12,-11+ear,-15,-8+ear,-16)
    l("blush",-2,3,1,3)
    l("clay",10,8,12,9,16,8)
    p("coal",16,4,20,3,22,4,21,7,18,8,16,6)
    l("pearl",17,5,19,4,20,4)
    if k.shut then
      l("outline",2,1,5,2,8,0)
    else
      p("outline",2,0,3,-2,6,-3,8,-1,8,2,6,4,3,3)
      l("bronze",4,3,6,3,7,2)
      l("milk",4,0,4,-1,5,-1)
      l("silver",6,2,6,2)
    end
  end
  local p,l=at(x,y)
  if k.roll then
    -- Fold the ends of each scute towards the navel. The scales turn
    -- with the animal while the pool of sunlight stays high on the left.
    local r=k.radius or 23
    local center=68-r
    for v=-r,r do
      for u=-r,r do
        local d=math.sqrt(v*v+u*u)
        if d<=r then
          local a=math.atan(v,u)-math.rad(k.roll)
          local w=(a/(2*math.pi)*12+1.5*(d/r)^2)%12
          local q=w%1
          local light=(-v-u*.65)/r
          local isGold=math.floor(w)%2==0 and w>=1
          local color=isGold and "honey" or "blue"
          if light>.55 then color=isGold and "wheat" or "pearl" end
          if light>.96 then color=isGold and "sand" or "silver" end
          if light<-.05 or q>.8 then color=isGold and "bronze" or "slate" end
          if light<-.78 then color=isGold and "clay" or "coal" end
          if q<.1 then color="coal" end
          if light>.65 and d>r-3 and q>.16 and q<.54 then color="milk" end
          if d<14 and math.abs(q-.5)*8+math.abs(d-11)<2.5 then
            color=light>0 and "milk" or "pearl"
          end
          if d<6+math.abs(q-.5)*6 then color="coal" end
          if d<5 then color="slate" end
          if d<3 then color="outline" end
          c:px(50+dir*u,center+v,color)
        end
      end
    end
    c:outline("outline")
    return
  end
  local tip=k.tail or 0
  if not k.front and not k.tuck then
    p("coal",-18,-6,-29,1,-34,6,-39,8+tip,-36,10+tip,-28,10,-18,6)
    p("blue",-20,-4,-30,3,-34,7,-38,8+tip,-34,9+tip,-23,6)
    l("pearl",-37,8+tip,-33,6,-27,1)
    l("wheat",-29,4,-28,6,-27,7)
  end
  foot(-1,true)
  foot(1,true)
  p("bark",-21,-7,19,-6,22,8,14,13,-2,15,-18,12)
  p("fox",-15,5,20,5,14,12,-2,13,-13,11)
  foot(-1,false)
  foot(1,false)
  if k.tuck then head() end
  shell()
  if k.front then
    p,l=at(50,y+2)
    for _,side in ipairs({1,-1}) do
      p("bark",side*6,0,side*15,-11,side*14,-15,side*8,-14,side*4,-5)
      l("blush",side*8,-6,side*12,-12,side*12,-9)
    end
    p("fox",-13,1,-10,-6,0,-10,10,-6,13,1,11,8,2,13,-2,13,-11,8)
    p("blue",-9,-6,-5,-10,5,-10,9,-6,0,-3)
    l("silver",-6,-8,-3,-9,2,-9)
    p("wheat",-11,5,-4,6,0,2,4,6,11,5,4,11,-4,11)
    for _,side in ipairs({1,-1}) do
      c:circle(50+side*7,y+3,3,"outline",true)
      c:px(49+side*7,y+2,"milk")
    end
    p("coal",-4,7,0,6,4,7,2,10,-2,10)
    l("silver",-2,7,0,7)
  elseif not k.tuck then head() end
  c:outline("outline")
end
-- Two diagonal pairs. A planted paw recedes by four pixels per pose.
local walk={{6,0},{2,0},{-2,0},{-6,0},{-8,1},{-5,4},{1,5},{6,3}}
local run={{9,0},{3,0},{-3,0},{-9,0},{-11,4},{-6,7},{3,8},{9,5}}
local clips={
  {"idle",150,{
    {},{nod=-1,tail=-2},{y=-1,nod=-2,ear=2,tail=-4},
    {y=-1,nod=-3,neck=26,tail=-5},{nod=-1,neck=27,tail=-3},
    {y=1,nod=1,shut=true,ear=-2},{y=1,nod=2,tail=1},{nod=1},
  }},
  {"patrol",100,{
    {y=1,nod=1},{nod=2,tail=-2},{y=-1,tail=-3},{nod=-1,ear=-2,tail=-2},
    {y=1,nod=1},{nod=2,tail=1},{y=-1,tail=-1},{nod=-1,ear=1,tail=-3},
  }},
  {"turn",100,{
    {},{x=3,width=.87,neck=17,nod=-2,spread=-3},
    {x=6,width=.77,front=true,spread=-2,y=-1},
    {x=6,width=.77,front=true,spread=-2,y=1},
    {x=3,width=.87,neck=19,nod=2,spread=2},{},
  }},
  {"pursuit",50,{
    {y=2,nod=2,tail=-6},{y=1,nod=3,tail=-8},{y=-1,nod=4,tail=-9},
    {y=-2,nod=2,tail=-5},{y=2,nod=1,tail=-3},{y=1,nod=3,tail=-6},
    {y=-1,nod=4,tail=-8},{y=-2,nod=2,tail=-7},
  }},
  {"hurt",50,{
    {x=-1,neck=19,shut=true,nod=-3,ear=-4},{x=-1,y=-3,neck=17,shut=true,nod=-6,ear=-5},
    {x=-1,y=-2,neck=19,shut=true,nod=-4,tail=-8},{y=2,nod=3,tail=-5},{},
  }},
  {"defeat",100,{
    {x=-1,y=-2,nod=-3,tail=-4},{y=-3,shut=true,ear=-5,nod=-5,tail=-8},
    {y=1,shut=true,nod=2,spread=3,tail=-9},
    {y=5,height=.8,shut=true,ear=-4,nod=1,spread=6,tail=-3},
    {y=3,height=.94,shut=true,ear=-6,nod=2,spread=5,tail=-1},
    {y=5,height=.88,shut=true,ear=-6,nod=1,spread=6,tail=3},
    {y=5,height=.86,shut=true,ear=-6,nod=1,spread=6,tail=5},
    {y=5,height=.86,shut=true,ear=-6,nod=1,spread=6,tail=5},
  }},
  -- Draw nose and tail under the plates. Coil backwards, roll through
  -- contact at 700 ms, then let the nose emerge before standing.
  {"attack",100,{
    {nod=-2,tail=-4},{y=2,neck=20,nod=2,ear=-4,tail=-7},
    {x=2,y=3,width=.93,neck=11,nod=3,shut=true,ear=-3,tail=-2},
    {x=4,y=4,width=.87,neck=5,nod=2,shut=true,tuck=true},
    {roll=0,radius=21},{roll=-12,radius=22},{roll=6},{roll=43,radius=24},
    {roll=71},{x=4,y=4,width=.89,neck=8,nod=2,shut=true,tuck=true},
    {x=1,y=2,neck=20,nod=3,ear=-4,tail=-3},{nod=-1,tail=-1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,ms,poses=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(poses) do
      frame=frame+1
      k.phase=i-1
      if name=="patrol" then k.gait=walk end
      if name=="pursuit" then k.gait,k.ear,k.neck=run,-4,28 end
      local face=name=="turn" and i>3 and -dir or dir
      draw(s:cel("animal",frame),face,k)
      s:duration(frame,ms)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
