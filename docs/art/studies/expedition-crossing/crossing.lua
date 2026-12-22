-- Morning on the Grand Aetherbridge. The terminal looks across the left
-- bank from higher up. From inside the ferry the horizon sits at row 200.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"lilac","#a4abe9"},{"pink","#ffc6df"},{"frost","#ffebdc"},{"haze","#ced3f6"},
  {"light","#fffacb"},{"sun","#ffdd94"},{"peach","#f7ac82"},{"coral","#d6807f"},
  {"gable","#6664a4"},{"spire","#56558f"},{"slate","#7282b8"},{"stone","#a69ac5"},
  {"plaster","#f6d2b4"},{"mortar","#d3b6c5"},{"window","#7374a9"},
  {"far","#a7bcee"},{"far_l","#e1cced"},{"high","#879fdb"},{"high_l","#bbbfec"},
  {"foothill","#6b94cc"},{"foothill_l","#8bbadd"},{"cove","#548abb"},
  {"pine","#387c93"},{"bush","#3d9392"},{"moss","#6cb69c"},{"shoot","#bddb82"},
  {"lime","#e8e58e"},{"root","#475787"},{"peat","#60458e"},{"bud","#edb0ff"},
  {"violet","#8457cd"},{"iris","#ab80f4"},{"spark","#ffdcff"},{"lavender","#dfadff"},
  {"foam","#83e2e4"},{"glint","#fff7da"},{"spray","#b0ecf5"},{"shadow","#386f9c"},
}) do p[#p+1]=v end
local function mix(a,b,t)
  local function at(i) return math.floor(a[i]+(b[i]-a[i])*t+.5) end
  return string.format("#%02x%02x%02x",at(1),at(2),at(3))
end
for i=0,64 do
  p[#p+1]={"air"..i,mix({68,126,235},{241,215,243},i/64)}
  p[#p+1]={"lake"..i,mix({90,204,238},{34,89,158},i/64)}
end
-- Mix the glow into each sky band so the perimeter disappears.
local function glow(x,y)
  local d=math.sqrt((x-107)^2+(y-83)^2)
  local f=math.max(0,1-d/45)
  return math.floor(13*f*f)
end
for y=13,42 do
  local t=y/64
  for i=1,12 do
    p[#p+1]={"ray"..y.."."..i,mix({68+173*t,126+89*t,235+8*t},{255,224,205},i/12)}
  end
end
local s=px.sprite{w=1280,h=360,palette=p}
local c=s:cel("valley",1)
local round=function(x) return math.floor(x+.5) end
local function hash(x,y)
  local n=(x*23884129+y*88431237+45)&0xffffffff
  n=((n ~ (n>>13))*1274126177)&0xffffffff
  return (n ~ (n>>16))%65521
end
local function line(x,y,w,col) c:fill(x,y,w,1,col) end
local function ellipse(x,y,w,h,col) c:ellipse(x,y,w,h,col,true) end
for y=0,199 do line(0,y,1280,"air"..math.min(64,y//3)) end
for y=39,127 do
  for x=63,151 do
    local i=math.min(12,glow(x,y))
    if i>0 then c:px(x,y,"ray"..(y//3).."."..i) end
  end
end
c:circle(107,83,10,"light",true)
c:circle(107,82,9,"glint",true)
-- Wind-sheared cloud banks, dark undersides and broken sunlit crests.
local function cloud(x,y,r)
  for i=-r,r,3 do
    local h=hash(i,x)
    local n=round((1-(i/r)^2)*(r*.2+math.sin(i*.15)*4+math.cos(i*.38)*2+h%4))
    if n>1 then
      local a,b=x+i,y-i//8
      ellipse(a,b,6,2,"haze")
      ellipse(a,b-n//2,5,n//2,"lilac")
      ellipse(a-1,b-n+3,4,3,"pink")
      line(a-4,b-n,4+h%3,"frost")
      if h%5==1 then line(a,b-n-2,3,"light") end
    end
  end
end
for _,v in ipairs({{5,102,57},{226,99,68},{362,112,42},{519,65,56},{640,111,75},
                    {791,92,42},{1128,68,97},{113,142,36},{307,150,77},{494,159,36},
                    {623,151,66},{750,161,70},{960,154,66},{1106,158,46},{1242,147,73}}) do
  cloud(table.unpack(v))
end
-- Overlapping broken ridges. Keep the top facets warm, the lee faces blue.
for j,role in ipairs({"far","high","foothill"}) do
  local a=-40
  while a<1320 do
    local h=hash(a,j)
    local w=50+h%67
    local top=115+j*15+h%22
    local x=a+w//2
    for i=-w,w do
      local u=x+i
      local rough=math.sin(i*.22)*1.6+math.sin(i*.053)*4+hash(u//3,j)%3
      local v=round(top+math.abs(i)*.56+rough)
      if v<200 then
        local side=i<0 and role.."_l" or role
        c:fill(u,v,1,201-v,role)
        c:fill(u,v,1,math.min(200-v,1+hash(u//5,j)%9),side)
        if j==1 and v<top+11 then
          c:fill(u,v,1,hash(u,j)%3+1,"haze")
        end
      end
    end
    a=a+41+h%63
  end
end
for x=0,1279,4 do
  local h=hash(x,19)
  local y=193-round(3*math.sin(x*.044))-h%4
  c:fill(x,y,5,201-y,"cove")
  line(x,y,4,"moss")
  if h%3==0 then c:line(x,y-3,x+1,y+1,"pine") end
end
for y=200,359 do
  local shade=math.min(63,(y-200)//2)
  line(0,y,1280,"lake"..shade)
  local x=-10
  while x<1280 do
    local h=hash(x,y)
    local r=2+h%(7+shade//3)
    local col="lake"..math.max(0,math.min(64,shade+hash(y,x)%17-7))
    if h%11==0 then col="foam" end
    line(x,y,r,col)
    if math.abs(x-108)<h%34 then line(x,y,r,h%2==0 and "sun" or "glint") end
    if h%17==0 then line(x-1,y,3,"spray") end
    x=x+r+2+h%13
  end
end
local function tree(x,y,r)
  ellipse(x,y,r,r-1,"pine")
  ellipse(x-1,y-2,r-1,r-2,"bush")
  for i=0,r*2 do
    local h=hash(x+i,y)
    local u=x+h%(r*2)-r
    local b=y-round(math.sqrt(r*r-(x-u)^2))
    ellipse(u,b,2,2,h%2==1 and "moss" or "shoot")
    if i%2==1 then line(u-1,b-2,2,"lime") end
  end
end
local function roof(x,y,r)
  c:poly({{x-r,y},{x-1,y-r},{x+r,y}},"gable")
  c:poly({{x-r,y},{x-1,y-r},{x+1,y}},"coral")
  c:line(x-r,y-1,x-1,y-r-1,"sun")
  line(x-r,y,2*r,"spire")
end
local function house(x,y,w,h)
  c:fill(x,y,w,h,"mortar")
  c:fill(x,y,w*2//3,h,"plaster")
  c:fill(x,y,1,h,"light")
  for a=x+2,x+w-2,4 do
    for b=y+2,y+h-3,5 do c:fill(a,b,2,3,"window"); c:px(a,b+1,"sun") end
  end
  roof(x+w//2,y,w//2+1)
end
local function tower(x,y,r)
  local top=y-r*4
  house(x-r,top,2*r+1,y-top)
  for _,u in ipairs({x-r,x+r}) do
    c:fill(u-1,top-5,3,y-top+5,"stone")
    c:line(u-1,top-6,u-1,y,"frost")
    c:line(u,top-10,u,top-5,"spire")
    c:px(u,top-11,"sun")
  end
  c:poly({{x-r,top},{x,top-r*3},{x+r,top}},"spire")
  c:poly({{x-r,top},{x,top-r*3},{x-2,top}},"slate")
  c:line(x,top-r*3-5,x,top-r*3+2,"sun")
  line(x-r-2,top,2*r+5,"light")
  line(x-r-2,top+2*r+1,2*r+5,"plaster")
  line(x-r-2,top+2*r+2,2*r+5,"spire")
  c:circle(x,top+r+1,r-1,"gable",true)
  c:circle(x,top+r+1,r-2,"light",true)
  c:path({{x-3,top+r-1},{x,top+r+1},{x+1,top+3}},"spire")
end
-- The current turns around islands suspended above the shallow river.
for x=434,1279 do
  local y=round(227+math.max(0,504-x)*.18+math.sin(x*.024)*8+math.sin(x*.012)*11)
  local r=math.min((x-433)//7,round(5+math.sin(x*.045)*2))
  for i=-r,r do
    local stripe=round(2*math.sin(x*.071)+i)
    local col=({"violet","iris","lavender","iris","violet"})[stripe%5+1]
    c:px(x,y+i,col)
    if hash(x,i)%13==0 then line(x,y+i,3,"spark") end
  end
  if x%3==1 then line(x,y+hash(x,2)%22-11,4,"lavender") end
end
-- Houses and gardens step down to the long inhabited viaduct.
for _,v in ipairs({{65,170,95},{284,202,122},{457,206,62}}) do
  local x,y,w=table.unpack(v)
  ellipse(x,y,w,32,"cove")
  for u=x-w+6,x+w-5,7 do
    local b=y-round(28*math.sqrt(1-((u-x)/w)^2))
    house(u,b-2,9,14)
    if u%3~=2 then tree(u,b+6,5) end
  end
end
tower(58,162,8)
tower(253,201,6)
tower(306,204,10)
tower(332,200,7)
for i=-18,511,13 do
  local h=hash(i,8)
  if i<155 or (i>199 and i<395) or i>448 then
    house(i,191-h%6,12,17+h%6)
    if h%2==1 then tree(i,202,5) end
  end
end
local function bridge(x,y,n,r)
  for i=0,n-1 do
    local u=x+i*2*r
    for a=-r,r do
      local k=round(math.sqrt(r*r-a*a)*.69)
      local b=y+round(r*.69)+4-k
      c:fill(u+a,y,1,b-y,"stone")
      c:fill(u+a,b-3,1,2,"plaster")
      c:px(u+a,b,"slate")
    end
    c:fill(u-r-2,y+2,6,r,"slate")
    c:fill(u-r-1,y+3,3,r,"mortar")
    line(u-r-4,y+3,9,"light")
    line(u-r-4,y+5,9,"gable")
    for a=u-r,u+r,4 do c:fill(a,y-3,1,4,"gable") end
    line(u-r,y-3,2*r,"plaster")
    line(u-r,y,2*r,"gable")
    line(u-r,y+1,2*r,"sun")
    for j=1,5 do line(u-r-6+hash(u,j)%6,y+r+j*2,4+j,"shadow") end
  end
end
bridge(14,166,7,18)
for x=140,248,36 do
  c:fill(x-2,183,6,24,"slate")
  c:fill(x-2,183,2,24,"mortar")
end
bridge(4,208,13,20)
for x=112,198,22 do
  c:fill(x,155,21,8,"spire")
  line(x+1,155,19,"peach")
  for a=x+2,x+18,4 do c:fill(a,157,2,3,"sun") end
end
-- Soft banks break up the far shore. Treetops hang over the final pier.
for x=504,1280,46 do
  local y=201+hash(x,19)%8
  local w=hash(x,23)%14+7
  ellipse(x,y,w,2,"pine")
  line(x-w,y+2,w*2,"spray")
  for i=-w,w do
    local h=hash(i,x)
    local v=y-2-h%4
    c:line(x+i,y,x+i,v,"bush")
    c:px(x+i,v,h%3==1 and "lime" or "shoot")
  end
end
for x=475,516,8 do tree(x,206-hash(x,6)%8,5) end
local function island(x,y,r)
  local n=hash(x,y)
  ellipse(x,y,r,r//3,"root")
  for i=-r,r do
    local h=hash(x+i,y)
    local b=y-round((1-(i/r)^2)*r*.35)
    local endY=y+round((1-(i/r)^2)*(5+h%10))
    c:line(x+i,y,x+i,endY,h%2==1 and "root" or "peat")
    c:line(x+i,b,x+i,y,"pine")
    c:line(x+i,b,x+i-1,b-h%5,"moss")
    c:line(x+i,b-2,x+i-1,b-2-h%5,h%3==1 and "lime" or "shoot")
    if h%5==1 then c:px(x+i-1,b-h%5-4,"light") end
  end
  for i=-r+2,r-2,4 do
    local a,b=x+i,y-4-hash(x+i,n)%10
    c:line(a,y-2,a+2,b,"shoot")
    c:line(a+2,b,a+4,b-3,"sun")
    c:px(a+4,b-4,"light")
  end
  c:path({{x-r+3,y},{x-3,y+6},{x,y+12},{x+3,y+6},{x+r-4,y}},"iris")
  c:line(x,y+6,x,y+21,"lavender")
  ellipse(x,y+18,2,3,"bud")
  c:px(x-1,y+17,"glint")
  line(x-6,y+23,12,"spray")
end
for _,v in ipairs({{535,202,14},{615,217,24},{745,193,15},{829,218,21},
                   {938,192,24},{1001,212,15},{1121,191,12},{1220,220,25}}) do
  island(table.unpack(v))
end
s:tag("Crossing",1,1)
s:duration(1,1000)
return s
