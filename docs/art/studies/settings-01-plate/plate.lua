-- Settings 01, 246 × 122. Side-on view over a twilight reed valley.
local s = px.sprite{w=246,h=122,palette=require("palette")}
s:tag("Static",1,1)
s:duration(1,1000)
local c = s:layer("Valley")
local ink, night, slate, haze = "outline","pants_d","pants","pants_l"
local plum, violet = "coat_d","coat"
local leaf, ochre = "rune_d","brass_d"
local function path(k,...)
  c:path({...},k,false)
end
local function shape(k,...)
  c:poly({...},k)
end
-- Clouds gather above the western pass, then thin into horizontal mist.
local blue = "iron_d"
c:fill(0,0,246,122,slate)
local function banks(k,groups)
  for _,p in ipairs(groups) do
    c:ellipse(p[1],p[2],p[3],p[4],k,true)
  end
end
banks(blue,{{60,0,145,19},{210,2,74,25},{4,15,32,14},{226,21,29,11}})
banks(plum,{{14,0,58,14},{81,0,49,9},{223,0,65,16}})
banks(violet,{{4,35,25,4},{8,32,13,5},{22,35,10,3},{31,37,11,1},
              {130,48,31,2},{151,46,15,3},{158,44,7,3},{188,32,18,2}})
banks(haze,{{5,38,28,1},{25,37,10,1},{42,39,7,1},{147,49,19,1},
            {210,40,14,1},{214,39,5,1}})
-- Crags in silhouette. Leave an open pass beneath the shelf.
shape(blue,{0,49},{20,47},{32,49},{48,44},{57,39},{63,37},{67,25},
  {70,24},{72,15},{75,12},{78,25},{82,26},{84,38},{96,52},{121,58},
  {156,54},{173,49},{181,39},{187,37},{190,42},{204,49},{219,42},
  {224,33},{231,30},{233,17},{238,11},{245,18},{245,80},{0,80})
shape(violet,{51,44},{65,35},{67,25},{70,24},{72,15},{75,12},{73,30},{68,33},{66,39})
shape(violet,{220,42},{224,33},{231,30},{233,17},{238,11},{235,31},{230,36},{229,35})
banks(slate,{{58,45,17,1},{65,44,6,1},{181,47,18,1},{233,43,20,1}})
banks(blue,{{111,63,109,9},{9,59,48,6}})
banks(slate,{{24,63,52,4},{52,60,14,2},{102,61,24,1},{155,57,38,2},
             {181,56,19,2},{205,54,23,1},{245,52,28,3}})
shape(plum,{0,57},{9,63},{23,78},{44,80},{71,66},{87,80},{103,87},
  {131,81},{159,69},{178,78},{198,82},{214,68},{237,56},{245,57},
  {245,121},{0,121})
shape(night,{0,78},{31,87},{57,86},{70,82},{93,91},{129,92},{152,89},
  {174,84},{193,88},{217,82},{245,69},{245,121},{0,121})

-- Windbreaks follow the two descending banks. Distant trees lose
-- their highlights against the sky, near ones reflect in the shallows.
local function fir(x,y,h,k)
  c:fill(x,y-h,1,h+1,k)
  for n=3,h-1,3 do
    local w=1+n//5
    path(k,{x-w,y-h+n+1},{x,y-h+n-2},{x+w-1,y-h+n})
    c:fill(x-w+1,y-h+n,2*w-1,2,k)
  end
end
for _,p in ipairs({{31,60,8},{35,57,5},{39,57,11},{45,54,7},{87,57,7},
    {94,56,4},{154,55,7},{182,54,8},{186,55,11},{190,56,5},{220,54,8}}) do
  fir(p[1],p[2],p[3],blue)
end
for _,p in ipairs({{3,64,14},{9,68,11},{14,71,7},{51,80,8},{56,77,11},
  {59,75,7},{67,71,10},{73,71,9},{77,74,13},{81,77,6},{87,81,8},
  {135,81,8},{142,77,11},{146,75,6},{157,71,9},{164,69,13},{169,74,10},
  {175,78,6},{212,74,9},{219,69,14},{225,65,11},{230,65,18},{244,60,14}}) do
  fir(p[1],p[2],p[3],plum)
