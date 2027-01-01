-- Keelward. A catch lever and liquid lift regulator, 100 × 112 in elevation.
-- The red grip turns about the gauge. The glass elbow meets the cradle.
-- Visual target: keelward-v1
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#33223b"}, {"wine","#623344"}, {"oxide","#914338"},
  {"bronze","#b85b37"}, {"copper","#ce6a35"}, {"amber","#e99842"},
  {"gold","#ffba54"}, {"straw","#ffde8a"}, {"sun","#fffcdf"},
  {"steel","#544458"},
  {"red0","#71132a"}, {"red1","#b60e25"}, {"red2","#ed1622"},
  {"red3","#ff5231"}, {"red4","#ffb175"},
  {"enamel","#f8e6ba"}, {"patina","#228174"}, {"mist","#99fff1"},
  {"tint","#958aca98"}, {"shine","#fff8ffc4"}, {"haze","#e7dcffdc"},
  {"glass","#dedbfbaa"}, {"frost","#e7f2ffce"}, {"sky","#95a4d6"},
  {"lead","#514571"}, {"ice","#f1fbff"}, {"pearl","#ddd9ff"},
  {"violet0","#311457"}, {"violet1","#4a1b85"}, {"violet2","#6722aa"},
  {"violet3","#892ed5"}, {"violet4","#ae4afd"}, {"violet5","#dc91ff"},
  {"violet6","#f7d8ff"},
}) do palette[#palette+1] = colour end

local s = px.sprite{w=100, h=112, palette=palette}
local abs, sin, cos, max, min = math.abs, math.sin, math.cos, math.max, math.min
local function round(v) return math.floor(v+.5) end
local function rows(c,x,y,w,...)
  for n,tone in ipairs({...}) do c:fill(x,y+n-1,w,1,tone) end
end
local mat = require("arcane.materials")
local brass = {"wine","oxide","copper","amber","straw","sun"}

-- Turned brass. Keep reflections in register across the stacked rings,
-- with a second, cooler bounce on the side facing the inlet.
local function ring(c,x,y,r,h)
  c:fill(x-r,y,2*r+1,h,"ink")
  for i=1-r,r-1 do
    local u = i/r
    local col = "amber"
    if u<-.91 then col="gold"
    elseif u<-.69 then col="bronze"
    elseif u<-.42 then col="amber"
    elseif u<-.26 then col="gold"
    elseif u<-.11 then col="straw"
    elseif u<.1 then col="gold"
    elseif u>.89 then col="copper"
    elseif u>.68 then col="wine"
    elseif u>.43 then col="oxide"
    elseif u>.20 then col="copper" end
    c:fill(x+i,y+1,1,h-2,col)
    c:px(x+i,y+1,u>.51 and "gold" or u>-.44 and u<-.1 and "sun" or "straw")
    c:px(x+i,y+h-2,u>.54 and "wine" or u>-.38 and u<.08 and "amber" or "oxide")
  end
  c:px(x-r+1,y+1,"sun")
  if h>=6 then
    c:fill(x-r+1,y+2,1,h-4,"straw")
    c:fill(x-r//4,y+2,1,h-5,"sun")
    c:px(x+r-2,y+2,"amber")
  end
end

local function foot(c,x,y,r)
  ring(c,x,y,r,8)
  for _,u in ipairs({x-r+2,x+r-4}) do
    c:fill(u,y+1,3,6,"wine")
    rows(c,u,y+1,2,"straw","amber","copper","copper","bronze","oxide")
    mat.rivet(c,u+1,y+3,brass,u<x)
  end
  for _,offset in ipairs({-10,0,9}) do
    mat.rivet(c,x+offset,y+3,brass,true)
    c:px(x+offset+1,y+5,offset>3 and "copper" or "gold")
  end
end

local function cap(c)
  -- A shallow copper dome under the two compression nuts.
  for i,r in ipairs({5,8,10,12,13,14,15,15,16,16}) do
    local y = 31+i
    c:fill(72-r,y,2*r+1,1,"ink")
    c:fill(73-r,y,2*r-1,1,"oxide")
    c:fill(73-r,y,r+3,1,"amber")
    c:fill(73-r,y,1,1,"straw")
    c:fill(74-r,y,r//2,1,"copper")
    c:fill(72-r//2,y,r//2,1,"gold")
    c:fill(75,y,r//2-1,1,"copper")
    c:px(71+r,y,"bronze")
  end
  c:path({{57,40},{59,37},{62,34},{66,32}},"sun")
  c:path({{60,40},{62,37},{66,34},{68,33}},"oxide")
  c:path({{61,40},{63,37},{67,34},{69,33}},"straw")
  c:path({{62,40},{64,37},{68,34}},"sun")
  c:fill(66,36,3,2,"straw")
  c:fill(66,36,2,1,"sun")
  c:fill(71,33,1,8,"copper")
  c:fill(72,34,1,7,"straw")
  c:fill(72,35,1,3,"sun")
  c:path({{75,33},{79,35},{82,38},{83,40}},"wine")
  c:path({{76,33},{80,35},{83,38},{84,40}},"amber")
  c:path({{81,34},{85,37},{86,39}},"gold")
  c:fill(65,40,5,1,"amber")
  c:line(64,39,68,35,"straw")
  c:line(65,38,67,36,"sun")
  c:line(73,35,74,37,"gold")
  c:px(74,38,"sun")
  c:line(77,38,78,40,"amber")
  c:fill(75,40,6,1,"bronze")
  ring(c,72,24,7,6)
  ring(c,72,29,6,5)
  ring(c,72,41,19,6)
end

local function casing(c)
  -- The outer tie rods stand clear of the glass.
  for _,x in ipairs({55,89}) do
    c:fill(x-1,45,3,52,"ink")
    c:fill(x,45,1,52,x<72 and "gold" or "copper")
    c:fill(x,53,1,8,x<72 and "straw" or "amber")
  end
  for _,x in ipairs({55,63,72,81,89}) do
    c:grid(x-2,46,{"iwgwi","igaci",".igi.",".iii."},
        {i="ink",w="wine",g="straw",a="amber",c="copper"})
    c:grid(x-2,92,{".iii.",".igi.","igaci","icrwi"},
        {i="ink",w="wine",g="straw",a="amber",c="copper",r="oxide"})
  end
  cap(c)
  ring(c,72,95,19,6)
  for _,x in ipairs({55,63,72,81,88}) do
    mat.rivet(c,x,43,brass,x<82)
    mat.rivet(c,x,97,brass,x<82)
  end
  ring(c,72,100,17,5)
  foot(c,72,104,22)
end

-- Sweep the glass section through a quarter turn. The first column
-- of glass touches the edge of the socket at screen column 533.
local function pipe(c,front,phase,frame)
  local tube = {"lead","pearl","sky","violet1","violet3","violet5",
                "glass","frost","pearl","sky","ice","pearl","lead"}
  local flood = {"violet1","violet2","violet3","violet1","violet2","violet3","violet5"}
  for y=5,25 do
    for x=53,78 do
      local u,v = max(0,x-61),max(0,22-y)
      local d = round(math.sqrt(u*u+v*v))-11
      if abs(d)<=6 then
        local t = 3 + 11*math.atan(v,u) + max(0,61-x) - max(0,y-22)
        local tone = tube[7+d]
        local edge = front-t-abs(d)*.5
        if abs(d)<=3 and edge>=0 then
          tone=flood[4+d]
          if edge<1.6 then tone="violet6"
          elseif edge<4 or d==-1 and edge>9 and edge<14 then tone="violet4" end
        elseif d==-1 and abs(t-(phase*6)%38)<2 then tone="ice" end
        if d==5 and t>11 and t<18 then tone="ice" end
        if d==3 and t>20 and t<25 then tone="ice" end
        if d==-4 and t>1 and t<9 then tone="ice" end
        if frame==28 and x<=55 and d>=1 and d<=3 then tone="violet6" end
        c:px(x,y,tone)
      end
    end
  end
end

-- Meniscus height at each station along the glass. The rising column
-- draws down the pool at the sides and leaves a low wave on its return.
local function vessel(c,phase,head,frame)
  local level = {}
  local charge = min(1,head/16)
  for x=58,86 do
    local u = x-72
    local bend = u + charge*.6*sin(phase*3)
    local wave = .83*sin(phase+u*.19) + .28*sin(phase*2-u*.45)
    local shoulder = max(0,abs(bend)-2.5)/2.8
    local crown = .45*charge*max(0,abs(bend)-1)^1.6
    local lift = max(0,head-crown)/(1+shoulder^2)
    level[x] = 74+round(2*charge+wave-2*(u/14)^6-lift)
  end

  c:fill(57,44,31,55,"lead")
  for x=58,86 do
    local u,a = x-72,abs(x-72)
    local glass = "glass"
    if a==14 then glass="sky"
    elseif a>11 then glass="tint"
    elseif u>=-7 and u<=-2 or u>=7 and u<=8 then glass="frost" end
    c:fill(x,46,1,49,glass)
    local lip = max(level[x-1] or 0,level[x+1] or 0,level[x])
    for y=max(46,level[x]),94 do
      local depth = y-level[x]
      local col = "violet2"
      if a>=13 then col="violet0"
      elseif u< -7 or u>9 then col="violet1"
      elseif u<=-2 then col="violet3"
      elseif u>1 and u<=6 then col="violet1" end
      if depth<5 and a<12 then col="violet3" end
      if y<76 and head>5 and a<5 then
        local crest = (y+frame*4)%19
        if crest<=3 then col="violet4"
        elseif crest<=6 or u<0 then col="violet3" end
        if u==-2 then col="violet5" end
      end
      if y<lip+1 then col="violet4" end
      if depth<=1 then col="violet5" end
      if depth==0 then col="violet6" end
      if y>=92 and a>3 then col="violet1" end
      if y>=94 or y>=93 and a>=10 then col="violet0" end
      c:px(x,y,col)
    end
  end
  -- Small bubbles escape up the stream while a slower bead rises in the pool.
  local function bead(x,y,big)
    if y<=level[x]+1 or y>93 then return end
    if big then
      c:grid(x-1,y-1,{".ab.","acb",".bb"},{a="violet6",b="violet4",c="violet2"})
    else
      c:px(x,y,"violet5")
      c:px(x,y+1,"violet3")
    end
  end
  if frame<20 then
    bead(76+round(sin(phase*2)),97-round(frame*1.42),frame>4)
    bead(74,103-round(frame*1.5),false)
  elseif frame>=23 then
    local dt = frame-23
    bead(71,95-6*dt,true)
    bead(73,116-6*dt,false)
    bead(77,106-2*dt,true)
    bead(62,95-2*dt,false)
  end

  -- Broken, vertical reflections on the near wall, tinted where the
  -- liquid lies behind them. The dark edge beneath the upper band is fixed.
  for y=47,94 do
    c:px(59,y,y<level[59] and "pearl" or "violet4")
    c:px(63,y,y<level[63] and "tint" or "violet0")
    c:px(66,y,y<level[66] and "ice" or "violet4")
    c:px(67,y,y<level[67] and "shine" or "violet5")
    c:px(81,y,y<level[81] and "sky" or "violet0")
    c:px(85,y,y<level[85] and "pearl" or "violet4")
  end
  if head<5 then
    c:poly({{67,61},{72,52},{75,52},{69,61}},"haze")
    c:line(72,59,76,53,"haze")
  end
  c:fill(66,51,2,7,"ice")
  c:fill(68,52,1,4,"ice")
  c:fill(59,51,1,10,"ice")
  c:fill(59,63,1,3,"ice")
  c:fill(80,54,1,9,"pearl")
  c:fill(85,65,1,5,"ice")
  c:fill(67,77,1,6,"violet6")
  c:fill(67,90,1,3,"violet6")
  c:fill(85,80,1,7,"violet5")
  for x=58,86 do
    if level[x]>=48 then c:px(x,47,"tint") end
  end
  if head<4 then
    local x = 72+round(3*sin(phase))
    c:fill(x,level[x],3,1,"ice")
    if frame>=6 and frame<=9 then
      c:px(x+1,level[x]-1,"ice")
      if frame==7 or frame==8 then
        c:line(x+1,level[x]-2,x+1,level[x]+1,"ice")
        c:fill(x-1,level[x],5,1,"ice")
      end
    end
  end
  casing(c)
end

-- Local axes of the moving rod, measured from the fixed spindle.
local function lever(c,degrees,phase)
  local a = math.rad(degrees)
  local ca,sa = cos(a),sin(a)
  local metal = {"ink","straw","gold","amber","copper","oxide","ink"}
  local grip = {"ink","red2","red4","red3","red2","red2","red1","red0","ink"}
  local band = {"ink","gold","sun","straw","gold","amber","copper","oxide","ink"}
  local gleam = 30 + round(8*cos(phase))
  for y=53,97 do
    for x=8,53 do
      local u = round((x-29)*ca+(y-97)*sa)
      local v = round((x-29)*sa-(y-97)*ca)
      local col
      if v>=7 and v<=18 then col=metal[u+4]
      elseif v>=19 and v<=42 and abs(u)<=4 then
        if v==19 or v==22 or v==39 then col="ink"
        elseif v==42 then col=abs(u)<4 and "ink"
        elseif v<22 or v>39 then
          col=band[u+5]
          if v==41 and u>=-3 and u<=1 then col="straw" end
          if v==41 and abs(u)==4 then col="ink" end
        else
          col=grip[u+5]
          if u==-2 and abs(v-gleam)<=1 then col="sun" end
          if u==-2 and v<25 then col="red3" end
        end
      end
      if col then c:px(x,y,col) end
    end
  end
end

local function gauge(c,needle,locked)
  -- A cast foot braces the outer rim of the dial. The little window in
  -- dial shows the sliding pawl when the test reaches the socket.
  c:poly({{12,105},{16,99},{18,93},{40,93},{42,99},{46,105}},"ink")
  for _,x in ipairs({14,39}) do
    c:fill(x+1,102,4,3,"wine")
    c:fill(x+2,100,2,3,"copper")
    c:px(x+1,102,"amber")
    c:px(x+2,101,"straw")
  end
  c:circle(29,97,13,"ink",true)
  c:circle(29,97,12,"oxide",true)
  c:circle(28,96,11,"gold",true)
  c:circle(29,97,10,"wine",true)
  c:circle(29,97,9,"ink",true)
  c:path({{17,98},{17,94},{19,90},{22,87},{26,85},{32,85}},"straw")
  c:path({{19,90},{22,87},{24,86}},"sun")
  c:path({{18,96},{18,94},{20,91},{23,88},{26,87}},"amber")
  c:path({{35,88},{38,91},{40,95},{40,99},{39,102}},"amber")
  c:line(18,98,19,102,"copper")
  c:line(38,93,39,96,"gold")

  -- Porcelain, with the working pressure marked in green on the rim.
  c:circle(29,97,8,"enamel",true)
  c:circle(29,98,7,"sun",true)
  for angle=-90,90,15 do
    if angle<=0 or angle>60 then
      local a = math.rad(angle)
      local r = angle%30==0 and 6.5 or 7.5
      c:line(29+8*sin(a),97-8*cos(a),29+r*sin(a),97-r*cos(a),"steel")
    end
  end
  c:grid(31,89,{"aa...","abba.","bbbbb","..bbb","...bb"},
         {a="patina",b=locked and "rune" or "patina"})
  c:fill(25,100,9,4,"ink")
  c:fill(26,101,7,2,locked and "rune" or "oxide")
  c:fill(27,101,5,1,locked and "mist" or "amber")
  if locked then
    c:fill(26,102,7,1,"mist")
    c:line(35,87,38,90,"rune_l")
    c:line(39,91,40,94,"rune")
  end
  local a = math.rad(needle)
  c:line(29-3*sin(a),97+3*cos(a),29+7*sin(a),97-7*cos(a),"outline")
  c:circle(29,97,2,"ink",true)
  c:circle(29,97,1,"copper",true)
  c:line(28,97,29,96,"straw")
  c:px(29,97,"gold")
  c:px(29,96,"sun")
  foot(c,29,104,19)
end

-- Zero-based frames. One idle loop, then a single catch test.
-- Swing past the stop and settle upright with Iven's raised hand.
-- Degrees at the lever and dial, then pixel travel in the tank and elbow.
local throw = {24,26,20,6,-7,-10,-4,2,0,0,0,0,0,0,-1,3,14,23,25,24}
local sweep = {-58,-58,-58,-56,-46,-26,-9,7,38,28,33,32,32,31,22,6,-18,-45,-61,-58}
local lift = {0,0,0,2,8,21,36,39,39,39,39,39,39,39,36,30,18,6,1,0}
local fill = {0,0,0,0,0,0,7,18,30,34,38,41,43,38,28,14,4,0,0,0}
for i=0,39 do
  local c = s:cel("structures",i+1)
  local key = i-19
  local phase = math.pi*(i%20)/10
  pipe(c,fill[key] or 0,phase,i)
  rows(c,35,97,23,"ink","straw","amber","oxide","ink")
  for _,x in ipairs({42,49}) do
    c:fill(x,96,4,7,"ink")
    rows(c,x+1,97,2,"straw","gold","copper","wine","bronze")
    c:px(x+1,98,"sun")
  end
  vessel(c,phase,lift[key] or 0,i)
  lever(c,throw[key] or 24,phase)
  gauge(c,sweep[key] or -58,i>=28 and i<=34)
  s:duration(i+1,100)
end
s:tag("Regulator",1,40)
return s
