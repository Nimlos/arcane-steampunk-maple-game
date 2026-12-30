-- Old Waterline. Sunset gravel underfoot at y256. Both edges wrap at 640.
local palette={table.unpack((require("palette")))}
for _,ink in ipairs({
  {"crevice","#745259"},{"stone","#a67564"},{"clay","#c28c6b"},
  {"oat","#ebb78a"},{"dust","#f9d5a9"},{"chalk","#ffe6bd"},
  {"spark","#fff4d5"},{"flint","#9e8380"},{"ash","#d3aca0"},
}) do palette[#palette+1]=ink end
local s=px.sprite{w=640,h=20,palette=palette}
local c=s:cel("gravel",1)
local seed=317
local function roll(n)
  seed=seed*16807%2147483647
  return seed%n
end
local function dash(x,y,n,ink)
  for i=0,n-1 do c:px((x+i)%640,y,ink) end
end

-- Packed sand. Keep a pale, quiet ribbon along the foot line.
c:fill(0,3,640,15,"skin_l")
local function scatter(y,count,inks,length)
  for i=1,count do
    dash(roll(640),y,1+roll(length),inks[1+roll(#inks)])
  end
end
for y=3,17 do
  local edge=math.min(y-3,17-y)
  if edge<=3 then
    scatter(y,120-20*edge,{"skin","oat","oat","clay"},7)
  end
  scatter(y,75,{"dust","dust","oat"},5)
end
for i=1,203 do
  local x,y=roll(640),4+roll(11)
  dash(x,y,1+roll(4),"dust")
  dash(x+2,y,1+roll(2),"chalk")
  dash(x-1,y+1,1+roll(3),roll(4)==0 and "skin" or "oat")
  dash(x+4+roll(4),y-1,1,"chalk")
end

-- Hand-cut profiles, with a bright lip on the lake side and a left shadow.
local cuts={
  {" a**","dbaac"," sd "},
  {"  cc*"," baccc","ddba "},
  {" b*","daac"},
  {" a*","db "},
  {"  ac**"," baccaa","ddbbd "},
  {" c","ba"},
}
local ramps={
  {s="crevice",d="stone",b="clay",a="skin",c="skin_l",["*"]="chalk"},
  {s="stone",d="clay",b="skin",a="oat",c="dust",["*"]="spark"},
  {s="crevice",d="flint",b="ash",a="skin_l",c="dust",["*"]="spark"},
}
local function pebble(x,y,k,ink)
  for j,row in ipairs(cuts[k]) do
    for i=1,#row do
      local color=ink[row:sub(i,i)]
      if color then c:px((x+i-1)%640,y+j-1,color) end
    end
  end
end
for _,front in ipairs({false,true}) do
  local x=0
  while x<640 do
    local n=3+roll(6)
    local top=front and 16+roll(2) or 1+roll(3)
    dash(x,top,n,"clay")
    dash(x,top+1,n,front and "stone" or "skin")
    x=x+n
  end
  for i=1,108 do
    local x=math.floor((i-1)*640/108)+roll(5)
    local y=front and 14+roll(4) or 1+roll(3)
    local tone=roll(5)
    pebble(x,y,1+roll(6),ramps[tone>3 and 3 or 1+tone%2])
    pebble(x+5,y+roll(2),front and 3 or 6,ramps[2])
    dash(x-2,y+1,1,"chalk")
  end
end
return s