end
for _,p in ipairs({{0,85,13},{7,83,10},{47,88,7},{52,87,11},{61,85,7},
  {76,89,8},{85,91,11},{153,92,7},{160,89,9},{166,88,14},{170,86,9},
  {179,88,6},{203,90,8},{210,87,10},{221,84,12},{237,81,10}}) do
  fir(p[1],p[2],p[3],night)
end
for _,x in ipairs({13,41,50,59,80,89,136,148,159,176,208,218}) do
  local y=85+x%6
  c:fill(x-3,y,9,1,slate)
  c:fill(x+1,y+2,5,1,slate)
  c:fill(x-1,y+3,3,1,blue)
  c:fill(x-3,y+5,7,1,plum)
end

-- Dark joints separate the suspended slabs. Light catches the left planes.
shape(ink,{59,27},{156,27},{153,33},{145,34},{138,38},{129,39},{125,45},
  {118,44},{111,53},{105,52},{102,46},{94,44},{90,48},{86,38},{75,36},{65,34})
shape(plum,{71,30},{148,30},{134,36},{122,38},{111,51},{106,50},{98,40},{90,43},{86,36})
shape(violet,{96,34},{105,36},{105,41},{109,45},{108,50},{103,43},{101,43})
shape(night,{107,32},{129,32},{120,39},{115,40},{111,48},{109,43})
shape(slate,{89,34},{96,35},{91,44},{89,41})
shape(violet,{120,38},{134,32},{127,39},{125,43},{121,42})
shape(ink,{79,32},{97,32},{94,36},{88,35},{85,37})
path(ink,{100,32},{107,35},{113,34},{118,36},{127,32})
path(ink,{114,45},{118,39},{121,38})
path(haze,{97,35},{101,37},{103,37})
path(slate,{109,37},{113,37},{115,38})
path(violet,{111,47},{112,43},{114,41})

-- The deeper moss curtains hang on the sheltered end.
for _,p in ipairs({{65,43},{69,53},{76,50},{80,67},{84,59},{94,53},
                    {101,47},{131,50},{142,58},{146,47},{153,39}}) do
  local x,y=table.unpack(p)
  path(night,{x,30},{x-1,36},{x+1,y-6},{x,y-3},{x+1,y})
  path(ink,{x-1,31},{x-2,36},{x,y-7})
  path(leaf,{x-1,y-10},{x-3,y-8},{x-3,y-7})
  c:fill(x+1,y-4,2,2,plum)
end
banks(ink,{{68,30,9,5},{79,31,9,6},{90,29,9,4},{107,29,12,4},
  {131,29,14,5},{146,30,11,5}})
for _,p in ipairs({{63,28,5,3},{71,26,6,3},{79,27,6,4},{87,26,5,3},
  {96,28,6,2},{104,28,4,2},{117,29,7,2},{126,27,6,2},{135,27,6,4},
  {142,28,5,4},{151,28,7,3}}) do
  local x,y,w,h=table.unpack(p)
  c:ellipse(x,y,w,h,blue,true)
  c:ellipse(x-1,y-1,w-1,h-1,leaf,true)
  c:fill(x-w+1,y-2,w,1,ochre)
  c:fill(x-2,y-h,2,1,"linen_d")
end
for _,x in ipairs({62,68,71,77,80,83,91,99,116,124,134,137,143,150,155}) do
  local y=29+x%3
  path(leaf,{x-1,y-3},{x,y},{x-1,y+2+x%5})
  path(ochre,{x-2,y-2},{x-1,y-1},{x-1,y+1})
