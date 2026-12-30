-- Steam Moorjaw, black sand sluice dredger. Variant of the lake Moorjaw.
-- Anchor (56,78). The host supplies travel, spray and the scalding jet.
local palette = require("palette")
for _,swatch in ipairs({
  {"deep","#171934"},{"navy","#153346"},{"blue","#056066"},{"wash","#0da296"},
  {"pool","#82f5d2"},{"shell","#fff3cc"},{"ivory","#fffde8"},
  {"umber","#532237"},{"ox","#912d2d"},{"bronze","#c34823"},
  {"cu","#fd7336"},{"rim","#ffb655"},{"gleam","#ffe283"},
  {"lamp","#ffcc1e"},{"hot","#ff530b"},{"ink","#2d1357"},
  {"mana","#6327a7"},{"swell","#ac50e1"},{"glint","#f5b5ff"},
}) do palette[#palette+1]=swatch end
local s=px.sprite{w=112,h=92,palette=palette}
local function round(x) return math.floor(x+.5) end

local function draw(c,k)
  local bob,trim,phase,open,reach=table.unpack(k)
  local bank=k.bank or 1
  local sink=0
  local rolling=false
  local function at(x,y)
    if rolling then return 56+round((x-56)*bank),round(y)-8 end
    return 56+round((x-56)*bank),round(y-9+bob+sink+trim*(x-49)/40)
  end
  local function points(...)
    local a,pts={...},{}
    for i=1,#a,2 do pts[#pts+1]={at(a[i],a[i+1])} end
    return pts
  end
  local function p(col,...) c:poly(points(...),col) end
  local function l(col,...) c:path(points(...),col) end
  local function disc(col,x,y,r)
    local u,v=at(x,y)
    c:ellipse(u,v,math.max(1,round(r*bank)),r,col,true)
  end

  -- Flared stack behind the cabin. The collar loosens as the boat founders.
  local drop=k.drop or 0
  local X,Y=13-drop*.6,18+drop*2
  p("deep",18,51,X, Y+5,X-4,Y+4,X-5,Y,X+12,Y,X+12,Y+5,X+10,Y+6,30,51)
  p("navy",19,48,X+1,Y+6,X+8,Y+6,27,48)
  p("blue",20,46,X+1,Y+6,X+4,Y+6,23,46)
  p("shell",X+3,Y+11,X+10,Y+11,X+11,Y+15,X+4,Y+15)
  p("bronze",X-3,Y+1,X+11,Y+1,X+11,Y+4,X-2,Y+4)
  l("rim",X-3,Y+1,X+6,Y+1,X+6,Y+3,X,Y+3)
  l("ivory",X,Y+1,X+3,Y+1)
  p("umber",13,52,15,43,20,40,31,40,34,52)
  l("rim",15,49,17,44,21,42,27,42)

  -- Small armoured wheelhouse and forward looking amber signal lens.
  sink=drop*1.6
  p("deep",22,51,26,34,34,26,43,24,53,26,60,33,65,56)
  p("blue",24,49,27,35,35,27,43,25,53,27,59,34,61,49)
  p("navy",24,49,28,40,35,35,52,31,59,34,61,49)
  p("wash",27,39,29,34,35,28,44,26,49,27,36,31)
  l("pool",29,34,35,28,42,26)
  for _,x in ipairs({30,35}) do
    l("umber",x-3,48,x+1,36,x+6,29,x+11,26)
    l("rim",x-4,48,x,36,x+5,29,x+10,26)
    l("gleam",x,36,x+5,29)
  end
  disc("deep",46,39,12)
  disc("bronze",46,39,10)
  disc("rim",45,38,10)
  disc("outline",46,39,8)
  if k.dark then
    disc("navy",46,39,6)
    l("wash",41,38,43,35,46,34)
  elseif k.shut then
    l("hot",40,37,48,40,52,40)
  else
    disc("hot",46,39,6)
    disc("lamp",46,38,5)
    disc("gleam",45,37,4)
    disc("umber",48,39,3)
    disc("outline",49,39,2)
    disc("ivory",45,36,2)
    l("shell",50,42,48,43)
  end
  p("deep",32,30,43,29,58,34,58,37,49,36,35,33)
  p("shell",33,30,43,29,57,33,57,35,44,32,36,32)
  l("ivory",35,30,44,30)

  sink=0

  -- High pressure riser and a spoked valve with one porcelain grip.
  local lever=k.valve or -drop*11
  local h=29+drop*2-(k.rise or 0)
  p("deep",55,46,55,h+5,61,h,70,h,70,50,62,54,62,h+9,60,45)
  p("bronze",63,h+3,68,h+3,68,49,63,45)
  l("rim",64,h+3,64,44)
  l("shell",65,h+9,65,h+12)
  local function ring(col,r)
    local pts={}
    for i=0,32 do
      local a=i*math.pi/16
      pts[#pts+1]={at(65+r*math.cos(a),h+r*math.sin(a))}
    end
    c:path(pts,col)
  end
  for i=0,3 do
    local a=math.rad(lever+i*90)
    local u,v=65+10*math.cos(a),h+10*math.sin(a)
    l("umber",65,h+1,u,v+1)
    l("cu",65,h,u,v)
  end
  for i,col in ipairs({"deep","umber","bronze","cu","deep"}) do ring(col,6+i) end
  for i=0,3 do
    local a=math.rad(lever+i*90)
    local u,v=65+10*math.cos(a),h+10*math.sin(a)
    disc("deep",u,v,3)
    disc(i==0 and "ivory" or "bronze",u,v,2)
    l("gleam",u-1,v-1,u,v-1)
  end
  disc("umber",65,h,4)
  disc("rim",65,h,3)
  disc("deep",65,h,2)
  l("ivory",64,h-2,66,h-2)

  -- Enamel hull and two cream slashes below the brass gunwale.
  p("deep",5,49,39,49,52,51,68,61,61,76,51,81,18,81,9,71)
  p("navy",7,51,40,51,53,53,65,61,55,72,37,77,14,73)
  p("blue",7,51,42,52,56,56,47,63,14,62)
  p("umber",5,48,35,48,55,51,57,56,30,53,6,53)
  l("rim",6,50,33,50,51,52)
  l("shell",7,49,24,49)
  for _,x in ipairs({39,46}) do
    p("linen",x,56,x+4,56,x-2,70,x-6,70)
    p("shell",x,56,x+4,56,x+1,62,x-3,62)
  end
  l("gleam",36,55,37,55)
  l("wash",35,73,53,73,60,69)
  l("blue",31,79,49,79,52,78)

  -- The wet-sand tread stays grounded under the rocking boiler.
  rolling=true
  p("deep",15,69,57,65,57,77,50,84,18,84)
  p("navy",23,73,55,70,52,79,47,82,25,82)
  disc("deep",48,73,11)
  disc("bronze",48,73,9)
  disc("rim",47,72,8)
  disc("navy",48,73,7)
  disc("wash",47,72,5)
  disc("deep",48,73,3)
  l("gleam",46,72,48,71)
  for i=0,2 do
    local u=31+8*i-round(phase*32/90)%8
    l("blue",u,82,u+5,82)
    l("navy",u,83,u+5,83)
  end
  -- Paddle blades sweep aft through the sand.
  disc("deep",21,68,14)
  disc("blue",21,68,12)
  disc("deep",21,68,11)
  for i=0,7 do
    local angle=math.rad(i*45+phase)
    local U,V=math.cos(angle),math.sin(angle)
    local function blade(col,a,b,w)
      p(col,21+a*U-w*V,68+a*V+w*U,21+b*U-w*V,68+b*V+w*U,
        21+b*U+w*V,68+b*V-w*U,21+a*U+w*V,68+a*V-w*U)
    end
    blade(V>0 and "navy" or "wash",3,14,1)
    blade("deep",11,15,3)
    blade(V>0 and "bronze" or "cu",12,15,2)
    blade(V>0 and "cu" or "gleam",13,14,2)
  end
  disc("umber",21,68,7)
  disc("bronze",21,68,6)
  disc("rim",20,67,5)
  disc("deep",21,68,4)
  disc("wash",21,68,2)
  l("gleam",20,67,21,67)
  l("shell",17,65,19,63,21,63)

  rolling=false
  -- A sliding carriage carries the reservoir and both bucket halves.
  local x,y=58+reach,61+drop*.22
  p("deep",44,58,x+9,y-7,x+9,y+8,45,71)
  l("wash",46,60,x+6,y-4)
  l("rim",44,66,x+4,y+2)
  l("bronze",44,67,x+4,y+3)
  local t=x+10
  p("deep",t-8,y-11,t+6,y-11,t+9,y-6,t+9,y+7,t+6,y+11,t-9,y+11)
  p("pool",t-6,y-9,t+5,y-9,t+7,y-6,t+7,y+6,t+5,y+9,t-6,y+9)
  p("blue",t-6,y-7,t+4,y-8,t+6,y-5,t+6,y+6,t-6,y+6)
  local wave=round(2*math.sin(math.rad(phase*4)))
  p("ink",t-6,y-4-wave,t,y-2,t+6,y-4+wave,t+6,y+6,t+4,y+8,t-6,y+8)
  p("mana",t-6,y-4-wave,t,y-2,t+5,y-4+wave,t+4,y+2,t-6,y+4)
  l("swell",t-6,y-4-wave,t,y-2,t+5,y-4+wave)
  l("glint",t-4,y-4-wave,t-1,y-3)
  l("ivory",t+4,y-7,t+5,y-5,t+5,y-2)
  l("glint",t+5,y,t+5,y+2)

  -- Porcelain steam lance. The scoops nest around its narrow neck.
  local tip=x+40+(k.extend or 0)
  p("deep",t+6,y-4,tip-4,y-4,tip-4,y+4,t+6,y+4)
  p("blue",t+7,y-2,tip-4,y-2,tip-4,y+2,t+7,y+2)
  l("ivory",t+7,y-2,tip-4,y-2)
  l("pool",t+7,y-1,tip-4,y-1)
  -- Rotate each toothed scoop about the same hinge. The lower one has
  -- a shorter throw to follow the shallow shell beds below the water.
  local function bucket(upper)
    local a=math.rad(open*(upper and -1 or .35))
    local U,V=math.cos(a),math.sin(a)
    local size=upper and -1 or .84
    local function jaw(col,...)
      local pts={...}
      for i=1,#pts,2 do
        local u,v=pts[i],pts[i+1]*size
        pts[i],pts[i+1]=x+u*U-v*V,y+u*V+v*U
      end
      p(col,table.unpack(pts))
    end
    jaw("outline",-3,0,-1,9,8,17,18,20,29,18,35,12,37,2,35,-1,31,3,21,4,15,7,8,5,4,0)
    jaw("umber",-2,1,0,9,9,16,18,19,29,17,34,12,36,3,21,5,13,9,5,3)
    for i=0,2 do
      local u=(upper and 23 or 19)+5*i
      jaw("outline",u-2,6,u-1,2,u+2,-1,u+4,6)
      jaw(upper and "shell" or "linen",u-1,5,u,2,u+2,0,u+2,5)
    end
    jaw(upper and "bronze" or "ox",0,6,7,15,18,19,28,17,34,11,35,5,22,6,13,9,6,5)
    jaw(upper and "cu" or "bronze",1,7,8,15,18,19,28,17,33,12,27,10,14,12,8,9)
    jaw(upper and "rim" or "cu",2,8,9,16,18,19,28,17,18,16,10,14)
    jaw(upper and "shell" or "rim",9,16,18,19,22,18,16,17)
    jaw("umber",17,7,19,12,24,17,27,17,22,11,21,6)
    jaw("rim",18,7,20,12,24,16,22,12,20,7)
    jaw("umber",25,5,35,4,35,7,25,8)
    jaw(upper and "rim" or "cu",26,6,35,5,34,6,26,7)
    jaw("gleam",29,12,30,13,31,12,30,11)
    jaw("gleam",12,12,13,13,14,12,13,11)
  end
  bucket(false)
  bucket(true)
  p("deep",tip-7,y-3,tip-3,y-6,tip+1,y-6,tip+1,y+6,tip-3,y+6,tip-7,y+3)
  p("pool",tip-6,y-2,tip-3,y-5,tip,y-5,tip,y+5,tip-3,y+5,tip-6,y+2)
  p("ivory",tip-6,y-2,tip-3,y-5,tip,y-5,tip,y+2,tip-6,y+2)
  l(k.fire and "ivory" or "blue",tip,y-3,tip,y+3)
  l("gleam",tip-5,y-2,tip-5,y+2)
  disc("outline",x,y,8)
  disc("bronze",x,y,7)
  disc("rim",x-1,y-1,6)
  disc("navy",x,y,5)
  disc("blue",x-1,y-1,4)
  disc("umber",x,y,3)
  disc("rim",x,y,2)
  l("ivory",x-1,y-1,x,y-1)
  l("shell",x-5,y-4,x-3,y-6,x,y-6)
  c:outline("outline")
end

-- Heave, bow trim, paddle degrees, jaw angle and piston travel in pixels.
local clips={
  {"idle",150,{
    {0,0,0,8,0},{-1,0,3,9,0},{-2,-1,5,10,0},{-1,-1,6,11,0},
    {0,0,4,10,0},{1,1,1,8,0,shut=true},{1,1,-2,7,0},{0,1,-1,7,0},
  }},
  {"patrol",100,{
    {0,-1,0,8,0},{-1,-2,11,9,0},{-2,-2,22,10,0},{-1,-1,34,11,0},
    {0,0,45,10,0},{1,1,56,9,0},{1,0,67,7,0},{0,-1,79,7,0},
  }},
  {"turn",100,{
    {0,-1,0,8,0},{-1,-2,10,6,-1,bank=.84},{-2,-2,16,5,-2,bank=.57},
    {-2,-2,18,5,-2,bank=.57},{-1,-1,9,7,-1,bank=.84},{0,0,0,8,0},
  }},
  {"pursuit",50,{
    {-1,-2,0,15,2},{-2,-3,11,16,2},{-2,-3,22,18,2},{-1,-2,34,20,2},
    {0,-1,45,19,2},{0,0,56,17,2},{-1,0,67,15,2},{-1,-1,79,14,2},
  }},
  {"hurt",50,{
    {0,-1,0,3,-2,shut=true},{-2,-3,-5,1,-4,shut=true},{-2,-2,-9,4,-3,shut=true},
    {-1,1,-7,11,-1},{0,1,-3,10,0},
  }},
  {"defeat",100,{
    {-1,-2,0,8,-2,shut=true},{-2,-3,8,16,-3,shut=true},{-1,-1,13,18,-2,dark=true,drop=2},
    {0,2,16,11,0,dark=true,drop=4},{3,3,18,1,0,dark=true,drop=6},
    {4,2,19,2,-1,dark=true,drop=7},{4,1,20,1,-2,dark=true,drop=7},
    {4,1,20,1,-2,dark=true,drop=7},
  }},
  -- Clamp, accelerate the pressure wheel and kick back on release.
  {"attack",100,{
    {0,0,0,5,-1,valve=6},{1,1,0,0,-3,valve=20,rise=1},
    {2,1,0,0,-4,valve=42,rise=3},{1,0,0,0,-4,valve=74,rise=5,extend=2},
    {0,-1,0,0,-4,valve=120,rise=4,extend=4},{-1,-1,0,0,-3,valve=180,rise=3,extend=6},
    {-2,0,0,0,1,valve=237,rise=4,extend=7},{0,0,0,0,-2,valve=284,rise=3,extend=7,fire=true},
    {1,0,0,0,-2,valve=319,rise=2,extend=7,fire=true},{1,0,0,0,-2,valve=344,rise=1,extend=5},
    {0,0,0,4,-1,valve=356,extend=3},{0,0,0,7,0,valve=360,extend=1},
  }},
}
local frame=0
for _,clip in ipairs(clips) do
  local name,hold,keys=table.unpack(clip)
  for _,dir in ipairs({1,-1}) do
    local first=frame+1
    for i,k in ipairs(keys) do
      frame=frame+1
      local c=s:cel("dredger",frame)
      draw(c,k)
      local face=name=="turn" and i>3 and -dir or dir
      if face<0 then
        c:map(function(x,y) return c:get(111-x,y) or false end)
      end
      s:duration(frame,hold)
    end
    s:tag(name..(dir==1 and "_right" or "_left"),first,frame)
  end
end
return s
