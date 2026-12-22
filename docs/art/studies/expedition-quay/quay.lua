-- Koi terminal, 960x360. Brass flowers and rosy marble frame a clear gangway.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"sand","#ebbd9c"},{"peach","#ffe0b6"},{"shell","#fff9d8"},
  {"dark","#382043"},{"indigo","#43316a"},{"blue","#59489c"},
  {"shade","#823c36"},{"amber","#d57c2c"},{"gold","#ffc655"},
  {"sun","#fff39a"},{"petal","#f484ae"},{"rose","#c73672"},
  {"lilac","#edc8ff"},{"leaf","#38734e"},{"bud","#9caa43"},
  {"slab","#947187"},{"ash","#715777"},{"rim","#c3918c"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=960,h=360,palette=palette}
local c=s:layer("structures")
local curve=require("arcane.curves").cubic
local ink,deep,red,gold,sun,lit="outline","dark","shade","gold","sun","shell"
local function band(x,y,w)
  c:fill(x,y,w,4,ink)
  c:fill(x,y,w,1,gold)
  c:fill(x+1,y+1,w-2,2,red)
  c:fill(x+1,y+1,w-3,1,"amber")
  c:line(x+1,y,x+w//3,y,lit)
end
local function column(x,y,h)
  c:fill(x-3,y,8,h,ink)
  for i,t in ipairs({gold,lit,"amber","brass_d",red,"amber"}) do
    c:line(x-3+i,y,x-3+i,y+h-1,t)
  end
  band(x-5,y,12)
  band(x-5,y+h-4,12)
end
local function fan(x,y,r)
  for i=-2,2 do
    local u,v=x+i*r//2,y-r+math.abs(i)*r//4
    local p=curve({x,y},{x+i,y-r//2},{u-i,v-2},{u,v},22)
    for j,a in ipairs(p) do
      c:px(a[1],a[2]+1,red)
      c:px(a[1],a[2],gold)
      if j>11 then c:px(a[1],a[2]-1,j<16 and sun or "amber") end
    end
  end
  c:px(x,y-r-1,lit)
end
local function roses(x,y,r)
  c:ellipse(x,y,r,r-2,deep,true)
  for j=1,19 do
    local a,b=j*2.39,r*(j/20)^0.5
    local u=x+math.floor(math.cos(a)*b)
    local v=y+math.floor(math.sin(a)*b)
    c:line(u,v,u+2,v-3,"leaf")
    c:line(u-1,v,u-2,v-3,"bud")
    if j%3~=2 then
      c:grid(u-2,v-2,{".lp..","lplp.","pwhhr",".prr.","..r.."},
        {p=j%3==0 and "petal" or "lilac",l=lit,w=sun,h="petal",r="rose"})
    end
  end
end
local function vase(x,y)
  column(x,y-14,14)
  c:ellipse(x,y-14,6,6,red,true)
  c:ellipse(x-1,y-14,4,5,"amber",true)
  c:line(x-3,y-17,x-2,y-11,sun)
  band(x-7,y-18,15)
  roses(x,y-21,10)
end
local function suitcase(x,y,w,h,t)
  c:rect(x+w//2-3,y-h-3,7,5,ink)
  c:line(x+w//2-2,y-h-3,x+w//2+2,y-h-3,"linen")
  c:fill(x,y-h,w,h,ink)
  c:fill(x+1,y-h+1,w-2,h-2,t)
  c:fill(x+1,y-h+1,w-2,1,"skin")
  c:fill(x,y-h+4,w,1,"leather_d")
  for _,u in ipairs({x+3,x+w-5}) do
    c:fill(u,y-h+1,2,h-2,"leather_d")
    c:line(u,y-h+1,u,y-2,"brass")
    c:fill(u,y-h+4,2,2,sun)
  end
end
local function arch(x,y,r)
  for i,t in ipairs({ink,gold,red,"indigo","blue","indigo",red,gold,ink}) do
    local a=r+1-i
    c:ellipse(x,y,a,a,t,true)
  end
  for i=1,12 do
    local a=i*math.pi/12
    local u=math.floor(x+(r-4)*math.cos(a))
    local v=math.floor(y-(r-4)*math.sin(a))
    c:line(u-1,v,u+1,v,"amber")
    c:px(u,v-1,sun)
  end
end

-- Kiosk. Enamel banner, half-round transom and a window for the cashier.
c:fill(0,174,42,114,deep)
arch(6,174,36)
c:fill(0,174,42,114,"indigo")
c:fill(0,248,41,40,"leather")
c:fill(2,189,33,73,ink)
c:fill(4,190,29,71,"amber")
for u=6,31,9 do
  c:fill(u,191,7,68,"sand")
  c:fill(u,191,4,65,lit)
  c:line(u,235,u+6,235,gold)
end
c:fill(11,179,25,48,ink)
c:rect(12,180,23,46,gold)
c:fill(13,181,21,44,"blue")
fan(23,205,9)
c:line(23,204,23,221,gold)
c:line(14,221,31,210,gold)
fan(21,179,17)
column(39,174,114)
band(0,178,44)
band(0,226,38)
band(0,261,40)
band(0,281,41)
fan(24,282,11)
-- Roses spill over the canopy down the left pilaster.
for _,p in ipairs({{5,146},{15,144},{6,158},{1,173},{2,191},{0,206},{1,224},{0,243}}) do
  roses(p[1],p[2],9)
end
vase(9,288)
-- Gilded bracket, lamp and an ivory railway dial.
c:path(curve({42,199},{46,178},{65,178},{69,188},36),ink)
c:path(curve({42,198},{46,177},{65,177},{69,187},36),gold)
for _,a in ipairs({{54,179},{47,192}}) do
  c:circle(a[1],a[2],4,deep,true)
  c:circle(a[1],a[2],3,gold)
  c:px(a[1],a[2],sun)
end
c:path(curve({43,164},{53,164},{70,164},{73,184},36),ink)
c:path(curve({43,163},{53,163},{70,163},{73,183},36),gold)
c:path(curve({43,179},{51,169},{62,173},{68,184},36),red)
c:path(curve({43,178},{51,168},{62,172},{68,183},36),gold)
c:path(curve({43,165},{48,166},{50,178},{51,184},36),deep)
c:circle(58,168,4,deep,true)
c:circle(58,168,3,gold)
c:px(58,168,lit)
column(39,146,31)
c:circle(39,144,4,deep,true)
c:circle(39,144,3,gold,true)
c:line(38,142,38,144,lit)
c:line(39,137,39,141,gold)
c:line(64,184,64,197,deep)
c:line(63,184,63,197,gold)
band(41,183,34)
c:line(48,188,48,219,red)
c:fill(45,219,7,12,ink)
c:fill(46,221,5,8,gold)
c:fill(47,221,3,6,lit)
band(44,217,9)
for i,t in ipairs({ink,gold,red,"amber",gold,deep,"peach",lit}) do
  c:circle(64,208,15-i,t,true)
end
for j=0,11 do
  local a=j*math.pi/6
  local u=math.floor(64.5+7*math.sin(a))
  local v=math.floor(208.5+7*math.cos(a))
  c:px(u,v,deep)
end
c:path({{60,205},{64,208},{68,203}},ink)
c:px(64,208,"amber")
c:line(61,195,66,195,lit)
c:fill(63,222,3,3,gold)

-- Low brass stanchions with drooping chain. Break the line on both sides
-- of the open door and at the ticket window beneath the two tail tips.
local function rope(start,stop,count)
  local prev
  for i=0,count do
    local x=start+(stop-start)*i//count
    if prev then
      local a=curve({prev,274},{prev+13,282},{x-13,282},{x,274},60)
      for j,p in ipairs(a) do
        c:px(p[1],p[2]+1,red)
        c:px(p[1],p[2],j%4==0 and sun or gold)
      end
    end
    column(x,274,14)
    c:circle(x,272,4,deep,true)
    c:circle(x,272,3,"amber",true)
    c:circle(x-1,271,2,gold,true)
    c:px(x-1,270,lit)
    prev=x
  end
end
rope(143,518,6)
rope(634,954,5)
suitcase(259,288,26,15,"hair_l")
suitcase(280,288,18,11,"coat")
suitcase(263,273,19,10,"leather_l")
suitcase(820,288,23,14,"hair")
vase(428,288)
vase(936,288)

suitcase(236,288,15,11,"leather_l")

-- Rose stone. The sun fan repeats below the ticket booth on each pier.
c=s:layer("terrain")
c:fill(0,288,960,72,deep)
for j=0,7 do
  for x=-12+j%2*12,960,24 do
    local y=288+j*9
    c:fill(x,y,23,8,"ash")
    c:fill(x,y,21,5,(x+j)%7>2 and "slab" or "pants_l")
    c:line(x,y,x+12,y,"rim")
    c:line(x,y,x,y+5,"rim")
  end
end
for x=0,960,24 do
  c:fill(x,288,23,6,"rim")
  c:fill(x,288,21,4,"sand")
  c:line(x,289,x+13,289,"peach")
end
c:line(0,288,959,288,lit)
band(0,296,960)
for x=24,960,146 do
  for i,t in ipairs({ink,"rim","ash","slab","slab","slab",deep,"pants_d","iron_d","rune_d"}) do
    c:circle(x+32,341,24-i,t,true)
  end
  c:fill(x+18,341,29,20,nil)
  for i=-14,14 do
    local h=math.floor(math.sqrt(14*14-i*i))
    c:fill(x+32+i,341-h,1,h,nil)
  end
  for _,u in ipairs({x,x+63}) do
    column(u,300,51)
    band(u-8,302,17)
    band(u-8,347,17)
  end
  fan(x+104,333,17)
  roses(x+79,303,7)
end
-- Flush boarding plate. Brass outer corners and fan inlay meet the open hall.
c:fill(528,288,96,7,red)
c:fill(529,288,94,5,"amber")
c:fill(529,288,94,2,sun)
for x=531,621,9 do c:line(x,290,x,292,red) end
c:line(541,288,610,288,lit)
fan(576,295,6)
s:tag("Quay",1,1)
s:duration(1,1000)
return s
