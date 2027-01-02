-- Veyra. The city over the falls in summer, one 1664 × 360 elevation.
-- Visual target: veyra-v3
-- The nearest buildings here are still across the gorge from the Traveller.
local palette = {table.unpack((require("palette")))}
local floor,min,max,sqrt,sin,abs = math.floor,math.min,math.max,math.sqrt,math.sin,math.abs
local function round(n) return floor(n+.5) end
local function tint(t,n) return t[max(1,min(#t,round(n)))] end

-- All materials take the same blue air. Work in a few broad planes of depth,
-- then push the lower wards back again where they disappear into spray.
local haze = {}
local function ramp(name,shades)
  local colors = {}
  for i,hex in ipairs(shades) do
    local k = name .. i
    colors[i] = k
    local r,g,b = tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5,6),16)
    haze[k] = {}
    for z=0,9 do
      local function mix(v,air) return round(v+(air-v)*z*.10) end
      local ink = z==0 and k or k.."air"..z
      local tone = string.format("#%02x%02x%02x",mix(r,195),mix(g,233),mix(b,255))
      palette[#palette+1] = {ink,tone}
      haze[k][z] = ink
    end
  end
  return colors
end
local rock = ramp("schist",{
  "21446d","235680","286791","327ca0","428cb3","58a6c5","76b9d1","94d3dc",
})
local grass = ramp("citron",{
  "16526c","13686d","36875d","77af41","b1dc35","e5f346","fff98d",
})
local stone = ramp("marble",{
  "344d79","516b99","7484a9","a5aac4","c2c3cf","eedac6","fff1d2","fffde7",
})
local tile = ramp("coral",{"993454","cb413d","f57043","ff9661","ffbf72"})
local dome = ramp("enamel",{"1d4278","155592","1573a0","2098bd","67c6de"})
local gold = ramp("gilt",{"af6558","db883d","ffbd42","ffe271","fffbaf"})
local fall = ramp("river",{
  "197fb5","1195c9","10afdc","39c7e9","62d9f4","8eedfa","aff5fe","dbfeff","fffffc",
})
local foam = ramp("froth",{
  "66b6e4","7cc7f0","92d4f7","a8e0fd","c0edff","d8f6ff","effdff","fffefa",
})
local mist = ramp("mist",{
  "91caf5","a7d9fa","b3e1ff","bfe8ff","ccefff","dbf5ff","eafaff","f6fffe",
})
local W,H = 1664,360
local sprite = px.sprite{w=W,h=H,palette=palette}
local c = sprite:layer("Veyra")
local function dot(x,y,k) c:px(x,y,k) end
local function box(x,y,w,h,k) c:fill(x,y,w,h,k) end
local function line(x,y,r,b,k) c:line(x,y,r,b,k) end
local function oval(x,y,w,h,k)
  if w>0 and h>0 then c:ellipse(x,y,w,h,k,true)
  else dot(x,y,k) end
end

-- Small local sequences keep a change to one grove from moving another.
local function dice(x,y)
  local seed = (x*47137+y*173+5911)%2147483647
  return function(n)
    seed = seed*48271%2147483647
    return seed%n
  end
end

-- Shelf profiles. The rock breaks into tall flakes with short cuts across
-- them, dark undercuts beneath the turf and light on the left edges.
local function cliff(knots,bed,light)
  for i=1,#knots-2,2 do
    local x,y,r,b = table.unpack(knots,i,i+3)
    for u=x,r-1 do
      local edge = round(y+(b-y)*(u-x)/(r-x))
      local nick = round(.87*sin(u*.73)+.65*sin(u*1.41)+.62*sin(u*.335))
      local start = edge+nick
      for v=start,bed do
        local a = u+.16*v+1.6*sin(.071*u+.083*v)+.72*sin(.19*v-.17*u)
        local k = sin(.23*a)+.75*sin(.49*a)+.32*sin(a*1.03)
        local ledge = .75*sin(.55*v-.7*a)+.55*sin(.19*v-.33*u)
        local wash = (v-start)/(bed-start+1)
        local shade = light+k+1.14*sin(.104*a)+.43*ledge
        if k>.6 and ledge>.42 then shade=shade+.9 end
        if k<-.3 and ledge<-.65 then shade=shade-1 end
        if v<start+4+nick then shade=shade-1.6 end
        if wash>.35 then shade=shade+4*(wash-.35) end
        dot(u,v,tint(rock,shade))
      end
      if abs(b-y)<r-x then
        local lip = round(2+.85*sin(u*.55)+sin(u*.22)+.73*sin(1.48*u))
        local g = start-1
        box(u,g,1,lip+2,grass[2])
        box(u,g,1,lip,tint(grass,4.1+.85*sin(.41*u)))
        dot(u,g,tint(grass,5.8+sin(u*.28)+.7*sin(u*.7)))
        if lip>2 then
          box(u,g+lip,1,1+u%3,grass[3])
          if u%3==0 then box(u,g+lip+1,1,2,grass[5]) end
        end
      end
    end
  end
end

-- A tufted canopy catches light at the top. Trails of leaves carry green
-- over the masonry and break the continuous horizontal line of a ledge.
local function grove(a,b,y,h)
  local dice = dice(a,y)
  local x=a
  while x<=b do
    local r = 2+dice(h//2+1)
    local v = y-dice(h//2+1)
    oval(x,v,r+1,r,grass[1])
    oval(x-1,v-1,r,r-1,grass[2])
    for i=1,r+2 do
      local dx = dice(2*r+1)-r
      local dy = round(sqrt(r*r-dx*dx))
      local q = 1+dice(2)
      local m,n = x+dx,v-dy+dice(3)
      local z = dx>0 and 2 or 3
      oval(m,n,q,q,grass[z])
      box(m-1,n-q,2,1,grass[z+2])
      dot(m-1,n-q+1,grass[z+1])
      if dx<=0 then
        dot(m,n-q,grass[6+dice(2)])
        box(m-1,n-q+1,2,1,grass[5])
      end
      if i==1 and h>5 then
        local endy = v+r+dice(7)
        line(m,v,m,endy,grass[2])
        for j=v+1,endy,2 do box(m-dice(2),j,2,1,grass[3+dice(3)]) end
      end
    end
    x=x+r+dice(3)
  end
end

local function cypress(x,y,h)
  local dice = dice(x,y)
  local r = max(1,h//9)
  for v=0,h-1 do
    local w = min(r,round(.19*v),round(.5*(h-v)))
    local a = x-w
    box(a,y-h+v,2*w+1,1,grass[1])
    box(a,y-h+v,w+1,1,grass[2+dice(2)])
    if v<h*.75 then dot(a,y-h+v,grass[4+dice(2)]) end
    if v>3 and dice(4)==0 then dot(x+w+1,y-h+v,grass[2]) end
  end
end

local function pennant(x,y,n)
  line(x,y-n,x,y,gold[3])
  dot(x,y-n-1,gold[5])
  for i=1,n+1 do
    local v = y-n+round(.6+.65*sin(i*.94-2))
    box(x+i,v,1,n>5 and i<n-2 and 3 or 2,i%5>2 and tile[2] or tile[3])
    dot(x+i,v,i%5>1 and gold[3] or gold[5])
  end
end

-- Ceramic cupolas and hipped red eaves. Faces are drawn in elevation,
-- with a sunlit rim and a narrow blue shadow on the masonry beneath.
local function cap(x,y,w,kind)
  local mid = x+w//2
  local r = w//2
  local h = kind=="spire" and r+3 or max(2,round(r*.58))
  if kind=="blue" or kind=="copper" then
    local t = kind=="blue" and dome or tile
    h = max(3,round(.85*r))
    for j=0,h do
      local q = round(r*sqrt(1-(1-j/h)^2))
      local v = y-h+j
      box(mid-q,v,2*q+1,1,t[1])
      box(mid-q,v,round(1.55*q)+1,1,t[2])
      box(mid-q,v,q+1,1,t[3])
      box(mid-q,v,q//2+1,1,t[4])
      if q>1 then dot(mid-q+1,v,t[5]) end
      dot(mid,v,gold[3])
      if q>3 then
        dot(mid+round(.66*q),v,gold[2])
        dot(mid-round(.66*q),v,gold[4])
      end
    end
    box(x-1,y,w+2,1,gold[4])
    line(mid,y-h-3,mid,y-h,gold[3])
    dot(mid,y-h-3,gold[5])
  else
    local flat = kind=="spire" and 0 or w//5
    for j=0,h do
      local q = flat+round((w//2+1-flat)*j/h)
      local v = y-h+j
      box(mid-q,v,2*q+1,1,tile[1])
      box(mid-q,v,round(1.45*q)+1,1,tile[2])
      box(mid-q,v,q+1,1,tile[3])
      box(mid-q,v,q//2+1,1,tile[4])
      dot(mid-q,v,tile[5])
      if q>4 then dot(mid+1,v,tile[4]) end
    end
    box(mid-flat,y-h,2*flat+1,1,tile[5])
    if kind=="spire" then
      box(mid,y-h-3,1,4,gold[3])
      dot(mid,y-h-3,gold[5])
    end
  end
end

local function house(x,y,w,h,kind)
  local v = y-h
  local dice = dice(x,v)
  box(x,v,w,h,stone[3])
  box(x,v,w-w//4-1,h,stone[6+dice(2)])
  box(x,v,max(1,w//4),h,stone[8])
  box(x+w-1,v,1,h,stone[2])
  local big = w>10 and h>=10
  local win = big and 2 or 1
  local stories = max(1,h//(big and 7 or 5))
  local gap = h//stories
  for level=0,stories-1 do
    local base = v+round(level*h/stories)
    if level>0 then
      box(x-1,base,w+2,1,stone[4])
      box(x-1,base-1,w-w//5,1,stone[8])
    end
    local l = x+1
    for u=l,x+w-win-1,win+2 do
      local j = base+(level==0 and 2 or 1)
      local n = min(big and 4 or 3,gap-2)
      box(u,j,win,n,stone[1+dice(2)])
      if n>2 then dot(u,j,stone[3]) end
      if win==2 then dot(u+1,j+n-1,stone[4]) end
      if u<x+w//2 and n>2 then box(u,j+n,win,1,stone[8]) end
    end
  end
  if kind==nil and w>=9 and h>=6 and dice(4)==0 then
    -- A row of canvas shades under the high windows.
    local u = x+w//2-3
    box(u,y-3,6,2,stone[3])
    box(u,y-3,6,1,tile[3])
    box(u+1,y-3,2,1,stone[7])
    dot(u+4,y-3,stone[7])
  end
  if kind=="spire" and h>12 then
    box(x-1,v+6,w+2,2,stone[4])
    box(x-1,v+6,w,1,stone[8])
    box(x,v+2,1,4,stone[7])
  end
  box(x-1,v,w+2,1,stone[2])
  box(x-1,v+1,w,1,stone[5])
  cap(x,v-1,w,kind)
end

local function street(x,r,y,scale)
  local dice = dice(x,r+y)
  local u=x
  while u<r-4 do
    local w = min(r-u,scale+dice(scale))
    local h = scale-1+dice(scale//2+2)
    if dice(5)==0 then cypress(u-1,y,h+4+dice(5)) end
    local kind = dice(9)
    house(u,y,w,h,kind==1 and "blue" or kind==2 and "copper" or nil)
    u=u+w+dice(3)
  end
  box(x-1,y,r-x+2,2,stone[3])
  box(x-1,y,r-x+2,1,stone[7])
  for i=x,r,6 do dot(i,y+1,stone[5]) end
end

-- One bay at a time lets the water cut a wider opening between districts.
-- A shadowed soffit follows the inner curve and grows into the far pier.
local function arches(y,foot,scale,...)
  local spans = {...}
  local first,last = spans[1],spans[#spans]
  local rise = scale+2
  local dice = dice(first,last)
  for i=1,#spans-1 do
    local x,r = spans[i],spans[i+1]
    local mid = (x+r)/2
    local radius = mid-x-scale+.5
    local height = min(24,round(radius*.92))
    for u=x+scale,r-scale do
      local t = (u-mid)/radius
      local v = y+rise+round(height*(1-sqrt(1-t*t)))
      local thick = abs(t)>.84 and scale+1 or scale
      box(u,y,1,v-y+thick+2,stone[1])
      box(u,y,1,v-y+thick,stone[t>0 and 4 or 2])
      box(u,y,1,v-y,stone[t>0 and 6 or 5])
      if v-y>5 and dice(3)==0 then dot(u,v-3,stone[4]) end
      box(u,v-thick,1,thick,stone[t<.1 and 6 or 7])
      if u%4==0 then dot(u,v-1,stone[4]) end
      if t>.7 then dot(u,v+1,stone[5]) end
    end
    local key = round(mid)
    box(key-1,y+1,3,rise,stone[5])
    box(key-1,y+1,2,rise,stone[8])
    dot(key,y+rise+1,stone[4])
  end
  for i,u in ipairs(spans) do
    local x,w = u-scale,2*scale+1
    box(x,y,w,foot-y,stone[1])
    box(x,y,w-1,foot-y,stone[3])
    box(x,y,w-2,foot-y,stone[5])
    box(x,y,scale-1,foot-y,stone[7])
    for v=y+6,foot-1,6 do
      box(x,v,scale+dice(2),1,stone[4])
      if dice(5)==0 then box(x,v+1,1,3,stone[6]) end
    end
    box(x-1,y+rise+3,w+2,2,stone[2])
    box(x-1,y+rise+3,w,1,stone[7])
    box(x-1,y,w+2,2,stone[3])
    box(x,y+2,scale,4,stone[6])
    if scale>1 then
      box(u-1,y+2,2,3,dome[2])
      dot(u,y+3,gold[4])
    end
    local flag = (i==2 or i==#spans-1) and scale>=3
    if flag then pennant(u,y-3,6) end
  end
  box(first-2,y,last-first+5,1,stone[3])
  box(first-2,y-1,last-first+5,1,stone[8])
  for x=first,last,4 do
    box(x,y-3,2,2,stone[4])
    dot(x,y-3,stone[7])
    if x%3==0 then dot(x,y-4,gold[3]) end
  end
  if scale>1 then box(first,y-3,last-first+1,1,stone[7]) end
end

-- Froth rolls up in banks. Give each billow a hooked bright crown, a
-- cast shadow under the next puff and a few bright tips clear of it.
local function breaker(x,y,r,z)
  local d = dice(x,y)
  oval(x,y,r,max(1,r*2//3),tint(foam,z))
  for j=0,4 do
    local a = x-r+j*r//2
    local h = max(1,r//3+d(r//4+1))
    local v = y-round((.3+.34*sin(j*.8))*r)+d(3)
    oval(a,v,h,h,tint(foam,z+1))
    oval(a-1,v-1,h-1,h-1,tint(foam,z+2))
    local h2 = max(1,h//2)
    oval(a-h2,v-h2,h2,h2,tint(foam,z+3))
    if d(3)==0 then box(a-h,v-h-1,2,1,tint(foam,z+4)) end
  end
end
local function spray(x,r,y,h,z)
  local d = dice(x,r+y)
  local u=x
  while u<r do
    local q = h//2+d(1+h//2)
    local v = y+round(.31*h*sin(.23*u)+.31*h*sin(.094*u))+d(3)-1
    breaker(u,v,q,z+d(2))
    if d(3)>0 then
      breaker(u-1,v-q+1,max(2,q//2),z+1)
      if d(2)==0 then dot(u+3,v-q-4,foam[8]) end
    end
    u=u+q
  end
end

-- Falling water. Streams bend around the lip and fan apart. A handful
-- travel clear of the main body, breaking up as they accelerate.
local function cascade(x,r,y,bed,drift)
  local d = dice(x,y)
  local width,h = r-x+1,bed-y
  local bend = max(3,min(13,width//4))
  local function crest(t)
    return round((.55-t)*drift+.4*sin(6*t)+.64*sin(12*t))
  end
  local function at(u,j)
    local curve = sqrt(min(j,bend)/bend)
    return u+round((drift+bend*.54*((u-x)/width-.5))*curve)
  end
  for j=0,h do
    local a,b = at(x,j),at(r,j)
    for u=a,b do
      local t = (u-a)/(b-a)
      local k = x+t*width+.42*sin(.36*j+u)+.25*sin(.14*j)
      local fold = .89*sin(k*.74)+.8*sin(k*.31)+.49*sin(k*1.56)
      local tone = 3.78+fold+.46*sin(.17*j+k)+.46*sin(.12*j-k)
      local lip = j/bend
      if lip<1 then tone=tone+5.25*(1-lip)^2 end
      if j>.38*h then tone=tone+5.4*(j/h-.38) end
      if t>.87 then tone=tone-.75 end
      local top = y+crest(t)
      dot(u,top+j,tint(fall,tone))
      if j<bend then dot(u,top+j+1,tint(fall,tone-.3)) end
    end
  end
  for off=-2,width+2 do
    local u=x+off
    local out = u<x or u>r
    if (out and (off==-2 or off==width+2)) or d(4)==0 then
      local top = y+crest(off/width)+d(2)
      local tail = min(h,2+d(bend*2+2))
      local a = max(x,min(r,u))
      local v = top
      for j=0,tail do
        local b = at(u,j)
        if j<tail//2 or not out or d(4)>0 then
          line(a,v,b,top+j,tint(fall,9.5-j*3/(tail+1)))
        end
        a,v=b,top+j
      end
      local start = tail+d(8)
      while start<h-3 do
        local len = min(h-start,1+d(max(3,h//6)))
        local p = at(u,start)
        box(p,y+start,1,len,fall[5+d(4)])
        if len>2 then dot(p,y+start+len,fall[8]) end
        start=start+len+3+d(14)
      end
    end
    if not out then
      local v = y+crest(off/width)-d(2)
      box(u,v,1,2+d(3),fall[8+d(2)])
      if d(5)==0 then box(u,v-1,2,1,fall[9]) end
    end
  end
  for i=1,width*h//90 do
    local j = 2+d(h-2)
    local a = at(x+d(width),j)
    if d(5)==0 then
      box(a,y+j,1,2,fall[9])
      dot(a+1,y+j+1,fall[7])
    else
      dot(a,y+j,fall[7+d(3)])
    end
  end
  -- A fringe of windblown droplets above each breaking wave.
  for u=x+drift,r+drift,3 do
    local rise = 3+d(min(13,h//4))
    local spread = d(11)-5
    for j=0,3 do
      local v = bed-rise+j*j//2
      local a = u+round(spread*(1-j/4))
      if d(4)>0 then dot(a,v,fall[7+d(3)]) end
    end
  end
  spray(x+drift,r+drift,bed,max(4,min(11,h//5)),4)
end

-- On outcrops where the buildings overhang the drop, shallow stone
-- brackets carry a sunlit sill. A few leaves spill from broken joints.
local function corbels(x,y,r)
  box(x-1,y,r-x+2,1,stone[7])
  box(x-1,y+1,r-x+2,1,stone[3])
  for u=x,r-3,5 do
    box(u,y+2,3,1,stone[2])
    box(u,y+2,1,3,stone[5])
    dot(u+1,y+3,stone[4])
  end
end

-- At each depth, tint just the newly painted pixels. The lower reaches
-- vanish into a luminous bank of airborne spray behind the market.
local function air(depth)
  for x=0,W-1 do
    local drift = 5*sin(.077*x)+7*sin(.029*x)+2*sin(.27*x)+1.4*sin(.86*x)
    for y=0,H-1 do
      local k = c:get(x,y)
      if haze[k] then
        local v = y+drift+3*sin(.17*y-.06*x)
        local cloud = min(1,max(0,(v-111)/118))
        local z = depth+(8.2-depth)*cloud*cloud
        if y>=251 then z=max(depth+1,z-(y-251)*.17) end
        dot(x,y,haze[k][min(9,round(z))])
      end
    end
  end
end

-- The far rim. Only the upper streets reach above the snow peaks.
cliff({0,79, 53,65, 110,64, 144,79, 231,76, 254,73, 311,72,
       359,88, 428,103, 499,102, 558,80, 633,64, 689,70, 739,70,
       784,55, 820,46, 868,46, 901,51, 916,66, 962,74, 1032,52,
       1092,39, 1146,45, 1220,79, 1253,100, 1330,108, 1382,85,
       1431,76, 1463,58, 1533,57, 1595,78, 1664,71},260,4.2)
cascade(103,121,70,126,5)
cascade(137,160,79,131,3)
cascade(267,292,73,137,-4)
cascade(417,465,104,179,-3)
cascade(470,486,103,185,-4)
cascade(628,669,67,133,-4)
cascade(971,989,71,130,-3)
cascade(1165,1180,63,138,4)
cascade(1233,1264,99,178,4)
cascade(1295,1319,108,180,-5)
cascade(1442,1451,76,139,-2)
cascade(1523,1558,65,146,-3)
cascade(1611,1636,77,136,-4)

-- Distant stair streets on either side of the main court.
street(21,62,69,5)
street(57,93,64,4)
house(64,64,6,16,"spire")
street(165,243,76,5)
street(254,270,73,5)
street(300,338,77,5)
street(327,368,88,5)
street(488,559,103,5)
street(538,612,84,5)
street(596,633,71,5)
street(663,701,69,5)
street(693,753,72,5)
street(740,798,61,5)
street(781,824,54,4)
street(805,880,46,5)
street(883,909,56,4)
street(928,961,72,4)
street(972,1015,66,5)
street(1000,1064,53,5)
street(1129,1165,50,5)
street(1162,1219,78,5)
street(1324,1375,101,5)
street(1340,1407,91,5)
street(1382,1447,78,4)
street(1457,1516,58,5)
street(1557,1617,78,5)
street(1642,1665,73,5)
house(183,76,7,16,"copper")
house(292,76,9,16,"blue")
house(343,86,6,12,"spire")
house(551,84,7,18,"spire")
house(719,72,6,15,"blue")
house(1009,53,7,12,"copper")
house(1195,78,7,12,"spire")
house(1362,96,7,15,"spire")
house(1391,78,8,17,"blue")
house(1462,58,6,14,"copper")
house(1485,58,8,19,"spire")
arches(79,141,1,349,372,395,418,441,464,487,510,533,556)
arches(85,150,1,1210,1232,1254,1276,1298,1320,1342,1364)
air(5)

-- The summit court. A pair of narrow towers, an open arcade and a little
-- pennant over the taller gate. Two separate rivers leave its gardens.
cliff({726,98, 758,64, 780,63, 803,54, 832,52, 838,46, 862,46,
       879,50, 891,55, 894,63, 915,69, 917,93, 937,138},167,3.8)
street(764,813,63,5)
street(792,854,54,5)
street(826,878,46,5)
house(821,47,8,15,"copper")
house(832,46,7,12,"spire")
house(840,46,13,12,"blue")
house(850,44,7,19,"spire")
pennant(853,19,4)
house(861,46,7,16,"copper")
cypress(873,46,11)
arches(45,69,1,838,851,864,877,890)
street(869,900,60,4)
grove(805,819,54,3)
grove(836,850,51,3)
grove(860,871,51,4)
grove(779,792,64,4)
cliff({690,127, 710,81, 762,70, 794,69, 817,75, 841,75, 854,72,
       888,73, 910,71, 952,73, 1002,116},175,4)
arches(63,107,1,738,754,770,786,802,818,834,850,866,882,898)
street(732,779,74,5)
street(811,840,68,4)
grove(780,807,70,4)
grove(844,866,71,4)
grove(926,955,73,4)
cascade(801,808,70,109,3)
cascade(813,838,77,110,6)
cascade(872,883,84,110,-6)
cascade(886,911,73,118,-7)
cascade(917,923,71,112,-2)
spray(755,938,111,8,4)
arches(66,121,1,663,686,709,732,755)
arches(69,130,1,889,914,939,964,989,1014)
house(706,66,6,10,"spire")
house(937,69,6,11,"spire")
air(3)

-- Lonely spring on the western wall and the green island below the high
-- bridge. Narrow watercourses emerge through the rock between gardens.
cliff({0,43, 42,44, 49,49, 90,50, 102,60, 109,79, 132,91, 166,100,
       172,124, 208,141, 222,196},257,3)
street(-5,47,44,7)
street(25,89,51,6)
house(29,43,10,19,"blue")
house(63,50,8,15,"spire")
pennant(67,28,5)
cypress(56,50,18)
cypress(51,50,23)
grove(38,66,54,5)
street(65,102,64,5)
grove(88,103,66,6)
cascade(53,61,57,125,3)
cascade(96,110,78,127,4)
cascade(119,134,91,123,3)
street(4,44,89,6)
grove(42,52,89,7)
grove(68,86,86,7)
arches(76,151,2,77,102,127,152,177,202,227)
house(123,76,8,10,"copper")
house(174,76,7,10,"copper")
cliff({132,197, 149,125, 176,102, 202,101, 209,72, 218,70,
       227,49, 258,50, 269,61, 305,60, 332,79, 361,98,
       377,103, 389,119, 420,158, 465,178},262,3.55)
street(220,262,51,6)
street(208,242,65,6)
street(231,304,62,7)
house(230,49,8,19,"spire")
house(245,50,10,17,"blue")
house(264,61,11,20,"copper")
cypress(243,50,20)
cypress(259,51,17)
grove(212,224,69,4)
grove(229,264,65,7)
grove(239,266,52,4)
grove(273,286,64,5)
grove(298,315,66,6)
cascade(224,236,68,122,1)
cascade(247,287,68,127,5)
cascade(292,301,72,127,-2)
street(180,215,104,6)
street(308,345,90,6)
street(323,376,105,6)
grove(169,207,106,5)
grove(321,346,107,6)
cascade(347,359,110,159,3)
arches(92,146,2,151,184,217,250,283,316,349)
house(215,92,7,13,"spire")
spray(195,323,123,9,4)

-- East. A high sliver of town, water on both sides, a broad gap to the
-- next village. Guardhouses punctuate the longest run of arches.
cliff({1068,89, 1097,48, 1137,39, 1172,39, 1182,59, 1206,61,
       1211,79, 1227,91, 1241,106, 1272,120, 1285,165, 1330,212},259,3.3)
street(1102,1145,48,6)
street(1136,1174,39,7)
street(1170,1207,62,6)
house(1145,39,9,17,"spire")
house(1160,39,7,12,"copper")
grove(1154,1171,43,5)
grove(1180,1206,65,5)
cascade(1175,1180,54,108,3)
cascade(1197,1223,82,141,3)
cascade(1242,1255,109,170,3)
cliff({1293,222, 1314,143, 1344,113, 1361,84, 1388,82, 1408,60,
       1448,60, 1455,45, 1492,47, 1507,52, 1547,52, 1562,71,
       1605,74, 1632,66, 1664,66},275,3.65)
street(1362,1405,85,5)
street(1385,1433,72,6)
street(1401,1463,60,6)
street(1457,1494,47,6)
street(1495,1551,53,6)
street(1571,1611,74,6)
house(1386,82,9,20,"spire")
house(1411,61,8,16,"copper")
house(1464,47,11,16,"blue")
house(1483,46,7,18,"spire")
house(1509,53,11,18,"blue")
house(1574,74,7,13,"spire")
cypress(1499,52,19)
cypress(1504,52,16)
grove(1381,1413,86,5)
grove(1416,1445,63,4)
grove(1508,1542,57,5)
grove(1571,1584,78,5)
cascade(1362,1379,88,161,-3)
cascade(1383,1388,95,142,-1)
cascade(1434,1458,75,142,-6)
cascade(1461,1471,69,141,-4)
cascade(1542,1582,81,144,6)
cascade(1588,1599,79,137,3)
arches(79,142,2,1180,1216,1252,1288,1324,1360,1396)
house(1212,79,9,14,"blue")
house(1356,79,9,14,"blue")
pennant(1216,57,6)
pennant(1360,57,6)

-- The first drop over the main gorge. The river splits at a spur of
-- basalt and rejoins in the white water behind the courier road.
cliff({362,205, 391,140, 436,131, 493,125, 529,107, 555,64,
       583,63, 615,51, 651,53, 679,65, 695,70, 728,78, 747,85,
       763,103, 800,110, 846,111, 851,109, 868,110, 882,105,
       900,102, 909,93, 937,91, 948,82, 973,81, 994,69,
       1014,58, 1032,52, 1073,46, 1138,60, 1158,86, 1214,143},237,3.4)
street(521,555,105,6)
street(544,600,66,6)
street(614,652,54,6)
street(648,682,65,6)
street(672,709,74,5)
street(710,738,81,5)
house(620,54,7,13,"copper")
house(647,54,6,11,"spire")
house(682,72,8,14,"copper")
grove(610,629,57,6)
grove(637,653,57,4)
grove(669,686,68,4)
grove(730,748,86,4)
arches(72,134,2,704,725,746,767,788,809)
house(742,72,7,13,"spire")
grove(758,787,108,4)
grove(837,861,111,4)
grove(927,959,98,6)
cascade(718,731,85,134,5)
cascade(760,781,109,151,6)
cascade(785,790,111,153,2)
cascade(799,831,112,150,3)
cascade(834,842,112,157,1)
cascade(859,875,112,157,-6)
cascade(878,912,106,155,-6)
cascade(918,933,104,149,-3)
cascade(962,985,88,153,-4)
cascade(1001,1009,76,136,-2)
spray(725,782,149,10,3)
spray(788,869,148,8,4)
spray(865,909,143,9,4)
spray(904,985,154,12,4)
street(908,938,92,5)
street(943,997,82,6)
corbels(963,82,982)
street(980,1023,69,6)
street(1008,1048,57,6)
street(1040,1081,48,7)
street(1073,1118,56,6)
house(978,82,7,13,"copper")
house(1024,57,9,14,"copper")
house(1051,48,8,17,"spire")
cypress(1037,52,20)
cypress(1042,48,19)
grove(945,965,85,5)
grove(986,1012,72,5)
grove(992,1007,81,4)
grove(1014,1035,60,5)
air(2)

-- Along the western road the smallest arches give way to a great span
-- between two gardens. A shallow court of the city stands on its crest.
cliff({0,92, 48,93, 65,102, 94,120, 116,128, 128,131, 146,137,
       217,123, 241,123, 266,130, 307,122, 336,126, 382,141,
       422,162, 497,160, 514,187, 565,192},262,3.8)
street(-5,40,78,8)
street(11,58,95,7)
grove(95,109,78,4)
grove(128,142,77,5)
house(8,78,11,26,"spire")
house(37,95,15,20,"blue")
grove(0,40,99,6)
grove(46,57,102,6)
grove(69,91,117,6)
cascade(55,74,114,195,5)
cascade(92,118,128,201,4)
cascade(154,170,135,202,-3)
cascade(210,226,125,203,5)
cascade(235,271,131,207,6)
cascade(275,311,128,211,-3)
cascade(319,341,132,205,-4)
cascade(366,375,148,193,2)
spray(200,350,193,10,3)
street(96,143,128,6)
street(149,190,126,6)
street(174,209,122,7)
house(177,122,13,16,"blue")
grove(172,199,124,5)
grove(226,236,128,4)
grove(303,320,128,4)
arches(121,222,3,7,48,89,130,171)
street(384,416,158,5)
street(451,495,158,5)
cascade(417,445,164,218,3)
spray(362,458,198,12,4)

-- Banks below the summit. The cupolas descend one at a time toward the
-- falls. Leave a tall open bay over the river east of the central drop.
cliff({448,209, 458,150, 496,119, 517,76, 564,75, 568,57,
       599,57, 618,64, 631,71, 657,73, 668,82, 692,87, 699,101,
       718,104, 741,108, 753,122, 786,143, 805,145, 833,149,
       861,149, 902,145, 936,140, 959,125, 989,111, 1012,102,
       1030,78, 1062,67, 1095,58, 1143,58, 1170,72, 1189,97,
       1211,115, 1262,178, 1358,199},262,3.35)
street(483,531,122,6)
street(501,541,94,8)
street(525,567,75,7)
street(563,609,58,7)
street(601,660,72,6)
street(639,676,84,7)
street(660,708,93,6)
street(690,734,104,6)
street(726,762,124,6)
house(515,94,11,25,"spire")
house(546,75,12,21,"blue")
house(574,57,9,21,"copper")
house(602,64,10,17,"spire")
house(654,82,13,13,"blue")
house(674,92,8,15,"copper")
house(713,104,7,12,"spire")
cypress(561,76,29)
cypress(567,77,21)
cypress(591,57,17)
cypress(596,57,24)
grove(507,536,98,6)
grove(543,557,76,6)
grove(566,591,60,6)
grove(608,629,75,6)
cypress(634,75,15)
cypress(638,75,12)
grove(622,637,74,5)
grove(646,657,86,4)
grove(665,692,96,6)
grove(685,692,103,4)
grove(697,716,106,5)
grove(731,747,127,4)
cascade(520,536,100,170,4)
cascade(555,567,84,159,3)
cascade(580,602,93,160,-3)
cascade(631,648,86,150,-2)
cascade(692,703,112,159,4)
cascade(742,760,131,166,4)
arches(87,167,2,548,574,600,626,652)
house(595,87,10,12,"copper")
arches(101,188,2,622,651,680,709)
pennant(650,98,8)
street(577,621,101,7)
corbels(580,101,621)
street(605,669,125,7)
corbels(620,125,644)
street(654,684,128,6)
corbels(654,128,684)
street(716,758,137,6)
corbels(714,137,739)
street(743,783,145,5)
house(604,100,12,19,"blue")
house(639,125,11,22,"spire")
house(660,127,8,13,"copper")
house(727,137,11,14,"copper")
cypress(611,125,22)
cypress(616,125,15)
grove(594,617,103,7)
grove(639,665,132,6)
grove(630,644,127,4)
grove(614,630,131,5)
grove(708,720,139,4)
grove(723,740,139,5)
grove(710,725,147,4)
grove(756,774,147,4)
grove(782,793,149,4)

street(962,1008,125,6)
street(1000,1063,100,6)
street(1039,1089,79,6)
street(1087,1148,59,7)
street(1144,1177,76,8)
corbels(1160,76,1177)
street(1157,1193,99,6)
street(1188,1222,122,6)
house(998,112,8,15,"spire")
house(1053,79,13,17,"blue")
house(1093,59,10,23,"spire")
house(1115,58,11,21,"copper")
house(1156,76,13,25,"blue")
house(1197,122,8,22,"copper")
cypress(1144,76,20)
cypress(1149,76,26)
grove(968,991,124,5)
grove(1042,1063,83,4)
grove(1080,1106,65,6)
grove(995,1028,69,5)
grove(1134,1150,72,5)
grove(1168,1185,104,5)
cascade(968,981,129,195,-5)
cascade(1001,1024,113,177,-4)
cascade(1062,1082,88,164,-1)
cascade(1111,1135,81,163,3)
cascade(1165,1179,110,183,3)
cascade(1204,1216,128,171,4)
cascade(645,659,142,202,5)
cascade(672,693,146,209,5)
cascade(696,701,146,183,2)
cascade(738,757,148,201,4)
cascade(766,777,150,199,2)
cascade(780,829,150,217,5)
cascade(834,846,151,204,3)
cascade(856,873,152,214,-3)
cascade(877,913,147,212,-7)
cascade(920,935,146,201,-4)
spray(666,790,207,13,3)
spray(787,848,214,11,3)
spray(856,946,209,13,4)
spray(914,977,197,12,3)
arches(92,184,3,898,951,986,1021)
street(977,1018,92,5)
street(1014,1056,88,6)
house(947,92,8,13,"copper")
grove(981,1000,95,4)
grove(1018,1040,91,4)

-- The eastern sun gardens are stacked over a long fan of waterfalls.
cliff({1137,199, 1160,171, 1207,155, 1253,131, 1309,129, 1330,117,
       1370,115, 1394,102, 1422,102, 1440,126, 1465,128, 1496,122,
       1512,108, 1539,90, 1562,92, 1594,68, 1621,59, 1664,57},262,3.55)
street(1219,1268,142,6)
grove(1208,1230,144,5)
street(1259,1310,129,6)
street(1305,1348,120,6)
street(1376,1429,104,7)
street(1479,1511,123,7)
street(1520,1565,92,7)
street(1569,1613,72,7)
street(1596,1667,59,7)
house(1256,134,9,14,"blue")
house(1316,124,9,16,"spire")
house(1395,102,12,17,"blue")
house(1411,103,8,16,"spire")
house(1536,92,9,19,"copper")
house(1600,66,8,18,"spire")
house(1627,59,15,19,"blue")
grove(1251,1268,139,5)
grove(1281,1304,132,4)
grove(1320,1339,122,6)
grove(1410,1426,108,5)
grove(1490,1512,125,5)
grove(1521,1538,98,4)
grove(1575,1593,75,6)
grove(1616,1641,65,6)
cascade(1219,1237,153,206,2)
cascade(1248,1274,148,203,7)
cascade(1283,1291,135,207,2)
cascade(1295,1339,134,207,-5)
cascade(1348,1371,120,199,-4)
cascade(1419,1437,120,195,6)
cascade(1443,1468,134,200,4)
cascade(1471,1502,131,208,-5)
cascade(1523,1529,113,172,-3)
cascade(1533,1558,108,176,-4)
cascade(1561,1574,98,168,-2)
cascade(1605,1617,88,177,-1)
arches(105,187,2,1386,1423,1460,1497,1534)
house(1456,105,9,13,"copper")
arches(83,166,2,1532,1565,1598,1631)
house(1560,83,10,16,"spire")
air(1)

-- On the near rim, the tall bell gates have a proper open mouth, with
-- the glint of the bronze tongue visible underneath the shaded lip.
local function bell(x,y,w,h,kind)
  local r = w//2
  local v = y-h
  house(x,y,w,h,kind)
  box(x-1,v+10,w+2,2,stone[3])
  box(x-1,v+10,w,1,stone[8])
  box(x+1,v+2,w-2,8,stone[6])
  box(x+2,v+2,w-4,8,stone[1])
  box(x+2,v+2,1,2,stone[6])
  box(x+w-3,v+2,1,2,stone[5])
  line(x+r,v+2,x+r,v+4,gold[1])
  box(x+r-1,v+4,3,4,gold[2])
  box(x+r-2,v+7,5,1,gold[3])
  box(x+r-1,v+4,1,3,gold[4])
  dot(x+r,v+8,gold[3])
  box(x+1,v+1,1,9,stone[8])
  if h>19 then
    box(x-1,v+13,w+2,1,stone[4])
    box(x-1,v+13,w-1,1,stone[8])
  end
end

-- Receiving terraces beneath the west bridge and the two small courts.
cliff({0,144, 34,144, 47,158, 85,163, 106,170, 147,169,
       177,176, 190,196, 247,214},253,3.8)
street(-5,48,144,9)
house(21,143,12,16,"blue")
street(27,78,162,7)
street(72,113,172,6)
street(104,150,173,6)
grove(4,26,148,5)
grove(67,95,174,6)
grove(122,146,176,6)
cascade(13,27,163,219,3)
cascade(66,72,177,220,4)
cascade(92,115,184,225,2)
cascade(159,180,185,221,2)
bell(104,77,11,26,"spire")
arches(159,239,3,143,185,227,269,311,353,395)
house(181,159,9,16,"copper")
house(348,159,10,15,"copper")
cliff({292,228, 312,203, 340,191, 367,179, 376,132, 389,129,
       402,140, 423,165, 463,165, 474,135, 494,128, 501,112,
       532,115, 553,125, 582,135, 592,147, 612,148, 625,159,
       639,160, 673,186, 698,195, 724,224},255,3.4)
street(371,398,136,6)
street(355,399,157,7)
corbels(360,157,399)
house(380,136,10,21,"blue")
grove(370,397,161,7)
grove(405,416,140,4)
grove(392,401,138,4)
street(456,504,145,7)
street(484,532,125,7)
street(510,560,135,7)
street(535,579,146,7)
street(540,600,158,6)
street(589,632,166,6)
street(618,669,184,6)
street(680,736,204,6)
bell(482,145,11,26,"blue")
house(518,125,13,19,"copper")
house(551,146,14,24,"blue")
house(577,158,9,18,"spire")
house(608,166,10,13,"copper")
house(700,204,12,15,"blue")
grove(717,741,207,4)
cypress(720,204,14)
cypress(505,135,24)
cypress(510,135,18)
cypress(569,155,25)
grove(451,475,149,5)
grove(491,526,138,7)
grove(469,485,149,5)
grove(534,576,153,6)
grove(594,626,169,6)
grove(646,665,186,6)
grove(687,723,205,5)
cascade(382,401,165,210,4)
cascade(476,505,151,226,-4)
cascade(513,526,153,217,-2)
cascade(576,587,167,213,3)
cascade(606,628,173,226,5)
cascade(658,675,197,225,3)
arches(146,198,2,570,601,632,663,694)
street(570,606,146,6)
street(622,637,146,6)
house(657,146,7,11,"copper")
spray(598,678,201,10,3)
spray(691,746,227,13,4)

-- East approach to the lift. The bell gate is visible above the pulleys.
cliff({916,217, 943,174, 963,160, 976,128, 996,123, 1019,115,
       1043,113, 1058,94, 1095,91, 1104,54, 1135,49, 1146,72,
       1168,76, 1186,108, 1216,116, 1232,154, 1268,206, 1320,229},251,3.25)
arches(51,125,2,1018,1041,1064,1087,1110,1133)
street(1048,1116,50,7)
street(1090,1144,48,8)
bell(1068,50,11,27,"spire")
pennant(1073,13,6)
house(1081,50,10,13,"copper")
house(1097,48,8,24,"spire")
house(1109,49,17,19,"blue")
house(1131,48,10,17,"copper")
cypress(1063,48,24)
cypress(1128,47,19)
grove(1030,1045,55,5)
grove(1121,1140,52,5)
grove(1061,1078,84,5)
grove(1049,1062,51,4)
grove(1083,1097,52,5)
street(1137,1180,83,8)
street(1107,1159,96,7)
street(1062,1127,104,8)
street(1000,1062,117,7)
street(978,1020,132,7)
street(950,1001,153,7)
street(974,1032,167,7)
house(1118,95,11,23,"spire")
house(1081,104,14,16,"blue")
house(1044,117,10,17,"copper")
house(1010,131,12,22,"spire")
house(960,153,10,14,"blue")
house(985,153,11,21,"copper")
house(1175,107,14,18,"blue")
cypress(1098,103,23)
cypress(1103,103,17)
cypress(1040,117,20)
grove(962,985,155,6)
grove(1014,1052,119,5)
grove(1042,1061,78,5)
grove(1020,1032,132,4)
grove(1061,1091,106,7)
grove(1109,1147,98,6)
grove(1148,1172,86,5)
grove(1177,1203,112,5)
cascade(940,957,174,215,-6)
cascade(989,1014,173,222,-5)
cascade(1036,1050,128,187,-4)
cascade(1054,1062,120,190,-1)
cascade(1111,1140,108,189,4)
cascade(1147,1171,97,163,5)
cascade(1204,1229,139,205,3)
arches(117,214,3,1074,1106,1138,1170,1202)
street(1129,1161,117,6)
street(1190,1232,136,7)
corbels(1190,136,1232)
grove(1186,1204,138,4)
house(1212,136,10,18,"spire")
arches(139,214,2,974,1005,1036,1067,1098)
grove(985,1019,170,7)
grove(1134,1162,118,5)
cliff({908,238, 934,211, 965,198, 1024,180, 1072,164, 1091,164,
       1109,148, 1143,147, 1167,160, 1182,174, 1215,176, 1227,194,
       1273,204, 1293,222},251,3.6)
street(942,981,202,5)
street(963,1002,189,6)
street(1015,1064,180,6)
street(1035,1098,165,7)
street(1090,1141,151,7)
street(1127,1178,166,7)
street(1170,1221,179,6)
house(1105,151,13,18,"blue")
house(1150,166,10,18,"spire")
house(1062,165,9,13,"copper")
grove(1039,1084,171,6)
grove(1104,1136,155,5)
grove(1154,1180,174,7)
cascade(961,978,209,238,-2)
cascade(999,1035,191,232,-4)
cascade(1074,1082,178,230,-3)
cascade(1105,1126,166,225,3)
cascade(1134,1152,181,222,2)
cascade(1182,1205,189,226,4)

-- The eastern view opens into a second basin, a twin-belled town at
-- the confluence and a last pair of abutments going out of frame.
cliff({1264,227, 1308,209, 1372,186, 1395,150, 1435,154, 1455,174,
       1490,177, 1520,163, 1539,146, 1553,146, 1581,118, 1631,112,
       1655,84, 1664,84},267,3.45)
street(1499,1547,159,7)
street(1537,1586,145,8)
corbels(1537,145,1586)
street(1573,1638,119,7)
corbels(1573,119,1638)
street(1611,1667,103,8)
house(1536,145,10,21,"copper")
house(1582,119,11,20,"spire")
bell(1643,103,11,26,"blue")
cypress(1416,151,23)
cypress(1421,151,17)
grove(1516,1544,159,6)
grove(1584,1619,123,6)
grove(1647,1667,107,7)
cascade(1378,1401,169,218,-7)
cascade(1416,1441,164,224,5)
cascade(1525,1552,169,229,4)
cascade(1569,1596,138,208,-5)
cascade(1605,1617,130,202,-4)
cascade(1635,1644,114,208,2)
arches(161,226,3,1384,1428,1472,1516,1560,1604,1648,1692)
arches(175,223,2,1219,1254,1289,1324,1359,1394)
house(1249,175,10,15,"blue")
house(1354,175,10,15,"blue")
cliff({1387,100, 1395,76, 1408,74, 1410,53, 1424,54, 1429,73,
       1444,76, 1452,108, 1460,119},136,3.6)
street(1390,1441,75,7)
house(1408,69,11,16,"blue")
bell(1408,53,11,23,"spire")
house(1426,75,9,19,"copper")
grove(1391,1414,79,6)
grove(1422,1443,79,5)
cascade(1393,1401,87,123,3)
cascade(1419,1430,82,131,2)
arches(98,139,2,1378,1403,1428,1453,1478)
grove(1372,1390,132,5)
grove(1416,1445,137,6)
grove(1467,1487,107,6)
grove(1492,1507,106,5)
grove(1495,1519,162,5)
grove(1569,1594,162,4)
grove(1621,1654,161,5)
street(1372,1436,152,8)
corbels(1372,152,1436)
house(1391,152,12,20,"blue")
grove(1381,1413,155,6)
-- Attaching the western garden and spring to the dividing spur.
cliff({353,201, 368,168, 377,160, 394,164, 408,192, 442,191,
       455,167, 468,150, 475,171, 478,191},250,3.8)
street(360,386,175,6)
street(397,433,192,6)
corbels(397,192,433)
street(443,474,176,6)
grove(359,388,177,6)
grove(425,459,190,6)
cascade(387,396,174,215,2)
cascade(455,470,180,215,-2)
air(1)

-- Looking down past the deck. Flecks of turf reappear out of the mist
-- on narrow tongues of rock. The last fall runs beyond the lower crop.
cliff({0,229, 52,248, 101,241, 130,249, 203,239, 265,253, 294,244,
       329,246, 366,237, 410,246, 476,246, 535,231, 589,233, 631,239,
       673,246, 711,251, 743,241, 790,245, 843,245, 891,248, 967,241,
       1004,243, 1066,253, 1112,249, 1158,238, 1214,242, 1298,247,
       1367,245, 1398,251, 1422,242, 1498,245, 1560,238, 1612,247,
       1664,249},359,3.8)
for _,run in ipairs({
  {4,24,248,3},{29,56,251,6},{77,92,246,-2},{114,135,257,4},
  {151,180,254,5},{192,214,254,5},{217,252,258,-4},{262,273,261,-3},
  {280,308,252,-2},{355,373,252,4},{381,396,253,3},{411,446,258,5},
  {452,494,252,-5},{521,532,244,-3},{557,594,254,5},{601,618,250,-2},
  {656,692,254,3},{696,712,255,1},{724,741,258,-2},
  {768,787,252,3},{789,829,255,6},{834,864,256,1},{867,912,256,-5},
  {918,947,251,-4},{977,987,247,-2},{1009,1031,252,3},{1039,1088,259,7},
  {1093,1116,257,-4},{1134,1146,255,-1},{1182,1213,248,3},{1227,1267,257,4},
  {1272,1291,256,2},{1302,1344,252,-4},{1353,1392,254,-4},{1440,1467,254,4},
  {1473,1493,249,5},{1512,1537,251,-3},{1576,1588,250,3},{1594,1627,253,-4},
  {1634,1663,254,-4},
}) do
  cascade(run[1],run[2],run[3],362,run[4])
end
for _,ledge in ipairs({
  {58,76,275},{133,149,289},{179,192,257},{307,341,264},{397,411,288},
  {507,522,293},{548,563,265},{617,655,279},{745,765,290},{833,843,314},
  {944,974,279},{992,1005,300},{1116,1132,256},{1148,1185,267},
  {1294,1305,297},{1392,1427,278},{1497,1512,302},{1543,1574,275},
}) do
  local a,b,y = table.unpack(ledge)
  cliff({a-13,y+64, a,y, b,y-2, b+7,y+59},359,3)
  grove(a,b,y,5)
end
spray(10,1664,349,17,3)
air(0)

-- Airborne spray collects in the lee of the water gates. Lay a soft,
-- broken bank over the feet of the falls. The crowns face the light,
-- the curls below pick up the blue of the rising canyon air.
local function billow(x,y,r,z)
  local d = dice(x,y)
  oval(x,y,r,r*3//4,tint(mist,z))
  for j=-2,2 do
    local u = x+j*r//3
    local v = y+r//2-d(3)
    local q = 2+d(3)
    oval(u,v,q,q,tint(mist,z))
    oval(u-1,v+2,q,q,tint(mist,z+1))
  end
  for j=0,4 do
    local q = max(2,r//4+d(max(1,r//4)))
    local a = x-r+j*r//2
    local v = y-round((.27+.34*sin(j*.8))*r)+d(3)
    oval(a,v,q,q,tint(mist,z+1))
    oval(a-1,v-1,q-1,q-1,tint(mist,z+2))
    for k=1,3 do
      local m = a+d(2*q+1)-q
      local n = v-round(sqrt(q*q-(m-a)^2))
      local w = max(1,q//3+d(2))
      oval(m,n,w,w,tint(mist,z+2))
      oval(m-1,n-1,w,w,tint(mist,z+3))
    end
  end
end
local function cloudbank(y,h,z)
  local d = dice(y,h)
  local u = 0
  while u<W+10 do
    local r = h//2+d(h//2+1)
    local rise = 6*sin(.019*u-.3)+5.6*sin(.058*u+y)+2.5*sin(.207*u)
    local v = y+round(rise)+d(7)
    billow(u,v,r,z+d(2))
    if d(2)==0 then billow(u-r//2,v-r,r//2,z+1) end
    u=u+r
  end
end
cloudbank(224,16,2)
cloudbank(237,15,3)
cloudbank(248,17,4)
-- Low plumes thrown out beyond the thick bank.
for _,p in ipairs({
  {77,265,14},{119,268,16},{137,275,9},{272,268,12},{305,263,18},{318,273,10},
  {371,283,15},{393,277,13},{410,262,16},{451,269,8},{597,268,13},
  {646,262,12},{673,272,18},{692,286,12},{701,284,7},{727,301,7},
  {942,269,10},{957,274,14},{982,289,11},{1001,297,9},{1086,269,12},
  {1122,270,11},{1237,269,12},{1254,280,10},{1457,266,17},{1480,275,11},
  {1582,268,9},{1596,281,13},{1612,288,11},
}) do billow(p[1],p[2],p[3],2) end
cloudbank(359,17,3)

return sprite
