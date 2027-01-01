-- Keelward. A broad oak arch carries a pier above the western quay.
-- 128 × 112, still side elevation. Visual target: keelward-v1
local palette = {table.unpack((require("palette")))}
local function ramp(name,shades)
  local colors = {}
  for i,hex in ipairs(shades) do
    colors[i] = name..i
    palette[#palette+1] = {colors[i],"#"..hex}
  end
  return colors
end
local steel = ramp("blue",{
  "221e36","2b2b48","343856","41496b","515c82","6879a0","94acd0"
})
local oak = ramp("wood",{
  "33223b","502d40","73404a","98534c","ab7659","d59866","efbd85","ffdfac"
})
local brass = ramp("gold",{
  "623344","914338","b85b37","ce6a35","e99842","ffba54","ffde8a","fffcdf"
})
local silk = ramp("silk",{"241743","302e76","3c3b93","5354b5","838ce2"})
local glass = ramp("glass",{"da5c2a","ff8b38","ffd652","fff28e","ffffcf"})
local snow = ramp("snow",{"7f94c7","a7c3ec","d2e7ff","eef9ff","fffefa"})
local s = px.sprite{w=128,h=112,palette=palette}
local c = s:layer("structures")
local ink = steel[1]
local sides = {11,116}
local function rows(x,y,w,...)
  for n,t in ipairs({...}) do c:fill(x,y+n-1,w,1,t) end
end
local function stud(x,y,lit)
  c:fill(x-1,y-1,3,3,ink)
  c:fill(x-1,y-1,2,2,brass[lit and 5 or 3])
  c:px(x-1,y-1,brass[lit and 8 or 6])
  c:px(x,y,brass[1])
end

-- Iron knees extend from the two outer pins of the truss. Keep the
-- five openings between the spars above the tie clear of the arch.
for _,x in ipairs({26,102}) do
  local a=x<64 and 13 or 95
  c:fill(a,22,20,20,ink)
  rows(a,27,19,steel[2],steel[3],steel[4],steel[4],steel[3],steel[3])
  c:fill(x-4,24,9,10,ink)
  c:fill(x-3,26,7,9,oak[2])
  c:fill(x-3,28,5,7,oak[4])
  c:fill(x-3,28,1,7,oak[6])
  stud(x,29,false)
end

-- The bent laminations are concentric ovals. A dark iron lip follows
-- the bottom of the arch, with a slim reflection from the ice below.
for y=22,54 do
  for x=10,117 do
    local u,v=x-63.5,y-54
    local n=0
    while n<=11 and (u/(44+n))^2 + (v/(22+n))^2 >= 1 do n=n+1 end
    if n>=1 and n<=11 then
      local face = x<64 and 5 or 4
      local tone = n==1 and ink or n==2 and steel[5] or n==3 and steel[3] or
          n==4 and oak[2] or n==5 and oak[3] or n<9 and oak[face] or
          n==9 and oak[face+2] or n==10 and oak[3] or ink
      if n==8 and x>=24 and x<=33 then tone=oak[6] end
      if n==7 and x>=75 and x<=86 then tone=oak[5] end
      if n==5 and x>=88 and x<=99 then tone=oak[4] end
      c:px(x,y,tone)
    end
  end
end
-- The bronze straps follow the curve right down to the iron return.
for _,dir in ipairs({-1,1}) do
  for y=26,38 do
    local x=63+dir*(29-(y-27)//2)
    for u=x-2,x+3 do
      if c:get(u,y) then
        local dark = not c:get(u,y+2)
        local tone = u==x-2 and ink or u==x+3 and ink or
          u==x-1 and brass[dark and 3 or 6] or u==x+2 and brass[1] or
          brass[dark and 2 or 4]
        c:px(u,y,c:get(u,y+1) and tone or ink)
      end
    end
  end
  stud(64+dir*27,31,true)
end
-- The centre key sits directly below the middle pin.
for j=0,7 do
  local r=5-j//3
  rows(64-r,27+j,2*r+1,ink)
  if j<7 then
    c:fill(65-r,27+j,2*r-1,1,brass[j==5 and 5 or 2])
    c:fill(65-r,27+j,1,1,brass[j==5 and 7 or 5])
  end
end
stud(64,30,true)

-- The uprights are boxed in blue iron. A strip of fresh oak catches
-- the light down the left bevel where the varnish has worn away.
local function upright(x)
  for y=8,95 do
    local shadow=y<20 or y>=64 and y<69
    local t=shadow and 3 or 4
    c:fill(x-7,y,15,1,ink)
    c:fill(x-6,y,2,1,steel[t])
    c:px(x-6,y,steel[t+2])
    c:fill(x-3,y,8,1,oak[t-2])
    c:fill(x-3,y,6,1,oak[t])
    c:px(x-3,y,oak[t+2])
    c:px(x+2,y,oak[t-1])
    c:px(x+5,y,steel[t])
    c:px(x+6,y,steel[2])
  end
  c:fill(x-2,70,2,11,oak[5])
  c:fill(x-2,72,1,6,oak[6])
  c:fill(x+1,66,1,9,oak[3])
  c:fill(x-6,75,1,5,steel[7])
  rows(x-9,10,19,ink,oak[5],oak[4],oak[3],oak[2],ink)
  rows(x-8,15,17,steel[6],steel[4],steel[2],ink)
  stud(x-5,13,true)
end

-- Both collars finish on a quay cut. The wide shoe below the second
-- collar carries the tallest span when its deck is at world y=144.
local function collar(x,y)
  c:fill(x-9,y,19,14,ink)
  rows(x-8,y+1,17,brass[5],brass[4],brass[3],brass[2],brass[1])
  c:fill(x-7,y+1,2,4,brass[5])
  c:fill(x-6,y+1,7,1,brass[7])
  c:fill(x-3,y+2,4,2,brass[4])
  c:fill(x+6,y+2,2,3,brass[1])
  stud(x-4,y+3,true)
  stud(x+4,y+3,false)
  rows(x-8,y+7,17,steel[5],steel[4],steel[4],steel[3],steel[3],steel[2])
  c:fill(x-8,y+7,1,5,steel[6])
  c:fill(x-7,y+8,2,4,steel[5])
  c:fill(x-4,y+8,1,5,steel[2])
  c:fill(x+5,y+8,3,5,steel[2])
  c:fill(x+5,y+8,1,4,ink)
  c:fill(x-1,y+9,3,3,steel[2])
  c:px(x-1,y+9,steel[5])
end
local function shoe(x)
  c:fill(x-8,96,17,11,ink)
  c:fill(x-7,96,15,10,steel[3])
  c:fill(x-7,96,2,10,steel[5])
  for i=-1,1 do
    local u=x+5*i
    c:fill(u-1,97,4,9,steel[2])
    c:fill(u-1,97,1,9,steel[4])
    c:fill(u-1,102,1,4,steel[5])
    stud(u,100,i==-1)
  end
  rows(x-10,106,21,ink,steel[6],steel[5],steel[4],steel[3],ink)
  c:fill(x-9,107,1,3,steel[7])
  c:fill(x+3,108,5,1,steel[3])
end
for _,x in ipairs(sides) do
  upright(x)
  collar(x,50)
  collar(x,82)
  shoe(x)
end

-- The light carries onto the iron flanges on either side of the glass.
c:fill(5,32,1,6,oak[6])
c:fill(6,30,1,10,oak[4])
c:fill(16,31,2,8,brass[2])
c:fill(16,32,1,5,brass[4])

-- A brass lamp on the water side. Three hot panes lie behind the cage,
-- with the brightest reflection on the upper-left edge of the hood.
c:grid(4,21,{
  "......iii......",
  ".....iHghi.....",
  ".....igbri.....",
  "....iihgrii....",
  "...iHgabgbri...",
  "..ihgabagbari..",
  ".ihgaahhgaabri.",
  "iHhhgggggaabbri",
  "irbbbbboobbbrri",
  ".ihhhggggaagri.",
  ".irooaoooaoori.",
  ".ibfgayyybgori.",
  ".ibgyawwwbyori.",
  ".ibgyawwwbyori.",
  ".irgyawwwbyori.",
  "..rgyaywybyor..",
  "..rfzagygbzfr..",
  "..ibgagfggbri..",
  "..ihhgggaabri..",
  "..irbbbbbbari..",
  "...irrgabari...",
  ".....irbri.....",
  "......igi......",
  ".....ihabi.....",
  "......iri......",
},{i=ink,r=brass[1],b=brass[3],a=brass[5],g=brass[6],h=brass[7],H=brass[8],
    o=glass[1],f=glass[2],z=glass[3],y=glass[4],w=glass[5]})

-- Short winter pennant on the opposite cheek. The gold fan repeats
-- the Bridge Company mark on the steamer and the city gate.
local x=116
for i=-7,7 do
  local u=x+i
  local bottom=47-math.abs(i)*2//3
  c:fill(u,22,1,bottom-21,ink)
  if math.abs(i)<7 then
    c:fill(u,23,1,bottom-23,brass[i<0 and 5 or 4])
    c:px(u,bottom-1,brass[6])
  end
  if math.abs(i)<6 then
    c:fill(u,24,1,bottom-26,silk[i<2 and 3 or 2])
    c:fill(u,24,1,3,silk[1])
  end
end
c:fill(111,27,1,12,silk[4])
c:fill(113,28,1,5,silk[4])
c:fill(119,28,1,11,silk[1])
c:fill(115,40,1,4,silk[4])
c:grid(111,29,{
  ".....h.....",
  "....hga....",
  "..h..g..g..",
  ".hga.g.ga..",
  "...a.g.a.hg",
  "hg..aga.ga.",
  "..ga.g.a...",
  "....ggg....",
  ".....g.....",
  ".....a.....",
  ".....a.....",
},{h=brass[7],g=brass[6],a=brass[5]})
rows(107,21,18,ink,brass[6],brass[3],brass[1],ink)
c:fill(109,22,8,1,brass[7])
stud(109,23,true)
stud(123,23,false)

-- A little snow clings to the outboard ends of the cold collars.
local function drift(x,y,heights)
  for i,h in ipairs(heights) do
    local u=x+i-1
    c:fill(u,y-h,1,h+1,snow[2])
    c:fill(u,y-h,1,math.max(1,h-1),snow[u<64 and 5 or 4])
    if h==3 then
      c:px(u,y-1,snow[3])
      c:px(u,y+1,snow[1])
    end
  end
end
drift(2,50,{1,2,2,2,1})
drift(119,50,{1,1,2,3,3,2,1})
drift(2,82,{1,2,3,3,2,2,1,1})
drift(107,82,{1,2,2,1})
drift(117,106,{1,2,2,3,3,2,2,1,1})

return s
