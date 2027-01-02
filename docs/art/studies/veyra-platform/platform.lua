-- Freight deck and sliding jaw, 208 × 46 in side elevation.
-- Visual target: veyra-v3
-- The host lowers the entire deck. All coordinates here ride with the load.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#25192d"},    {"plum","#45243a"},    {"wine","#713039"},
  {"umber","#87422a"},  {"bronze","#aa5320"},  {"copper","#d87522"},
  {"amber","#f99b21"},  {"gold","#ffbf2c"},    {"honey","#ffda57"},
  {"wax","#fff396"},    {"sun","#fffce3"},
  {"pitch","#1e203c"},  {"navy","#293155"},    {"steel","#44466b"},
  {"smoke","#696183"},  {"alloy","#a67867"},   {"dusk","#c2824c"},
  {"straw","#f6ba62"},  {"patina","#8db5df"},  {"ice","#c1faff"},
  {"night","#221061"},  {"iris","#a447ff"},    {"lilac","#c48bff"},
  {"deep","#203175"},   {"sky","#4298fa"},     {"glass","#71dcff"},
}) do palette[#palette+1]=colour end
local s=px.sprite{w=208,h=46,palette=palette}
local metal=require("arcane.materials")
local brass={"umber","bronze","copper","amber","gold","wax"}

local function bands(c,x,y,w,tones)
  for i,tone in ipairs(tones) do c:fill(x,y+i-1,w,1,tone) end
end
local function flutes(c,x,y,h,tones)
  for i,tone in ipairs(tones) do c:fill(x+i-1,y,1,h,tone) end
end

-- Rolled edges catch warm sky above a narrow, dark return. The long
-- glints shift across the plates as each face meets the sun.
local function tread(c)
  bands(c,0,0,208,{"wax","honey","gold","amber","amber","copper","bronze","plum","umber","ink"})
  local function plate(x,w,g,n)
    local r=x+w-1
    bands(c,x,0,1,{"bronze","umber","plum","plum","ink","ink","ink","plum","plum"})
    bands(c,x+1,0,1,{"sun","wax","honey","gold","gold","copper","bronze"})
    bands(c,r,0,1,{"gold","copper","bronze","bronze","umber","umber","wine"})
    c:fill(x+2,1,w//2,1,"wax")
    c:fill(x+2,3,w//3,2,"gold")
    c:fill(r-5,4,5,1,"copper")
    c:fill(x+1,0,g+n+1,1,"sun")
    c:fill(x+g+1,2,n+1,1,"honey")
    c:fill(x+g,3,n,1,"wax")
    c:fill(x+g-1,4,n,1,"honey")
    c:fill(x+g,3,n//2,1,"sun")
    c:fill(x+1,6,w-3,1,"amber")
    c:fill(x+g-1,6,n+2,1,"honey")
    c:fill(x+2,8,g,1,"bronze")
    metal.rivet(c,x+3,3,brass,true)
    metal.rivet(c,r-3,3,brass,true)
  end
  plate(0,16,7,3)
  plate(16,32,9,10)
  plate(48,32,15,5)
  plate(80,32,13,9)
  plate(112,32,8,6)
  plate(144,32,16,10)
  plate(176,16,7,4)
  plate(192,16,6,3)
  c:fill(0,0,1,10,"ink")
  c:fill(207,0,1,10,"ink")
  c:fill(1,0,1,6,"sun")
end

-- Two cast knees. The lip throws a short shadow onto their webs.
-- Thicker bosses ride the uprights of the permanent bridge behind.
local function socket(c,x)
  local reach={30,26,23,20,18,16,14,13,12,11,10,9,9,8,8,7,7}
  for i,r in ipairs(reach) do
    local y=i+9
    local h=reach[i+3] or 7
    local l=reach[i+1] or 7
    c:fill(x-r,y,r*2+1,1,"ink")
    c:fill(x-r+2,y,r*2-3,1,"bronze")
    c:fill(x-h,y,h*2+1,1,"plum")
    c:fill(x-h+1,y,h*2-1,1,i<3 and "pitch" or "steel")
    if i>1 then
      c:fill(x-l,y,l-h+1,1,i<5 and "copper" or "amber")
      c:fill(x+h,y,l-h+1,1,i<4 and "umber" or "bronze")
      c:px(x+h,y,"dusk")
      if i>=4 and i<=9 then c:px(x-l,y,"gold") end
    end
  end
  for _,u in ipairs({-11,9}) do
    c:fill(x+u,13,2,2,"pitch")
    c:px(x+u,13,"dusk")
  end
  c:fill(x-16,11,6,1,"navy")
  c:fill(x+9,11,5,1,"navy")
  flutes(c,x-6,10,21,{"ink","umber","gold","copper","wine","pitch","navy",
    "steel","ink","bronze","dusk","wine","ink"})
  flutes(c,x-4,10,14,{"plum","bronze","copper","amber","copper","bronze","umber","plum","ink"})
  c:fill(x-3,10,7,2,"plum")
  c:fill(x-3,12,6,1,"dusk")
  c:fill(x-1,13,1,9,"gold")
  c:circle(x,16,3,"wine",true)
  c:circle(x,16,2,"copper",true)
  c:fill(x-1,15,2,2,"honey")
  c:px(x-1,15,"sun")
  c:fill(x-3,22,6,2,"wine")
  -- The ferrule narrows back to the post after the seam.
  bands(c,x-9,23,19,{"ink","straw","bronze","copper","bronze","umber","ink"})
  c:fill(x-9,24,1,5,"ink")
  c:fill(x+9,24,1,5,"ink")
  c:fill(x-7,24,8,1,"honey")
  c:fill(x-3,25,5,3,"amber")
  c:fill(x-2,25,1,3,"honey")
  c:fill(x+3,25,4,3,"umber")
  for _,u in ipairs({-6,4}) do metal.rivet(c,x+u,25,brass,true) end
  c:fill(x-6,31,13,1,"ink")
end

-- The keeper is open at the left. The waterfall shows between the teeth
-- until the nose of the sliding bolt reaches the stone.
local function guide(c)
  c:poly({{0,9},{60,9},{50,13},{44,18},{44,32},{37,39},{24,39},{13,32},
    {18,32},{18,19},{3,19}},"ink")
  c:poly({{2,11},{52,11},{43,17},{42,31},{36,38},{25,38},{16,33},
    {19,33},{19,17},{4,17}},"steel")
  c:fill(18,19,23,14,"pitch")
  c:fill(16,22,24,9,"navy")
  c:fill(16,23,24,7,"ink")
  c:path({{2,12},{26,12},{28,14},{43,14},{48,11}},"plum")
  c:path({{3,13},{25,13},{27,15},{43,15},{48,12}},"dusk")
  c:fill(2,13,6,1,"honey")
  c:fill(3,14,22,3,"wine")
  c:fill(4,14,8,2,"copper")
  c:fill(4,14,3,2,"gold")
  c:fill(15,14,9,2,"bronze")
  c:fill(39,12,4,1,"smoke")
  c:fill(40,13,2,1,"patina")
  for _,u in ipairs({10,17,22}) do metal.rivet(c,u,14,brass,u==10) end
  -- Paired runners, steel in the shade and brass towards the daylight.
  bands(c,1,17,42,{"ink","straw","bronze","plum","pitch","smoke"})
  bands(c,1,31,42,{"pitch","patina","steel","ink","dusk","bronze","ink"})
  c:fill(3,18,14,1,"gold")
  c:fill(3,21,10,1,"patina")
  c:fill(9,32,8,1,"ice")
  c:fill(9,35,12,1,"copper")
  c:fill(10,36,9,1,"umber")
  for _,y in ipairs({16,31}) do
    c:fill(1,y,7,7,"ink")
    c:fill(0,y+1,9,5,"ink")
    flutes(c,1,y+1,5,{"bronze","amber","honey","amber","copper","bronze","wine"})
    c:fill(2,y+1,5,1,"wax")
    c:fill(1,y+5,6,1,"umber")
    metal.rivet(c,3,y+2,brass,true)
  end
  -- Fluted stop at the right and a split bearing beneath the slide.
  flutes(c,37,17,19,{"ink","bronze","amber","gold","copper","umber","plum","ink"})
  for _,y in ipairs({16,32}) do
    bands(c,36,y,9,{"ink","dusk","bronze","umber","ink"})
    c:fill(36,y+1,1,3,"ink")
    c:fill(38,y+1,3,1,"honey")
    c:fill(44,y+1,1,3,"ink")
  end
  bands(c,23,37,19,{"ink","dusk","bronze","umber","ink"})
  c:fill(23,38,1,3,"ink")
  c:fill(41,38,1,3,"ink")
  c:fill(25,38,7,1,"straw")
  c:fill(29,38,2,2,"amber")
  for _,u in ipairs({25,37}) do metal.rivet(c,u,38,brass,false) end
end

-- Rolled brass around the lamp. The lower bevel reflects the bright
-- deck. Preserve the rim's silhouette from the first pose to the last.
local bezel={
  ".......iiiiiii.......",
  ".....iihwwwwghii.....",
  "....iwwwhhhggggoi....",
  "...ifwhocbbbbcoooi...",
  "..ifwhbbiiiiibbooci..",
  ".ifwhbi.......ibocii.",
  ".iwhbi.........iboci.",
  "ihhbi...........iboci",
  "ighbi...........ibuci",
  "ighbi...........ibuci",
  "igobi...........ibuci",
  "igobi...........iboci",
  "igcbi...........iboci",
  "iocoi...........ihooi",
  ".iocbi.........ihoci.",
  ".ioccoi.......ihocci.",
  "..iocohiiiiiiihocci..",
  "...iccchhhhhhhocci...",
  "....icccoooccccci....",
  ".....iibbuubbbii.....",
  ".......iiiiiii.......",
}
local rim={i="ink",b="plum",u="umber",c="bronze",o="copper",g="amber",
  h="gold",w="wax",f="sun"}
local lens={
  "....p....",
  "...wls...",
  "..wwlss..",
  ".wlllaas.",
  "plllllllp",
  ".saallls.",
  "..saals..",
  "...sas...",
  "....s....",
}
local waiting={p="wax",w="sun",l="lilac",s="iris",a="night"}
local locked={p="ice",w="sun",l="rune_l",s="rune",a="rune_d"}
local flash={p="rune_l",w="sun",l="sun",s="ice",a="glass"}

local function slide(c,x,f)
  -- A bevel on the nose and a sky reflection under the shaft.
  bands(c,x+2,22,35-x,{"ink","honey","sun","gold","amber","copper","bronze","wine","ink"})
  c:fill(x+1,23,1,7,"ink")
  c:fill(x,24,1,5,"ink")
  c:fill(x+1,24,1,5,"honey")
  c:fill(x+1,27,3,2,"bronze")
  c:fill(x+3,23,1,4,"sun")
  c:fill(x+2,29,4,1,"dusk")
  c:fill(32,23,5,1,"bronze")
  c:fill(32,24,5,1,"amber")
  c:fill(34,24,1,5,"umber")
  c:fill(35,24,1,5,"bronze")
  c:fill(36,24,1,5,"plum")
  c:fill(28,29,5,1,"alloy")

  local cx=x+15
  local seated=f>=12 and f<19
  local charge=seated and "deep" or "night"
  if f==12 then charge="glass"
  elseif f==13 then charge="sky"
  elseif f==14 then charge="rune_d" end
  c:fill(cx-5,21,11,11,charge)
  c:grid(cx-10,16,bezel,rim)
  c:grid(cx-4,22,lens,f==12 and flash or seated and locked or waiting)
end

-- The lock knocks before the reflection has run the length of the bar.
local function contact(c,f)
  if f==12 then
    c:line(3,17,3,34,"wax")
    c:line(0,26,11,26,"sun")
    c:line(3,20,3,30,"sun")
    c:fill(1,25,6,3,"sun")
    c:fill(2,23,3,6,"sun")
    c:line(5,24,9,20,"wax")
    c:line(6,28,8,30,"wax")
    c:fill(23,24,5,1,"rune_l")
    c:fill(25,25,2,1,"ice")
  elseif f==13 then
    c:line(1,26,6,26,"wax")
    c:line(3,22,3,29,"sun")
    c:fill(26,24,5,1,"ice")
    c:fill(27,25,3,1,"rune_l")
  elseif f==14 then
    c:fill(29,24,4,1,"ice")
    c:fill(30,25,2,1,"rune_l")
  elseif f==15 then
    c:fill(32,24,2,1,"wax")
  end
end

local base=s:cel("terrain",1)
for _,x in ipairs({96,160}) do socket(base,x) end
guide(base)
tread(base)

-- Frame numbers start at zero. Wheel contacts are 8 and 16.
-- Start with a short take-up, accelerate into the stop, then ease back.
local travel={16,16,16,16,16,16,16,16,16,15,12,7,0,0,0,0,0,0,0,2,7,13,16,16}
for f=2,#travel do s:dup_frame(1) end
for i,x in ipairs(travel) do
  local c=s:cel("terrain",i)
  slide(c,x,i-1)
  contact(c,i-1)
end
s:duration(100)
s:tag("Platform",1,24)
return s
