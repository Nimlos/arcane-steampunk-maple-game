-- Blue Post, 420 x 256. A sealed letter in a glacial wall, behind the path.
local palette={table.unpack((require("palette")))}
local function ramp(name,colours)
  local r={}
  for hex in colours:gmatch("%x+") do
    r[#r+1]=name..(#r+1)
    palette[#palette+1]={r[#r],"#"..hex}
  end
  return r
end
local ice=ramp("ice","254475 305d91 3776ab 4891c2 68aed9 89c9e8 a9def5 d1ecff f2faff")
local sea=ramp("sea","163850 195264 206672 2d7a80 429596 65b6ad 90d6c9 bbf2e0 e8fff9")
local cork=ramp("oak","372737 613e36 825337 a97248 d59961 f4bf80 ffe0ab")
local rim=ramp("rim","372838 6d472c a87536 d79b47 fcd17e fff2b0 fffff2")
local roll=ramp("roll","453537 795843 9d7e5d c8a877 e7cd98 f9e4b7 fff7d9")
local red=ramp("bow","4e2031 872331 b62c38 e24339 fc6750 ff9b76")
local s=px.sprite{w=420,h=256,palette=palette}
local floor,abs,sin,sqrt=math.floor,math.abs,math.sin,math.sqrt
local function shade(r,t)
  return r[math.max(1,math.min(#r,floor(t+.5)))]
end
local function shape(layer,col,...)
  local p,coords={},{...}
  for i=1,#coords,2 do p[#p+1]={coords[i],coords[i+1]} end
  layer:poly(p,col)
  layer:path(p,col,true)
end
local function plane(layer,level,...)
  shape(layer,ice[level],...)
end
local back=s:layer("pressed ice")
plane(back,3, 5,255,42,235,65,191,85,158,110,93,128,64,174,42,188,19,214,0,294,0,294,255)
plane(back,5, 39,255,74,175,86,163,74,225,137,123,116,209,127,255)
plane(back,6, 43,255,71,186,66,213,83,194,61,239)
plane(back,4, 76,210,89,147,112,92,128,64,176,41,131,116)
plane(back,2, 87,177,128,72,151,61,133,106)
plane(back,5, 98,156,117,127,130,117,157,60,158,98)
plane(back,6, 110,101,128,64,179,40,153,59,132,69)
plane(back,8, 118,82,128,64,177,41,159,55,147,56,131,66)
plane(back,5, 129,120,166,45,177,37,184,20,212,0,277,0)
plane(back,6, 155,77,182,23,206,4,181,64,177,46)
plane(back,8, 161,64,181,20,209,0,218,0,185,24)
plane(back,4, 161,95,224,0,249,0,217,63,184,121)
plane(back,2, 192,106,223,33,238,17,218,79,256,43,294,19,294,145,189,255,132,255)
plane(back,4, 212,234,264,83,294,53,294,255,180,255)
plane(back,5, 221,167,278,86,294,32,294,94)
plane(back,7, 267,101,294,50,294,62,282,88)
plane(back,2, 51,255,106,188,101,206,129,170,136,255)
local function frost(layer)
  local index={}
  for i,c in ipairs(ice) do index[c]=i end
  layer:map(function(x,y,c)
    if not index[c] then return end
    local u=floor((x+.41*y+1.4*sin(y*.18+x*.11))/3)
    local v=floor((y+x*.62)/5)
    local grain=sin(u*3.42+v*1.63)*.48+sin(x*.14+y*.05)*.38
    local vein=sin(x*.51+y*.24+sin(y*.19+x*.11))
    return shade(ice,index[c]+grain+.39*vein)
  end)
end
frost(back)

-- Measure down and across the bottle from the middle of the cork.
local function material(u,v,x,y)
  local a=abs(v)
  local bow=u-v*v*.006
  if bow>=20 and bow<31 and a<29 then
    local d=bow-20
    if a>28 or d<1 or d>10 then return rim[1] end
    for _,k in ipairs({-23,-9,7,22}) do
      local dist=(v-k)^2+(d-5.3)^2
      if dist<5 then return dist>2 and rim[2] or d<5.4 and rim[7] or rim[4] end
    end
    local t=4-.056*v+1.4*sin(.32*v+.5)
    if d<2 or d>9 then t=6-.04*v elseif d>8 then t=2.2 end
    return shade(rim,t)
  end
  if bow>=-5 and bow<22 and a<21.5+u*.06 then
    if a>20.5+u*.06 or bow< -4 then return cork[1] end
    local chip=sin(floor(v*.39)*3.31+floor(u*.45)*2.1)
    local t=4.7-v*.088+.46*sin(v*.84)+chip*.47
    if chip>.94 then t=t-2 end
    if bow< -2 then t=t+2 elseif bow>18 then t=t-1.6 end
    return shade(cork,t)
  end
  if bow<25 then return end
  local r=53
  if u<56 then r=23+math.max(0,u-49)^2*.08
  elseif u<91 then r=25+28*sqrt(1-((u-91)/35)^2)
  elseif u>232 then r=53-((u-232)/5)^2 end
  local edge=r-a
  if edge<0 or u>250 then return end
  if edge<1.6 then return sea[1] end

  -- A turned lower end reveals the successive layers of the scroll.
  local h=v-1-.045*(u-139)
  local z=u-140
  local spiral=sqrt((h/16.8)^2+((u-213)/6.7)^2)
  if spiral<1 then
    if spiral>.87 then return roll[2] end
    local twist=(spiral*2.7+math.atan(u-213,h*.42)/6.283)%1
    return shade(roll,2.1+twist*2.5-.04*h)
  end
  if abs(h)<16.8 and u>82+.019*h*h and u<213 then
    if abs(h)>15.8 or u<83+.019*h*h then return roll[2] end
    local t=5.8-.105*h-.005*h*h+.28*sin(h*.55+sin(u*.22))
    if u<85+.019*h*h then t=t+.9 end
    if h>9+.04*z then t=t-.86 end
    if abs(z)<6+.009*h*h then return red[2] end
    if abs(z)<10+.018*h*h then t=t-1.25 end
    return shade(roll,t)
  end

  local f=v/r
  local shine=abs(f+.64+.055*sin(u*.055))
  local t=3.45-f*.73+sin(x*.13+y*.066)*.39+sin(y*.26+x*.14)*.3
  if edge<3 then t=v<0 and 7 or 4
  elseif edge<5 then t=v<0 and 5 or 2
  elseif edge<9 then t=t+1.5
  elseif shine<.086 then t=t+(u<97 and 4 or 2.3)
  elseif shine<.16 then t=t+1.1 end
  if u<56 and abs(v)<11 then t=t+sin(u*.32)*.68 end
  if bow<34 then t=t-1.6 end
  local cap=u-56-35*(1-sqrt(math.max(0,1-((a-25)/28)^2)))
  if a>24 and u<91 and cap<6 then t=t+1.8 end
  if u>176 then t=t+.95 end
  return shade(sea,t)
end
local glass=s:layer("sea glass and letter")
for y=0,255 do
  for x=75,294 do
    local u,v=-.5*(x-265)+.866*(y-16),.866*(x-265)+.5*(y-16)
    local c=material(u,v,x,y)
    if c then glass:px(x,y,c) end
  end
end

local ribbon=s:layer("scarlet silk")
local function silk(k,...) shape(ribbon,red[k],...) end
-- Forked tails curve around the roll.
silk(1, 194,135,182,144,157,154,144,164,154,163,151,175,164,163,181,155,196,141)
silk(4, 192,138,181,146,157,155,148,162,156,162,153,171,161,163,179,154)
silk(3, 186,143,166,154,156,162,177,154)
silk(5, 151,160,161,154,168,152,159,157)
silk(1, 195,139,196,158,192,188,201,180,205,186,206,173,201,151,198,139)
silk(3, 196,140,198,160,194,185,201,178,204,182,205,173)
silk(4, 199,153,203,170,201,176,197,181,199,168)
silk(5, 197,175,199,162,200,169)
-- Cupped loops and their deep inner folds.
silk(1, 196,135,188,121,178,115,173,116,166,135,169,139,180,142,194,140)
silk(4, 194,134,187,122,178,116,174,117,167,134,179,134,191,139)
silk(5, 173,120,178,117,182,119,189,129,178,125,170,129)
silk(6, 174,120,178,118,180,119,176,120)
silk(3, 168,135,176,130,191,138,178,136)
silk(2, 168,136,172,134,189,139,181,141,171,139)
silk(1, 182,127,190,131,194,137,186,133)
silk(1, 197,135,209,132,221,134,227,139,226,144,218,157,213,158,204,151,197,142)
silk(3, 199,136,208,133,220,135,226,140,225,144,218,155,212,148,199,141)
silk(4, 200,136,211,134,221,137,224,142,215,140)
silk(5, 209,135,216,135,221,138,212,137)
silk(2, 201,142,213,149,217,156,212,156,206,151)
silk(4, 200,140,212,143,220,150,210,146)
silk(1, 199,138,211,138,215,141,207,140)
silk(1, 189,136,193,131,200,131,204,135,202,141,198,145,192,144,189,141)
silk(3, 190,136,193,132,200,132,203,135,197,144,190,141)
silk(2, 194,143,195,137,200,132,197,138,196,143)
silk(5, 191,137,194,132,198,132,194,136,192,140)
silk(5, 198,138,201,134,202,135,199,139)
ribbon:line(193,135,195,133,red[6])

local glint=s:layer("reflected snow")
shape(glint,sea[8], 176,97,186,77,196,66,210,61,200,70,194,74)
shape(glint,sea[9], 184,82,190,71,200,65,205,65,195,72,189,82)
glint:path({{199,58},{208,55},{218,55}},sea[8],false)
glint:line(222,56,228,58,sea[7])
glint:line(234,48,240,37,sea[9])
glint:line(126,182,146,148,sea[7])
glint:line(151,139,169,106,sea[8])
glint:line(121,195,124,187,sea[8])
glint:line(215,195,227,174,sea[6])
glint:line(235,159,242,147,sea[7])
glint:path({{262,118},{267,105},{267,95}},sea[6],false)

-- Ice caught in front of the bottle. Keep the centre of the roll clear.
local front=s:layer("splintered ice")
local function shard(k,...) plane(front,k,...) end
shard(4, 0,255,15,243,40,241,61,222,73,230,99,212,133,199,142,245,156,255)
shard(5, 5,255,17,245,40,241,62,222,54,248,66,241,92,218,132,199,105,237,80,254)
shard(7, 1,255,16,243,37,241,24,246,21,253,16,247)
shard(6, 26,255,39,242,62,222,44,248,56,242,71,233,54,255)
shard(7, 54,250,86,221,101,214,124,203,109,218,91,224,77,241)
shard(8, 72,235,88,219,131,199,111,211,97,216,90,221)
shard(6, 76,255,117,215,112,231,124,220,100,255)
shard(5, 132,202,144,255,124,255,108,253)
shard(3, 113,255,127,225,122,246,132,236,136,210,142,255)
shard(4, 97,255,139,233,169,221,176,255)
shard(6, 106,255,143,231,167,223,147,244,152,234,121,255)
shard(8, 111,247,143,229,169,221,159,227,149,230)
shard(3, 171,255,239,183,254,175,294,97,294,255)
shard(5, 180,255,203,236,223,225,239,185,263,169,247,213,238,255)
shard(7, 211,247,238,183,259,173,244,186)
shard(4, 219,255,246,193,236,232,248,216,241,255)
shard(6, 246,205,263,142,294,99,294,132,270,166)
shard(8, 253,176,265,135,294,98,277,128,270,135)
shard(5, 255,248,268,163,294,126,287,194)
shard(6, 231,255,259,204,294,186,294,255)
shard(4, 250,255,266,205,294,188,277,228,294,210,294,255)
shard(8, 241,239,257,203,294,186,286,195,261,209)
frost(front)
local crack=s:layer("stress lines")
local function split(points)
  local shadow={}
  for i,p in ipairs(points) do shadow[i]={p[1],p[2]+1} end
  crack:path(shadow,ice[5],false)
  crack:path(points,ice[8],false)
end
split({{186,23},{171,73},{181,84},{187,102},{204,112},{234,123},{243,129},{267,118},{294,98}})
split({{243,129},{249,140},{263,148}})
split({{187,102},{179,100},{163,122},{150,132},{117,104}})
split({{150,132},{154,139}})
split({{81,168},{88,174},{117,190},{133,199},{163,221},{174,220},{238,183},{284,157}})
split({{117,190},{156,179},{191,163},{212,150}})
split({{191,163},{185,172}})
split({{169,221},{173,239},{173,246}})
split({{265,145},{233,168},{212,197}})
split({{183,56},{216,30},{240,0}})
for _,p in ipairs({{187,102},{243,129},{117,190},{169,221},{150,132},{238,183},{171,73}}) do
  local x,y=table.unpack(p)
  crack:line(x-2,y,x+1,y,ice[9])
  crack:line(x,y-2,x,y+2,ice[9])
end

-- Far side of the iceberg, revealed as the camera passes the letter.
-- Carry the oblique breaks in the ice through the edge of the first view.
local ridge=s:layer("lee face")
local function facet(k,...) plane(ridge,k,...) end
facet(3, 295,0,315,0,326,16,329,46,345,67,349,86,347,109,365,101,371,137,368,166,382,189,385,214,397,232,415,246,419,255,295,255)
facet(2, 295,19,316,5,320,47,341,72,329,106,309,155,295,183)
facet(5, 295,29,306,0,316,0,320,21,312,69,298,94,295,94)
facet(6, 300,19,307,0,315,0,304,33)
facet(7, 295,49,312,17,305,47,295,63)
facet(4, 299,84,319,17,328,44,316,83,320,52)
facet(3, 320,15,327,20,330,47,322,67,325,42)
facet(2, 311,110,340,65,344,75,324,124,310,172)
facet(4, 327,103,343,67,349,87,338,111,342,88)
facet(6, 295,98,321,78,308,105,295,125)
facet(8, 295,98,320,79,312,90)
facet(5, 295,126,316,95,320,80,330,94,310,137,315,113,302,132)
facet(4, 295,145,306,125,298,149,315,141,295,174)
facet(2, 297,177,322,133,326,109,339,97,317,173)
facet(4, 304,185,334,116,364,101,359,143,332,184)
facet(6, 307,180,330,119,346,110,335,132,329,136)
facet(8, 326,133,332,116,365,101,352,111,337,118)
facet(5, 319,173,354,111,341,153,347,135,337,168)
facet(3, 359,112,365,102,371,137,362,157,353,159,365,127,359,134)
facet(2, 326,198,350,152,358,125,354,164,369,141,366,167,342,215)
facet(6, 295,186,320,174,336,154,322,179,308,204,295,214)
facet(5, 295,189,313,180,302,200,295,207)
facet(8, 295,186,318,172,327,164,321,175,309,181)
facet(4, 295,209,309,194,327,169,313,213,330,185,315,255,295,255)
facet(3, 302,255,324,187,344,165,334,202,327,217,314,255)
facet(2, 310,255,325,206,339,193,356,167,348,197,362,178,347,255)
facet(4, 329,247,350,201,356,180,368,165,380,191,365,228)
facet(6, 340,221,357,177,367,166,365,179,357,186,352,202)
facet(3, 350,230,369,168,378,185,366,207,371,189)
facet(5, 298,255,327,218,360,207,377,194,371,226,392,232,405,255)
facet(7, 306,244,326,217,360,206,334,220,322,223)
facet(4, 313,255,340,218,355,210,346,235,364,211,361,240,356,255)
facet(3, 352,253,377,199,373,224,384,215,390,239,386,255)
facet(6, 332,255,354,239,372,233,386,224,400,241,415,246,419,255)
facet(8, 345,246,371,233,386,224,390,230,381,229,372,237)
facet(4, 355,255,381,232,382,243,393,233,401,245,410,247,417,255)
facet(5, 381,255,394,241,402,246,390,248)
frost(ridge)
local seam=s:layer("outer fractures")
seam:path({{295,97},{320,79},{326,57},{334,52}},ice[8],false)
seam:path({{320,79},{328,94},{343,111}},ice[7],false)
seam:path({{295,151},{306,144},{331,130},{336,115}},ice[7],false)
seam:path({{331,130},{345,151},{358,159},{366,167}},ice[6],false)
seam:path({{320,174},{326,187},{339,193},{352,209}},ice[7],false)
seam:path({{339,193},{347,188},{358,178}},ice[7],false)
return s
