-- Veyra. The courier bridge in summer, 768 × 145 in side elevation.
-- Visual target: veyra-v3
local palette = {table.unpack((require("palette")))}
local function ramp(name,shades)
  local colors = {}
  for hex in shades:gmatch("%x+") do
    local k = name..(#colors+1)
    colors[#colors+1] = k
    palette[#palette+1] = {k, "#"..hex}
  end
  return colors
end
local stone = ramp("ivory", "344267 485783 666c99 868cbc a4a7c7 c6bed0 e8d3c8 ffeac9 fff8dc fffef2")
local gold = ramp("gilt", "543652 8b4847 b26438 e49639 fabe45 ffdf79 fff9c6")
local red = ramp("berry", "863965 b03769 d7386d ee4576 fd6487 ff929b ffc5aa")
local yellow = ramp("saffron", "af5843 d37d2c eb9626 fbb718 ffd733 ffed64 fff9b0")
local teal = ramp("dome", "273c68 245683 147aa4 259ec1 5bc8d4 a5ece7")
local leaves = ramp("leaf", "214d6b 166360 40894a 86b93b b5db3c f0f566")
local flower = ramp("petal", "703880 ad57b9 f397de ffe6fe")
local haze = {}
for i=1,#palette do
  local k,hex=table.unpack(palette[i])
  if k:match("^ivory") or k:match("^dome") then
    haze[k]={[0]=k}
    for level=1,11 do
      local name=k.."mist"..level
      haze[k][level]=name
      palette[#palette+1]={name,hex..string.format("%02x",255-level*21)}
    end
  end
end
local motion = require("arcane.motion")
local s = px.sprite{w=768,h=145,palette=palette}
local c = s:layer("Span")
local function round(x) return math.floor(x+.5) end
local function wave(t) return math.sin(2*math.pi*t) end
local function stripe(x,y,w,...)
  for i,k in ipairs({...}) do c:fill(x,y+i-1,w,1,k) end
end

-- Two cables drop from the outer piers to the low wire rail.
local function stays(x,d)
  for i=0,96 do
    local y = round(30-17*(1-i/96)^2)
    if i%12==0 then
      c:line(x+d*i,y,x+d*i,30,stone[4])
      c:px(x+d*i,y,gold[4])
    else
      c:px(x+d*i,y,stone[2])
    end
  end
end
stays(36,1)
stays(732,-1)

-- Leave the runners a clear landing at y36. Narrow pin joints between
-- the plates cast cool shadows down the side of the deck.
stripe(21,36,726,stone[8],stone[6],stone[5],stone[4],stone[3],stone[2])
c:fill(23,30,722,1,gold[2])
for x=24,732,12 do
  c:fill(x,31,1,5,stone[2])
  c:px(x,30,gold[6])
  c:px(x-1,31,gold[3])
  c:px(x+1,31,gold[3])
  c:px(x,35,gold[3])
  c:fill(x,37,1,4,stone[3])
  c:fill(x+1,37,1,2,stone[7])
  c:fill(x+3,37,2+x%5,1,stone[7])
  c:fill(x+8,39,4,1,stone[3])
  c:fill(x+1,30,3+x%7,1,gold[4])
  if x%24==0 then
    c:fill(x+1,36,7,1,gold[6])
    c:fill(x+8,41,4,1,stone[3])
  end
  if x%36==12 then
    c:fill(x,29,2,7,gold[2])
    c:fill(x,29,1,6,gold[5])
    c:fill(x-1,30,3,1,gold[4])
    c:px(x,29,gold[7])
    c:fill(x-1,35,3,1,gold[2])
    stripe(x-2,41,5,stone[2],gold[3])
    c:fill(x-1,43,3,1,stone[2])
  end
end

-- The two swags nearest the lift have a shorter drop than the rest.
local function swag(x,w,cloth,drop)
  for i=0,w do
    local u=i/w
    local dip=4*u*(1-u)
    local top=round(37+3*dip)
    local hem=round(38+(drop or 10)*dip)
    local depth=hem-top
    for v=0,depth do
      local tone
      if v==0 then tone=5
      elseif v==depth then tone=2
      elseif v==1 then tone=3
      elseif v==depth-1 then tone=4
      elseif v==round((.36+.14*u)*depth) then tone=6
      elseif v==depth-2 then tone=3
      else tone=5 end
      if u>.68 or (u<.21 and v<3) then tone=math.max(1,tone-1) end
      c:px(x+i,top+v,cloth[tone])
    end
  end
  for _,u in ipairs({x,x+w}) do
    c:fill(u-1,37,3,2,gold[2])
    c:px(u-1,37,gold[7])
    c:px(u,37,gold[5])
  end
end

-- Beneath each gate, a stone rib turns upwards under the
-- first plates. The lower courses lose their colour in the spray.
local function abutment(x,d)
  for i=0,45 do
    local u=x+d*(12+i)
    local rise=1-math.sqrt(1-(1-i/45)^2)
    local height,band,lip=round(37*rise),round(29*rise),round(23*rise)
    c:line(u,41,u,42+height,stone[2])
    c:line(u,41,u,41+band,stone[4])
    c:px(u,41+band,stone[7])
    if lip>0 then c:line(u,41,u,40+lip,stone[5]) end
    if i==12 or i==24 then c:line(u,41,u,42+height,stone[3]) end
  end
  -- Chamfered sides and a sunlit rim on each course.
  for y=42,144 do
    for i=-14,14 do
      local u=x+i
      local v=(y-49)%9
      local p=(i+(y-49)//9*5)%11
      local k
      if i==-14 or i==14 then k=2
      elseif i==-13 or i==-9 or i==10 then k=9
      elseif i<-10 or i>10 then k=i<0 and 7 or 4
      elseif i==-10 or i==9 then k=3
      elseif i>7 then k=5
      elseif i<-6 then k=7
      else k=i<1 and 8 or 7 end
      if v==0 then k=k-2
      elseif v==1 then k=k+1
      elseif p==0 and math.abs(i)<9 then k=k-1
      elseif y<54 then k=k-3 end
      c:px(u,y,stone[math.max(1,k)])
    end
  end
  for _,u in ipairs({x-6,x,x+6}) do
    for _,y in ipairs({58,99}) do
      local h=u==x and 23 or 19
      local top=u==x and y-3 or y
      c:fill(u-2,top+2,5,h,stone[9])
      c:fill(u-2,top+1,4,h,stone[3])
      c:fill(u-1,top,2,h,stone[3])
      c:fill(u-1,top+2,3,h-2,stone[1])
      c:fill(u,top+4,2,h-4,teal[2])
      c:fill(u+1,top+6,1,h-6,teal[3])
      c:fill(u-2,top+9,4,1,stone[5])
      c:fill(u-2,top+1+h,5,1,stone[5])
    end
  end
  stripe(x-16,82,33,stone[9],stone[5],stone[3])
  stripe(x-17,85,35,stone[8],stone[6],stone[3])
  stripe(x-16,88,33,stone[4],stone[3])
  stripe(x-15,90,31,stone[5],stone[6])
  stripe(x-18,45,37,stone[6],stone[4],stone[2])
  stripe(x-16,48,33,stone[7],stone[5],stone[4])
  stripe(x-20,40,41,stone[5],stone[2],stone[3],stone[8],stone[6],stone[3])
  stripe(x-22,36,45,stone[9],stone[7],stone[6],stone[3],stone[5])
  stripe(x-23,38,47,gold[6],gold[4],gold[2])
  for _,k in ipairs({-12,0,12}) do
    stripe(x+k-2,38,5,gold[3],gold[2],gold[1],gold[3],gold[2])
    stripe(x+k-1,38,3,gold[7],gold[5],gold[3],gold[6],gold[4],gold[2])
    c:px(x+k-1,39,gold[7])
  end
end
abutment(24,1)
abutment(743,-1)

-- A small domed tollhouse at each end. Light comes through the open
-- arch behind the runners and glances off the ribs above the entrance.
local function gate(x)
  c:fill(x-16,14,33,22,stone[2])
  c:fill(x-15,15,30,21,stone[7])
  c:fill(x-14,17,5,17,stone[9])
  c:fill(x+8,17,7,17,stone[5])
  c:fill(x-15,15,31,4,stone[4])
  for i=-10,10 do
    local v=round(math.sqrt(100-i*i))
    for j=-v,8 do
      local r = math.sqrt(i*i+math.min(j,0)^2)
      local k
      if r>9.6 then k=stone[4]
      elseif r>8.5 then k=stone[i+j*.3>2 and 7 or 9]
      elseif r>7.5 then k=stone[5]
      elseif r>6.5 then k=stone[1]
      else k=stone[j<0 and 2 or 3] end
      c:px(x+i,27+j,k)
    end
  end
  c:fill(x-5,25,9,11,teal[2])
  c:fill(x-4,24,7,2,teal[2])
  c:fill(x-3,23,5,1,teal[2])
  c:fill(x-4,28,2,8,teal[4])
  c:fill(x-4,30,1,6,teal[5])
  c:fill(x+2,25,1,11,teal[3])
  for _,d in ipairs({-1,1}) do
    local u=x+d*13
    c:fill(u-2,20,5,14,stone[4])
    c:fill(u-2,21,1,11,stone[9])
    c:fill(u-1,20,3,13,teal[1])
    c:fill(u-1,21,2,11,teal[3])
    c:fill(u-1,22,2,5,teal[4])
    stripe(u-1,23,3,gold[3],gold[5],gold[2])
    c:px(u,22,gold[6])
    c:px(u,26,gold[4])
    stripe(u-3,33,7,stone[9],stone[5],stone[6])
    stripe(u-2,18,5,stone[9],gold[4],gold[2])
  end
  stripe(x-2,17,5,gold[4],gold[2])
  stripe(x-1,18,3,gold[6],gold[4],gold[2])
  for i=-15,15 do
    local v=math.sqrt(1-(i/15)^2)
    local h=round(10*v)
    for j=0,h do
      local span=15*math.sqrt(1-(j/10)^2)
      local u=span>0 and i/span or 0
      local light=round(2.6-.9*u+.12*j-1.3*wave(.62*u))
      local k=teal[math.min(6,math.max(1,light))]
      if j==h then k=i>6 and gold[3] or gold[6]
      elseif j==0 then k=teal[2]
      elseif i==round(.63*span) or i==round(-.63*span) or i==0 then
        k=i>0 and gold[4] or gold[6]
      elseif i==1 or i==round(.63*span)+1 then k=teal[1] end
      c:px(x+i,14-j,k)
    end
  end
  stripe(x-18,14,37,stone[9],gold[4],gold[2],stone[3])
  stripe(x-1,1,3,gold[3],gold[5],gold[2],gold[5])
  c:px(x-1,1,gold[7])
  c:px(x+1,3,gold[1])
end
gate(24)
gate(743)

-- A few trailing flowers carry the colour of the gardens out over
-- the river. They grow away from the dry cable sockets.
local function garden(x,y,shoots)
  local key={
    a=leaves[1],b=leaves[2],c=leaves[3],d=leaves[4],e=leaves[5],f=leaves[6],
    p=flower[1],q=flower[2],r=flower[3],s=flower[4],
  }
  for _,spray in ipairs(shoots) do
    local u,v,h=table.unpack(spray)
    u,v=x+u,y+v
    for j=h,1,-1 do
      local r=u+round(wave(j*.115+u*.14))
      local side=j%2==1 and 1 or -1
      c:px(r,v+j,leaves[2])
      c:px(r+side,v+j,leaves[3])
      if j%3==0 then c:px(r-1,v+j-1,leaves[5]) end
    end
    c:grid(u-3,v-2,{
      "..fd...","defddc.","ceecbbb",".dcbba.",".cbb.a.",
    },key)
    if h>4 then
      c:grid(u-3,v-2,{".s..r.","rsrrsp",".rqpq.","..p..."},key)
    end
  end
end
garden(13,44,{{-7,1,3},{-4,0,9},{0,1,4},{3,-1,6},{7,0,3}})
garden(752,44,{{-6,1,2},{-1,0,7},{2,-1,3},{5,1,10},{9,0,3}})

for _,x in ipairs({72,156,240,312,480,564,648}) do swag(x,24,yellow) end
for _,x in ipairs({108,192,276,516,600,684}) do swag(x,24,red) end
swag(348,24,red,7)
swag(432,24,red,7)

-- The lowest windows disappear into the spray behind the street.
for _,x in ipairs({24,743}) do
  for y=57,144 do
    for u=x-17,x+17 do
      local k=c:get(u,y)
      if haze[k] then
        local level=math.max(0,math.floor((y-54+3*wave(.032*u+.019*y))/7))
        c:px(u,y,haze[k][level])
      end
    end
  end
end

-- Leave a window onto the far lift between the fourth and fifth poles.
-- Each row gives the mast position, cloth length, dye and gust delay.
local flags={
  {108,4,30,yellow,.13},{228,3,29,red,0},{336,3,30,red,.89},
  {408,3,27,red,.80},{540,4,28,yellow,.67},{660,3,29,red,.54},
}
for _,f in ipairs(flags) do
  local x,y=f[1],f[2]
  c:fill(x,y,2,36-y,gold[1])
  c:fill(x,y,1,36-y,gold[4])
  c:fill(x,y+3,1,6,gold[6])
  c:fill(x,y+9,1,2,gold[3])
  c:px(x,y+11,gold[6])
  stripe(x-1,29,4,gold[6],gold[2])
  stripe(x-1,33,4,gold[4],gold[3],gold[1])
  c:fill(x,30,1,5,gold[6])
  c:grid(x-1,y-2,{".II.","ISGi","iGai",".ii."},
    {I=gold[2],S=gold[7],G=gold[5],i=gold[1],a=gold[3]})
end

-- A ripple travels out along the upper pennon. The loose lower strip
-- lifts a little later and shows between its folds.
local function pennant(x,y,width,dye,phase)
  local w = width+round(wave(phase))
  for i=0,w do
    local u=i/w
    local q=phase-.92*u
    local drift=3.4*u*wave(q)
    local curl=wave(2*q-.08)
    local top=round(y+2+4.8*u+drift+curl*1.1*u)
    local tail=round(y+8+2.6*u+drift+1.45*u*wave(2*q-.24))
    local h=round(4.5-4*u^1.8)
    if i<w-2 then
      c:fill(x+2+i,tail,1,i<w-5 and 2 or 1,yellow[5])
      c:px(x+2+i,tail,drift>1 and yellow[3] or yellow[4])
    end
    local light=wave(q+.24)*u+.27*curl*u
    local tone=light>.37 and 3 or light<-.38 and 5 or 4
    c:fill(x+2+i,top,1,h+1,dye[tone])
    if i<w-2 then
      c:px(x+2+i,top,dye[tone+1])
      c:px(x+2+i,top+h,dye[tone-1])
    end
    if i<4 then
      c:px(x+2+i,y+3,dye[6])
      c:px(x+2+i,y+7,dye[3])
    end
  end
end
local function breeze(frame,t)
  c=s:cel("Span",frame)
  for _,f in ipairs(flags) do pennant(f[1],f[2],f[3],f[4],t+f[5]) end
end

-- Duplicate the bare bridge once per cel before flying the first flags.
-- A single layer keeps the large transparent strip cheap to render.
motion.loop(s,"Bridge",16,100,breeze)
breeze(1,0)
return s
