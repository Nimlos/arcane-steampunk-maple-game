-- Saloon chime, side elevation, 128x100. A gilded koi with two sails of violet glass.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"edge","#4A2636"},{"bronze","#813F2B"},{"copper","#B66330"},
  {"honey","#EA923D"},{"gold","#FFC45A"},{"cream","#FFE493"},{"sun","#FFFFDE"},
  {"berry","#391367"},{"juice","#6820AC"},{"violet","#A557F2"},
  {"lilac","#D189FF"},{"pearl","#FFD9FF"},{"bloom","#FFB9C9"},
  {"glass","#A557F2BF"},{"light","#D189FFB9"},{"dusk","#6820ACBA"}
}) do palette[#palette+1]=p end
-- The rigid brass and glass are drawn once, as in chime.lua.
local koi=px.sprite{w=128,h=100,palette=palette}
local c
local function path(col,...)
  local p={...}
  local a={}
  for i=1,#p,2 do a[#a+1]={p[i],p[i+1]} end
  c:path(a,col)
end
local function shape(col,...)
  local p={...}
  local a={}
  for i=1,#p,2 do a[#a+1]={p[i],p[i+1]} end
  c:poly(a,col)
  c:path(a,col,true)
end
local function bead(x,y)
  c:grid(x-2,y-2,{".bbb.","bshhb","blggb","bghcb",".bbb."},
    {b="edge",s="sun",l="cream",g="gold",h="honey",c="copper"})
end
local function round(x) return math.floor(x+0.5) end
local function chain(x,y,v,dx)
  c:line(x,y,x+dx,v,"edge")
  for j=y,v-3,6 do
    local u=x+round(dx*(j+1-y)/(v-y))
    c:rect(u-1,j,3,4,"edge")
    c:line(u-1,j+1,u-1,j+2,"gold")
    c:px(u,j,"cream")
    c:px(u,j+3,"honey")
    c:px(u-1,j+4,"copper")
  end
end
local function flower(x,y)
  for _,p in ipairs({{-3,0},{3,0},{0,-3},{0,3}}) do bead(x+p[1],y+p[2]) end
  bead(x,y)
end
local function drop(x,y)
  c:grid(x-3,y-5,{"...e...","..ege..","..epe..",".elple.",".epvve.","eglvvge",
    ".elvje.",".evjje.","..ele..","..ege..","...e..."},
    {e="edge",g="gold",p="pearl",v="violet",j="juice",l="lilac"})
end
local function suspension(dx,phase)
  -- Each free end trails its attachment. Long drops turn last.
  local function trail(delay)
    return round(2.4*(math.cos(phase-delay)-math.cos(delay)))
  end
  for _,x in ipairs({32,96}) do
    local tip=trail(0.55)
    chain(x,2,56,dx)
    flower(x+round(dx*35/54),37)
    chain(x+dx,56,80,tip-dx)
    drop(x+tip,84)
  end
  chain(64,16,46,dx)
  local left,right=trail(0.42),trail(0.65)
  chain(40+dx,64,80,left-dx)
  drop(40+left,84)
  chain(86+dx,61,86,right-dx)
  flower(86+right,81)
  drop(86+right,90)
  for i=0,3 do
    local root=51+i*7
    local inner=i==1 or i==2
    local y=inner and 81 or 78
    local x=root+trail((inner and 0.48 or 0.24)+i*0.05)
    chain(root+dx,65,y,x-root-dx)
    for j,col in ipairs({"edge","cream","gold","copper","edge"}) do
      c:line(x+j-3,y,x+j-3,y+13,col)
    end
    bead(x,y-1)
    c:line(x-2,y+13,x+2,y+13,"edge")
    c:line(x-1,y+12,x+1,y+12,"honey")
    c:line(x-1,y+4,x-1,y+8,"sun")
  end
end

-- Irregular fork. The upper streamer curls back above the tip of the fin.
c=koi:layer("tail")
shape("glass",84,60,91,57,100,49,105,47,114,47,118,46,124,39,
      122,47,118,52,111,54,106,58,102,59,94,60)
shape("light",91,58,102,50,106,49,115,49,121,46,118,50,107,52,103,54)
shape("dusk",94,59,106,54,109,54,104,57)
path("cream",86,59,92,56,100,49,105,47,114,47,118,46,124,39)
path("gold",87,60,101,59,106,58,111,54,118,52,122,47,124,39)
path("pearl",91,58,101,52,106,51,113,51)
path("sun",101,49,106,47,110,47)
path("pearl",117,47,122,42)
shape("glass",86,61,101,61,106,62,113,68,119,70,122,73,125,78,
      120,75,116,75,107,77,102,77,96,74,89,65)
shape("light",91,63,101,68,108,71,118,72,111,75,106,75,101,73)
shape("dusk",94,62,104,63,110,68,104,67)
path("gold",87,61,100,61,106,62,113,68,119,70,122,73,125,78)
path("honey",87,62,90,66,96,74,102,77,107,77,116,75,120,75,125,78)
path("pearl",90,62,97,65,103,69,108,70,115,70)
path("cream",94,71,99,75,103,76,108,76)
path("sun",103,62,106,62,110,65)
c:outline("edge")


c=koi:layer("fins")
shape("copper",47,52,52,44,57,41,66,40,59,46,67,44,77,46,82,44,75,49,66,50,59,54)
path("cream",47,52,52,44,57,41,66,40)
path("gold",50,51,55,45,61,42)
path("cream",54,51,60,46,65,44,77,46,82,44)
path("bloom",59,50,65,47,75,47)
path("gold",63,51,69,49,74,49)
shape("honey",69,62,81,71,74,70,69,68,66,64)
path("gold",69,64,76,69,80,70)
shape("honey",46,67,52,76,48,75,45,72)
c:outline("edge")

c=koi:layer("scales")
shape("juice",28,59,38,51,46,49,55,49,65,51,81,58,87,59,
      87,62,67,67,55,69,38,69)
for i=0,10 do
  local x=42+i*5-math.max(0,i-5)
  local y=58+math.floor(i/3)
  local r=math.max(2,5-math.floor(i/4))
  for j=-1,1 do
    local h=y+(j*2+i%2)*r
    for v=-r,r do
      local w=r-math.abs(v)
      for u=-w,w do
        if c:get(x+u,h+v) then
          local col=(v<0 and "violet" or "juice")
          if math.abs(u)==w then col=v<=0 and "gold" or "bronze"
          elseif v==r-1 then col="berry"
          elseif u<0 and v<=0 then col="lilac"
          elseif u==0 and v==1-r then col="pearl" end
          c:px(x+u,h+v,col)
        end
      end
    end
  end
end
path("cream",37,52,46,49,55,49,65,51,81,58,87,59)
path("gold",37,69,54,69,67,67,87,62)
path("sun",45,50,53,50)
bead(86,60)
c:px(86,60,"violet")
c:outline("edge")

c=koi:layer("cheek")
shape("gold",23,62,29,56,37,52,40,52,43,56,44,62,42,67,39,69,32,68,25,65)
shape("honey",25,64,37,61,41,57,42,62,39,68,32,67)
shape("copper",30,66,37,65,42,62,39,67,34,67)
path("cream",24,61,30,56,38,52,40,52,43,56,44,61)
path("sun",29,57,35,54,38,54)
path("bronze",39,54,42,58,42,63,39,68)
path("cream",25,65,32,68,38,68)
path("edge",23,64,27,64,28,63)
path("gold",22,63,26,63)
c:grid(29,56,{".bbbb.","bsciib","bwsiib","biieeb","bceehb",".gggg."},
 {b="bronze",s="sun",w="cream",i="outline",e="edge",c="copper",h="honey",g="gold"})
c:outline("edge")
c=koi:layer("flipper")
shape("honey",50,64,56,64,61,67,66,73,71,76,64,76,57,73,53,70)
path("gold",51,64,56,64,61,67,66,73,71,76)
path("cream",52,65,56,66,64,73,67,75)
path("gold",53,68,60,73,64,74)
path("copper",53,70,57,73,64,76,68,76)
c:outline("edge")

-- Flatten the opaque details over the tail, leaving glass over the chains.
local body=koi:layer("tail")
for _,layer in ipairs({"fins","scales","cheek","flipper"}) do
  local part=koi:layer(layer)
  for y=38,78 do
    for x=20,90 do
      local color=part:get(x,y)
      if color then body:px(x,y,color) end
    end
  end
end

local function reflection(c,phase)
  -- A slanted window reflection crosses the two glass sails and returns.
  local center=82+round(22*(1-math.cos(phase)))
  for y=40,77 do
    local start=center+math.floor((60-y)/3)
    for x=start,start+4 do
      local color=c:get(x,y)
      if color=="glass" or color=="light" or color=="dusk" then
        local bright=x==start+1 or x==start+2
        c:px(x,y,bright and "pearl" or "light")
      end
    end
  end
end

local s=px.sprite{w=128,h=100,frames=48,palette=palette}
for i=1,48 do
  -- Start at the right extreme so the tail keeps its one-pixel margin.
  local phase=2*math.pi*(i-1)/48
  local dx=round(2*(math.cos(phase)-1))
  c=s:cel("suspension",i)
  suspension(dx,phase)
  c=s:cel("koi",i):copy_from(body)
  reflection(c,phase)
  c:shift(dx,0)
  s:duration(i,100)
end
s:tag("Swing",1,48)
return s
