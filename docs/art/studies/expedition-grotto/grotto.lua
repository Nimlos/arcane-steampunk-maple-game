-- Reedbank Trail, the living arch. Native 2560 x 360 at world origin,
-- behind the three playable surfaces. No lip, pickup or collision here.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"night","#211f39"},{"hollow","#2a2844"},{"pit","#34324e"},
  {"rock","#41394e"},{"loam","#524459"},{"earth","#69535b"},
  {"clay","#845e51"},{"ridge","#ae7558"},{"oat","#dfa16a"},
  {"sun","#ffdd93"},{"day","#fff5bc"},{"silver","#a18d94"},
  {"slate","#716881"},{"heath","#5e5c76"},{"cool","#4a4965"},
  {"fern","#236054"},{"vine","#386044"},{"fir","#173b41"},
  {"leaf","#719132"},{"lime","#b7c535"},{"shoot","#f8e84b"},
  {"root","#4e3269"},{"ink","#653889"},{"iris","#8652b2"},
  {"mauve","#af66d9"},{"bud","#d888fa"},{"pink","#ffbbfc"},
  {"lilac","#edb8fd"},{"pearl","#fff2fd"},{"amber","#ffb175"},
  {"reed","#8abb64"},{"mint","#9bdea6"},{"blue","#557e9d"},
}) do palette[#palette+1]=p end
local s=px.sprite{w=2560,h=360,palette=palette}
local c=s:cel("grotto",1)
local pi,cos,sin,abs=math.pi,math.cos,math.sin,math.abs
local function int(x) return math.floor(x+.5) end
local function hash(x,y)
  local n=(x*374761393+y*668265263+1447)&0xffffffff
  n=((n ~ (n >> 13))*1274126177)&0xffffffff
  return (n ~ (n >> 16))%65521
end
local function tint(ramp,i)
  return ramp[math.min(#ramp,math.max(1,int(i)))]
end
local function line(x,y,u,v,col) c:line(int(x),int(y),int(u),int(v),col) end
local function disk(x,y,r,col) c:circle(int(x),int(y),r,col,true) end
local function oval(x,y,r,h,col) c:ellipse(int(x),int(y),r,h,col,true) end
local function shape(points,col) c:poly(points,col) c:path(points,col,true) end
local earth={"night","hollow","pit","rock","loam","earth","clay","ridge","oat","sun"}
local stone={"night","hollow","pit","cool","heath","slate","silver","oat","sun"}
-- The dark wall recedes into a cool recess on the left. The light of the
-- lake shows through the open right-hand span of the grotto.
local function ceiling(x)
  local t=(x-1168)/74
  return int(237-69*math.sqrt(math.max(0,1-t*t))+1.6*sin(x*.14))
end
local function side(y)
  if y<157 then return 1058+int(2*sin(y*.26)) end
  if y<181 then return 1063+int(3*cos(y*.13)) end
  if y<208 then return 1057-int((y-181)*.8) end
  return 926+int(9*cos(y*.13))-int(.2*(y-208))
end
local function right(y)
  return math.min(1275+math.max(0,y-160),int(1271+6*cos(y*.083)+.006*(y-188)^2))
end
for y=132,275 do
  for x=905,1304 do
    local h=hash(x,y)
    local jitter=hash(x//4,y//4)%4
    local u=x-1168
    local edge=ceiling(x)+hash(x//4,73)%4
    local inside=abs(u)<74+int(2*sin(y*.13))+jitter and y>edge
    local bank=x>=side(y)+jitter and x<right(y)+jitter
    if y>=183 and x<1021 and x>919+int(5*sin(y*.18))+jitter then bank=true end
    if bank and not inside then
      local radius=math.sqrt((x-1168)^2+(y-232)^2)
      local depth=radius-68
      local grain=int(1.7*sin(x*.16)+2.4*sin(y*.22))
      local grainX=x+grain+jitter//2
      local grainY=y+grain+jitter//2
      local tile=hash(grainX//11,grainY//8)
      local m=3+tile%3
      if tile%9==0 then m=m+1 end
      if abs(u)<111 and depth<17 then m=m-1 end
      if x>=1034 and x<1112 and y>176 then m=m-2 end
      if y<158 or y<202 and x<1021 then m=m-1 end
      if grainY%8==0 then m=m+1 end
      if grainX%11==10 then m=m-1 end
      if x<side(y)+5 and y<210 and x>1030 then m=7 end
      if h%91==0 then m=m+2 end
      if abs(u)<83 and depth<7 then m=1+tile%2 end
      c:px(x,y,tint(tile%3==0 and stone or earth,m))
    end
  end
end
local function boulder(x,y,r,h,light)
  local points={{x-r,y},{x-r+2,y-h//2},{x-r//2,y-h+2},{x+1,y-h},
    {x+r-2,y-h+3},{x+r,y-3},{x+r-3,y+1},{x-r//2,y+2}}
  shape(points,"hollow")
  c:poly({{x-r+1,y-1},{x-r+3,y-h//2},{x-r//2,y-h+2},{x+1,y-h},
    {x+r-3,y-h+3},{x+r-1,y-4},{x,y}},tint(stone,light))
  c:poly({{x-r+2,y-h//2},{x-r//2,y-h+2},{x+1,y-h},{x+r-2,y-h+3},
    {x-1,y-h+4},{x-r//2,y-h//3}},tint(stone,light+1))
  c:poly({{x+1,y-h+4},{x+r-3,y-h+3},{x+r-1,y-4},{x+1,y-1}},tint(stone,light-1))
  line(x-r+2,y-h//2,x-r//2,y-h+2,tint(stone,light+2))
end
for _,v in ipairs({{940,233,13,16,5},{970,250,15,12,4},{925,261,17,14,5},
  {943,269,10,9,4},{1008,246,11,14,4},{1020,264,16,14,4},
  {1048,233,14,9,3},{1069,265,14,13,3},{1083,268,16,9,3},
  {1229,188,12,10,4},{1245,231,9,12,4},{1264,262,16,14,4},
  {1286,270,11,10,5},{1276,211,8,11,4}}) do boulder(table.unpack(v)) end
-- Curved exposed willow roots. Separate the spurs before tapering
-- the main strand, with the brightest light only near the crown.
local function path(p)
  local out={}
  local function knot(a,b,d,e,t)
    return int(b+.5*t*(d-a+t*(2*a-5*b+4*d-e+t*(3*(b-d)+e-a))))
  end
  for i=1,#p-1 do
    local a,b,d,e=p[math.max(1,i-1)],p[i],p[i+1],p[math.min(#p,i+2)]
    local n=abs(b[1]-d[1])+abs(b[2]-d[2])
    for j=0,n do
      local x=knot(a[1],b[1],d[1],e[1],j/n)
      local y=knot(a[2],b[2],d[2],e[2],j/n)
      out[#out+1]={x,y}
    end
  end
  return out
end
local function strand(p,r,lit)
  local points=path(p)
  for k=0,4 do
    for i,v in ipairs(points) do
      local x,y=v[1],v[2]
      local d=int(r*(1-i/#points*.83))
      local width=d-k+1
      if width>0 then disk(x,y-k//2,width,earth[k+1]) end
      if k==4 then
        local col=y<210 and "ridge" or "earth"
        if y<197 and i%19<7 then col="oat" end
        if i%31<3 and y<218 then col="sun" end
        c:px(x-1,y-d+1,col)
        if d>=5 then c:px(x+2,y+2,"earth") end
      end
    end
  end
  if lit then
    for k=2,0,-1 do
      for i,v in ipairs(points) do
        local x,y=v[1],v[2]
        local d=int(r*(1-i/#points*.83))
        local level=(y<198 and 5 or y<226 and 4 or 3)-k
        local col=tint({"root","ink","iris","mauve","pink"},level)
        if k==0 then c:px(x,y,col)
        elseif d>=k then disk(x,y,k,col) end
      end
    end
  end
end
local roots={
  {5,false,{{1101,143},{1118,150},{1140,156},{1167,157},{1205,165},{1223,178},{1234,177}}},
  {5,false,{{1172,153},{1154,163},{1126,169},{1106,181},{1096,198},{1097,212},{1092,226}}},
  {5,false,{{1086,139},{1071,166},{1064,186},{1048,202},{1034,224},{1021,228},{1016,236}}},
  {4,true,{{950,185},{957,204},{970,215},{958,229},{946,238},{929,241},{923,255}}},
  {4,false,{{999,184},{996,208},{975,231},{968,247},{947,258},{939,267}}},
  {3,false,{{960,198},{949,206},{943,221},{927,226},{919,238}}},
  {4,false,{{1055,214},{1045,232},{1051,253},{1044,269}}},
  {4,true,{{1064,182},{1061,196},{1045,210},{1015,213},{990,209},{971,214}}},
  {3,true,{{1113,149},{1106,171},{1086,185},{1082,198},{1073,203}}},
  {8,true,{{1104,138},{1090,160},{1065,179},{1057,204},{1034,213},{1013,233},{982,249},{969,263}}},
  {3,true,{{1017,229},{1009,246},{996,262},{997,270}}},
  {7,false,{{1193,143},{1211,157},{1221,173},{1253,193},{1257,208},{1248,221},{1254,241},{1245,257}}},
  {5,false,{{1241,147},{1248,167},{1266,178},{1261,195},{1266,205}}},
  {4,true,{{1193,147},{1202,161},{1218,171},{1227,188},{1245,201}}},
  {5,true,{{1245,145},{1240,166},{1248,179},{1247,196},{1265,219},{1266,237},{1287,257}}},
  {6,true,{{1225,142},{1222,161},{1238,173},{1250,197},{1250,215},{1260,228},{1250,249},{1251,263}}},
  {3,false,{{1248,209},{1242,223},{1247,239},{1240,250},{1238,263}}},
}
for _,r in ipairs(roots) do strand(r[3],r[1],r[2]) end
for _,p in ipairs({
  {{1057,200},{1060,214},{1054,224},{1055,230}},
  {{970,216},{953,215},{944,222}},
  {{1226,157},{1219,165},{1208,166}},
  {{1244,186},{1236,183},{1228,185}},
  {{1100,192},{1106,199},{1102,207}},
  {{1032,217},{1013,222},{1002,233}},
  {{1100,155},{1125,162},{1134,169}},
  {{1259,211},{1271,219},{1275,236}},
  {{1212,172},{1205,177},{1202,185}},
  {{1121,166},{1111,175},{1103,177}},
}) do c:path(path(p),"ridge") end
local function vine(x,y,n,bright)
  local a=x
  for i=0,n do
    local u=x+int(sin((x+i)*.32))
    line(a,y+i-1,u,y+i,"fir")
    a=u
    if i%3==0 then
      local d=i%2==0 and 1 or -1
      line(a,y+i,a+d*2,y+i+2,"vine")
      line(a+d*2,y+i+2,a+d*2,y+i+4,"fir")
      line(a+d,y+i+1,a+d,y+i+3,bright and "leaf" or "fern")
      if bright and i%9==0 then c:px(a+d,y+i,"lime") end
    end
  end
end
local function moss(x,y,w,n,bright)
  for a=x,x+w,2 do
    local h=hash(a,y)
    local b=y+h%3+int(2*sin(a*.41))
    if h%4==0 then vine(a,b,h%n+4,bright) end
    disk(a,b+1,3,"fir")
    disk(a-1,b-1,2,"vine")
    line(a-2,b-2,a,b-3,bright and "lime" or "fern")
    if bright and h%4~=3 then c:px(a-1,b-4,"shoot") end
  end
end
for _,v in ipairs({{932,197,17,14,true},{995,197,24,16,false},{1047,200,9,13,true},
  {1060,156,15,20,true},{1122,165,10,9,false},{1137,164,9,12,false},
  {1177,166,10,11,false},{1204,174,10,12,false},{1252,160,20,19,true},
  {1266,204,8,15,true},{926,222,10,11,false},{968,240,12,8,false},
  {1255,250,10,8,false}}) do moss(table.unpack(v)) end
for _,v in ipairs({{1062,174,19,true},{1089,174,30,false},{1116,177,17,false},
  {1099,203,20,false},{1217,181,14,false},{1224,193,21,false},
  {1229,200,25,false},{1161,168,12,false},{1199,167,12,false},
  {1263,162,28,true},{1273,158,29,true}}) do vine(table.unpack(v)) end
local function spray(x,y,r,light)
  for i=-4,4 do
    local h=hash(i,x)
    local u=x+int(i*r*.31)
    local v=y-r+abs(i)+h%4
    local p=path({{x,y},{x+int(i*r*.12),v+3},{u,v},{u+int(i*.58),v+3}})
    c:path(p,"fir")
    for j=2,#p,3 do
      local a,b=p[j][1],p[j][2]
      line(a,b,a+(i>0 and -1 or 1),b+2,j%2==0 and "vine" or "fern")
      if j<#p*.7 then c:px(a-1,b,light and "lime" or "leaf") end
    end
  end
end
for _,v in ipairs({
  {929,224,10,true},{1015,216,9,true},{1029,211,12,true},{1053,183,9,true},
  {922,269,10,true},{940,268,16,false},{963,273,12,false},{997,270,9,false},
  {1034,268,12,false},{1075,269,17,false},{1091,266,10,false},
  {1236,265,14,false},{1282,271,14,true},{1269,198,10,true},{1289,270,9,false},
}) do spray(table.unpack(v)) end
-- A rooted cluster of inverted calyxes. They remain on their stems,
-- suspended well above the traveller's path.
local function bell(x,y,r)
  for i=r+4,1,-1 do
    local col=i>r+2 and "root" or i>r and "ink" or "iris"
    oval(x,y,i+2,i,col)
  end
  for d=-1,1,2 do
    for j=0,3 do
      local col=({"ink","mauve","pink","pearl"})[j+1]
      local a=x+d*(r+4)
      c:path(path({{x,y-r},{x+d*(r-2),y-r+2},{x+d*r,y+3-j},{a,y+2-j}}),col)
    end
  end
  oval(x,y,r-2,r,"mauve")
  oval(x,y+2,r-3,r-2,"bud")
  oval(x,y+4,r-3,r-4,"pink")
  oval(x,y+5,2,2,"pearl")
  for i=-1,1,2 do
    c:path(path({{x,y-r},{x+i*(r-2),y-r+3},{x+i*(r-2),y+1},{x,y+r}}),"lilac")
  end
  line(x,y+r,x,y+r+3,"amber")
end
c:path(path({{1092,163},{1082,170},{1078,181},{1079,193}}),"iris")
c:path(path({{1091,163},{1081,170},{1077,181},{1078,193}}),"bud")
c:path(path({{1081,172},{1071,178},{1069,192}}),"mauve")
c:path(path({{1082,170},{1091,181},{1092,189}}),"mauve")
oval(1069,194,3,4,"iris")
oval(1069,196,2,3,"mauve")
oval(1092,190,2,4,"iris")
bell(1079,194,7)
-- Short, scattered warm highlights on the facets facing the lake.
for _,p in ipairs({
  {{1070,163},{1066,166},{1064,172},{1061,175}},
  {{1096,164},{1082,172},{1073,180},{1069,192}},
  {{1110,174},{1124,166},{1139,164},{1146,160}},
  {{1149,162},{1155,160},{1162,159}},
  {{1040,210},{1022,218},{1018,225}},
  {{974,228},{962,237},{958,244}},
  {{1244,172},{1250,180},{1250,188}},
  {{1249,228},{1244,239},{1242,245}},
  {{1265,214},{1275,222},{1280,235}},
}) do
  local q=path(p)
  for i,v in ipairs(q) do
    local x,y=v[1],v[2]
    local h=hash(x,y)
    if h%5~=0 then c:px(x,y,y>225 and "clay" or "ridge") end
    if y<216 and h%3==0 then c:px(x-1,y-1,"oat") end
  end
end
for _,p in ipairs({
  {{1084,165},{1088,169},{1092,171}},
  {{1068,198},{1066,207},{1059,215}},
  {{1235,170},{1242,173},{1254,175}},
  {{1226,180},{1220,183},{1216,183}},
  {{1235,174},{1239,187},{1238,192}},
  {{994,209},{987,215},{979,216}},
}) do c:path(path(p),"mauve") end
for _,x in ipairs({916,924,936,945,1039,1057,1065,1072,1092,1233,1240,1274,1288}) do
  local n=hash(x,72)
  local y=267-n%9
  line(x,271,x-2,y,"vine")
  line(x-1,y-1,x-3,y+1,"reed")
  line(x-3,y-1,x-2,y+2,"heath")
end
s:tag("Grotto",1,1)
s:duration(1,1000)
return s
