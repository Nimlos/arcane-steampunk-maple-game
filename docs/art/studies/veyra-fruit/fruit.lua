-- Veyra. The weigh house beside the winder, 120 × 108 side elevation.
-- Visual target: veyra-v3
-- The silk reaches over the cart lane. One pan still holds the last two apples.
local palette = {table.unpack((require("palette")))}
local function ramp(name, codes)
  local shades = {}
  for hex in codes:gmatch("%x+") do
    local tone = name .. (#shades+1)
    palette[#palette+1] = {tone,"#"..hex}
    shades[#shades+1] = tone
  end
  return shades
end

-- Neighbours share the exchange's gilt, coloured silk and planted ledges.
local gold = ramp("gilt", "48243c 773737 a14d2c d67c27 f4a530 ffd350 fff19b fffff1")
local silk = ramp("silk", "581f48 8d214b bb2751 e22a4d ff4f56 ff876f ffc69e ffe7be")
local wood = ramp("timber", "432f48 643c4c 804645 9c5a40 b76e40 dd934e ffb865 ffdb8d")
local cool = ramp("shade", "26213f 312c4b 393558 433f61 514c70 69618a 8982a4 bcb3c9")
local blue = ramp("indigo", "202344 213166 24498d 1865ad 2688cf 3cb0de")
local leaf = ramp("sprig", "1c2a48 174d55 177a51 579f2e a8d31d ddee20 fff954 fffda5")
local bloom = ramp("petal", "402657 763579 af4ea8 e76dc9 ffb1e0 ffe6f3 fffdf3")
local red = ramp("pippin", "721b38 a21c26 cd1e22 f12e23 ff5440 ff866b ffb68c fffde1")
local yellow = ramp("citrus", "80343b b34b1a e57d0a ffa907 ffd018 ffea45 fff694 ffffe7")
local curves = require("arcane.curves")
local s = px.sprite{w=120,h=108,palette=palette}
local c = s:layer("structures")
local ink = cool[1]
local function rows(x,y,w,...)
  for i,t in ipairs({...}) do c:fill(x,y+i-1,w,1,t) end
end
local function cols(x,y,h,...)
  for i,t in ipairs({...}) do c:fill(x+i-1,y,1,h,t) end
end

-- The shutter meets the gate behind the right post. Keep its full height
-- opaque across local columns 36–119 as the next delivery comes through.
local function stall()
  c:fill(36,29,84,79,cool[2])
  for x=38,111,8 do
    c:fill(x,38,7,44,cool[3])
    local y = 52+(x-38)//8
    c:fill(x,y,8,79-y,cool[4])
    c:fill(x,y+3,7,76-y,cool[5])
    c:fill(x,y+6,7,73-y,cool[6])
    c:fill(x,y+7,1,6,cool[7])
    c:fill(x,y+6,3,1,cool[5])
  end
  rows(37,39,81,ink,wood[3],wood[2],ink)
  rows(37,68,81,cool[4],cool[7],cool[5],cool[4])
  for _,x in ipairs({35,111}) do
    for _,d in ipairs(x==35 and {-1,1} or {-1}) do
      for j,t in ipairs({ink,gold[5],wood[4],ink}) do
        c:path(curves.cubic({x,55+j},{x+3*d,42+j},{x+9*d,38+j},
                            {x+17*d,35+j}),t)
      end
    end
    cols(x-3,32,76,ink,wood[6],wood[5],wood[4],wood[3],wood[2],ink)
    for _,y in ipairs({43,75,99}) do
      rows(x-4,y,9,ink,gold[6],gold[4],gold[3],ink)
      cols(x-3,y+1,3,gold[7],gold[5])
      cols(x+2,y+1,3,gold[3],gold[2])
      c:px(x-3,y+1,gold[8])
    end
    c:fill(x-2,48,1,11,wood[4])
    c:fill(x-2,59,1,13,wood[7])
    c:fill(x-1,58,2,15,wood[6])
    c:fill(x+1,60,1,11,wood[5])
  end
end

-- The long overhang throws shade across the open lane by the lift.
-- Fan the seams from one high pin, with a bright fold to each seam's left.
local function awning()
  local function fold(x)
    return curves.cubic({62,8},{62+(x-62)*.23,16},{x+(62-x)*.35,25},{x,29},64)
  end
  for i=1,8 do
    local edge = 2+(i-1)*14
    local t = i<=3 and 5 or i<=6 and 4 or 3
    for _,band in ipairs({{0,14,t},{1,5,t+1},{10,14,t-1},{13,14,t-2}}) do
      local a,b=fold(edge+band[1]),fold(edge+band[2])
      for j=#b,1,-1 do a[#a+1]=b[j] end
      c:poly(a,silk[band[3]])
    end
  end
  for x=2,114,14 do
    c:path(fold(x),gold[x<60 and 7 or 6])
  end
  rows(2,29,113,gold[7],gold[5],gold[2])
  for i=1,8 do
    local x = 2+(i-1)*14
    for j=0,13 do
      local depth=({3,5,6,7,8,8,8,8,8,8,7,6,5,3})[j+1]
      local t=({2,3,4,5,5,5,4,4,4,4,3,3,2,2})[j+1]-(i>5 and 1 or 0)
      c:fill(x+j,32,1,depth,silk[t])
      c:px(x+j,32,silk[t+1])
      c:px(x+j,31+depth,silk[math.max(1,t-1)])
      rows(x+j,32+depth,1,gold[j<6 and 7 or 5],gold[3],gold[1])
    end
    cols(x,31,9,gold[4])
    rows(x-1,38,3,gold[2],gold[6],gold[4],gold[1])
    c:px(x,42,gold[4])
  end
  c:grid(58,1,{
    "....i....",
    "...igi...",
    "..iWygi..",
    "..iygai..",
    "...iai...",
    "...igi...",
    "..iWggi..",
    ".iyggaai.",
    "ibbbbbbbi",
  },{i=ink,b=gold[2],a=gold[4],g=gold[5],y=gold[6],W=gold[8]})
end

local function lantern()
  c:grid(5,42,{
    ".....i.....",
    "....iYi....",
    "...iygai...",
    "..iygaabi..",
    ".iyYggaabi.",
    "ibbbbbbbbbi",
    ".iaoygoybi.",
    ".igWWgWyoi.",
    ".igWWgyyoi.",
    ".iaWygoybi.",
    "..bggaggb..",
    ".iyggaaaai.",
    "..ibbabbi..",
    "....igi....",
    ".....i.....",
  },{i=ink,b=gold[2],a=gold[4],g=gold[5],Y=gold[7],
     o=yellow[4],y=yellow[7],W=yellow[8]})
end

local function apple(x,y,fruit)
  c:grid(x-3,y-3,{
    ".bbibb.",
    "bfmMfmb",
    "bhfMMmd",
    "bMMmmds",
    "bmmmdsb",
    ".bddsb.",
    "..bbb..",
  },{i=wood[1],b=fruit[1],s=fruit[2],d=fruit[3],m=fruit[4],M=fruit[5],f=fruit[6],h=fruit[8]})
end

-- The scale hangs in the shade. The loaded pan draws the arm down
-- towards the gate. The empty space between the slings frames the pointer.
local function balance()
  cols(71,39,9,gold[1],gold[5],gold[3],gold[1])
  for j,t in ipairs({ink,gold[6],gold[4],gold[1]}) do
    c:line(54,41+j,90,45+j,t)
  end
  for _,endPoint in ipairs({{54,44},{90,48}}) do
    local x,y=table.unpack(endPoint)
    for _,d in ipairs({-1,1}) do
      c:line(x+d,y+1,x+8*d,y+13,ink)
      c:line(x,y+1,x+7*d,y+13,d<0 and gold[6] or gold[4])
    end
    c:grid(x-2,y-2,{
      ".iii.",
      "iYggi",
      "igbai",
      ".gai.",
      "..b..",
    },{i=ink,b=gold[2],a=gold[4],g=gold[5],Y=gold[7]})
  end
  c:grid(68,42,{
    "...iii...",
    ".iiYyyii.",
    ".iYggaai.",
    "iygbbbabi",
    "iygiWbabi",
    "iagbbbaai",
    ".iagggbi.",
    "..ibbbi..",
    "...igi...",
    "...iyi...",
    "...iai...",
    "....i....",
  },{i=ink,b=gold[2],a=gold[4],g=gold[5],y=gold[6],Y=gold[7],W=gold[8]})
  c:grid(49,50,{
    "....iii....",
    "...iWybi...",
    "....iai....",
    "..iWWgabi..",
    "..ipmdssi..",
    ".ipmddsssi.",
    ".imddssssi.",
  },{i=ink,a=gold[4],b=gold[2],g=gold[5],y=gold[6],W=gold[8],
     p=cool[8],m=cool[6],d=cool[4],s=cool[2]})
  apple(87,58,red)
  apple(93,58,red)
  for _,p in ipairs({{46,57},{82,61}}) do
    c:grid(p[1],p[2],{
      "iWWWYYYYyyyyyyyai",
      ".iagggaaagggabbi.",
      "..ibggyaaaababi..",
      "....ibbbbbbbi....",
    },{i=ink,b=gold[2],a=gold[4],g=gold[5],y=gold[6],Y=gold[7],W=gold[8]})
  end
end

local function stem(x,y)
  c:grid(x-5,y-6,{
    ".....v..vee.",
    ".veevbveLt..",
    "..vLevevv...",
    "...vvb......",
  },{b=wood[2],v=leaf[2],e=leaf[4],L=leaf[6],t=leaf[5]})
end

-- Shallow trays on the sill. Keep a little air under the heavier pan.
local function tray(x,y,w)
  rows(x,y,w,wood[1],wood[7],wood[5],wood[2],wood[1])
  c:fill(x+2,y+1,w//3,1,wood[8])
  c:fill(x+w-9,y+2,6,1,wood[4])
  for _,u in ipairs({x+1,x+w-4}) do
    cols(u,y+1,3,gold[6],gold[4],gold[2])
    c:px(u,y+1,gold[7])
  end
end

local function display()
  for _,p in ipairs({
    {49,69,leaf},{46,73,leaf},{54,72,leaf},{43,76,leaf},{50,76,leaf},{57,76,leaf},
    {67,67,red},{74,65,red},{70,70,red},{64,71,red},{77,69,red},
    {61,74,red},{68,74,red},{75,73,red},{81,74,red},
    {88,71,yellow},{94,70,yellow},{100,72,red},{106,69,red},
    {86,76,yellow},{92,75,yellow},{98,76,yellow},{104,75,red},{111,75,red}
  }) do apple(table.unpack(p)) end
  stem(49,69)
  stem(74,65)
  stem(106,69)
  tray(38,77,22)
  tray(59,76,25)
  tray(85,77,30)
  rows(29,82,91,ink,wood[8],wood[6],wood[4],wood[2],ink)
  c:fill(55,83,18,1,gold[7])
  c:fill(59,84,7,1,wood[7])
end

-- A small blue cloth repeats the exchange's gold embroidery. Its tip
-- falls between the loose crate and the woven hamper.
local function cloth()
  for i=-10,10 do
    local h=20-math.abs(i)//2
    local n=i<-7 and 2 or i<-4 and 4 or i<4 and 3 or 2
    c:fill(71+i,82,1,h,blue[n+1])
    c:px(71+i,82,blue[n+2])
    rows(71+i,81+h,1,gold[i<0 and 6 or 5],gold[3],ink)
  end
  cols(61,82,15,ink,gold[6])
  cols(80,82,15,gold[4],ink)
  c:grid(66,86,{
    ".....y.....",
    "....ygb....",
    "....ygb....",
    "yg..yyy..gy",
    ".ygaggaggy.",
    "...gyyyg...",
    "....ygb....",
    ".....g.....",
    "....ygb....",
  },{y=gold[6],g=gold[5],b=gold[3],a=gold[4]})
end

local function crate(x,y,w)
  for _,p in ipairs({{10,-8},{17,-7},{5,-3},{12,-1},{19,-2},{25,-2}}) do
    apple(x+p[1],y+p[2],yellow)
  end
  c:grid(x+4,y-13,{
    "vve.....",
    ".getv.b.",
    "...vgvb.",
    ".....bb.",
  },{b=wood[2],v=leaf[2],g=leaf[3],e=leaf[4],t=leaf[6]})
  c:fill(x,y,w,16,wood[1])
  for _,v in ipairs({y+4,y+8}) do
    rows(x+3,v,w-6,wood[4],wood[6],wood[5],wood[2])
    c:fill(x+5,v+1,w//3,1,wood[7])
    c:fill(x+w-10,v+2,7,1,wood[4])
    c:fill(x+9+(v-y),v+1,3,1,wood[5])
    c:fill(x+8,v+2,3,1,wood[6])
  end
  for _,a in ipairs({x+1,x+w-5}) do
    cols(a,y+4,8,wood[2],wood[7],wood[5],wood[2])
    c:fill(a+1,y+4,1,2,wood[5])
    c:fill(a+2,y+10,1,2,wood[4])
  end
  for _,v in ipairs({y,y+12}) do
    rows(x,v,w,wood[1],wood[7],wood[5],wood[1])
    c:fill(x+1,v+1,w//3,1,wood[8])
    c:fill(x+w-11,v+2,7,1,wood[4])
    for _,a in ipairs({x+1,x+w-5}) do
      cols(a,v+1,2,wood[3],gold[5],gold[4],wood[2])
      c:px(a+1,v+1,gold[7])
    end
  end
end

local function hamper(x,y)
  for i,t in ipairs({wood[1],wood[7],wood[4],wood[1]}) do
    local r=14-i
    c:path(curves.cubic({x-r,y},{x-r,y-20},{x+r,y-20},{x+r,y}),t)
  end
  for _,p in ipairs({
    {-3,-11,red},{4,-8,red},{-7,-7,red},{0,-6,red},
    {-10,-2,red},{-4,-2,red},{3,-3,red},{9,-2,leaf}
  }) do apple(x+p[1],y+p[2],p[3]) end
  for j=0,11 do
    local w=12-j//4
    for i=-w,w do
      local t=i<-8 and 4 or i<0 and 6 or i<6 and 5 or 4
      if j%2==1 then t=t-1 end
      if (i-2*(j//2))%4==0 then t=t-1 end
      c:px(x+i,y+j,math.abs(i)==w and wood[1] or wood[t])
    end
  end
  rows(x-13,y,27,wood[1],wood[7],wood[5],wood[2])
  c:fill(x-10,y+1,10,1,wood[8])
  for i=-9,9,6 do
    cols(x+i,y+3,7,wood[3],wood[6],wood[3])
    c:px(x+i+1,y+3,wood[7])
    c:fill(x+i+1,y+7,1,2,wood[5])
  end
  rows(x-10,y+10,21,wood[5],wood[3],wood[1])
end

local function counter()
  for x=38,113,6 do
    cols(x,85,22,wood[2],wood[5],wood[4],wood[4],wood[4],wood[3])
  end
  rows(32,101,88,wood[1],wood[5],wood[4],wood[2],wood[2],wood[1],ink)
  display()
  cloth()
  crate(29,92,29)
  hamper(99,95)
end

-- A flowering vine trails down the gate end, where the silk falls into shade.
local function petals(x,y,t)
  c:grid(x-3,y-2,{
    ".hh.pp.",
    "hWphppl",
    ".ppYlld",
    ".plldd.",
    "..dds..",
  },{s=bloom[1],d=bloom[t-2],l=bloom[t-1],p=bloom[t],h=bloom[t+1],
     W=bloom[t+2],Y=gold[7]})
end

local function sprig(x,y,d,t)
  c:line(x,y+2,x+4*d,y+1,leaf[2])
  c:line(x,y+1,x+4*d,y,leaf[t-1])
  c:line(x,y,x+4*d,y-1,leaf[t])
  c:line(x+d,y-1,x+3*d,y-2,leaf[t+1])
end

local function flowers()
  for _,a in ipairs({{96,23},{103,20},{110,23},{114,25}}) do
    local x,y=table.unpack(a)
    c:ellipse(x,y,5,4,leaf[1],true)
    sprig(x,y,-1,4)
    sprig(x,y,1,5)
    sprig(x-2,y-2,-1,6)
    sprig(x+1,y-2,1,6)
  end
  for _,p in ipairs({{98,25,4,12},{107,22,-4,20},{110,24,-3,32}}) do
    local x,y,dx,h=table.unpack(p)
    local vine=curves.cubic({x,y},{x-6,y+5},{x+dx+4,y+h-5},{x+dx,y+h},h)
    c:path(vine,leaf[2])
    for i=1,h-3,3 do
      local u,v=table.unpack(vine[i])
      local d=i%2==1 and -1 or 1
      sprig(u,v,d,i<8 and 5 or 4)
      if i<h*.7 then petals(u-d,v+1,i<11 and 5 or 4) end
    end
    c:fill(x+dx,y+h-2,1,3,leaf[4])
  end
  for _,p in ipairs({{93,21},{99,18},{104,21},{111,19},{113,25},{106,26},{98,24}}) do
    petals(p[1],p[2],5)
  end
end

stall()
lantern()
awning()
balance()
counter()
flowers()
return s
