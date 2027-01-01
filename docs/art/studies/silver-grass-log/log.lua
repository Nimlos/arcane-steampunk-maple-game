-- Grass above the spray · N08/B/H5. A snapped, sun-bleached tree in profile.
-- The entire top row meets the boots. Both twisted knees root at y80.
local palette = {table.unpack((require("palette")))}
local function ramp(name, rgb)
  for i, v in ipairs(rgb) do palette[#palette+1] = {name..i, "#"..v} end
  return function(i) return name..math.max(1,math.min(#rgb,math.floor(i))) end
end
-- Extend the Fern Pools bark from violet hollows to the exposed heartwood.
local wood = ramp("bark", {"211c35","33283e","493649","5c4350","78534c","966147",
                           "b47b50","d59a5a","edb974","ffda90","ffefbd"})
local moss = ramp("moss", {"172635","213d31","426323","788e16","adbf1a","e1e82a","fffa67","ffffb6"})
local bloom = ramp("violet", {"4d2a65","8656b9","bc88e5","ebb3ff","fff0fe"})
local s = px.sprite{w=384,h=82,palette=palette}
local c = s:layer("terrain")
local floor, sin, exp = math.floor, math.sin, math.exp
local function hash(x,y)
  local n=(x*0x38deed13+y*0x65fe5671+0x798bb09a)&0xffffffff
  n=((n~(n>>16))*0x5bd1e995)&0xffffffff
  return ((n~(n>>14))%173)/173
end

-- Sweep between asymmetric contours. Each row gives y, left edge and right edge.
-- The grain follows the bend, widening where a root flares into the earth.
local function knee(light,rows)
  for i=2,#rows do
    local a,b=rows[i-1],rows[i]
    for y=a[1],b[1] do
      local t=(y-a[1])/(b[1]-a[1])
      local l=floor(a[2]+t*(b[2]-a[2])+.5)
      local r=floor(a[3]+t*(b[3]-a[3])+.5)
      for x=l,r do
        local u=(x-l)/math.max(1,r-l)
        local g=u*14+.64*sin(.23*y+4*u)+.73*sin(.11*y+x*.14)
        local facet=sin(g)+.62*sin(2.2*g)
        local chips=hash(x,y//3)+.58*hash(x,y)
        local k=light+1.6-3.1*u+1.26*facet+chips
        if facet>.55 and chips>.89 then k=k+1.3 end
        if x==r or y==80 then k=1 elseif x==l then k=light-.7 end
        c:px(x,y,wood(k))
      end
    end
  end
end
knee(2,{{14,14,59},{33,24,46},{48,24,43},{60,17,45},{71,9,55},{80,0,66}})
knee(3,{{18,42,72},{24,40,59},{31,36,49},{43,31,42},{57,34,41},{70,41,53},{77,52,61},{80,58,69}})
knee(3,{{23,13,35},{35,21,35},{47,20,32},{59,12,25},{74,1,16},{80,0,11}})
knee(4,{{17,35,57},{27,29,44},{40,26,38},{55,22,32},{70,18,28},{80,15,34}})
knee(2,{{16,316,362},{32,332,358},{44,337,357},{62,335,367},{71,323,377},{80,311,383}})
knee(3,{{17,307,336},{25,322,345},{39,336,353},{52,338,349},{64,333,344},{73,322,336},{80,303,328}})
knee(4,{{18,334,350},{29,342,360},{42,345,363},{56,346,359},{64,341,353},{76,330,348},{80,326,350}})
knee(3,{{39,355,359},{50,348,368},{63,354,372},{74,361,377},{80,370,381}})

-- The lower bark ends in two short, forked branch heels. Keep the span
-- between them shallow, even under the knot at the centre.
local function branch(points)
  c:poly(points,wood(1))
  c:path(points,wood(1),true)
end
branch{{39,21},{91,14},{78,23},{70,31},{52,36},{49,39},{54,34},{44,35},{67,29}}
branch{{74,24},{83,30},{93,32},{81,32},{70,27}}
branch{{289,15},{305,14},{319,26},{333,29},{327,30},{331,35},{318,30},{314,35},{315,28}}
c:path({{82,18},{69,30},{54,34}},wood(5))
c:path({{79,18},{67,29},{57,32}},wood(6))
c:path({{76,24},{82,30},{90,31}},wood(4))
c:path({{300,16},{318,28},{326,29}},wood(4))
c:path({{304,17},{319,27},{326,28}},wood(6))
c:path({{301,16},{317,28},{327,32}},wood(5))

-- Warm streaks fan around old knots and disappear into the violet underside.
for x=0,383 do
  local knots=exp(-((x-119)/13)^2)+.84*exp(-((x-278)/16)^2)
  local depth=20+.88*sin(.065*x)+.7*sin(.142*x)+hash(x//4,9)+1.4*knots
  local bottom=math.min(23,floor(depth))
  for y=0,bottom do
    local u=y/depth
    local g=y-.7*sin(.102*x+u*5)-.38*sin(.233*x+u*2)-4.5*knots*(2*u-1)
    local facet=sin(g*1.55)+.5*sin(2.87*g+.053*x)
    local chip=hash(x//4,y)+.6*hash(x,y)+.65*hash(x//7,y//2)
    local k=9.7-7.9*u+1.24*facet+1.3*(chip-1)
    if g<9 and facet>.14 then k=k+1.95 end
    if y==bottom then k=1 end
    if x>=math.abs(4*sin(y*.49))+y*.32 and x<384-floor(2.4-2.4*sin(y*.55)) then
      c:px(x,y,wood(k))
    end
  end
end
for _,p in ipairs({{119,12},{278,11}}) do
  local x,y=table.unpack(p)
  for j=-4,4 do
    for i=-10,10 do
      local f=(i+.7*j)^2/90+j*j/15
      if x==278 then f=(i-1.22*j)^2/44+j*j/11 end
      if f<1 then
        local k=f<.21 and 1 or 5+1.85*sin(f*9.5)-.49*j+.68*hash(i,j)
        c:px(x+i,y+j,wood(k))
      end
    end
  end
  c:line(x-4,y,x-1,y-1,wood(7))
  c:line(x,y+1,x+2,y+1,wood(4))
end

-- Broken planes of dry wood. Jog the cracks at the cut, keeping their tips sharp.
local function shard(points,k)
  c:poly(points,wood(k))
  c:path(points,wood(k),true)
end
shard({{0,7},{15,11},{11,8},{42,18},{23,23},{7,20},{12,18},{1,13}},2)
shard({{0,7},{18,13},{16,9},{39,18},{20,17},{5,11}},6)
shard({{0,7},{8,9},{17,14},{5,10}},9)
shard({{1,1},{17,1},{42,9},{48,18},{24,16},{6,8}},4)
shard({{2,1},{25,2},{51,12},{29,11},{22,9},{26,12},{11,7}},8)
shard({{2,0},{9,0},{20,6},{31,9},{16,6}},11)
shard({{14,0},{26,1},{45,8},{30,6}},10)
shard({{8,5},{20,10},{15,10},{31,15},{20,12}},6)
shard({{382,8},{383,12},{376,14},{363,14},{378,12}},3)
shard({{382,5},{381,9},{364,10},{374,7}},8)
shard({{376,12},{382,14},{380,17},{362,19}},5)
shard({{367,15},{379,14},{375,16}},7)
knee(3,{{27,380,380},{30,378,382},{53,346,378},{65,344,374},{80,347,380}})
knee(5,{{31,371,372},{41,362,370},{51,348,367},{64,337,361},{73,346,353}})
knee(6,{{25,379,379},{30,375,379},{42,370,377},{52,362,371},{59,350,367},{64,348,362}})
shard({{379,25},{374,39},{368,48},{374,34}},11)
shard({{372,31},{365,43},{352,53},{363,42}},10)
shard({{367,49},{357,56},{364,48},{372,42}},9)
knee(5,{{44,34,34},{53,25,38},{64,20,42},{74,13,49},{80,7,30}})
shard({{34,44},{32,54},{19,67},{25,55}},9)
shard({{37,51},{40,63},{33,57},{30,60}},7)

-- Bark flakes peel away from the dry central patches.
shard({{92,9},{99,7},{113,7},{104,9},{107,9},{96,10}},8)
shard({{102,7},{108,6},{116,6},{110,7}},10)
shard({{132,14},{139,11},{152,10},{142,12}},6)
shard({{167,9},{177,7},{187,8},{192,7},{185,10},{171,10}},8)
shard({{174,8},{180,8},{184,9},{175,9}},10)
shard({{202,12},{196,14},{174,14},{195,13}},3)
shard({{226,11},{243,8},{235,11},{232,10}},7)
shard({{239,8},{251,6},{263,6},{248,8}},10)
shard({{252,8},{267,5},{274,5},{263,8}},8)
shard({{273,14},{290,9},{300,10},{288,11},{284,13}},6)
shard({{324,9},{332,7},{351,8},{342,9}},9)

-- The junctions thicken at the trunk and run out to splinter-thin tips.
shard({{88,16},{76,22},{69,29},{60,31},{69,31},{81,22}},4)
shard({{84,17},{76,21},{68,29},{76,23}},7)
shard({{75,24},{83,30},{89,31},{82,31}},5)
shard({{291,15},{305,15},{316,25},{327,29},{317,28},{301,19}},4)
shard({{294,14},{302,15},{316,25},{320,27},{314,26},{301,17}},7)
shard({{294,14},{301,14},{307,18},{303,17}},9)
shard({{317,27},{322,29},{331,33},{326,33}},5)
c:path({{61,32},{55,31},{51,31}},wood(3))
c:path({{89,31},{94,31},{98,33}},wood(2))
c:path({{317,27},{314,35},{311,37}},wood(3))

-- Clumps of soft moss pile up over the split ends. Light only catches
-- the shoulders of the lower cushions, leaving the two little hollows dark.
local function pillow(x,y,w,h,light)
  for i=-w,w do
    local rise=math.sqrt(1-(i/w)^2)
    local top=floor(y-h*.52*rise+sin(.66*i)+hash(x+i,y))
    local base=floor(y+h*.45*rise+1.6*hash(x+i,y))
    for j=top,base do
      local fleck=hash((x+i)//2,j//2)+hash(x+i,j)
      local k=light-4*(j-top)/h-.64*i/w+1.93*(fleck-1)
      if j==base then k=1 end
      c:px(x+i,j,moss(k))
    end
  end
end
for _,p in ipairs({
  {29,75,27,9,4},{46,76,15,7,5},{16,70,15,8,6},{27,64,10,7,6},
  {38,69,9,9,5},{21,72,8,8,5},{31,60,6,6,6},
  {346,74,25,10,4},{354,63,12,9,6},{343,68,10,7,5},{334,72,11,7,5},
  {362,68,8,9,6},{372,72,10,8,5},{357,59,7,6,6}
}) do pillow(table.unpack(p)) end
c:grid(25,68,{"...abccca...","..abddbcba..",".abddaaaaba.",".adaaaaaaab.","bdaaaaaaaaab","daaaaaaaaaaa"},
         {a=wood(1),b=wood(3),c=wood(6),d=wood(4)})

-- Irregular cushions sit above trailing strands of heart-shaped leaves.
local function trail(x,y,h,light)
  for j=0,h do
    local u=x+floor(1.3*sin(j*.36+x))
    c:line(u,y+j,u,y+j+1,moss(2))
    if j%3==0 then
      local side=j%6==0 and 1 or -1
      local k=light-floor(1.5*j/h)
      for i=0,3 do
        c:line(u+side*i,y+j+i//2,u+side*i,y+j+3+i//2,moss(1))
      end
      c:line(u+side,y+j+1,u+side*3,y+j+2,moss(k+1))
      c:line(u+side,y+j+2,u+side*3,y+j+3,moss(k))
      c:px(u+side*2,y+j+1,moss(k+2))
    end
  end
end
for _,v in ipairs({
  {30,13,16,5},{43,8,14,4},{51,7,20,5},{59,6,26,4},{68,6,15,4},
  {84,4,6,5},{157,5,11,4},{163,6,7,5},{216,4,12,5},{222,5,6,5},
  {305,4,6,5},{311,6,12,4},{319,5,5,5},{373,3,7,4}
}) do trail(table.unpack(v)) end
for _,v in ipairs({
  {35,14,12,10,6},{50,9,16,10,6},{64,7,17,10,6},{79,5,12,7,6},
  {153,5,15,8,6},{167,5,10,7,6},{218,6,16,9,6},{310,5,15,8,6},{366,5,13,7,6}
}) do pillow(table.unpack(v)) end
for x=0,383 do
  local drape=1.5+sin(.17*x)+.65*sin(.51*x)+1.4*hash(x//2,13)
  if x<23 then drape=0 end
  for y=0,math.max(0,floor(drape)) do
    local chip=hash(x//2,y)+hash(x,y)
    local k=7.1-.95*y+1.58*(chip-1)
    if y==0 then k=7.15+.88*chip end
    c:px(x,y,x<23 and wood(11) or moss(k))
  end
end

-- Violets mark the left break and the foot of the splintered stump.
local function violet(x,y)
  c:grid(x-3,y-3,{"..243..","3324322","3435332",".23s21.",".341431.",".32.32.","..1.1.."},
    {["1"]=bloom(1),["2"]=bloom(2),["3"]=bloom(3),["4"]=bloom(4),["5"]=bloom(5),s=moss(7)})
end
for _,p in ipairs({{51,8},{60,6},{56,13},{14,71},{47,74},{365,70},{371,74}}) do
  violet(table.unpack(p))
end
for _,x in ipairs({42,65,69,148,151,164,215,304,312,356,362}) do
  local y=2+x%3
  c:line(x,y,x+1,y+2,moss(4))
  c:line(x-1,y,x+1,y,bloom(5))
  c:px(x,y-1,bloom(5))
end
return s
