-- Veyra lift. The market winder in side elevation, 174 × 216.
-- Visual target: veyra-v3
-- The axle and cast housing stay still as the sheave turns behind them.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#25192d"},    {"plum","#45243a"},    {"wine","#713039"},
  {"umber","#87422a"},  {"bronze","#aa5320"},  {"copper","#d87522"},
  {"amber","#f99b21"},  {"gold","#ffbf2c"},    {"honey","#ffda57"},
  {"wax","#fff396"},    {"sun","#fffce3"},
  {"shade","#475678"},  {"slate","#61779d"},  {"blue","#7489ad"},
  {"pewter","#899bb9"}, {"oak","#765370"},
  {"clay","#a78172"},   {"sand","#d0a578"},   {"glow","#ffd27e"},
  {"pitch","#1e203c"},  {"navy","#293155"},    {"steel","#44466b"},
  {"alloy","#a67867"},  {"dusk","#c2824c"},
  {"straw","#f6ba62"},  {"patina","#8db5df"},  {"ice","#c1faff"},
  {"glass","#71dcff"},  {"sky","#4298fa"},     {"azure","#2d65ba"},
  {"deep","#203175"},   {"night","#221061"},   {"indigo","#360f95"},
  {"grape","#5210cb"},  {"violet","#8024ef"},  {"iris","#a447ff"},
  {"lilac","#c48bff"},  {"pearl","#f4cbff"},   {"spark","#fffaff"}
}) do palette[#palette+1]=colour end

local s=px.sprite{w=174,h=216,palette=palette}
local motion=require("arcane.motion")
local sin,cos,pi=math.sin,math.cos,math.pi
local function round(x) return math.floor(x+0.5) end
local c

-- Narrow strips of reflected sky on spun metal.
local function bands(x,y,w,tones)
  for n,tone in ipairs(tones) do c:fill(x,y+n-1,w,1,tone) end
end

local function flutes(x,y,h,tones)
  for n,tone in ipairs(tones) do c:fill(x+n-1,y,1,h,tone) end
end

local function bolt(x,y,lit)
  c:fill(x-1,y-1,3,3,"plum")
  c:fill(x-1,y-1,2,2,lit and "amber" or "bronze")
  c:px(x-1,y-1,lit and "sun" or "straw")
  c:px(x,y,lit and "bronze" or "wine")
end

-- Rounded cap with a broad face and a lip that catches the high sun.
local function collar(x,y,r,h,lit)
  local left=x-r
  local span=2*r+1
  c:fill(left+1,y,span-2,h,"ink")
  c:fill(left,y+1,span,h-2,"ink")
  c:fill(left+1,y+1,span-2,h-2,"bronze")
  c:fill(left+1,y+1,r+3,h-3,lit and "gold" or "dusk")
  c:fill(x+3,y+1,math.max(1,r-4),h-3,lit and "amber" or "bronze")
  c:fill(left+1,y+1,1,h-3,"copper")
  c:fill(left+3,y+1,math.max(1,r//4),h-3,lit and "wax" or "straw")
  c:fill(x+1,y+1,1,h-3,"copper")
  c:fill(x+r-2,y+2,1,h-4,"wine")
  c:fill(x+r-1,y+2,1,h-4,"dusk")
  c:fill(left+2,y+1,span-4,1,lit and "honey" or "straw")
  c:fill(left+3,y+1,r-2,1,lit and "sun" or "honey")
  c:fill(left+2,y+h-2,r+2,1,lit and "copper" or "umber")
  if r>=8 and h>=6 then
    bolt(x-1,y+3,lit)
    bolt(x+r-4,y+3,false)
  end
end

local function medallion(x,y,r,lit)
  c:circle(x,y,r,"ink",true)
  c:circle(x,y,r-1,"bronze",true)
  c:circle(x-.5,y-.5,r-1.6,lit and "wax" or "straw",true)
  c:circle(x,y,r-2.2,lit and "amber" or "copper",true)
  c:circle(x,y,r-3,"wine",true)
  c:circle(x-.6,y-.6,r-4,lit and "gold" or "dusk",true)
  c:line(x-r+4,y-1,x-1,y-r+4,lit and "sun" or "honey")
  c:fill(x-2,y-2,2,2,"wax")
  c:px(x-1,y-2,"sun")
  c:px(x+1,y+1,"copper")
  c:line(x-1,y+r-2,x+1,y+r-2,"amber")
end

-- The two columns share one cast foot. Blue highlights on the narrower
-- piston put it behind the gold crown and the exposed return line.
local function columns()
  for _,y in ipairs({29,71,112,164,203}) do
    bands(109,y,55,{"ink","dusk","bronze","umber","plum","ink"})
    c:fill(146,y+1,5,1,"honey")
    c:fill(147,y+3,4,1,"copper")
  end
  flutes(151,24,189,{"outline","ink","steel","azure","patina","ice",
    "patina","azure","navy","navy","pitch","steel","ink","outline"})
  for _,y in ipairs({33,48,54,78,127,164,184}) do
    c:fill(156,y,1,4,"sky")
    c:fill(155,y,1,2,"glass")
    c:fill(157,y+4,1,5,"patina")
  end
  for _,y in ipairs({23,39,66,73,107,164,198,209}) do
    collar(158,y,9,7,y<80)
    if y<209 then c:fill(152,y+7,11,2,"pitch") end
  end
  flutes(113,8,207,{"outline","plum","bronze","dusk","wine","pitch","steel",
    "plum","ink","ink","umber","straw","amber","bronze","wine","plum",
    "navy","navy","steel","pitch","ink","bronze","plum","ink","ink",
    "navy","steel","pitch","plum","copper","umber","ink","outline"})
  for _,x in ipairs({117,130,140}) do
    local shades=x==130 and {"ink","copper","gold","wax","amber","copper","plum"}
      or {"ink","dusk","bronze","wine","plum","navy","ink"}
    flutes(x-3,12,201,shades)
    for _,y in ipairs({15,44,74,114,169}) do
      c:fill(x-2,y,5,5,"plum")
      c:fill(x-2,y+5,4,3,"umber")
      c:fill(x-2,y+5,1,2,"dusk")
      c:fill(x,y+15,1,5,x==130 and "sun" or "dusk")
      c:fill(x-1,y+20,1,7,x==130 and "honey" or "bronze")
    end
  end
  for _,y in ipairs({42,74,101,165,206}) do
    collar(129,y,18,8,y<80)
    c:fill(114,y+8,30,2,"ink")
    for _,x in ipairs({115,123,136}) do bolt(x,y+4,y<80) end
  end
  -- Capital. A domed crown, two square sockets and a round sun boss.
  c:fill(115,1,27,10,"ink")
  bands(116,2,25,{"honey","amber","bronze","plum"})
  c:fill(118,2,11,1,"sun")
  collar(129,4,19,12,true)
  for _,x in ipairs({115,121,137,143}) do
    c:fill(x-2,7,5,7,"umber")
    c:fill(x-2,7,4,6,x<130 and "gold" or "copper")
    c:fill(x-2,7,4,1,"wax")
    c:fill(x-2,7,1,5,"honey")
    bolt(x,10,x<130)
  end
  medallion(129,10,7,true)
  -- Shoe and two sunk anchor blocks below the reservoir.
  flutes(117,176,35,{"ink","bronze","straw","dusk","umber","plum","ink",
    "navy","steel","navy","pitch","pitch","ink","wine","bronze","dusk",
    "bronze","plum","ink","navy","navy","pitch","ink","dusk","bronze","plum","ink"})
end

-- Four running lines and two bronze slideways seen through the sheave.
local function slides()
  for _,x in ipairs({57,76,83,104}) do
    flutes(x,60,125,{"ink",x==76 and "alloy" or "umber","ink"})
    c:fill(x+1,60,1,47,"plum")
    c:fill(x+1,160,1,13,"wine")
  end
  for _,x in ipairs({66,95}) do
    flutes(x-5,58,140,{"ink","umber","gold","bronze","ink","pitch",
      "navy","plum","dusk","bronze","ink"})
    flutes(x-4,69,39,{"plum","umber","wine","pitch","ink","navy","ink","wine","plum"})
    c:fill(x-3,108,1,18,"wax")
    c:fill(x-3,131,1,22,"straw")
    c:fill(x+3,122,1,19,"straw")
    collar(x,155,6,6,false)
  end
end

-- Sweep of the bracket above the hanging weights.
local function jib()
  local gusset={{12,57},{32,57},{39,55},{46,50},{57,34},{108,32},
    {114,28},{121,28},{120,80},{104,84},{88,77},{69,82},{57,91},
    {44,78},{34,73},{23,71},{8,71}}
  c:poly(gusset,"ink")
  c:poly({{14,58},{32,58},{40,56},{47,51},{56,39},{120,31},
    {119,79},{71,72},{51,83},{42,75},{32,71},{23,70},{10,70}},"bronze")
  c:poly({{18,61},{34,59},{48,54},{112,39},{112,79},{74,71},
    {49,78},{32,69},{17,67}},"plum")
  c:path({{15,58},{33,58},{39,56},{45,52},{53,42}},"wax")
  c:path({{35,59},{42,56},{48,52}},"gold")
  c:path({{19,70},{31,70},{38,72},{43,75},{50,81}},"gold")
  -- Open the upper web to the falls. The horizontal shaft continues
  -- through the hub, with the casting visible through the bottom spokes.
  c:ellipse(79,50,24,16,nil,true)
  c:ellipse(77,79,13,9,nil,true)
  c:fill(5,60,99,10,"ink")
  bands(5,61,83,{"wax","amber","umber","plum","ink","gold","copper","umber"})
  c:fill(12,61,10,1,"sun")
  c:fill(29,61,6,1,"sun")
  c:fill(28,66,8,1,"straw")
  bands(49,60,38,{"umber","bronze","plum","pitch","ink","wine","bronze","plum","ink"})
  c:fill(52,68,16,2,"ink")
  for _,x in ipairs({22,111}) do
    c:fill(x-4,55,9,10,"ink")
    c:fill(x-3,56,7,8,"bronze")
    c:fill(x-3,56,5,7,"gold")
    c:fill(x-3,56,5,1,"sun")
    c:fill(x-3,57,1,5,"wax")
    bolt(x,59,true)
  end
  bands(99,33,21,{"ink","wax","amber","copper","umber","ink","wine","bronze","ink"})
  flutes(114,31,11,{"ink","wax","gold","amber","bronze","wine","ink"})
  c:fill(114,30,7,1,"ink")
  c:fill(115,31,5,1,"sun")
  bolt(117,36,true)
  for _,x in ipairs({17,30,37}) do bolt(x,64,false) end
  c:fill(1,63,10,8,"ink")
  c:fill(2,64,5,5,"bronze")
  c:fill(2,65,4,2,"honey")
  c:px(3,65,"sun")
  medallion(10,65,7,true)
end

-- The lattice stays in shade behind the porter. The highlights follow
-- its outer handrail down to the walk, leaving the middle quiet.
local function gate()
  -- The gate sits back in its arch. Cool reflections from the falls
  -- lighten the panels behind passing hands, coat hems and boots.
  c:fill(49,175,74,41,"ink")
  c:fill(52,176,68,39,"shade")
  c:fill(57,154,57,24,"slate")
  c:fill(53,159,65,19,"slate")
  c:fill(54,160,63,14,"blue")
  c:fill(57,160,48,1,"pewter")
  for i=0,2 do
    local x=56+i*20
    c:fill(x,180,19,35,"blue")
    c:fill(x,181,2,34,"slate")
    c:fill(x+18,181,1,34,"pewter")
    c:fill(x+2,181,16,3,"slate")
    c:fill(x+4,185,2,11,"pewter")
    c:fill(x+2,212,16,3,"slate")
    c:fill(x+15,203,1,4,"pewter")
    c:fill(x+3,204,2,4,"pewter")
    c:line(x,182,x+18,198,"slate")
    c:line(x,181,x+18,197,"clay")
    c:line(x,198,x+18,182,"shade")
    c:line(x,197,x+18,181,"sand")
    c:fill(x+8,188,3,3,"slate")
    c:fill(x+8,188,2,2,"sand")
    c:px(x+9,189,"clay")
  end
  for _,y in ipairs({179,199,208}) do
    bands(55,y,62,{"sand","clay","shade"})
    c:fill(56,y,9,1,"straw")
    c:fill(109,y,6,1,"straw")
  end
  for x=55,115,20 do
    flutes(x-1,177,39,{"clay","shade"})
    c:fill(x-1,178,1,11,"sand")
    for _,y in ipairs({180,200,209}) do
      c:fill(x-1,y-1,2,2,"oak")
      c:px(x-1,y-1,"sand")
    end
  end
  for _,d in ipairs({-1,1}) do
    local x=d<0 and 51 or 120
    for i=0,11 do
      local y=167-round(math.sqrt(121-(11-i)^2))
      bands(x-i*d,y-2,1,{"ink","straw","bronze","plum","ink"})
    end
    flutes(x-2,161,16,{"ink","straw","bronze","plum","ink"})
    c:path({{x,164},{x-d,161},{x-5*d,157},{x-9*d,156}},"dusk")
    c:path({{x+d,162},{x,160},{x-3*d,157},{x-8*d,155}},"honey")
    flutes(x-4,174,42,{"ink","umber","sand","dusk","umber","plum","clay","wine","ink"})
    c:fill(x-2,181,1,17,"glow")
    collar(x,173,5,6,false)
    collar(x,208,5,6,false)
  end
  bands(61,154,49,{"shade","sand","clay","oak","shade"})
  bands(54,174,63,{"sand","clay","shade"})
  for _,x in ipairs({63,83,103}) do
    flutes(x,158,17,{"clay","shade"})
    c:fill(x,174,2,2,"oak")
    c:px(x,174,"sand")
  end
end

-- One cable doubles back around the left eye. The warm strands catch
-- short reflections that travel with the load.
local function weight(x,y,paired)
  for _,u in ipairs(paired and {x-3,x+3} or {x}) do
    c:fill(u-1,70,2,y-67,"ink")
    c:fill(u-1,75,1,y-73,"umber")
    for v=y-4,76,-11 do
      c:fill(u-1,v,1,3,"dusk")
    end
  end
  c:grid(x-4,y,{
    "..iiiii..",".iwgggbi.","isaiiigi","igi..ibi",
    "iai..iui",".ibiiiui.","..ibubi..","..igabi.."
  },{i="ink",w="wax",g="gold",a="amber",b="bronze",u="umber",s="sun"})
  c:fill(x-3,y+8,7,28,"ink")
  bands(x-2,y+31,5,{"gold","copper","bronze","plum"})
  c:fill(x-6,y+9,13,22,"ink")
  for i=0,5 do
    local v=y+8+i*4
    local lit=paired and i<4
    c:fill(x-7,v+1,15,3,"ink")
    c:fill(x-6,v,13,4,"ink")
    flutes(x-6,v+1,2,{"copper","gold",lit and "sun" or "wax","honey",
      "gold","amber","amber","copper","bronze","umber","plum","wine","copper"})
    c:fill(x-5,v,10,1,lit and "honey" or "gold")
    c:fill(x-5,v,4,1,lit and "sun" or "wax")
    c:fill(x-4,v+3,7,1,"umber")
    c:px(x+3,v+1,"straw")
  end
  -- Domed end caps narrow to a seven-pixel stud.
  bands(x-4,y+6,9,{"ink","wax","amber"})
  c:fill(x-3,y+7,2,2,"sun")
  c:fill(x+2,y+7,2,2,"bronze")
  c:fill(x-6,y+9,1,2,"umber")
  c:px(x-5,y+9,"wax")
  c:line(x+4,y+9,x+5,y+10,"umber")
  bands(x-5,y+31,11,{"umber","amber","plum","ink"})
  c:fill(x-4,y+32,3,1,"wax")
  c:fill(x-3,y+33,6,1,"bronze")
  c:fill(x-3,y+35,7,1,"ink")
  c:fill(x-2,y+34,5,1,"umber")
  c:fill(x-2,y+34,2,1,"gold")
  for i=0,5 do
    local v=y+8+4*i
    c:px(x-6,v,"ink")
    c:px(x-5,v,"copper")
    c:px(x-6,v+1,"amber")
    c:px(x+5,v,"ink")
    c:px(x+4,v,"bronze")
    c:px(x+4,v+2,"umber")
    c:px(x+5,v+2,"plum")
    c:px(x-5,v+3,"amber")
    c:px(x-4,v+3,"copper")
    c:px(x-2,v+2,i%3==0 and "amber" or "gold")
  end
end

local cx,cy=79,65
local radius=38
local function spoke(x,y,theta)
  local phase=math.atan(y,x)-theta
  local a=theta+round(phase*4/pi)*pi/4
  local u,v=cos(a),sin(a)
  local along=x*u+y*v
  local across=y*u-x*v
  local facing=v-u
  local side=(facing<0 and -across or across)
  local width=3.85 + math.max(0,along-25)*.37 + math.max(0,16-along)*.31
  if math.abs(side)>width then return end
  if math.abs(side)>width-1.05 then return "ink" end
  if along>29 then return side>0 and "copper" or "umber" end
  if math.abs(facing)<.26 and math.abs(side)>width-2.4 then return "copper" end
  if side>width-2.15 then return along>20 and math.abs(facing)>.6 and "wax" or "honey" end
  if side<1.6-width then return "umber" end
  if side<2.5-width then return "copper" end
  if along<14 then return "bronze" end
  if along>23 and along<25 then return "amber" end
  if x+y>7 and side<0 then return "amber" end
  return along<18 and "amber" or "gold"
end

-- Cut the brass rim across the light. The broad bands stay registered
-- with the sky while the narrow fasteners travel with the casting.
local function rim(r,x,y)
  local light=(-.65*x-.76*y)/r
  local flare=light>.82 or math.abs(light-.12)<.085
  if r>37.5 or r<31 then return "ink" end
  if r>36.45 then
    return flare and "sun" or light>.05 and "honey" or light>-.68 and "copper" or "wine"
  elseif r>35.55 then
    return light>.52 and "honey" or light>.24 and "gold" or "amber"
  elseif r>34.7 then
    return light>.45 and "copper" or "bronze"
  elseif r>32.9 then
    return flare and "wax" or light>0 and "honey" or light>-.7 and "gold" or "amber"
  elseif r>31.8 then
    return light<-.48 and "honey" or "copper"
  end
  return "wine"
end

local function wheel(theta)
  -- A slim inner support ring shows through between the arms.
  for y=-39,40 do
    for x=-38,39 do
      local r=math.sqrt(x*x+y*y)
      if r>9 then
        local tone
        if r>=30.1 and r<radius+.48 then
          tone=rim(r,x,y)
        elseif r<30.1 then
          tone=spoke(x,y,theta)
          if not tone and spoke(x-1,y-2,theta) then tone="plum" end
          if not tone and r>27.8 and y<-2 then
            tone=r>29.3 and "plum" or r<28.85 and "ink" or "bronze"
          elseif not tone and r>17.15 and r<20.35 then
            tone=r>19.65 and "ink" or r<18.4 and "plum" or x+y<0 and "bronze" or "dusk"
          end
        elseif (x-1)^2+(y-2)^2<38.4^2 then
          tone=(x-1)^2+(y-2)^2<37.4^2 and "umber" or "ink"
        end
        if tone then c:px(cx+x,cy+y,tone) end
      end
    end
  end
  for i=0,15 do
    local angle=theta+i*pi/8
    local u,v=cos(angle),sin(angle)
    local x,y=cx+round(34*u),cy+round(34*v)
    c:fill(x-1,y,2,2,"umber")
    c:px(x-1,y,"sun")
    c:px(x,y,"amber")
    if i%2==0 then
      bolt(cx+round(27*u),cy+round(27*v),true)
      c:px(cx+round(21*u),cy+round(21*v),"honey")
    end
  end
end


-- One quadrant of a pipe, with concentric skins. The same side of each
-- band continues down the vertical run after the turn.
local function bend(x,y,rx,ry,d,tones,dir)
  local r=#tones//2
  for i=0,rx+r do
    for j=0,ry+r do
      for n=1,#tones+1 do
        local a=rx+r+1.5-n
        local b=ry+r+1.5-n
        if (i/a)^2+(j/b)^2>1 then
          if n>1 then c:px(x+(dir or 1)*i,y+d*j,tones[n-1]) end
          break
        end
      end
    end
  end
end

local function feed()
  -- The back fork enters the dome, the front one feeds the bypass.
  bend(105,92,26,23,-1,{"ink","umber","bronze","copper","amber","straw","bronze","plum","ink"})
  flutes(127,92,13,{"ink","honey","amber","copper","bronze","umber","plum","dusk","ink"})
  c:fill(128,93,1,6,"sun")
  c:path({{121,77},{126,83},{128,89}},"wax")
  c:path({{120,78},{123,81},{126,87}},"gold")

  local brass={"ink","wax","gold","amber","gold","gold","amber","bronze","umber","plum","ink"}
  bands(79,60,25,brass)
  bend(103,91,45,26,-1,brass)
  c:fill(92,61,13,1,"sun")
  c:fill(95,62,7,1,"honey")
  c:fill(91,66,8,1,"honey")
  c:fill(94,68,16,1,"copper")
  c:path({{112,62},{120,63},{125,65}},"wax")
  c:path({{126,65},{131,67},{135,69}},"sun")
  c:path({{133,69},{137,71},{142,76}},"wax")
  c:path({{143,76},{147,81},{149,87}},"honey")
  c:path({{147,81},{149,85},{149,88}},"wax")
  c:path({{140,84},{142,88},{142,91}},"gold")
  c:fill(108,59,5,13,"plum")
  flutes(109,59,11,{"wax","gold","bronze"})
  bolt(110,61,true)
  bolt(110,69,false)
  for _,p in ipairs({{100,65},{119,67},{129,70},{139,76}}) do
    local x,y=table.unpack(p)
    c:fill(x,y,2,2,"bronze")
    c:px(x,y,"sun")
    c:px(x+1,y+1,"umber")
  end
  flutes(143,91,16,{"ink","honey","gold","copper","bronze","umber","ink","plum","dusk","wine","ink"})
  collar(148,88,7,6,true)
  collar(148,103,7,6,false)
  medallion(142,85,5,true)

  -- The exposed return line curls back into the lower right socket.
  local glass={"ink","sky","ice","violet","grape","indigo","ink"}
  bands(151,94,9,glass)
  bend(159,105,8,8,-1,glass)
  flutes(164,105,37,{"ink","indigo","grape","violet","ice","sky","ink"})
  bend(159,142,8,8,1,{"ink","indigo","grape","violet","ice","sky","ink"})
  bands(141,147,19,glass)
  for _,y in ipairs({112,140}) do collar(167,y,5,6,true) end
  c:fill(168,121,1,8,"lilac")
  c:fill(168,134,1,3,"pearl")
  c:fill(151,95,5,1,"pearl")
  c:fill(153,149,7,1,"lilac")
  c:fill(150,90,3,1,"sun")
end

local function bearing()
  -- The central brass nut stays locked to the axle.
  c:circle(cx+1,cy+1,12,"ink",true)
  c:circle(cx,cy,12,"ink",true)
  c:circle(cx,cy,11,"bronze",true)
  c:circle(cx-.5,cy-.5,10.6,"copper",true)
  c:circle(cx-1,cy-1,10.15,"gold",true)
  c:circle(cx-.5,cy-.5,9.5,"wine",true)
  c:circle(cx,cy,9.2,"ink",true)
  c:path({{68,63},{69,60},{74,55},{78,54}},"wax")
  c:line(70,59,74,55,"sun")
  c:path({{83,75},{86,74},{89,71}},"amber")
  c:circle(cx,cy,8,"copper",true)
  c:circle(cx-1,cy-1,7.4,"honey",true)
  c:circle(cx,cy,6.6,"umber",true)
  c:circle(cx,cy,5.5,"copper",true)
  c:circle(cx-1,cy-1,4.7,"gold",true)
  c:circle(cx-2,cy-2,3,"honey",true)
  c:line(75,64,78,61,"wax")
  c:line(76,62,78,61,"sun")
  c:px(77,63,"sun")
  c:line(81,66,82,65,"amber")
  c:line(80,68,82,66,"amber")
  c:line(74,70,78,72,"amber")
end

local function vessel()
  -- A fluted bell encloses the inlet.
  c:fill(112,114,37,45,"ink")
  flutes(113,116,43,{"dusk","plum","ink","azure","deep"})
  flutes(144,116,43,{"deep","azure","plum","bronze","ink"})
  c:ellipse(131,115,15,12,"ink",true)
  c:ellipse(131,115,14,11,"umber",true)
  c:ellipse(129,114,12,10,"amber",true)
  c:ellipse(126,114,8,9,"gold",true)
  c:path({{117,113},{119,109},{124,106},{130,104}},"wax")
  c:path({{121,112},{123,109},{128,105}},"copper")
  c:path({{125,112},{126,109},{129,105}},"sun")
  c:path({{136,112},{135,108},{133,105}},"bronze")
  c:path({{139,112},{138,108},{134,105}},"gold")
  c:path({{144,112},{141,108},{138,106}},"dusk")
  collar(131,98,8,7,true)
  collar(131,110,16,6,true)
  collar(131,114,19,6,true)
  c:fill(117,115,10,1,"sun")
  c:fill(131,115,7,1,"wax")
  c:fill(120,116,2,2,"sun")
  c:fill(139,118,6,1,"bronze")
  -- Two raised knees support the glass over the sump.
  flutes(107,155,19,{"ink","straw","amber","bronze","plum","ink","bronze","ink"})
  collar(110,165,5,6,false)
  collar(110,151,5,6,true)
  collar(131,157,18,8,true)
  collar(131,164,20,6,false)
  flutes(138,154,15,{"ink","honey","amber","copper","wine","plum","dusk","ink"})
  c:fill(137,157,10,1,"ink")
  collar(142,158,6,6,true)
  collar(142,166,7,6,false)
end


-- Liquid sits below a travelling meniscus. A bright current rises in
-- the glass, leaning against the stroke of the counterweights.
local function mana(t)
  local phase=2*pi*t
  local surface={}
  for x=116,145 do
    local u=(x-130)/14
    local y=130+round(1.4*sin(phase)+1.2*sin(2*phase+3*u)-1.5*u*u)
    surface[x]=y
    local edge=math.abs(u)
    local sky=edge>.83 and "azure" or u<-.19 and "sky" or u<.36 and "azure" or "deep"
    c:fill(x,120,1,y-120,sky)
    c:fill(x,120,1,2,"deep")
    c:px(x,122,"azure")
    for v=y,156 do
      local light=math.abs(x-130)*.72 + (156-v)
      local tone=light<4 and "lilac" or light<8 and "iris" or light<11 and "violet"
        or light<15 and "grape" or edge>.82 and "night" or edge>.59 and "indigo"
        or light<24 and "indigo" or "grape"
      c:px(x,v,tone)
    end
    c:px(x,y+1,"violet")
    c:px(x,y,x<=125 and "spark" or x>=140 and "iris" or "lilac")
    if x>=132 and x<=136 then c:px(x,y,"pearl") end
  end
  for i=0,6 do
    local x,y,a=motion.particle(t+i/7,121+(i*7)%18,156,2,-23,i%2==0 and 2 or -2)
    if a>.12 and y>surface[x]+1 then
      if i%3==0 and a>.7 then
        c:fill(x,y,2,2,"violet")
        c:px(x+1,y+1,"lilac")
      end
      c:px(x,y,a>.68 and "spark" or a>.35 and "lilac" or "iris")
    end
  end
  local path={}
  for n=0,21 do
    local x=130+round((.9+n*.24)*sin(phase+n*.36)-1.7*sin(phase*2-n*.2))
    path[n+1]={x,156-n}
  end
  for _,glow in ipairs({{3,"violet",21},{2,"iris",19},{1,"lilac",18}}) do
    for i=1,glow[3] do
      local x,y=table.unpack(path[i])
      local radius=math.min(glow[1],(24-i)//4)
      c:fill(x-radius,y,radius*2+1,1,glow[2])
    end
  end
  c:path(path,"pearl")
  for i=1,12 do
    c:line(path[i][1],path[i][2],path[i+1][1],path[i+1][2],"spark")
  end
  c:line(126,156,134,156,"pearl")
  c:line(129,156,132,156,"spark")
  -- Long unbroken sky reflections describe the glass over the current.
  c:fill(116,121,1,35,"azure")
  c:fill(117,123,1,32,"glass")
  c:fill(118,134,1,19,"violet")
  c:fill(119,123,1,9,"ice")
  c:fill(119,132,1,16,"lilac")
  c:fill(120,124,1,5,"glass")
  c:fill(122,121,1,22,"sky")
  c:fill(122,123,1,12,"ice")
  c:fill(122,125,1,5,"spark")
  c:fill(123,124,1,6,"glass")
  c:fill(122,143,1,8,"lilac")
  c:fill(139,122,1,23,"violet")
  c:fill(139,122,1,10,"sky")
  c:fill(140,126,1,10,"lilac")
  c:fill(140,128,1,4,"ice")
  c:fill(143,123,1,23,"glass")
  c:fill(144,121,1,25,"azure")
  c:fill(145,121,1,25,"deep")
  c:fill(131,121,1,3,"patina")
  c:fill(132,121,1,2,"ice")
  c:fill(118,147,1,6,"lilac")
  c:fill(119,152,1,4,"pearl")
  c:fill(124,155,2,1,"lilac")
end

local function draw(frame,t)
  c=s:cel("structures",frame)
  columns()
  slides()
  jib()
  local drop=round(11*cos(t*2*pi))
  weight(26,110-drop,true)
  weight(46,111+drop,false)
  wheel(t*pi/2-.14)
  feed()
  bearing()
  vessel()
  mana(t)
  bend(147,155,5,5,-1,{"ink","wax","gold","amber","bronze","plum","ink"},-1)
  flutes(139,155,2,{"ink","wax","gold","amber","bronze","plum","ink"})
  c:fill(140,153,1,4,"sun")
  gate()
end

-- Fresh cels keep the space exposed by each rising weight transparent.
for frame=1,24 do draw(frame,motion.phase(frame,24)) end
s:duration(100)
s:tag("Winder",1,24)
return s
