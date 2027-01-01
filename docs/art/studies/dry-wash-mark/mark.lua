-- Dry Wash, Wind notch. Side elevation, 310 x 252. An old copper
-- intake with sun-shaped vanes bolted to a wind-cut sandstone bank.
local palette = {table.unpack((require("palette")))}
local function ramp(name, hexes)
  local colors = {}
  for i,hex in ipairs(hexes) do
    colors[i] = name..i
    palette[#palette+1] = {colors[i],"#"..hex}
  end
  return function(t)
    return colors[math.max(1,math.min(#colors, math.floor(t+.5)))]
  end
end
local stone = ramp("rock", {"663543","873e42","a04c47","bc5f51","d7765a",
                           "e88c66","f6a66f","ffbc79","ffda90"})
local copper = ramp("cup", {"38212b","582d2d","81402c","a6532b","ca7131",
                            "ea9339","ffb74d","ffdc79","fff3bd"})
local oxide = ramp("patina", {"36323b","525051","777560","a5a069","ccc68a"})
local s = px.sprite{w=310,h=252,palette=palette}
local c = s:layer("Wind notch")
local sin,cos,abs,sqrt,floor,pi = math.sin,math.cos,math.abs,math.sqrt,math.floor,math.pi
local function round(x) return floor(x+.5) end

-- Fluted bedding. Each row moves the narrow shoulders of the bank as a
-- group, then breaks them into smaller sunlit facets along fault lines.
local edge = {{0,105,299},{19,93,305},{35,88,306},{47,94,300},
  {68,98,303},{82,104,300},{104,101,292},{115,93,296},{133,88,295},
  {150,74,291},{161,72,296},{182,65,302},{202,48,304},{213,43,302},
  {227,22,307},{239,15,304},{252,2,308}}
local flutes = {{0,21,6},{21,15,4},{36,36,5},{72,24,3},{96,41,4},
                {137,15,4},{152,36,6},{188,43,5},{231,26,6},{257,55,5}}
for i=2,#edge do
  local a,b = edge[i-1],edge[i]
  for y=a[1],b[1]-1 do
    local f=(y-a[1])/(b[1]-a[1])
    local left=a[2]+(b[2]-a[2])*f
    local right=a[3]+(b[3]-a[3])*f
    for x=round(left),round(right) do
      local bed=y+x*.39+4*sin(x*.047+y*.023)+sin(x*.083-y*.12)
      local u=x-left+2*sin(x*.16+y*.083)+6*sin(x*.065+y*.05)
      u=u+3*sin(bed*.092)+.55*sin(bed*.62)
      local t=5
      for _,fl in ipairs(flutes) do
        if u<fl[1]+fl[2] then
          local d=(u-fl[1])/fl[2]
          t=fl[3]+(d<.06 and 2 or d<.24 and 1 or d<.6 and 0 or d<.92 and -1 or -2)
          if abs(d-.38)<.018 then t=t-.8 end
          break
        end
      end
      local seam=(bed+13*sin(.019*bed)+8*sin(.044*bed))%39
      if seam<1 then t=t-1.6 elseif seam<5 then t=t-1
      elseif seam>36 then t=t+1.4 end
      local grit=sin(5.1*floor(bed/2)+3.6*floor(u/5))
      t=t+.28*grit+.29*sin(bed*.31)+.33*sin(u*.62)
      if x-left<2 then t=8.5 elseif right-x<2 then t=2.8 end
      -- Shade under the bell.
      local dist=sqrt(((x-167)*1.08)^2+(y-101)^2)
      if dist<76+4*sin(math.atan(y-101,x-167)*14) then t=t-2.2 end
      c:px(x,y,stone(t))
    end
  end
end

-- The old elbow turns up into a shadowed socket, with patches of
-- verdigris between the raised collars.
for i,r in ipairs({25,22,20,17}) do
  c:ellipse(266,39,r,round(r*.69),stone(({7,4,2,1})[i]),true)
end
local function weather(x,y,t)
  local patch=sin(x*.32+y*.21)+sin(y*.46-x*.22)+sin(x*.62+y*.71)*.4
  if patch>1.1 then return oxide(t*.65) end
  return copper(t+.35*sin(x*.6+y*.29))
end
for j=0,360 do
  local a=j/360*pi/2
  local x,y=202+64*cos(a),39+46*sin(a)
  local radius=13+17*(j/360)^2
  local collar=math.min(abs(j-27),abs(j-119),abs(j-225),abs(j-313))
  if collar<10 then radius=radius+2 end
  for k=-floor(radius*3),floor(radius*3) do
    local d=k/(radius*3)
    local xx,yy=round(x+k/3*cos(a)),round(y+k/3*sin(a))
    local t=4.2-1.7*d+.46*sin(d*10)
    if abs(d+.56)<.12 then t=t+1.8 end
    local col=weather(xx,yy,t)
    if collar<10 then col=copper(t+1.2) end
    if collar<4 then col=copper(t+2.6) end
    if collar>=8 and collar<=11 or abs(d)>.95 then col=copper(1) end
    c:px(xx,yy,col)
  end
end
for x=209,155,-1 do
  local r=30+12*(209-x)/54
  local band=math.min(abs(x-203),abs(x-181))
  if band<3 then r=r+2 end
  for k=-floor(r),floor(r) do
    local d=k/r
    local t=3.5-1.9*d+.42*sin(d*14)
    local xx=x+round(12*sqrt(1-d*d))
    local col=weather(xx,90+k,t)
    if band<3 then col=copper(t+1.2) end
    if band==2 or abs(d)>.94 then col=copper(1) end
    c:px(xx,90+k,col)
  end
end

-- Fourteen individually cupped vanes. The tips sweep clockwise.
local cx,cy=155,90
local function petal(i,shadow)
  local a=i*2*pi/14-.06
  local length=77+2*sin(4*i)
  for y=-84,84 do
    for x=-80,80 do
      local u,v=x/.92*cos(a)+y*sin(a),y*cos(a)-x/.92*sin(a)
      if u>=37 and u<length then
        local p=(u-37)/(length-37)
        v=v-7*p^4+1.6*sin(pi*p)
        local width=8.5*(1-p)+6.8*sin(pi*p)^.82
        local edgeDist=(width-abs(v))
        if edgeDist>=0 then
          local t=5.1+.75*sin(p*4.8)-.66*sin(a)-.5*cos(a)
          t=t+.78*sin(v/width*3.1)*cos(a+1.9)+.85*sin(p*12+i)
          local col=weather(cx+x,cy+y,t+.7)
          if abs(v)<.65 then col=copper(t-1.6)
          elseif edgeDist<1.1 or length-u<1 then col=copper(1.3)
          elseif edgeDist<2.4 then col=copper(7.5-sin(a)-cos(a))
          elseif p<.21 then col=copper(2+p*12) end
          if shadow then
            c:px(cx+x+5,cy+y+6,stone(2))
          else
            c:px(cx+x,cy+y,col)
          end
        end
      end
    end
  end
end
for i=0,13 do petal(i,true) end
for i=0,13 do petal(i,false) end

-- Rolled lip. Successively smaller hoops recede towards the right
-- wall, leaving the throat dark even under the brightest reflection.
for y=-43,43 do
  for x=-40,40 do
    local r=sqrt((x/.91)^2+y*y)
    if r<=43 then
      local t=5.7-.035*(x+y)
      local col=copper(t)
      if r>41.8 or (r<38.3 and r>36.9) then col=copper(1)
      elseif r>40.7 then col=copper(t+1.6)
      elseif r<37 then
        local z=math.max(0,37-r)
        local glow=math.max(0,(y-6)*.035)
        local depth=37-(37-r*r/37)/(1.01-x/.91/37)
        local ring=depth%11
        t=2.65+.026*y-.033*x-.035*z+glow
        if ring<1.65 or abs(y-.09*x-2)<.8 then t=t-1.1
        elseif ring<2.8 then t=t+.6 end
        col=copper(t)
        if y>11 and ring>3 and ring<8 and x<0 then col=oxide(t-.8) end
      end
      c:px(cx+x,cy+y,col)
    end
  end
end
for j=0,19 do
  local a=j*pi/10
  local x,y=cx+round(36.4*cos(a)),cy+round(40*sin(a))
  c:circle(x,y,1,copper(2),true)
  c:px(x,y-1,copper(9))
end
return s
