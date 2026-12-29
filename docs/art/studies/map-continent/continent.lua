-- North-up relief, 468 x 268. Raised ridges in warm morning light.
local palette = require("palette")
local function ramp(k, hex)
  local colors = {}
  for h in hex:gmatch("%x+") do
    local name = "co_"..k..(#colors + 1)
    palette[#palette+1] = {name, "#"..h}
    colors[#colors+1] = name
  end
  return colors
end
local sea = ramp("sea","101e43 102d54 103d69 09537c 09708e 1193a3 3cbeb5 93ecce")
local pine = ramp("pine","192e42 184451 236055 3f8059 77a55f b5c460 e6d273")
local grass = ramp("grass","425947 697b42 95a94a b9be58 ded371 ffdc85")
local rock = ramp("rock","262441 413655 654d65 966965 c18a64 e1b376 ffe2a0")
local ice = ramp("ice","262749 444366 68698a 9691ac b0cbe0 e0eceb fff8de")
local gold = ramp("gold","753a50 9f4a45 c16341 de8546 ecaa54 ffce74 ffeda4")
local iris = ramp("iris","332247 523065 74468c a462af d28ad0 f6b4d7")
local mist = ramp("mist","548293 88afbb bed4d2 e4e5cf")
local w,h = 468,268
local s = px.sprite{w=w,h=h,palette=palette}
local c = s:layer("Terrain")
local abs,min,max,floor = math.abs,math.min,math.max,math.floor
local seed = 919
local function roll(n)
  seed = seed*48271%2147483647
  return seed%n
end
local function points(coords)
  local t = {}
  for i=1,#coords,2 do t[#t+1]={coords[i],coords[i+1]} end
  return t
end
local function poly(k,...) c:poly(points{...},k) end
local function line(k,...) c:path(points{...},k) end
local function dot(k,x,y,len) c:fill(x,y,len or 1,1,k) end
local function oval(k,x,y,a,b) c:ellipse(x,y,a,b,k,true) end

-- Shape the principal bays and headlands at chart scale, then break their
-- edges into little coves. The two sides of the opening inlet are four px apart.
local land = grass[3]
poly(land, 9,78, 35,48, 14,49, 39,20, 51,25, 74,11, 92,19,
  99,43, 122,53, 117,56, 134,61, 127,47, 110,37, 135,15, 161,9,
  177,16, 184,9, 195,17, 215,10, 234,15, 263,8, 278,18, 296,12,
  263,39, 273,41, 260,53, 273,59, 285,50, 278,44, 315,23,
  308,10, 339,7, 353,17, 384,9, 416,15, 431,12, 453,24, 408,23,
  382,38, 365,41, 362,50, 380,56, 409,58, 432,44, 449,52, 420,66,
  418,79, 449,87, 459,96, 420,115, 392,124, 403,132, 438,133,
  459,127, 448,143, 431,152, 401,158, 369,175, 383,192, 352,183,
  344,195, 384,204, 401,215, 355,218, 321,227, 302,216, 226,234,
  213,241, 220,251, 196,238, 216,214, 188,206, 166,218, 159,233,
  132,221, 100,214, 103,228, 56,223, 25,239, 18,231, 39,212,
  78,189, 58,191, 82,178, 66,161, 41,155, 53,144, 82,155, 111,142,
  94,143, 80,135, 57,137, 82,128, 112,136, 124,127, 135,126,
  141,116, 121,110, 97,110, 121,100, 103,87, 88,87, 65,81,
  86,75, 58,66, 64,76, 35,67)
poly(land,98,118,128,111,135,108,137,117,129,120,121,123,107,121)
-- Freshwater basin, with two drowned ridges and a low southern peninsula.
poly(sea[1],280,125,311,108,332,105,357,100,380,102,363,111,345,116,
  359,132,350,145,332,161,333,151,313,152,322,158,292,148,308,135)
for _,a in ipairs{
  {35,87,10,95,24,78,37,76,54,86}, {9,107,34,93,69,105,37,99},
  {29,145,16,132,22,121,59,109,47,120,26,129}, {43,132,79,110,69,121},
  {13,149,43,159,27,157}, {70,97,96,108,81,105},
  {205,222,228,210,270,220,214,236}, {381,211,415,217,398,220,368,237}
} do poly(land,table.unpack(a)) end
for _,a in ipairs{
  {119,121,5,3},{126,129,5,3},{48,120,6,3},{87,73,4,4},{302,132,6,4},
  {331,154,6,5},{318,127,4,2},{336,112,5,2},{349,140,3,2},{401,130,4,3},
  {388,204,6,3},{307,236,8,3},{385,236,6,2},{421,244,10,3}
} do oval(land,table.unpack(a)) end
-- Reefs and broken chains of coastal rocks.
for _,a in ipairs{
  {9,73,25,25},{19,22,39,10},{105,32,118,12},{386,8,446,17},
  {15,86,8,102},{29,106,9,122},{88,116,95,109},{18,188,47,166},
  {33,247,69,259},{137,246,165,239},{211,245,237,256},{313,236,355,238},
  {400,191,438,180},{419,194,449,199},{443,203,431,237},{428,236,371,251}
} do
  for i=0,9 do
    oval(land,a[1]+(a[3]-a[1])*i//9+roll(4),a[2]+(a[4]-a[2])*i//9+roll(4),roll(3)+1,roll(2)+1)
  end
end
local grid = {}
for i=0,65535 do grid[i] = roll(256)/128-1 end
local function wave(x,y)
  local u,v=x%1,y%1
  local i=(floor(x)+256*floor(y))%65024
  return (grid[i]*(1-u)+grid[i+1]*u)*(1-v)+(grid[i+256]*(1-u)+grid[i+257]*u)*v
end
local ground,depth = {},{}
for y=0,h-1 do
  for x=0,w-1 do
    local i=y*w+x
    local k=(abs(x-123)<12 and abs(y-125)<10) and 0 or 1
    local dx=3*wave(x/10,y/7)+2*wave(x/3,y/2)+roll(3)-1
    local dy=2*wave(x/8,y/6+7)+1.5*wave(x/3,y/2+7)+roll(3)-1
    ground[i]=c:get(x+floor(k*dx+.5),y+floor(k*dy+.5))==land
    depth[i]=ground[i] and 0 or 99
  end
end
-- Distance to land defines a shallow turquoise shelf and fine breakers.
for _,d in ipairs{1,-1} do
  for i=d==1 and 0 or w*h-1,d==1 and w*h-1 or 0,d do
    depth[i]=min(depth[i],1+(depth[i-d] or 99),1+(depth[i-w*d] or 99),
      1.4+(depth[i-w*d-1] or 99),1.4+(depth[i-w*d+1] or 99))
  end
end
local trees={}
for y=0,h-1 do
  for x=0,w-1 do
    local i=y*w+x
    local v=wave(x/19,y/11)+wave(x/6,y/4)*.5+wave(x/2,y/2)*.25
    local shade=wave(x/11,y/6)+.4*wave(x/5,y/2)+roll(10)*.025
    local col
    if ground[i] then
      local grove = y>165+v*12 and x>158+v*21 or x>357+v*8 and y>90
        or x<70+v*7 or x<185+v*9 and y<133+v*12 and (x>143+v*5 or y<99+v*9)
      local ramp = grove and pine or grass
      if x>226 and y>51+v*9 and y<99+v*10 and x+y*.85>323+v*13 then ramp=gold
      elseif x>310+v*7 and y>195+v*7 and y<226 and x<415 then ramp=rock
      elseif abs(x-212+(.46*(158-y)))<33+v*8 and abs(y-161)<11+v*6 then ramp=iris
      elseif y<39+v*12 or y<51+v*9 and x<110 then ramp=ice end
      local level = (ramp==gold and 5 or ramp==pine and 4 or 3.7)+v*1.6+shade
      col=ramp[min(#ramp,max(2,floor(level)))]
      if not ground[i-1] or not ground[i-w] then col=rock[7]
      elseif not ground[i+w] or not ground[i+1] then col=rock[5]
      elseif ramp==pine or ramp==grass or ramp==iris then
        if shade<.31 and roll(ramp==grass and 21 or 7)==0 then
          trees[#trees+1]={x,y,ramp==iris and iris or pine}
        end
      end
    else
      local d=depth[i]
      local reef=x>361 and y>183 and y<251
      local tide=wave(x/12,y/3)*.65+v*.49+roll(10)*.04
      local level=6.9-d*.45
      if reef then level=7-d*.2 end
      if x>283 and x<379 and y>100 and y<160 then level=max(level,5) end
      if d>11 then level=max(level,2.4+wave(x/37,y/18)) end
      col=sea[max(1,min(7,floor(level+tide)))]
      if d==1 then col=sea[8] end
      if ground[i-w] and not reef then col=rock[2+roll(3)] end
    end
    c:px(x,y,col)
  end
end
for j=1,1550 do
  local x,y=roll(w),roll(h)
  local i=y*w+x
  local d=depth[i]
  if d>2 then
    local l= d<9 and 7 or 4
    dot(sea[l+roll(2)],x,y,1+roll(3))
  end
end
for _,t in ipairs(trees) do
  local x,y,p=table.unpack(t)
  local a=2+roll(4)
  dot(p[2],x-1,y,4)
  c:line(x,y,x,y-a,p[1])
  for j=1,a-1 do
    dot(p[2],x-j//3,y-a+j,2+j//2)
    dot(p[3+roll(2)],x-j//3,y-a+j,1+j//3)
  end
  dot(p[5],x,y-a)
end

-- Folded massifs. Each peak has a craggy sunlit face, cold shadow,
-- and a broken cap. The lower spurs use exposed rock instead of ice.
local function peak(x,y,a,p)
  local left,right=a+roll(5)-2,a+roll(6)
  local rise=a//2
  local crest=y-a
  poly(p[1],x-left,y,x-left//2,crest+rise,x,crest-1,x+right//3,crest+rise-1,
    x+right,y-1,x+right//2,y,x+2,y-2,x-4,y)
  poly(p[3],x-left,y-1,x,crest,x+1,y-4,x-2,y-2,x-4,y-4)
  poly(p[4],x-left+2,y-2,x,crest,x-2,crest+rise,x-4,y-4)
  line(p[2],x+1,crest+2,x+right//2,y-5,x+right-3,y-2)
  line(p[5],x-left,y-1,x-5,y-6,x-3,crest+5,x,crest)
  if a>9 then
    line(p[2],x-6,y-2,x-3,y-5,x-1,crest+5,x-1,y-6)
    line(p[5],x-2,y-3,x+1,crest+5,x+2,y-6,x+6,y-4)
    line(p[4],x+5,crest+6,x+7,y-6,x+11,y-4)
  end
  if p==ice then
    poly(p[6],x-rise,crest+rise,x,crest-1,x+rise,crest+rise,x+2,crest+3,
      x,crest+rise-1,x-2,crest+3)
    line(p[7],x-rise-1,crest+rise,x,crest-1,x-1,crest+3,x-4,crest+rise)
    line(p[5],x,crest+1,x+1,crest+3,x+2,crest+3,x+rise,crest+rise)
    dot(p[7],x-1,crest,3)
  end
end
local function ridge(p,coords)
  for i=1,#coords,3 do peak(coords[i],coords[i+1],coords[i+2],p) end
end
ridge(ice,{
  67,23,10,78,26,13,57,29,9,83,31,9,68,35,13,43,37,14,92,42,12,77,44,16,
  34,43,9,50,45,14,57,51,11,45,56,10,
  149,21,11,163,24,10,176,20,8,186,23,14,200,26,10,150,28,14,
  135,33,12,123,37,8,146,40,11,160,40,15,175,45,9,151,47,10,
  218,26,13,229,24,9,245,21,10,260,25,16,268,30,10,254,32,12,
  214,34,11,224,35,15,202,41,12,245,43,12,257,44,16,
  183,52,10,198,53,9,211,52,14,233,54,10,163,58,8,177,62,11,219,64,11,
  319,20,11,331,21,13,338,25,14,389,24,13,402,23,9,419,22,7,
  351,29,9,364,27,11,374,29,8,317,31,12,329,32,10,310,39,11,
  296,46,9,323,45,10,338,46,13,353,40,10,367,43,7
})
ridge(rock,{
  29,60,8,54,63,10,104,61,11,88,66,8,116,69,9,99,74,7,125,81,10,135,86,8,
  152,91,9,165,94,8,180,79,9,203,72,8,231,71,7,279,69,7,434,61,10,
  397,102,9,410,96,10,421,91,9,439,94,8,391,122,10,381,128,9,
  426,147,8,400,151,10,389,157,8,372,157,7,359,176,10,373,180,8,
  284,179,11,272,181,9,260,186,8,213,191,9,
  82,161,10,93,167,8,101,171,8,121,178,7,96,183,11,88,188,9,
  114,193,10,138,195,9,167,205,7,82,206,8,65,215,10,50,218,8,33,228,7
})
local function river(...)
  local a=points{...}
  c:path(a,sea[4])
  for _,pt in ipairs(a) do pt[2]=pt[2]-1 end
  c:path(a,sea[7])
end
local function pool(x,y,r)
  oval(sea[4],x,y,r,3)
  oval(sea[6],x,y,r-2,2)
  dot(sea[8],x-r+2,y-1,r-2)
  dot(ice[7],x+1,y,3)
end
pool(168,30,8)
pool(236,40,10)
pool(75,53,7)
river(54,39,63,42,64,49,75,53,92,54,95,58,85,62,71,60,68,65)
river(167,31,180,34,183,38,172,40,178,47,155,53,149,58,156,62,143,69,
  151,75,164,76,170,82,164,89,158,91)
river(227,40,232,44,224,47,232,49,235,55,248,58,259,57,268,62,287,61)
river(362,27,351,32,356,38,349,40,340,39,332,45,305,54)
river(136,95,141,103,134,115,145,121,148,128,137,135,141,142,129,148,
  117,149,106,155,99,154,89,160)
river(128,148,111,144,107,139,92,135,80,138)
river(140,142,146,146,142,152,130,155,133,161,127,167,141,171,153,167,163,171)
river(158,161,170,164,164,171,175,177,168,181,178,185,173,191,181,199,179,204,190,211)
river(142,196,129,198,123,206,107,208,97,212,105,219)
river(259,182,242,187,247,193,238,199,256,204,265,211,260,217,271,221)
river(305,149,299,157,306,161,322,164,328,171,311,177,299,181,307,187,301,191,
  306,198,297,202,303,207,282,216)
river(330,177,318,182,309,181,299,181)
river(279,187,267,196,254,198,249,202)

-- Undercut ledges. The top and base follow separate broken contours.
local function shelf(x,y,r,drop,desert)
  local rim,wall=desert and gold or grass,desert and gold or rock
  for i=-r,r do
    local u=x+i
    local a=floor(y-abs(i/r)^3*4+wave(u/8,y)*2+wave(u/2,y))
    local b=floor(a+drop*(1-abs(i/r)^4)*.85+wave(u/3,y)*2+1)
    local k=floor(4-i/r+wave(u/3,y)*1.6+roll(3)-1)
    local col=min(5,max(2,k))
    if b>a then
      c:line(u,a,u,b,wall[col])
      dot(wall[1],u,b)
      if col>2 then dot(wall[col+1],u,a+1) end
      if desert and b>a+4 then dot(wall[max(1,col-1)],u,a+4) end
    end
    c:line(u,a-3-roll(2),u,a,rim[desert and 5 or 4])
    dot(rim[6],u,a)
    if roll(3)==0 then dot(rim[5],u,a-2,2) end
  end
end
for _,a in ipairs{
  {309,56,21,8},{343,58,24,10},{366,63,24,9},{312,64,14,8},
  {325,69,16,9},{385,72,25,11},{301,76,12,6},{356,77,12,10},
  {386,84,11,10},{363,89,10,8},{273,74,25,9},{258,68,18,8}
} do shelf(a[1],a[2],a[3],a[4],true) end
river(345,56,341,60,348,64,341,71,344,75,336,78,342,83,329,87,315,86,306,95,316,100,310,107)
river(400,87,393,92,381,95,370,104)
for _,a in ipairs{
  {214,86,37,9},{267,94,31,10},{190,100,23,12},{232,104,32,12},
  {170,112,21,10},{201,119,23,14},{258,125,31,12},{183,132,17,9},
  {218,141,24,10},{258,145,21,8},{245,157,23,10}
} do shelf(table.unpack(a)) end
local function fall(x,y,b)
  for i=0,3 do
    c:line(x+i,y,x+i,b,({sea[6],ice[7],sea[8],sea[5]})[i+1])
  end
  dot(sea[8],x-3,b+1,10)
  dot(ice[7],x-1,b,5)
  dot(ice[7],x-3,b-1,2)
end
river(213,68,201,74,208,79,191,83,190,96,184,100)
river(162,91,173,97,164,101,160,112,153,122,145,121)
river(246,90,234,96,239,100,223,104,229,111,214,115,209,119,202,131,186,136)
river(281,108,274,114,264,114,259,119,248,120,246,125,232,135,211,141)
fall(189,84,94)
fall(183,100,111)
fall(159,112,122)
fall(222,104,114)
fall(208,119,132)
fall(245,125,136)
fall(210,141,151)
ridge(iris,{265,109,7,273,111,10,281,113,8,200,152,7,207,155,9,226,169,7})
-- The basalt spur and its split glowing vent.
ridge(rock,{320,205,8,334,202,11,365,211,9,343,210,17,386,216,8})
line(gold[2],344,195,348,204,357,210,379,215,385,220)
line(gold[4],344,195,348,203,357,209,367,211)
dot(gold[6],344,194,3)
-- Hanging fragments throw narrow shadows to the southeast.
for _,a in ipairs{{201,88,2},{210,82,5},{218,85,2},{222,81,1}} do
  local x,y,r=table.unpack(a)
  oval(pine[3],x+3,y+r*2+4,r+1,1)
  poly(rock[1],x-r,y,x-r+1,y-2,x+r,y-4,x+r,y,x,y+r+2)
  poly(rock[4],x-r+1,y,x+r-1,y-3,x,y+r)
  line(rock[7],x-r+1,y,x+1,y-2,x+r-1,y-3)
  line(iris[4],x,y+1,x+1,y+2)
end

-- Silt bars split the water outside the sheltered inlet. Golden reeds on
-- its southeast edge face dark pines on the sloping northwest bank.
poly(sea[6],97,125,110,123,122,124,134,119,128,124,116,129,114,133,106,131)
line(sea[8],104,124,110,123,121,124,131,120)
line(grass[6],113,132,116,129,123,127,129,126)
dot(sea[7],115,126,5)
dot(sea[8],110,128,3)
for _,a in ipairs{{126,128},{116,130},{134,125},{117,137},{101,137},{88,133},{120,145},{100,153}} do
  for i=0,5 do
    local x,y=a[1]+i,a[2]+roll(2)
    c:line(x,y,x,y-roll(3),grass[3+roll(4)])
  end
end
for _,a in ipairs{{115,121},{119,122},{111,120}} do
  local x,y=table.unpack(a)
  poly(pine[1],x-2,y,x,y-6,x+2,y)
  line(pine[4],x-2,y-2,x,y-6,x,y-3)
  dot(pine[5],x,y-6)
end
-- High crowns on the southern waterways and in the violet groves.
for _,a in ipairs{
  {183,160,iris},{198,162,iris},{221,165,iris},{242,153,iris},{211,170,iris},
  {191,195,pine},{233,212,pine},{270,198,pine},{285,185,pine},{315,194,pine},
  {340,178,pine},{371,145,pine},{422,101,pine},{383,141,pine},{164,129,pine}
} do
  local p=a[3]
  for i=1,20 do
    local x,y=a[1]+roll(22)-11,a[2]+roll(7)-4
    oval(p[1],x,y,3,2)
    oval(p[3],x-1,y-1,2,2)
    dot(p[4],x-3,y-2,3)
    dot(p[5],x-2,y-3,2)
  end
end
-- Sea fog lies in narrow pockets across the eastern passes. Thin streaks
-- of the same colour mark spray in the forest and steam over basalt.
local function fog(x,y,r)
  for i=1,r do
    local u,v=x+roll(2*r)-r,y+roll(4)
    dot(mist[1],u,v,3+roll(7))
    dot(mist[2],u-1,v-1,3+roll(6))
    if i%3==0 then dot(mist[3],u,v-2,4) end
  end
  dot(mist[4],x-2,y-2,r//2+2)
end
fog(409,109,14)
fog(391,111,6)
fog(434,105,7)
fog(411,145,10)
fog(363,166,9)
fog(149,100,6)
fog(181,113,5)
fog(374,204,4)
fog(348,193,3)
-- Cold runoff carves a cove below the western shoulder. The barrier
-- ridge frames a much calmer sound to the south.
river(61,56,59,61,53,64,51,67,48,70)
poly(sea[5],45,74,47,70,52,66,56,65,58,68,60,74)
line(sea[8],45,72,48,68,52,66,56,65)
line(rock[6],38,123,45,121,51,121,54,119)
line(pine[4],39,122,44,120,51,120,54,118)
line(sea[8],34,128,40,125,44,125,47,124,51,124)
-- Long crests loop around the outer reefs, leaving still blue channels.
line(sea[7],450,211,445,226,434,239,419,246,403,249)
line(sea[8],444,226,440,231,437,237,427,242)
line(sea[8],415,247,406,249,401,249)
for _,a in ipairs{
  {78,9},{12,160},{58,175},{13,219},{66,245},{97,235},{181,230},
  {263,245},{319,250},{358,255},{409,173},{444,117},{390,47},{450,38}
} do
  local x,y=table.unpack(a)
  for i=1,8 do
    dot(sea[3+roll(2)],x+roll(16)-8,y+roll(6)-3,2+roll(5))
  end
  dot(sea[5],x,y,4)
  dot(sea[5],x-2,y+1,2)
end
return s
