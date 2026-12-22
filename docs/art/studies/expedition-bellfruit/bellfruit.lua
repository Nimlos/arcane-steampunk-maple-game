-- Bellfruit Orchard, fixed 1280x256 side elevation. Upper-left sun, water
-- beyond the roots. All wood, blossom and ladder marks sit behind the actors.
local s=px.sprite{w=1280,h=256,palette=require("palette")}
local c=s:layer("Bellfruit")
local ink,shadow,bark,oak,honey="outline","hair_d","leather","leather_l","skin"
local gold,light,pale="brass","brass_l","linen_l"
local violet,iris,lav="coat_d","coat","coat_l"
local deep,teal="rune_d","rune"
local sin,cos,floor=math.sin,math.cos,math.floor
local function round(n) return floor(n+.5) end
local function noise(a,b)
  local v=(a*73856093 ~ b*19349663)
  return ((v ~ (v>>11))*1531)%4093
end

-- Smooth hand-placed boughs, radii included, using Catmull-Rom interpolation.
local function sweep(nodes,plot)
  local dist=0
  for i=1,#nodes-1 do
    local a,b,d,e=nodes[math.max(1,i-1)],nodes[i],nodes[i+1],nodes[math.min(#nodes,i+2)]
    local n=math.ceil(1.7*math.sqrt((d[1]-b[1])^2+(d[2]-b[2])^2))
    for j=0,n do
      local function at(k)
        local p,q,r,h=a[k] or 0,b[k] or 0,d[k] or 0,e[k] or 0
        local t=j/n
        return q+.5*t*(r-p+t*(2*p-5*q+4*r-h+t*(3*q-3*r+h-p)))
      end
      plot(at(1),at(2),at(3),dist)
      dist=dist+1
    end
  end
end
-- Plait shadow and illuminated strips around the branch, then break each
-- ridge into facets. Avoid a concentric shaded halo on tight turns.
local dyes={ink,shadow,"leather_d",bark,oak,honey,light,pale}
local function branch(nodes,bias)
  local path={}
  sweep(nodes,function(x,y,r)
    path[#path+1]={x,y,math.max(1,r)}
  end)
  local function at(i) return path[math.min(#path,math.max(1,i))] end
  for i,p in ipairs(path) do
    local a,b=at(i-4),at(i+4)
    local dx,dy=b[1]-a[1],b[2]-a[2]
    local l=math.sqrt(dx*dx+dy*dy)
    p[4],p[5]=dy/l,-dx/l
  end
  local function ridge(i,v)
    local p=at(i)
    return {round(p[1]+p[4]*v*p[3]),round(p[2]+p[5]*v*p[3])}
  end
  for pass=1,2 do
    for i=1,#path,2 do
      local p=path[i]
      if pass==1 then c:circle(p[1],p[2],p[3]+.5,ink,true)
      else c:circle(p[1],p[2],math.max(1,p[3]-1),shadow,true) end
    end
  end
  for i=1,#path do
    local p=path[i]
    local r=p[3]
    for j=-r+.9,r-.9,.7 do
      local v=j/r
      local pt=ridge(i,v)
      local x,y=pt[1],pt[2]
      local lambert=-(p[4]+p[5])*v+.35*(1-v*v)
      local z=j+math.min(2.5,r*.22)*sin(i*.042+v*3)+1.2*sin(i*.011-j*.28)
      local grain=sin(z*1.04)+.35*sin(2.21*z+.03*i)
      local n=noise(x//2,y//2)%7
      local value=2.7+lambert*1.7+grain*.8+(bias or 0)
      if n==0 then value=value+.65 end
      if n==3 then value=value-.45 end
      if lambert>.6 and (j>r-2 or j<2-r) and sin(i*.08)>.1 then value=value+1.6 end
      c:px(x,y,dyes[math.min(8,math.max(1,round(value)))])
    end
  end
end
local function vein(nodes)
  sweep(nodes,function(x,y) c:circle(x,y,2,violet,true) end)
  sweep(nodes,function(x,y,i,t)
    c:circle(x,y,1,iris,true)
    if t%47==3 then c:circle(x,y,1,lav,true) end
  end)
  sweep(nodes,function(x,y,i,t)
    c:px(x,y,t%39<8 and pale or lav)
    if t%61==19 then
      c:line(x-1,y,x+1,y,lav)
      c:line(x,y-2,x,y+2,lav)
      c:px(x,y,pale)
    end
  end)
end
local function pendant(x,y,n)
  c:line(x,y,x,y+n,violet)
  c:line(x-1,y+1,x-1,y+n,lav)
  c:ellipse(x,y+n,2,3,violet,true)
  c:ellipse(x,y+n,1,2,lav,true)
  c:px(x-1,y+n-1,pale)
end

-- The old tree spreads one bough across the ladder, a taller one over
-- the lake. A neighbouring crown on the west frames a break in the sky.
branch{{-24,41,20},{35,27,13},{74,30,10},{112,7,9},{136,-18,6}}
branch{{9,26,10},{84,-3,8},{97,-12,6}}
branch{{26,31,7},{65,53,4},{88,48,1}}
branch{{202,-12,12},{238,16,9},{318,33,8},{400,6,6},{430,-10,2}}
branch{{275,21,6},{311,-6,5},{337,-26,2}}
branch{{387,9,6},{394,29,3},{434,52,1}}
branch{{408,-20,12},{482,19,10},{541,19,8},{620,-12,6}}
branch{{457,3,7},{493,38,5},{560,51,3},{596,39,1}}
branch{{541,12,8},{597,29,7},{660,25,5},{706,54,1}}
branch{{1289,36,19},{1251,46,16},{1196,87,20},{1139,91,36}}
branch{{1241,56,9},{1243,82,5},{1276,110,1}}
branch{{1161,78,25},{1143,29,18},{1169,-10,14}}
branch{{1087,54,18},{1049,9,12},{997,-14,9}}
branch{{887,46,12},{900,23,9},{969,-20,6}}
branch{{812,57,9},{773,51,5},{721,64,1}}
branch{{739,22,10},{729,4,8},{755,-26,7}}
branch{{1014,56,8},{980,71,7},{918,88,4},{903,80,2}}
-- The small picking bough dips into the upper shelf and bends back above
-- the five one-way platforms. The picking ladder itself has no collision.
branch{{717,139,3},{744,130,6},{798,102,9},{877,95,11},{976,119,15},{1103,123,24}}
branch{{984,124,9},{916,118,5},{900,128,1}}
branch{{1021,123,9},{980,96,5},{942,99,1}}
branch{{877,99,7},{914,109,3},{958,118,2}}
vein{{725,136},{761,123},{792,104},{818,98},{852,102},{883,95},{940,115},{968,121},{997,118},{1042,128},{1090,125}}
pendant(852,105,14)
pendant(967,132,11)
-- The high crown.
branch{{545,-11,5},{592,4,8},{668,12,9},{726,33,11},{781,27,12},{852,59,16},
  {935,39,16},{1013,63,22},{1097,46,30},{1156,90,36},{1120,147,36},
  {1138,194,44},{1159,239,54},{1158,289,38}}
branch{{630,14,2},{713,8,7},{761,32,8},{793,36,7},{828,53,3}}
branch{{908,48,3},{951,35,7},{996,47,10},{1033,78,11},{1110,61,8},{1157,89,2}}
branch{{1065,61,4},{1114,45,11},{1168,70,15},{1160,123,16},{1125,167,13},{1172,213,3}}
vein{{634,14},{674,11},{718,30},{791,26},{835,57},{872,59},{926,43},
  {956,45},{1008,69},{1049,59},{1107,56},{1144,79},{1149,113},
  {1123,151},{1134,190},{1177,221}}
vein{{1134,135},{1163,120},{1178,84},{1211,79},{1240,50}}
vein{{87,23},{66,29},{43,25},{18,32},{-5,33}}
vein{{220,5},{252,18},{301,30},{341,27},{364,15}}
pendant(301,38,17)
pendant(691,26,14)
pendant(1007,84,17)

-- Roots weave around a narrow, closed harvest cellar.
branch{{1141,153,13},{1114,183,25},{1041,208,16},{1000,244,10},{951,262,3}}
branch{{1053,207,8},{1059,237,7},{1096,259,3}}
branch{{1110,180,4},{1097,220,12},{1043,250,10},{1026,267,3}}
branch{{1117,178,4},{1089,192,9},{1015,200,7},{976,217,1}}
branch{{1126,122,4},{1110,159,12},{1127,185,17},{1177,202,16},{1197,239,9},{1210,260,2}}
branch{{1069,263,4},{1107,243,9},{1119,222,10},{1151,197,17},{1192,183,8},{1200,160,1}}
vein{{1109,139},{1103,162},{1118,181},{1068,198},{1033,216},{1014,240},{989,251}}
vein{{1093,215},{1108,222},{1131,209},{1146,200},{1164,204},{1187,220},{1197,233}}
local function door()
  local x=1168
  local function arch(r,col)
    c:circle(x,227,r,col,true)
    c:fill(x-r,227,2*r+1,29,col)
  end
  arch(21,ink)
  arch(19,"leather_d")
  arch(17,"leather_l")
  arch(16,"brass_d")
  arch(15,ink)
  arch(13,"leather")
  for i=-12,12,5 do
    local y=227-floor(math.sqrt(169-i*i))
    c:line(x+i,y,x+i,254,"leather_d")
    c:line(x+i+1,y,x+i+1,254,"leather_l")
    c:line(x+i+3,y+10,x+i+3,251,noise(i,5)%2==0 and "leather_l" or "leather_d")
  end
  for _,y in ipairs({230,247}) do
    c:fill(x+6,y,10,3,"pants_d")
    c:line(x+7,y,x+15,y,"pants_l")
    c:px(x+8,y,gold)
  end
  c:circle(x-7,239,3,ink,true)
  c:circle(x-7,239,2,gold)
  c:px(x-8,238,pale)
  c:fill(x-16,253,33,3,"iron_d")
  c:line(x-15,253,x+14,253,"iron_l")
  branch{{1110,261,3},{1132,239,9},{1138,209,8},{1164,195,9},{1193,213,6},{1207,217,1}}
  branch{{1134,225,2},{1147,209,4},{1190,198,5},{1203,177,1}}
  -- Warm brass lamp, well below the exit sign.
  c:fill(x-4,200,9,11,ink)
  c:fill(x-3,201,7,8,gold)
  c:fill(x-2,202,5,6,light)
  c:fill(x-1,202,2,6,pale)
  c:line(x-4,209,x+4,209,honey)
  c:line(x-5,200,x+5,200,oak)
  c:line(x-2,198,x+2,198,gold)
end
door()
local function ladder()
  for _,x in ipairs({808,824}) do
    c:fill(x-2,95,5,65,ink)
    c:fill(x-1,96,3,64,bark)
    c:line(x-1,96,x-1,159,oak)
    for _,y in ipairs({100,149}) do
      c:fill(x-2,y,5,4,"brass_d")
      c:line(x-2,y,x+2,y,light)
    end
  end
  for y=102,159,8 do
    c:fill(806,y,21,4,ink)
    c:fill(807,y,19,2,oak)
    c:line(808,y,825,y,honey)
    c:px(808,y,light)
    c:px(824,y+1,gold)
  end
end

-- New leaflets carry gold, older crowns have cool teal lower faces.
local leafDyes={
  {ink,"pants_d","iron_d",deep},
  {"pants_d","iron_d",deep,teal},
  {"pants_d",deep,deep,teal},
  {shadow,"brass_d",gold,light},
  {"brass_d",gold,light,pale},
}
local function leaf(x,y,dx,dy,w,n)
  local colors=leafDyes[n]
  local len=math.sqrt(dx*dx+dy*dy)
  local ux,uy=dy*w/len,-dx*w/len
  if ux+uy>0 then ux,uy=-ux,-uy end
  local tip={x+dx,y+dy}
  local function at(t,k) return {x+t*dx+k*ux,y+t*dy+k*uy} end
  c:poly({{x,y},at(.28,1),at(.68,.85),tip,at(.56,-1),at(.26,-.8)},colors[1])
  c:poly({{x,y},at(.28,.92),at(.6,.7),tip,at(.4,-.54)},colors[2])
  c:path({at(.09,0),at(.43,.64),at(.73,.43)},colors[3])
  if n>1 then c:path({at(.26,.9),at(.54,.77)},colors[4]) end
end
local function bloom(x,y,n)
  for i=0,4 do
    local a=i*math.pi*.4+1.1
    local u,v=x+cos(a)*n,y+sin(a)*n
    c:circle(u,v+1,n*.55,iris,true)
    c:circle(u,v,n*.55,"skin_l",true)
    c:circle(u-.6,v-.4,n*.38,pale,true)
  end
  c:circle(x,y,1,"hair_l",true)
  c:px(x,y-1,light)
end
local function tuft(x,y,r,shade)
  local seed=noise(x,y)
  for i=1,19 do
    local j=noise(seed,i)
    local a=j*.012
    local d=(j%11)/10
    local dx,dy=r*d*cos(a),r*d*sin(a)*.59
    local xx,yy=x+dx,y+dy
    local side=dx>0 and 1 or -1
    c:line(x,y,xx,yy,shadow)
    for k=1,3 do
      local m=noise(i*13+k,seed)
      local t=math.pi*(.32*k-.2)+.038*(m%11)
      local length=8+m%7
      local sun=math.max(1,math.min(5,shade+(j%3)-1+((dy<0 and i>6) and 1 or 0)))
      leaf(xx,yy,side*length*cos(t),length*sin(t),3+m%2,sun)
    end
  end
end
-- Crown gaps keep morning light over the western shore and centre shelf.
for _,p in ipairs({
  {4,10,39,2},{55,8,33,1},{106,0,31,2},{80,19,21,3},
  {223,-3,26,3},{266,8,23,2},{310,0,28,2},{365,4,36,2},
  {412,-3,28,3},{474,2,26,1},{523,7,30,3},{559,8,23,2},
  {612,-11,32,2},{671,-6,32,3},{722,5,21,2},{766,3,33,1},
  {799,15,28,2},{864,5,21,3},{906,3,35,3},{962,1,25,2},
  {1031,-3,37,2},{1094,8,31,3},{1134,6,36,1},{1187,14,39,3},
  {1229,-1,36,2},{1267,16,31,2}
}) do tuft(table.unpack(p)) end

local peach="skin_l"
local fruitColors={k=shadow,d=bark,o="hair_l",g=gold,y=light,a=peach,c=pale}
local function fruit(x,y)
  c:grid(x-9,y,{
    "........kkk........",
    ".......kgggk.......",
    "......kgyyygk......",
    ".....kgycyygok.....",
    ".....kyccayggk.....",
    ".....kycayyygk.....",
    "....kgyayyyygok....",
    "....kyyyyyyyggk....",
    "...kgyycyyyyggok...",
    "..kgyyyayyaygggok..",
    "..kyyaayyyayyygok..",
    ".kgyaayyyggayyygok.",
    ".kgycyyygggayyygok.",
    "kgyayyygggyygayggok",
    "kgyaayygoyyyyayygdk",
    "kogyayyoyyaayyggodk",
    ".kogyggoyyyygggodk.",
    "..kggokgyyyyokgdk..",
    "...kkk.kgoook.kk...",
    "........kkkk.......",
  },fruitColors)
  c:line(x-1,y,x+2,y,oak)
end
local function cluster(x,y,h,twin)
  local k=noise(x,y)
  c:path({{x,y},{x-6,y+9},{x-1,y+h}},shadow)
  c:path({{x-1,y},{x-7,y+9},{x-2,y+h}},oak)
  if twin then
    c:path({{x-6,y+9},{x+12,y+7},{x+14,y+h-5}},bark)
    fruit(x+14,y+h-5)
  end
  fruit(x-1,y+h)
  for i=1,7 do
    local d=i%2==0 and 1 or -1
    local n=noise(i,k)
    leaf(x-4,y+i, d*(8+n%9),n%12+3,3+n%2,2+n%4)
  end
  if k%3>0 then bloom(x+5,y+5,3) end
end
for _,p in ipairs({
  {13,35,26,true},{76,45,17},{104,12,25},{240,17,28,true},
  {335,28,22},{407,39,22,true},{472,17,18},{553,45,11},
  {658,11,23,true},{731,58,18},{861,7,18},{940,32,19},
  {1003,12,18,true},{1089,6,15},{1205,20,19,true},{1262,97,14}
}) do cluster(table.unpack(p)) end
for _,p in ipairs({
  {51,42,13,2},{19,8,19,3},{94,26,12,2},{210,2,15,4},{277,25,14,3},
  {377,12,17,3},{435,0,18,4},{515,40,9,3},{597,29,12,2},
  {727,54,10,3},{674,24,10,2},{747,11,12,2},{888,18,17,2},{1033,32,13,2},{1142,14,13,3},
  {1264,92,12,2},{1278,65,21,2},{1201,77,11,2},{915,80,7,3},{1086,126,8,3},
  {1051,195,9,2},{1126,183,12,3},{1004,201,7,3}
}) do tuft(table.unpack(p)) end
for _,p in ipairs({
  {33,15},{89,20},{100,25},{212,13},{275,30},{285,33},{344,16},
  {382,14},{430,9},{498,22},{523,39},{532,47},{599,19},{611,28},
  {758,15},{805,20},{898,26},{911,82},{1028,33},{1131,12},
  {1141,20},{1197,72},{1264,64},{1093,122},{1112,188},{1127,182},
  {1137,187},{1057,194},{1003,203}
}) do bloom(p[1],p[2],2+noise(p[1],p[2])%2) end
ladder()
s:tag("Bellfruit",1,1)
s:duration(1000)
return s
