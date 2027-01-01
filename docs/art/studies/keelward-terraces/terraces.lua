-- Keelward, 1792 × 252. Four headlands and the boatyards between them.
-- A winter morning in side elevation. Keep the inlet open under the keel.
-- Visual target: keelward-v1
local palette = {table.unpack((require("palette")))}
local function ramp(name,shades)
  local colors = {}
  for i,hex in ipairs(shades) do
    colors[i] = name .. i
    palette[#palette+1] = {colors[i],"#" .. hex}
  end
  return colors
end
local rock = ramp("slate",{
  "3c4c76","495c89","516c9b","5e7bac","6d8dbe","809fca","96b6dc","b1d0ee",
})
local ice = ramp("frost",{"7a9ac9","99c5ef","b7dbf7","d9ecff","edf8ff","fffdf3"})
local pine = ramp("spruce",{"345573","416888","53849d","74a1af","b0c1ae"})
local stone = ramp("bridge",{"5e6791","7480a8","909ac0","b3b6d2","dfd1ca","ffedd4"})
local wood = ramp("oak",{"483e61","5d5070","785d77","986f78","b8867c","dca182","f4bf91"})
local roof = ramp("tile",{"42436d","535482","64699d","7e85b5","9aaad5"})
local lamp = ramp("lamp",{"bf786d","ef9d67","ffbb6c","ffdc88","fff2b0"})
local brass = ramp("bronze",{"955f65","be7d60","df9e65","ffd88a","fff4bd"})
local lake = ramp("wake",{"37698e","3982a7","519cc3","75c8e3","aae7f8","e4fcff"})
local steam = ramp("smoke",{"aac1ecb0","d3ddffce","fef3f4db","fffff7"})
local s = px.sprite{w=1792,h=252,palette=palette}
local c = s:layer("Cliff wards")
local floor,abs,sin,max,min = math.floor,math.abs,math.sin,math.max,math.min
local function round(n) return floor(n+.5) end
local function tint(t,n) return t[max(1,min(#t,round(n)))] end
local function line(x,y,r,b,k) c:line(x,y,r,b,k) end
local function box(x,y,w,h,k) c:fill(x,y,w,h,k) end
local function dot(x,y,k) c:px(x,y,k) end
local function poly(k,...)
  local points,a = {},{...}
  for i=1,#a,2 do points[#points+1] = {a[i],a[i+1]} end
  c:poly(points,k)
end

-- Frost-split rock. Interpolate the snow line from sections cut for each
-- street. The two sets of diagonal joints open onto different blue planes.
local function cliff(knots,shore,light)
  local top = {}
  for i=1,#knots-2,2 do
    local x,y,r,b = table.unpack(knots,i,i+3)
    for u=x,r do top[u] = round(y+(b-y)*(u-x)/(r-x)) end
  end
  local first,last = knots[1],knots[#knots-1]
  for x=first,last do
    local y = top[x]
    local ledge = abs((top[x+2] or y)-(top[x-2] or y)) <= 6
    local cut = .57*sin(.39*x)+.41*sin(.88*x)+.32*sin(x*1.72)
    local drift = round(cut+.45*sin(.16*x))
    for v=y,shore do
      local a = x+.25*v + round(2.6*sin(.091*v-.03*x)+1.4*sin(.17*v+.11*x))
      local b = v-.82*x
      local p = sin(.32*a+.55*sin(.07*v))+.41*sin(.68*a)+.36*sin(.64*a+.51*b)
      local q = sin(.13*a-.03*v)+.55*sin(.53*a-.1*b)
      local k = light + floor(1.05*p+.5)+floor(.83*q+.5)+.28*sin(.92*a+.1*v)
      if p>.3 and sin(.22*b-.29*a)>.5 then k=k+1.3 end
      if p<-.5 and sin(.27*b-.38*a)>.75 then k=k-1.4 end
      if v<y+5+drift then k=k-1.6 end
      if v>shore-3+drift then k=k-1 end
      dot(x,v,tint(rock,k))
    end
    if ledge and y<shore-1 then
      local lip = max(1,2+drift+round(.6*sin(.11*x)))
      for v=y,min(y+lip,shore) do
        dot(x,v,tint(ice,5.8-(v-y)*1.3+.38*sin(.16*x)))
      end
      if x%13==3 and lip>=2 then line(x,y+lip,x,min(y+lip+3,shore),ice[3]) end
      if x%19==2 then box(x,y+1,2,1,ice[6]) end
      if cut>.7 then box(x,y-1,2,1,ice[5]) end
    end
  end
end

local function wash(x,r,y)
  box(x,y,r-x,2,lake[1])
  for i=x,r-8,5 do
    local n = (i*3+i//7)%11
    local length = 2+n//2
    box(i,y+2,length,1,lake[2])
    if n>5 then box(i+2,y,4,1,lake[4]) end
    box(i+2,y+4+n%3,length,1,lake[2+n%2])
    if n<4 then box(i+1,y+9-n,6,1,lake[4]) end
    if n%4==0 then box(i,y-1,4,1,lake[5]) end
    if n==1 then box(i+1,y+11,5,1,lake[5]) end
  end
end

local function grove(x,y,heights)
  for i,h in ipairs(heights) do
    local a = x+(i-1)*4
    local d = max(2,h//5)
    line(a,y-h,a,y,pine[2])
    for j=1,3 do
      local v = y-h+round((.24*j+.08)*h)
      local w = max(1,round(d*(.54+.15*j)))
      poly(pine[1+i%2],a-w,v,a,v-h//3,a+w,v)
      line(a-w,v,a,v-h//3,pine[3])
      if j%2==1 then line(a-w,v,a-1,v-1,ice[3]) end
    end
  end
end

-- The two inner promontories. Deep re-entrants leave daylight beneath
-- the approach spans. A second foot of rock carries the timber docks.
cliff({400,209,409,194,420,188,432,187,438,163,447,159,459,139,466,108,
  479,108,486,85,505,85,516,61,524,53,543,53,552,44,564,44,566,58,
  595,58,598,65,620,65,624,74,643,74,646,83,660,83,665,117,675,140,
  691,147,697,85,705,85,711,119,714,150,720,185,725,198,728,211},211,4.55)
cliff({427,211,445,180,461,180,469,165,482,163,499,117,518,115,
  533,108,607,108,614,122,632,127,640,157,659,167,676,169,681,197,
  693,197,702,214},214,3.8)
wash(400,728,212)
cliff({1106,209,1108,194,1111,187,1113,149,1114,102,1118,77,1126,77,
  1135,124,1145,133,1152,116,1163,79,1173,77,1180,59,1193,59,
  1203,47,1223,47,1232,51,1240,66,1258,66,1264,80,1282,80,
  1286,103,1292,119,1301,121,1307,151,1313,161,1326,170,1334,208},211,4.8)
cliff({1110,214,1120,188,1138,181,1144,162,1157,158,1163,130,
  1174,112,1181,97,1243,97,1254,104,1265,130,1283,133,1291,164,
  1309,181,1317,213},214,3.95)
wash(1106,1336,212)
grove(435,165,{12,16,10,19,14})
grove(466,109,{12,9,15,12})
grove(1118,77,{8,14,9})
grove(1270,80,{9,13,16,11})
grove(1311,167,{16,14,12})



-- These pointed outcrops put a few large planes in front of the seams.
local function spur(x,y,w,h)
  local r,b = x+w,y+h
  local m,a = x+w//4,y+h//3
  poly(rock[2],x,b,m,a,r-2,y,r+2,b-8,x+w//3,b+2)
  poly(rock[4],x,b,m,a,r-2,y,r-3,a,m+1,b-5)
  poly(rock[6],x,b-5,m,a,r-2,y,m+3,a-2,m+1,y+h//2)
  poly(rock[5],r-3,a+2,r-2,b-11,m+1,b-6)
  poly(ice[3],m-1,a,m+3,a-8,r-2,y-1,r+1,y+3,r-4,y+2,m+2,a-1)
  line(m+1,a-4,r-2,y-1,ice[6])
end

local function rail(x,y,w,step)
  line(x,y-4,x+w,y-4,wood[5])
  line(x,y-5,x+w,y-5,stone[6])
  for u=x,x+w,step do
    box(u,y-5,1,6,wood[3])
    if (u-x)%(3*step)==0 then
      box(u,y-7,2,7,wood[4])
      box(u,y-7,1,6,brass[3])
      dot(u,y-7,brass[5])
    end
  end
end

-- Cut stone viaducts. Each pier sits at its own level in the ravine.
local function viaduct(x,y,bay,feet)
  local w = bay*(#feet-1)
  local radius = bay//2-2
  for i=1,#feet-1 do
    local mid = x+(i-1)*bay+bay//2
    for j=-radius,radius do
      local u = mid+j
      local rise = round(1.15*math.sqrt(radius*radius-j*j))
      local edge = y+6+radius-rise
      box(u,y+2,1,edge-y-1,stone[3])
      box(u,edge-1,1,2,j<0 and stone[2] or stone[4])
      box(u,edge+1,1,3,j<2 and stone[1] or stone[2])
      if j%4==0 then dot(u,edge-1,stone[2]) end
    end
    box(mid-1,y+3,3,4,stone[4])
    box(mid-1,y+4,2,2,stone[5])
  end
  for i,b in ipairs(feet) do
    local u = x+(i-1)*bay
    box(u-2,y+2,5,b-y-1,stone[1])
    box(u-2,y+3,3,b-y-3,stone[2])
    line(u-2,y+3,u-2,b-2,stone[4])
    for v=y+9,b-3,6 do box(u-2,v,2,1,stone[3]) end
    box(u-3,y+6+radius,7,2,stone[1])
    box(u-3,y+6+radius,5,1,stone[3])
    box(u-3,b-3,7,4,stone[2])
    box(u-3,b-3,4,1,ice[3])
  end
  box(x-3,y,w+7,4,stone[1])
  box(x-3,y-1,w+7,3,stone[4])
  box(x-3,y-1,w+7,1,ice[5])
  for u=x,x+w,5 do dot(u,y,stone[3]) end
  rail(x-2,y-1,w+4,5)
end

local function smoke(x,y)
  for _,p in ipairs({{0,0,1},{1,-2,2},{3,-3,2},{5,-5,2},
    {7,-6,3},{11,-7,2},{13,-9,3},{16,-10,2},{19,-10,1}}) do
    local u,v,h=x+p[1],y+p[2],p[3]
    c:circle(u,v,h,steam[1],true)
    c:circle(u-1,v-1,h-.5,steam[u-x>9 and 2 or 3],true)
    dot(u-1,v-h,steam[3])
  end
end

local function chimney(x,y,h,lit)
  local v=y-h
  if lit then smoke(x+1,v-1) end
  box(x,v,4,h,wood[2])
  box(x,v+2,2,h-2,wood[4])
  box(x-1,v,6,3,wood[3])
  box(x-1,v,5,1,ice[5])
  box(x-1,v+1,3,1,wood[6])
  box(x,v+5,3,1,wood[3])
  if h>=10 then dot(x,v+7,wood[6]) end
end

-- A closed shutter, a lamp, or the cool reflection of snow. The brightest
-- lights cluster together in the projecting gable of each house.
local function pane(x,y,w,h,kind)
  box(x-1,y,w+2,h+1,wood[2])
  box(x,y-1,w,1,wood[2])
  local colors = kind==0 and roof or lamp
  box(x,y,w,h,colors[2])
  box(x,y,w,h-1,colors[3])
  box(x,y+1,w-1,h-2,colors[4])
  if kind==2 then
    box(x,y+1,w-1,2,lamp[5])
    dot(x+1,y+h-2,lamp[2])
  end
  if w>3 then line(x+w//2,y,x+w//2,y+h-1,wood[3]) end
  box(x-1,y+h,w+2,1,wood[5])
end

local function house(x,y,w,floors,offset,fire)
  local r=x+w-1
  local e=y-10*floors
  local gable=min(8+(offset%4),w//2+1)
  local m=x+offset
  local peak=e-gable-(w%3)
  if fire then
    chimney(m<(x+r)//2 and r-5 or x+2,e-1,fire,fire>10)
  end
  box(x,e-4,w,y-e+5,wood[2])
  box(x-1,e-5,w+2,4,roof[2])
  box(x-2,e-6,w+4,2,ice[4])
  box(x-1,e-7,w-5,2,ice[6])
  for u=x+3,r-2,6 do
    box(u,e-5,3,1,ice[3])
    if u%5<2 then line(u,e-4,u,e-2,ice[4]) end
  end
  for f=1,floors do
    local v=y-10*f
    box(x+1,v+1,w-2,8,wood[3])
    box(x+1,v+3,w-4,6,wood[4])
    box(x-1,v+9,w+2,1,wood[6])
    for u=x+3,r-5,7 do
      pane(u,v+3,3,5,(u+f)%4==1 and 0 or 1)
      box(u-2,v+2,1,8,wood[5])
    end
  end
  box(m-gable+2,e,gable*2-3,y-e,wood[2])
  box(m-gable+3,e,gable*2-5,y-e,wood[4])
  poly(wood[3],m-gable+1,e,m,peak,m+gable-1,e)
  poly(wood[4],m-gable+3,e,m,peak+1,m+1,e)
  line(m-1,peak+3,m-1,e-1,wood[6])
  line(m,peak+3,m,e,wood[2])
  if w>24 and x%3~=2 then
    box(m-2,e-5,5,4,wood[3])
    box(m-1,e-5,3,4,wood[2])
    box(m-1,e-4,2,3,lamp[3])
    dot(m-1,e-4,lamp[5])
    line(m-2,e-1,m+2,e-1,wood[5])
  end
  for j=-1,1,2 do
    local u=m+gable*j
    line(m,peak+2,u,e+2,wood[1])
    line(m,peak+1,u,e+1,wood[5])
    line(m,peak,u,e,roof[2])
    line(m,peak-1,u,e-1,ice[4])
    line(m,peak-2,u,e-2,ice[j<0 and 6 or 5])
    line(u-j,e-1,u-j,e+2,ice[3])
    if w>=23 and j==-1 then
      line(u,e-3,u+3,e-6,ice[5])
      line(u+2,e-3,u+2,e+2,ice[4])
      dot(u+2,e+3,ice[3])
    end
  end
  box(m-gable+2,e,1,y-e,wood[6])
  for f=1,floors do
    local v=y-10*f
    box(m-gable+2,v,gable*2-3,2,wood[2])
    box(m-gable+2,v,gable*2-4,1,wood[5])
    pane(m-4,v+3,3,5,2)
    pane(m+1,v+3,3,5,f==1 and 2 or 1)
  end
  box(x-1,y,w+2,1,wood[1])
  box(x-1,y+1,w+1,1,ice[4])
  box(x,y+1,w//2,1,ice[6])
  if w>23 then
    box(m-1,peak-2,3,3,wood[4])
    dot(m,peak-2,brass[4])
  end
end


-- Low glass-fronted halls link the gables. The barrel vaults are seen
-- end-on, with a white cap above the fanlight.
local function hall(x,y,w,h)
  local r,e=x+w-1,y-h
  local m=x+w//2
  box(x,e,w,h+1,wood[2])
  box(x+1,e+2,w-3,h-2,wood[4])
  for u=x-1,r+1 do
    local v=e-1-round((1-((u-m)/(w*.5))^2)*4)
    box(u,v,1,e-v+1,roof[2])
    if u%4<2 then box(u,v,1,e-v,roof[3]) end
    box(u,v-1,1,2,ice[4])
    dot(u,v-1,ice[6])
    if abs(u-m)<w*.32 then box(u,v+2,1,e-v-1,wood[3]) end
  end
  box(x-1,e+1,w+2,1,wood[6])
  box(x,e+2,w,1,wood[2])
  for u=x+2,r-5,6 do
    pane(u,e+4,4,h-6,(u//6)%3==0 and 0 or 1)
    line(u-1,e+5,u+4,e+5,wood[4])
    dot(u-1,e+3,brass[3])
  end
  box(x,y,w,1,wood[2])
  box(x-1,y+1,w+2,1,ice[4])
  box(x,y+1,w//3,1,ice[6])
end

local function pennant(x,y,n)
  line(x,y,x,y+9,wood[2])
  poly(wood[4],x+1,y+1,x+n//2,y,x+n,y+2,x+4,y+3,x+1,y+4)
  line(x+1,y+1,x+n//2,y,brass[3])
  dot(x,y-1,brass[4])
end

local function spire(x,y,h,flag)
  local v=y-h
  local b=v+12
  box(x-5,b,11,h-11,wood[2])
  box(x-4,b,7,h-12,wood[4])
  box(x-2,b,5,h-12,wood[3])
  for u=y-8,b+4,-10 do
    pane(x-2,u,5,6,1)
  end
  box(x-6,b+1,13,9,wood[2])
  box(x-5,b+2,10,7,wood[4])
  for u=x-4,x+2,3 do pane(u,b+3,2,5,2) end
  box(x-7,b+9,15,2,wood[2])
  box(x-7,b+9,13,1,wood[6])
  box(x-7,b,15,2,wood[3])
  box(x-7,b,9,1,brass[3])
  poly(roof[1],x-8,b-1,x-3,v+4,x,v-3,x+3,v+4,x+8,b-1)
  poly(roof[3],x-7,b-2,x-3,v+4,x,v-3,x-1,b-2)
  line(x-8,b-2,x-4,v+5,ice[4])
  line(x-3,v+4,x,v-3,ice[5])
  line(x-6,b-3,x-2,b-4,ice[4])
  line(x+4,v+7,x+7,b-2,roof[4])
  line(x,v,x,v-7,brass[1])
  box(x-1,v-3,3,2,brass[3])
  dot(x-1,v-3,brass[5])
  if flag then pennant(x,v-10,13) end
end

-- Timber aprons bolt into the rock below the streets. Leave the space
-- between the knees of the braces open to the cliff face.
local function deck(x,y,w,h,balusters)
  local bays=max(1,(w-5)//14)
  local step=(w-6)/bays
  for i=0,bays do
    local u=x+3+round(step*i)
    local deep = min(9,h-3)
    for j=-1,1,2 do
      if i+j>=0 and i+j<=bays then
        line(u+deep*j,y+3,u,y+deep+3,wood[1])
        line(u+deep*j,y+2,u,y+deep+2,wood[4])
        line(u+(deep-1)*j,y+2,u,y+deep+1,wood[3])
      end
    end
    box(u-2,y+2,5,h,wood[2])
    box(u-1,y+2,2,h,wood[3])
    box(u-1,y+6,1,h-4,wood[5])
    box(u-2,y+6,5,1,roof[1])
    dot(u-1,y+6,wood[7])
    if h>16 then
      box(u-1,y+7,1,3,wood[6])
      box(u-2,y+14,5,1,wood[2])
      dot(u-1,y+14,brass[3])
    end
    box(u-2,y+h-1,5,2,roof[1])
    line(u-2,y+h-1,u,y+h-1,roof[3])
  end
  box(x,y,w+1,5,wood[1])
  box(x,y,w+1,3,wood[4])
  box(x,y,w,1,ice[3])
  for u=x+1,x+w-5,8 do
    box(u,y,6,1,ice[5])
    box(u,y+2,3,1,wood[5])
    if u%3==0 then
      box(u+1,y-1,4,1,ice[6])
      box(u,y+1,1,3,ice[3])
    elseif u%5==1 then
      box(u+3,y+1,2,2,ice[4])
      box(u+4,y+2,1,4,ice[3])
    else
      box(u,y+1,3,1,wood[6])
    end
  end
  if balusters then rail(x+1,y-1,w-2,5) end
end

local function stairs(x,y,r,b)
  local d = r>x and 1 or -1
  local n = abs(r-x)
  line(x,y+3,r,b+3,wood[1])
  line(x,y-5,r,b-5,wood[3])
  line(x,y-6,r,b-6,wood[6])
  for i=0,n do
    local u,v=x+i*d,y+round((b-y)*(i//2*2)/n)
    box(u,v,1,3,wood[4])
    dot(u,v,ice[4])
    if i%6==0 then line(u,v-6,u,v+2,wood[3]) end
  end
end


-- Brass bells at the bridge heads below little snow roofs. The low
-- post on the opposite side carries a shuttered harbour lamp.
local function bell(x,y)
  box(x-6,y-2,13,4,stone[1])
  box(x-6,y-2,11,2,stone[4])
  box(x-5,y-14,2,12,wood[3])
  box(x+4,y-14,2,12,wood[2])
  box(x-5,y-13,1,10,wood[6])
  box(x-6,y-14,13,3,wood[2])
  line(x,y-12,x,y-5,wood[2])
  poly(brass[1],x-3,y-5,x-1,y-10,x+1,y-10,x+3,y-5)
  box(x-1,y-9,2,4,brass[3])
  dot(x-1,y-9,brass[5])
  box(x-3,y-6,7,1,brass[4])
  dot(x,y-4,brass[2])
  poly(roof[2],x-7,y-14,x-2,y-18,x,y-23,x+2,y-18,x+7,y-14)
  line(x-7,y-15,x-1,y-19,ice[5])
  line(x-1,y-19,x,y-23,ice[5])
  line(x+3,y-18,x+7,y-15,ice[3])
  box(x-2,y-15,6,1,roof[4])
  box(x-1,y-24,3,2,brass[3])
  dot(x-1,y-24,brass[4])
end

local function lampstand(x,y)
  box(x-1,y-8,3,8,wood[2])
  line(x-1,y-8,x-1,y-1,wood[5])
  box(x-2,y-12,5,6,wood[2])
  box(x-1,y-11,3,4,lamp[3])
  box(x-1,y-11,2,3,lamp[5])
  box(x-2,y-13,5,1,ice[4])
  box(x-1,y-14,2,1,brass[3])
end

spur(645,96,12,45)
spur(658,134,12,25)
spur(1121,103,7,30)
spur(1106,115,10,37)
grove(1110,124,{10,15})
spur(1186,63,12,31)
viaduct(656,82,22,{110,149,106})
viaduct(1120,76,24,{97,138,99})
bell(701,82)
lampstand(1122,75)
grove(512,61,{8,16,19,12})
grove(562,54,{11,17,13})
grove(1174,70,{17,24,19})
grove(1229,61,{14,18,11})
deck(518,53,40,9)
deck(551,44,19,8)
deck(565,58,34,8)
deck(596,65,26,8)
deck(620,74,26,9)
deck(640,83,21,9)
hall(520,52,24,12)
spire(544,52,35)
hall(550,43,20,12)
house(567,57,32,1,15,20)
chimney(598,60,23,true)
hall(598,64,24,13)
house(619,73,27,1,13,10)
hall(645,82,16,11)
stairs(493,85,518,53)
deck(1162,77,26,9)
deck(1177,59,28,9)
deck(1199,47,37,8)
deck(1234,66,23,8)
deck(1254,80,24,10)
hall(1163,76,24,11)
house(1178,58,25,1,11,15)
hall(1200,46,30,14)
spire(1230,52,38)
house(1236,65,21,1,10)
hall(1256,79,22,12)
stairs(1254,80,1234,66)

-- The double row of workshops tucked below the high street.
house(483,84,26,1,11,15)
deck(480,85,31,11)
spur(616,83,9,31)
chimney(548,87,20,true)
hall(511,113,29,14)
deck(508,114,34,13)
house(535,107,33,2,13)
house(566,107,36,2,22,21)
deck(533,108,76,12)
stairs(512,115,480,143)
deck(1152,97,96,19)
hall(1161,96,32,12)
house(1186,96,31,1,16,17)
house(1215,96,27,2,15,14)
rail(1153,96,27,4)
stairs(1248,98,1272,121)



-- One jib swivels out over the harbour to take a crate. The other
-- tackles hang empty over the ribs of boats still on the stocks.
local function derrick(x,y,h,reach,drop,cargo)
  local d = reach<0 and -1 or 1
  local t = x+reach
  local v = y-h
  local p = v+h//3
  line(x-d*4,v+5,t,v+1,wood[2])
  line(x-d*4,v+4,t,v,wood[5])
  line(x+3*d,p+8,t,v+1,wood[2])
  line(x+3*d,p+9,t,v+2,wood[4])
  for i=-1,2 do line(x,p+i,t,v+i,wood[i+3]) end
  line(x,p-1,t,v-1,brass[3])
  line(t-d*4,v,t-d*9,v+2,brass[4])
  box(x-3,v,7,h,wood[1])
  box(x-2,v,4,h-1,wood[4])
  box(x-2,v,1,h-2,wood[6])
  box(x,v+3,1,h-5,wood[2])
  for _,u in ipairs({v+1,p,y-9,y-4}) do
    box(x-4,u,9,3,wood[2])
    box(x-4,u,6,1,brass[3])
    dot(x-2,u,brass[5])
  end
  local drum=x-5*d
  c:circle(drum,y-10,4,wood[1],true)
  c:circle(drum,y-10,3,wood[4],true)
  c:circle(drum,y-10,2,wood[2],true)
  dot(drum-1,y-11,brass[4])
  line(x+3*d,y-11,x+10*d,y-1,wood[2])
  line(x+2*d,y-11,x+9*d,y-1,wood[5])
  line(t,v,t,v+drop,wood[2])
  for _,u in ipairs({x,t}) do
    c:circle(u,v,2,wood[2],true)
    box(u-1,v-1,3,2,brass[3])
    dot(u-1,v-1,brass[5])
    box(u-1,v-2,2,1,brass[4])
  end
  local b=v+drop
  box(t-1,b-2,3,4,wood[2])
  box(t-1,b-2,2,2,brass[3])
  dot(t-1,b-2,brass[5])
  if cargo then
    for j=-1,1,2 do line(t,b+2,t+j*4,b+5,wood[2]) end
    box(t-5,b+5,11,7,wood[2])
    box(t-4,b+6,9,5,wood[4])
    box(t-5,b+5,10,1,wood[7])
    for u=t-3,t+3,3 do line(u,b+6,u,b+10,wood[3]) end
  else
    box(t,b+2,1,3,wood[2])
    box(t,b+4,2,1,wood[3])
    dot(t+1,b+3,wood[2])
  end
end

-- Sweep of a local launch. Each rib carries a sunlit lip, an inset plank
-- follows the rise of the bow and shoring holds the boat level.
local function slip(x,y,w,d)
  local h = w//5
  local function at(i) return d<0 and x+w-i or x+i end
  local function sheer(i)
    return y-h-round(h*(.5*max(0,1-i/(w*.26))^2+max(0,(i/w-.69)/.31)^2*.85))
  end
  for i=5,w-7,9 do
    local u=at(i)
    box(u-1,y-7,3,7,wood[2])
    line(u,y-1,u-3,y-5,wood[3])
    line(u,y-1,u+3,y-5,wood[5])
    line(u-1,y-6,u-1,y-2,wood[5])
  end
  for i=2,w-5,7 do
    local u,v=at(i),sheer(i)
    local height=min(12,h+2-(i*13)%4)
    for j=0,height do
      local a=u+round(j*j*.039)*d
      box(a-1,v-j,3,1,wood[2])
      dot(a-1,v-j,wood[6])
      if j==height then dot(a,v-j,brass[4]) end
    end
  end
  for i=0,w do
    local u,v=at(i),sheer(i)
    local bottom = max(v+1,y-4-round((y-4-v)*(.8*max(0,1-i/(w*.19))^2+max(0,(i/w-.67)/.33)^2)))
    box(u,v,1,bottom-v+1,wood[2])
    box(u,v,1,min(3,bottom-v),wood[4])
    dot(u,v,wood[7])
    if bottom-v>4 then dot(u,v+3,wood[3]) end
    if i%7==3 then dot(u,v+1,brass[4]) end
  end
  line(at(w),sheer(w)-1,at(w)+2*d,sheer(w)-5,wood[2])
  box(at(w)+2*d-1,sheer(w)-6,3,2,brass[3])
end

local function launch(x,y,w,d,sail)
  local m=x+w//2
  local function at(i) return d<0 and x+w-i or x+i end
  if sail then
    local top=y-w
    line(m,top,m,y-4,wood[2])
    line(m-1,top+3,m-1,y-7,wood[5])
    line(m,top+2,at(2),y-6,stone[1])
    line(m,top+4,at(w-2),y-6,stone[2])
    poly(stone[3],m,top+4,at(w*3//4),y-13,at(w-5),y-7,m,y-9)
    poly(stone[6],m,top+4,at(w*3//4),y-13,at(w-8),y-9,m,y-10)
    poly(ice[4],m-3*d,top+10,at(5),y-10,m-3*d,y-12)
    pennant(m,top-2,8)
  else
    box(m-7,y-10,13,6,wood[2])
    box(m-8,y-11,15,2,ice[4])
    for i=m-6,m+2,4 do box(i,y-9,3,3,lamp[4]) end
    box(m+2,y-14,3,4,brass[1])
    box(m+2,y-14,3,1,wood[2])
    line(at(5),y-14,at(5),y-4,wood[3])
  end
  for i=0,w do
    local v=y-4-round(2*max(0,1-i/5)+3*max(0,(i-w+8)/8)^2)
    local b=y-round(4*max(0,1-i/5)+6*max(0,(i-w+9)/9)^2)
    box(at(i),v,1,b-v+1,roof[1])
    dot(at(i),v,brass[3])
    dot(at(i),v+1,wood[3])
  end
  wash(x+3,x+w-2,y+1)
  box(x-1,y,w//3,1,lake[5])
  box(x+w-4,y-1,5,1,lake[5])
end

local function stack(x,y,n)
  for i=1,n do
    local u=x+((i-1)%2)*8
    local v=y-6*((i-1)//2+1)
    box(u,v,8,6,wood[2])
    box(u+1,v,6,5,wood[4])
    box(u,v,7,1,wood[6])
    line(u+1,v+4,u+5,v+1,wood[5])
  end
end

-- At the west dock a second boat is being framed beneath the first.
hall(463,142,38,12)
spire(457,148,34,true)
deck(451,143,52,15)
stairs(497,143,523,165)
stairs(554,108,568,128)
house(507,164,29,1,15,15)
hall(535,164,26,12)
deck(505,165,61,13)
rail(551,164,15,5)
deck(558,129,54,10)
stack(578,129,3)
stairs(611,129,629,151)
grove(644,148,{14,18,11})
deck(605,151,95,28)
lampstand(696,150)
slip(636,151,49,1)
derrick(626,151,50,33,18)
stack(606,151,2)
rail(664,150,34,6)
stairs(691,151,712,174)
deck(700,174,16,14)
house(561,179,35,2,18,17)
deck(557,180,51,14)
hall(593,189,34,13)
deck(591,190,43,12)
deck(635,196,86,17)
slip(676,196,37,1)
derrick(666,196,32,19,10)
stack(638,196,3)
rail(643,195,32,5)
rail(698,195,21,5)
stairs(483,143,456,181)
deck(416,181,74,21)
stack(464,181,3)
derrick(446,181,36,-26,15)
house(484,193,25,1,13)
hall(510,193,36,13)
deck(475,194,88,16)
stack(550,194,2)
launch(414,216,34,-1,false)
launch(568,216,28,1,true)

-- The east quay is unloading timber. Its galleries carry the route
-- around the back of the bluff to the smaller fishing harbour.
spur(1254,84,10,28)
deck(1266,121,42,28)
house(1270,120,28,1,16,19)
deck(1148,142,114,19)
derrick(1174,142,36,-21,18,true)
slip(1184,142,43,-1)
hall(1233,141,27,15)
rail(1224,141,37,5)
stairs(1259,142,1281,162)
stairs(1170,142,1142,165)
deck(1110,167,38,21,true)
stack(1120,167,3)
lampstand(1112,166)
house(1158,178,28,1,13,13)
hall(1188,178,28,12)
house(1218,178,31,2,16,16)
deck(1152,179,103,16)
deck(1269,162,50,26)
derrick(1297,162,35,24,17)
stack(1275,162,3)
stairs(1285,162,1263,189)
deck(1126,201,87,13)
derrick(1139,201,29,-17,12)
slip(1151,201,35,1)
stack(1191,201,3)
rail(1170,200,40,5)
hall(1262,191,30,13)
deck(1256,192,60,18)
stack(1295,192,4)
rail(1290,191,22,6)
launch(1225,216,28,-1,false)


-- Above the western channel the tide clock has two stories of louvers,
-- a copper cupola and a large brass dial facing the berths.
local function tideclock(x,y)
  local v=y-46
  box(x-11,v,23,47,roof[1])
  box(x-10,v,20,47,wood[3])
  box(x-7,v,14,47,wood[2])
  for _,u in ipairs({x-10,x-8,x+6,x+8}) do
    box(u,v,1,47,wood[5])
    for h=v+15,y,6 do box(u,h,2,1,wood[2]) end
  end
  for i=0,1 do
    local h=y-14-i*13
    box(x-11,h,23,2,wood[1])
    box(x-10,h,21,1,wood[5])
    for j=-1,1 do pane(x-1+j*4,h+3,3,7,2) end
    line(x-7,h+5,x+6,h+5,wood[4])
  end
  for i,k in ipairs({roof[1],wood[4],brass[3],wood[2],brass[2],lamp[4]}) do
    c:circle(x,v,15-i,k,true)
  end
  c:circle(x-1,v-1,7,lamp[5],true)
  for j=0,11 do
    local t=j*math.pi/6
    line(x+math.cos(t)*8,v+sin(t)*8,x+math.cos(t)*9,v+sin(t)*9,wood[3])
  end
  line(x,v,x+6,v-3,wood[1])
  line(x,v,x-4,v-4,wood[2])
  box(x-1,v-1,3,3,brass[2])
  dot(x-1,v-1,brass[4])
  for j=-1,1,2 do
    local u=x+13*j
    line(u,v+8,u,v-14,wood[2])
    box(u-1,v-15,3,3,brass[3])
    dot(u-1,v-15,brass[5])
  end
  for i=-10,10 do
    local h = round(9*math.sqrt(1-(i/10)^2))
    box(x+i,v-14-h,1,h+1,wood[2])
    if h>1 then box(x+i,v-13-h,1,h-1,i<3 and brass[3] or brass[2]) end
  end
  c:ellipse(x-5,v-18,2,3,brass[4],true)
  for j=-1,1,2 do line(x+j*3,v-22,x+j*6,v-14,brass[1]) end
  line(x,v-22,x,v-14,brass[4])
  box(x-13,v-14,27,4,wood[2])
  box(x-12,v-14,25,2,ice[4])
  box(x-11,v-15,12,2,ice[6])
  box(x-2,v-26,5,4,wood[2])
  box(x-1,v-26,2,3,brass[3])
  line(x,v-22,x,v-31,brass[2])
  dot(x,v-31,brass[5])
end

-- The old channel. An opening in the piers frames a waterfall in the
-- long view. The shore is low and broken on the far side of the span.
cliff({0,55,18,55,23,67,48,67,56,81,73,81,79,99,94,100,98,125,
  107,140,111,160,119,164,129,183,135,187,144,211},211,4.35)
cliff({0,112,29,113,38,126,69,126,81,144,96,177,106,180,118,214},214,3.8)
cliff({191,211,198,200,204,182,214,178,222,141,226,139,230,115,246,115,
  251,127,263,128,271,158,287,172,297,190,309,191,315,212},212,4.65)
wash(0,142,213)
wash(191,315,213)
grove(57,80,{13,15,12})
grove(227,116,{12,19,23,20,14,8})
grove(258,128,{15,17,14})
grove(279,172,{8,12,16,11})
spur(28,85,12,34)
spur(251,150,13,38)
viaduct(85,114,24,{140,159,192,211,211,179,144})
for _,u in ipairs({157,181}) do wash(u-4,u+6,211) end
for _,u in ipairs({109,157,205}) do lampstand(u,114) end
deck(0,55,23,8)
house(0,54,23,2,11,19)
hall(0,83,27,16)
hall(52,80,22,14)
house(70,98,23,1,11,13)
deck(67,99,33,12)
stairs(68,99,47,83)
tideclock(38,84)
deck(0,85,63,14)
rail(0,84,21,5)
house(1,111,26,1,16)
hall(27,124,39,14)
deck(0,112,32,12)
deck(24,125,47,14)
stairs(74,114,84,114)
stairs(71,125,80,114)
house(67,154,33,1,18,15)
hall(0,154,38,13)
deck(0,155,102,17)
stack(39,155,4)
rail(19,154,46,5)
stairs(89,155,76,190)
deck(16,190,135,23)
derrick(95,190,32,27,11)
slip(104,190,42,1)
stack(65,190,5)
house(22,189,34,1,15,13)
rail(45,189,45,5)
launch(100,217,35,1,false)

spire(235,114,32,true)
hall(245,127,22,11)
deck(244,128,26,12)
stairs(270,128,249,150)
deck(209,151,47,18)
house(216,150,25,1,12)
stairs(251,151,281,186)
hall(240,185,29,12)
deck(209,186,77,18)
derrick(219,186,29,-17,12)
stack(270,186,3)
rail(260,185,24,5)
launch(266,214,32,-1,true)
launch(347,213,30,1,false)


-- The eastern road rises steeply, so a heated cabin carries the shift
-- from the water stairs to the signal house. Its two ropes share the sag.
local function lift(x,y,r,b,position)
  local function height(u)
    local f=(u-x)/(r-x)
    return y+round(f*(b-y)+19*f*(1-f))
  end
  for u=x+1,r do
    local h,k=height(u-1),height(u)
    line(u-1,h,u,k,wood[2])
    line(u-1,h+3,u,k+3,stone[1])
  end
  local m,v=position,height(position)
  for _,u in ipairs({x,r,m-3,m+3}) do
    c:circle(u,height(u)+1,2,wood[2],true)
    dot(u-1,height(u),brass[4])
  end
  line(m-3,height(m-3)+2,m,v+8,wood[2])
  line(m+3,height(m+3)+2,m,v+8,wood[2])
  line(m,v+6,m,v+9,wood[2])
  box(m-8,v+9,17,13,wood[2])
  box(m-7,v+11,15,10,wood[4])
  box(m-10,v+9,21,3,wood[2])
  box(m-10,v+8,20,2,ice[4])
  box(m-7,v+8,10,1,ice[6])
  for i=-1,1 do pane(m+5*i-1,v+13,3,5,1) end
  box(m-6,v+20,13,1,brass[3])
  box(m-7,v+22,15,1,roof[1])
end

-- A signal lantern at the east lip of the pass, with a brass storm hood.
local function lantern(x,y)
  poly(wood[2],x-14,y,x-9,y-38,x+9,y-38,x+14,y)
  poly(stone[3],x-13,y,x-8,y-38,x+6,y-38,x+9,y)
  poly(stone[4],x-13,y,x-8,y-38,x-4,y-38,x-6,y)
  for i=0,2 do
    local v=y-8-i*11
    local w=12-i
    box(x-w,v,2*w+1,3,wood[2])
    box(x-w,v,2*w-3,1,wood[5])
    box(x-w+1,v+1,w,1,wood[4])
    box(x-3,v-6,5,6,stone[1])
    box(x-2,v-5,3,5,i==1 and roof[2] or lamp[3])
    box(x-2,v-5,2,3,i==1 and roof[3] or lamp[5])
  end
  box(x-10,y-53,21,17,wood[2])
  for j=-2,2 do pane(x-9+4*(j+2),y-51,3,11,2) end
  box(x-9,y-49,19,1,wood[4])
  box(x-14,y-39,29,4,wood[2])
  box(x-14,y-39,28,2,wood[5])
  box(x-14,y-39,19,1,brass[4])
  rail(x-14,y-39,28,7)
  poly(roof[1],x-13,y-53,x-6,y-59,x,y-67,x+6,y-59,x+13,y-53)
  poly(roof[3],x-11,y-54,x-5,y-59,x,y-67,x-2,y-54)
  line(x-11,y-55,x-5,y-60,ice[6])
  line(x-4,y-61,x,y-67,ice[5])
  box(x-13,y-54,27,2,wood[2])
  box(x-12,y-54,19,1,brass[3])
  line(x,y-66,x,y-75,wood[2])
  box(x-1,y-68,3,2,brass[3])
  pennant(x,y-74,17)
end

-- Gull landing. Two launches lie to the inside of a short breakwater.
-- Beyond it the rock falls away, opening the long view of the summits.
cliff({1375,211,1382,192,1393,184,1399,168,1410,167,1416,149,
  1433,149,1438,156,1444,177,1453,178,1462,200,1474,211},211,4.7)
wash(1374,1474,212)
grove(1414,150,{10,18,14,25,18,14})
grove(1445,179,{12,16,10})
hall(1398,167,25,12)
house(1417,167,23,1,11,15)
deck(1395,168,48,13)
stairs(1407,168,1385,188)
deck(1362,189,62,20)
lampstand(1365,188)
rail(1390,188,30,6)
stack(1370,189,3)
deck(1425,197,47,15)
derrick(1445,197,26,18,11)
launch(1340,215,32,-1,true)
launch(1409,215,35,1,false)
launch(1518,215,43,-1,true)

-- The ascent. The cable runs in front of the ravine, clear of the peak.
cliff({1576,212,1592,196,1604,190,1616,179,1619,164,1625,161,
  1631,143,1645,143,1654,167,1678,181,1687,161,1693,131,
  1706,112,1712,78,1721,66,1736,66,1743,62,1767,62,1775,50,1791,50},212,4.35)
cliff({1664,211,1685,173,1704,164,1712,125,1727,124,1734,108,
  1755,108,1772,96,1791,96},214,3.8)
wash(1576,1792,213)
grove(1596,194,{13,19,11,17,21,13})
grove(1629,149,{9,14,24,16})
grove(1692,140,{13,17,16,19})
grove(1710,95,{19,22,17,26})
grove(1774,50,{17,28,21,25,20})
spur(1725,72,17,42)
spur(1751,115,13,49)
spur(1651,170,11,38)
deck(1713,66,55,14)
hall(1714,65,21,14)
house(1768,49,26,1,14,21)
deck(1767,50,26,9)
lantern(1751,82)
deck(1735,83,34,13)
stairs(1769,84,1782,96)
house(1763,95,34,1,19,18)
deck(1759,96,34,19)
house(1616,151,35,1,16,15)
deck(1613,152,42,19)
lift(1634,135,1713,55,1675)
stairs(1654,152,1676,177)
deck(1669,177,37,18)
hall(1699,165,37,14)
deck(1697,166,42,17)
stairs(1706,166,1689,177)
hall(1718,124,29,12)
house(1744,124,28,1,16)
deck(1715,125,61,13)
stairs(1716,125,1694,149)
deck(1692,149,24,11)
stack(1701,149,2)
hall(1767,163,26,13)
deck(1762,164,31,20)
deck(1606,198,75,15)
derrick(1630,198,32,-21,14)
stack(1641,198,4)
rail(1640,197,38,5)
deck(1687,195,105,19)
derrick(1753,195,49,-29,18,true)
slip(1701,195,42,-1)
stack(1766,195,6)
rail(1745,194,44,5)
launch(1626,218,40,-1,false)

return s
