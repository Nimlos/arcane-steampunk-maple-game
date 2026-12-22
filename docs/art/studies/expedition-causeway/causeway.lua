-- Hollow Sluice. Side-on 1280x360 masonry at world origin. Warm uplight
-- from the river reaches the soffits, direct sun picks out worn upper edges.
local palette = {table.unpack((require("palette")))}
-- Match the study-local station moss and reflected light.
for _,p in ipairs({
  {"fern","#236050"},{"moss_d","#495227"},{"moss","#77862b"},
  {"blade","#bac83b"},{"sun","#ffed82"},{"glint","#fff6c1"},
  {"slate","#37354e"},{"dust","#86748a"},{"wet","#22304a"},
  {"beam","#ffdb8564"},{"light","#ffeb9e42"},{"haze","#fff4ab20"},{"petal","#bb83da"},{"lilac","#edbefe"},
  {"coral","#ee6556"},{"glaze","#cda58b"},
}) do palette[#palette+1]=p end
local s=px.sprite{w=1280,h=360,palette=palette}
local c=s:layer("reflections")
-- Mist just beneath the vault catches sunlight from the left. Fade it
-- above head height, so the water stays visible through the opening.
c:poly({{1167,157},{1205,157},{1242,207},{1204,207}},"haze")
c:poly({{1174,157},{1194,157},{1228,202},{1208,202}},"light")
c:poly({{1178,157},{1188,157},{1212,189},{1202,189}},"beam")
c:line(1193,157,1224,198,"beam")
c=s:layer("structures")
local curve=require("arcane.curves").cubic
local function hash(x,y)
  local n=(x*374761393+y*668265263+1447)&0xffffffff
  n=((n ~ (n >> 13))*1274126177)&0xffffffff
  return (n ~ (n >> 16))%997
end
local ink,deep,shade,slab,face="outline","pants_d","slate","pants","pants_l"
local gold,gleam,sun,lit="brass","brass_l","sun","glint"
local function round(x) return math.floor(x+0.5) end

-- Ashlar courses with spalled facets and hairline fractures.
local function stone(x,y,w,h)
  local n=hash(x,y)
  local a,b=x+w-1,y+h-1
  local tint=({face,face,"dust","iron",slab})[n%5+1]
  local bevel=n%3==0 and "glaze" or "iron_l"
  c:fill(x,y,w,h,deep)
  c:fill(x+1,y+1,w-2,h-2,shade)
  c:poly({{x+1,y+2},{x+3,y},{a-2,y},{a-1,b-4},{a-4,b-1},{x+1,b-1}},slab)
  c:poly({{x+1,y+2},{x+3,y},{a-2,y},{a-3,b-5},{x+5,b-3},{x+2,b-1}},tint)
  c:line(x+2,y+1,x+1,y+3,bevel)
  c:line(x+3,y,x+w//2,y,bevel)
  c:px(x+3,y,n%4==0 and sun or "linen_l")
  if n%4==1 and w>=12 then
    c:path({{a-5,y},{a-6,y+3},{a-9,y+5},{a-9,y+7}},deep)
    c:line(a-5,y+3,a-7,y+5,"glaze")
  end
  if n%2==1 then c:line(x+3,b-4,x+4,b-5,"dust") end
end
local function wall(x,y,w,rows)
  for j=0,rows-1 do
    local u,v=x,y+j*11
    while u<x+w do
      local span=13+hash(u,v)%10
      if x+w-u<span+10 then span=x+w-u end
      stone(u,v,span,11)
      u=u+span
    end
  end
end

-- Cut clear through to the water, then lay the wedged stones. Keep the
-- underside in deep shadow except for light grazing the lookout's reveal.
local function arch(x,y,rx,ry,t,count,lookout)
  local function at(a,r)
    return {x+round((rx+r)*math.cos(a)),y-round((ry+r)*math.sin(a))}
  end
  for i=-rx,rx do
    local h=round(ry*math.sqrt(1-(i/rx)^2))
    c:fill(x+i,y-h,1,360-y+h,nil)
  end
  local setback=lookout and 6 or 4
  for j=1,count do
    local a,b=(j-1)*math.pi/count,j*math.pi/count
    local function wedge(l,r,col)
      c:poly({at(a,l),at(b,l),at(b,r),at(a,r)},col)
    end
    local n=hash(x,j)
    local k=j==(count+1)//2 and 2 or 0
    local high=j<count*0.68
    wedge(-setback,t+k,ink)
    wedge(1-setback,0,high and (lookout and "glaze" or shade) or "wet")
    wedge(1,t+k-1,n%3==0 and "dust" or face)
    wedge(1,3,slab)
    c:path({at(a,-setback),at(a,t+k)},deep)
    c:path({at(a,t+k),at(b,t+k)},deep)
    c:path({at(a,t+k-1),at(b,t+k-1)},high and "linen" or "iron_l")
    if high then
      c:path({at(b-0.03,4),at(b-0.03,t+k-1)},"glaze")
      c:path({at(b-0.03,t+k-2),at(b-0.03,t+k-1)},lit)
    end
    if lookout and j<6 then c:path({at(a,1-setback),at(b,1-setback)},sun) end
  end
end

-- Recessed gold on the old pier faces.
local function sunrise(x,y,r)
  for d=1,0,-1 do
    local col=d==0 and gleam or "leather_d"
    local function point(j,len)
      return {x+d+round(math.cos(j*math.pi/8)*len),y+d-round(math.sin(j*math.pi/8)*len)}
    end
    for j=1,7 do
      c:path({point(j,r//3),point(j,j%2==0 and r or r-3)},col)
    end
    c:path({point(4,r-7),point(3.6,r-4),point(4,r),point(4.4,r-4),point(4,r-7)},col)
    local line={}
    for j=0,16 do line[#line+1]=point(j/2,r//3) end
    c:path(line,col)
    c:line(x-r+2,y+d,x+r-2,y+d,col)
  end
  c:px(x,y-r,lit)
  c:line(x-2,y-r//3,x+1,y-r//3,sun)
end

local function vine(x,y,h,flowers)
  local u=x
  for j=1,h do
    if j%5==1 then u=u+hash(x,j)%3-1 end
    local v,k=y+j,j%4<2 and 1 or -1
    c:line(u,v,u+1,v,deep)
    if j%2==1 then
      if flowers then
        c:line(u-k,v+1,u+2*k,v,"coat")
        c:line(u-k,v,u+2*k,v-1,"petal")
        c:px(u+k-1,v-1,j%4==1 and "lilac" or lit)
      else
        local tip=u+k*(j>h-6 and 1 or 2)
        c:line(u,v,tip,v+2,"fern")
        c:line(u-1,v-1,tip-1,v+1,j%4==1 and "moss" or "blade")
      end
    end
  end
end
local function moss(x,y,r,h,flowers)
  for u=x-r+2,x+r-2,4 do
    local length=hash(u,y)%h
    vine(u,y+2,length,flowers and (u-x+r)%12==6)
  end
  for u=x-r,x+r do
    local n=hash(u,y)
    local drop=(r-math.abs(u-x))//4+n%3+hash(u//4,y)%4
    c:line(u,y,u,y+drop+2,deep)
    c:line(u,y,u,y+drop,"moss_d")
    c:line(u,y,u,y+drop//2,"moss")
    c:line(u,y,u,y+n%3,"blade")
    c:px(u,y,n%2==0 and gleam or sun)
  end
end
-- Bent heads of wild grain mixed with short flowers at the water's edge.
local function garden(x,y,h)
  for j=-4,4,2 do
    local u=x+j
    local a,b=x+5*j+7,y-h+math.abs(j)*2+hash(x,j)%8
    local path=curve({u,y},{u,y-h//2},{a-8,b-8},{a,b},32)
    c:path(path,"fern")
    for i,p in ipairs(path) do
      c:px(p[1]-1,p[2],i<9 and "moss" or "blade")
      if i>19 and i%2==0 then
        c:line(p[1]-1,p[2],p[1]+1,p[2]-2,gold)
        c:line(p[1]-1,p[2]-1,p[1]+1,p[2]-3,gleam)
        c:px(p[1]+1,p[2]-3,lit)
      end
    end
  end
  for j=-13,13 do
    local n=hash(x+j,y)
    local u=x+j*2
    local a,b=u+n%11-5,y-3-n%10
    local path=curve({u,y},{u-1,y-4},{a,b-4},{a+1,b},16)
    c:path(path,deep)
    for i,p in ipairs(path) do
      c:px(p[1]-1,p[2],i<10 and "fern" or "blade")
    end
    if n%4==0 or j==-9 or j==7 then
      c:grid(a-2,b-2,{"..p..",".h.h.","lpypd",".p.p.","..d.."},
             {p=n%3==0 and "linen_l" or "coral",l=lit,h="skin_l",y=sun,d="hair"})
    end
  end
end
local function rubble(x,y,w,h)
  local a=x+w//3
  c:poly({{x,y},{x+1,y-h+6},{a,y-h},{x+w-5,y-h+1},{x+w,y-2},{x+w,y}},deep)
  c:poly({{x+1,y-1},{x+2,y-h+6},{a,y-h},{x+w-6,y-h+1},{x+w-2,y-2}},slab)
  c:poly({{x+1,y-1},{x+2,y-h+6},{a,y-h},{x+w-6,y-h+1},{a+1,y-3}},face)
  c:poly({{x+2,y-h+6},{a,y-h},{x+w-6,y-h+1},{a,y-h+3}},"glaze")
  c:line(x+2,y-h+6,a,y-h,lit)
end

-- The broken lookout frames the far shore. Its arch has no threshold.
wall(1055,230,225,3)
wall(1080,198,200,3)
wall(1109,166,171,3)
wall(1130,145,150,2)
wall(1143,134,41,1)
wall(1256,123,30,2)
for _,r in ipairs({
  {1037,256,31,16},{1053,232,26,10},{1067,230,30,26},
  {1080,198,23,11},{1091,198,24,24},{1117,168,25,17},
  {1144,136,18,11},{1175,148,15,12},{1235,146,29,17}
}) do rubble(table.unpack(r)) end
arch(1200,201,38,42,12,15,true)
for _,x in ipairs({1156,1244}) do
  for j=0,3 do stone(x-6,201+j*14,13,14) end
  stone(x-10,200,21,8)
  stone(x-11,244,23,13)
  c:line(x-8,202,x+7,202,gleam)
  local u=x<1200 and x+7 or x-12
  c:fill(u,203,5,50,x<1200 and "wet" or "glaze")
  if x>1200 then c:line(u,203,u,243,sun) end
end
sunrise(1129,211,18)
moss(1147,134,14,32,true)
moss(1188,145,15,20,false)
moss(1269,123,10,38,true)
moss(1117,166,11,30,true)
moss(1088,198,11,18,false)
vine(1258,153,41,false)
vine(1254,155,25,true)
vine(1111,198,28,false)
garden(1143,135,22)
garden(1130,256,32)
garden(1068,256,19)
garden(1266,256,31)
garden(1006,256,16)
garden(865,256,25)
garden(175,256,27)
garden(-10,256,31)
for _,x in ipairs({159,183,853,876,1001,1062,1127,1258}) do
  for j=-1,1 do
    local u,v=x+j*5,236+hash(x,j)%9
    c:line(u,v+1,x+2*j,255,"fern")
    c:line(u-1,v+2,u-3,v,"blade")
    c:grid(u-2,v-3,{"..h..",".pyp.","hpypd",".pdp."},
      {p="coral",h="skin_l",y=sun,d="hair"})
  end
end

c=s:layer("terrain")
local function rim(x,y,w)
  c:fill(x,y,w,5,ink)
  for u=x,x+w-1 do
    local n=hash(u,y)
    c:line(u,y,u,y+2+n%2,"moss_d")
    c:line(u,y,u,y+1,hash(u//6,y)%3==0 and "blade" or gleam)
    c:px(u,y,n%5==0 and lit or sun)
  end
end

-- Freestanding corbels taper into narrower piers behind the traveller.
local function watch(x,y)
  local mid=x+48
  wall(mid-18,y+16,36,(256-y)//11)
  for j=1,3 do
    local w=38-j*6
    stone(mid-w,y+6+j*4,2*w,9)
  end
  for j=0,4 do stone(x+19*j,y+2,j==4 and 20 or 19,12) end
  if y==160 then
    sunrise(mid,223,18)
    stone(mid-21,225,42,8)
  end
  moss(x+18,y+2,11,31,true)
  moss(mid-11,y+17,6,19,false)
  moss(x+72,y+1,14,39,true)
  rim(x,y,96)
end
watch(256,208)
watch(384,160)

wall(0,259,1280,5)
for _,x in ipairs({49,140,263,354,445,536,659,750,841,932,1055,1146,1237}) do
  arch(x,298,36,26,9,13,false)
end
for _,x in ipairs({201,597,993}) do sunrise(x,299,33) end
for _,x in ipairs({6,90,116,170,253,300,330,416,477,550,640,707,780,878,910,1032,1082,1150,1230,1276}) do
  moss(x,258,8+hash(x,4)%10,13+hash(x,5)%28,x==300 or x==1032 or x==1150)
end
for _,x in ipairs({172,207,290,430,846,883,987,1077,1111,1157,1258}) do
  moss(x,256,8+hash(x,12)%7,18,false)
end
rim(0,256,1280)
-- Set a matching brass lozenge under each takeoff point on the safe bank.
for _,x in ipairs({496,784}) do
  c:fill(x-10,256,21,4,ink)
  c:fill(x-9,256,19,3,gold)
  c:fill(x-8,256,17,1,lit)
  c:poly({{x-9,259},{x+9,259},{x,269}},ink)
  c:poly({{x-7,259},{x+7,259},{x,266}},gleam)
  c:poly({{x-5,259},{x+5,259},{x,264}},deep)
  c:path({{x-3,261},{x,258},{x+3,261},{x,264},{x-3,261}},sun)
  c:fill(x-1,260,3,3,"rune_l")
end
s:tag("Causeway",1,1)
s:duration(1,1000)
return s