end
for _,p in ipairs({{65,26,4},{74,25,3},{84,27,6},{92,27,3},
                    {110,28,5},{122,27,4},{133,26,4},{147,26,4}}) do
  local x,y,w=table.unpack(p)
  c:fill(x,y,w,2,blue)
  c:fill(x-1,y,w-1,1,leaf)
  c:fill(x,y-1,2,1,ochre)
end
path(leaf,{73,29},{75,32},{74,36},{76,39},{76,43})
path(ochre,{81,26},{80,32},{81,35},{80,39})
path(leaf,{145,29},{143,34},{144,40})
for _,x in ipairs({71,73,81,84,86,136,144,149}) do
  local y=25+x%2
  path(leaf,{x,y},{x-1,y-3},{x-3,y-4})
  path(ochre,{x,y},{x+2,y-3-x%4})
end

-- Slanted fractures and grass on the near bank.
shape(ink,{202,108},{214,96},{220,94},{225,86},{236,82},{245,80},{245,111})
shape(slate,{207,106},{217,96},{223,94},{227,87},{245,82},{245,107})
shape(plum,{214,106},{224,96},{229,95},{235,87},{245,85},{245,106})
shape(night,{219,106},{230,98},{238,96},{245,89},{245,107})
path(haze,{216,98},{220,96},{224,96},{230,88},{236,86})
path(ink,{224,104},{233,96},{237,95},{240,90})
path(leaf,{212,98},{216,94},{220,94},{225,86},{237,81},{245,81})
path(ochre,{222,90},{225,85},{235,81},{239,81})

local function reeds(x,y,h,d)
  path(ink,{x,y},{x,y-7},{x+d,y-h+3},{x+d,y-h})
  c:fill(x+d-1,y-h,2,6,ochre)
  c:fill(x+d-1,y-h,1,3,"linen_d")
  path(leaf,{x-1,y},{x-2,y-9},{x-6,y-14})
  path(slate,{x+1,y},{x+3,y-10},{x+7,y-14})
end
reeds(3,105,37,2)
reeds(9,106,29,3)
reeds(15,106,19,-1)
reeds(64,106,17,4)
reeds(70,106,22,3)
reeds(240,83,17,-2)

-- A quiet continuous strip under the boots and landing marker.
c:fill(0,106,246,16,night)
for _,x in ipairs({0,6,10,16,46,53,59,63,70,76,176,208,215,223,227,234,242}) do
  local y=102-x%4
  shape(leaf,{x,106},{x-2,y},{x+2,y+4},{x+5,y-2},{x+4,105})
  path(ochre,{x,105},{x+3,y+1})
  c:fill(x+3,105,5,1,slate)
end
c:fill(0,106,246,1,slate)
-- A fine moss lip runs under the toes, stopping just short of the rim.
for x=0,245 do
  if x < 80 or x > 182 then
    local h=(x*7+x//7)%5
    c:fill(x,107,1,h+1,blue)
    if h>2 then c:fill(x,107,1,h-2,slate) end
    c:fill(x,106,1,1,leaf)
    if x%13<5 then c:fill(x,106,1,1,ochre) end
    if x%7==3 then c:line(x,105,x+1,103,ochre) end
    if x%5==1 then c:line(x,106,x-1,104,leaf) end
  end
end
for _,x in ipairs({0,13,27,36,55,66,74,185,194,211,228,240}) do
  c:fill(x,106,4,1,"linen_d")
  c:fill(x+1,109+x%3,4,1,plum)
end
shape(ink,{0,117},{9,115},{12,117},{26,117},{34,120},{53,116},
  {62,116},{67,119},{79,119},{81,121},{0,121})
shape(ink,{182,121},{195,118},{211,119},{217,116},{228,116},{232,118},
  {237,117},{245,114},{245,121})
for _,x in ipairs({3,9,17,45,50,57,72,76,178,181,209,215,223,236,242}) do
  local y=104-x%4
  path(slate,{x,105},{x-1,y},{x-3,y-2})
  path(leaf,{x,105},{x+1,y},{x+4,y-4})
  c:fill(x-1,105,3,1,ochre)
end
return s
