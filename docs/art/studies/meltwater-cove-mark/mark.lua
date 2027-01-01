-- Meltwater Cove, a 560 x 244 glacier above the shipyard.
local palette = {table.unpack((require("palette")))}
local function ramp(prefix, list)
  local names = {}
  for i, hex in ipairs(list) do
    names[i] = prefix .. i
    palette[#palette+1] = {names[i], "#" .. hex}
  end
  return function(n) return names[math.min(#names,math.max(1,math.floor(n+.5)))] end
end
local ice = ramp("glacier", {
  "1a487f","195890","196da1","2484af","339bbc","45b4ca","63ced7",
  "8fe3e0","bdf3e6","e6f9dc","fffbe1"})
local snow = ramp("snow", {
  "5987ba","79a3d3","9bc2e8","bfdcf9","d9ebff","f4faff","fff9ea"})
local s = px.sprite{w=560,h=244,palette=palette}
local c = s:layer("ice arch")
local function point(x,y) return {math.floor(x+.5),math.floor(y+.5)} end
local function mix(a,b,t)
  return point(a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t)
end

-- Cross sections from left to right. Ridge, cornice, upper shear, lower
-- shear and the distant edge of the vault. Each pair carries its own light.
local sections = {
  {  2,134,   2,151,   2,191,   2,242,   7,242,   5,4,3},
  { 12, 72,  14, 79,   9,132,  19,242,  35,242,   6,5,4},
  { 47, 49,  44, 58,  28,115,  39,181,  57,242,   8,6,4},
  { 65, 34,  61, 43,  48, 98,  55,150,  79,237,   7,5,3},
  { 82, 39,  80, 46,  58, 98,  69,145,  95,217,   6,6,4},
  {111, 28, 104, 43,  83, 87,  73,128, 101,194,   7,6,3},
  {136, 18, 131, 23, 121, 67, 105,113, 120,171,   8,7,3},
  {145, 14, 143, 19, 129, 65, 115,112, 142,157,   6,5,4},
  {155, 21, 153, 27, 149, 76, 134,126, 158,138,   6,8,3},
  {181, 18, 169, 30, 165, 79, 156,109, 182,127,   7,7,4},
  {210,  6, 198, 17, 179, 54, 177,102, 202,121,   8,5,3},
  {230,  2, 224,  8, 205, 48, 198, 94, 220,121,   8,7,4},
  {238,  7, 235, 13, 219, 47, 212, 89, 234,110,   7,8,3},
  {252,  3, 250,  8, 241, 39, 235, 79, 251,104,   6,6,3},
  {259, 11, 258, 16, 262, 39, 258, 77, 269, 95,   5,5,3},
  {287, 11, 286, 21, 280, 49, 271, 78, 289, 94,   5,6,2},
  {302, 22, 303, 30, 304, 55, 295, 74, 301, 97,   4,5,2},
  {328, 23, 326, 35, 327, 49, 313, 73, 321, 91,   5,5,2},
  {348, 28, 348, 47, 356, 59, 347, 72, 343, 93,   4,4,1},
  {383, 31, 377, 50, 383, 58, 379, 82, 363,100,   5,4,2},
  {397, 40, 399, 58, 403, 66, 405, 97, 384,112,   4,4,1},
  {418, 42, 417, 57, 423, 71, 423, 98, 396,130,   5,5,2},
  {437, 50, 434, 64, 441, 77, 447,108, 419,145,   4,4,2},
  {459, 48, 459, 61, 460, 87, 468,130, 437,173,   4,5,1},
  {485, 61, 483, 68, 478, 94, 486,151, 444,207,   5,6,2},
  {517, 52, 517, 64, 505, 87, 509,174, 440,239,   4,5,3},
  {540, 40, 539, 52, 531, 76, 525,197, 465,242,   5,4,3},
  {553, 43, 553, 50, 550, 76, 549,219, 507,242,   4,5,3},
  {557, 93, 557,110, 557,145, 557,242, 553,242}
}
local function face(a,b,d,e,shade,n,seed)
  local function at(u,v) return mix(mix(a,d,v),mix(b,e,v),u) end
  local function poly(light,...)
    local p,xy = {}, {...}
    for i=1,#xy,2 do p[#p+1] = at(xy[i],xy[i+1]) end
    c:poly(p,shade(n+light))
  end
  c:poly({a,b,e,d},shade(n))
  local h = .35 + seed%5*.08
  poly(-1, 0,0, .68,0, .17,h, 0,.91)
  poly(-1, 1,0, 1,1, .61,1, .84,.45)
  poly(.8, 0,.98, .21,h, .87,.21, .5,.85)
  poly(1.7, .07,1, .33,.68, .64,h, .35,.89)
  poly(-.8, .87,.14, .99,0, .8,.65)
  poly(1, .03,.42, .08,.21, .32,.14, .09,.25)
  if seed%3==0 then poly(2, 0,0, .07,0, .03,.47) end
  if seed%4~=1 then
    poly(1.8, .1,1, .54,.87, .82,.68, .61,.93)
    poly(2.6, .36,.98, .6,.93, .73,.84)
  end
end
for i=1,#sections-1 do
  local l,r = sections[i],sections[i+1]
  for j=4,1,-1 do
    local k = 2*j-1
    local light = j==1 and (i<14 and 6 or 4) or l[j+9]
    face(point(l[k],l[k+1]),point(r[k],r[k+1]),point(l[k+2],l[k+3]),
      point(r[k+2],r[k+3]),j==1 and snow or ice,light,i*7+j)
  end
end

-- Two deep fissures undercut the colder wall. Low blue bounce off the inlet.
local function shard(color,...)
  local p,xy = {}, {...}
  for i=1,#xy,2 do p[#p+1] = point(xy[i],xy[i+1]) end
  c:poly(p,color)
end
shard(ice(1),354,76,382,82,407,97,426,98,453,111,433,106,407,104,382,86)
shard(ice(3),423,109,435,115,465,147,486,154,467,153,452,143)
shard(ice(2),418,112,451,143,471,155,490,199,487,177,500,219,465,166,443,145)
shard(ice(4),439,144,461,166,479,201,462,184)
shard(ice(5),458,176,473,196,478,222,471,205)
shard(ice(3),489,156,520,191,525,213,504,188)
shard(ice(5),504,186,522,209,538,241,506,241,516,227)
shard(ice(6),494,240,502,222,505,229,520,237)
shard(ice(3),148,116,173,104,204,91,178,106,160,119,124,145)
shard(ice(6),102,150,130,131,117,147,105,159,92,181)
shard(ice(4),74,198,84,156,102,134,95,156)
shard(ice(7),43,169,74,130,54,170,41,194)

-- Broken seams catch light where the sun shines through the left pier.
for _,p in ipairs({
  {17,126,56,99},{39,151,72,130},{63,96,123,68},{96,114,126,109},
  {89,156,126,131},{143,116,166,84},{149,75,179,55},{182,54,238,40},
  {169,100,208,89},{207,39,223,10},{218,86,255,77},{79,89,101,46}
}) do
  local a,b = point(p[1],p[2]),point(p[3],p[4])
  local m = mix(a,b,.55)
  c:poly({a,b,point(m[1]+4,m[2]-4)},ice(8))
  c:poly({mix(a,b,.3),mix(a,b,.77),point(m[1]+2,m[2]-3)},ice(10))
  c:path({mix(a,b,.83),b},ice(9))
  c:poly({point(m[1]-1,m[2]-4),point(m[1]+1,m[2]-8),point(m[1]+2,m[2]-6)},ice(9))
end
shard(snow(5),12,95,57,79,99,63,69,67,48,75)
shard(snow(7),12,95,40,81,73,71,68,76)
shard(snow(4),134,53,162,36,185,29,177,35)
shard(snow(7),134,53,163,36,173,35)
shard(snow(3),301,44,343,37,390,41,451,66,410,58,377,47,341,42)
shard(snow(4),331,39,365,31,394,38,423,51,413,50,391,43,358,37)
shard(snow(5),381,45,423,53,478,60,514,55,551,46,523,69,477,79,447,66)
shard(snow(4),395,49,478,64,495,72,479,79,463,69)
shard(snow(3),444,65,461,67,477,78,486,74,518,70,481,86,458,74)
shard(snow(5),436,68,477,76,528,65,493,83,466,88)
shard(snow(6),452,77,481,80,503,77,471,89)

local function icicle(x,y,w,h,t)
  local half = math.floor(w/2)
  local tip = point(x,y+h)
  local a,b = point(x-half,y),point(x+half,y+2)
  c:poly({a,b,point(x+half-1,y+math.floor(h*.27)),tip},snow(t))
  c:poly({a,point(x,y+3),tip},ice(9))
  c:path({a,point(x-1,y+math.floor(h*.55)),tip},snow(6))
  if w>5 then
    c:path({point(x,y+3),point(x+1,y+math.floor(h*.3))},snow(6))
    c:line(x-half,y,x,y-2,snow(6))
  end
end
for _,p in ipairs({
  {56,77,3,9,3},{84,68,5,17,3},{91,65,3,10,3},{139,24,3,10,3},
  {418,59,5,19,3},{430,62,7,33,3},{438,67,4,24,3},
  {446,70,10,63,2},{451,75,4,35,3},{456,80,5,22,4},
  {465,84,7,36,3},{472,84,6,56,3},{478,82,4,23,4},
  {485,82,9,48,3},{490,81,4,16,3},{497,77,6,30,3},
  {505,74,5,19,3},{522,66,5,32,3},{529,64,3,16,3}
}) do icicle(table.unpack(p)) end

-- Spalled blocks at the waterline overlap the compressed layers in each foot.
local function floe(x,y,w,h,t)
  local function at(u,v) return point(x+w*u,y-h*v) end
  local a,b,d,e,f,g = at(0,0),at(.16,.66),at(.52,1),at(.78,.89),at(.94,.44),at(1,0)
  c:poly({a,b,d,e,f,g},ice(t))
  c:poly({d,e,f,g,at(.72,.1)},ice(t-1))
  c:poly({a,b,d,at(.31,.28)},ice(t+1))
  c:poly({at(.21,0),at(.32,.33),at(.65,.59),at(.48,.25)},ice(t+1))
  c:poly({at(.62,.85),at(.84,.59),at(.91,.18)},ice(t+1))
  c:poly({b,d,e,at(.53,.72),at(.39,.73)},snow(t-2))
  c:poly({b,d,at(.66,.93),at(.48,.88)},snow(t-1))
end
floe(80,242,49,26,4)
floe(70,242,30,16,5)
floe(114,242,23,9,4)
floe(5,242,67,22,6)
floe(45,242,28,12,5)
floe(460,242,41,20,4)
floe(494,242,59,37,5)
floe(482,242,39,12,6)
c:outline(snow(1))
return s
