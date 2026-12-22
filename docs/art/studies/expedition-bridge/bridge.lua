-- Founders' Plaza. A morning through the railway viaduct. 720x360 at 25%.
-- The last eighty columns extend the canal to the Koi Terminal's camera stop.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"white","#ffffe7"},{"light","#ffedc8"},{"pink","#ffd5d7"},
  {"pearl","#ead6ef"},{"cloud","#c2b9f1"},{"haze","#cdd3fa"},{"ice","#edf3ff"},
  {"far","#a8b4ed"},{"ridge","#8eabe1"},{"glade","#a0c6d3"},{"high","#89a1d1"},
  {"mist","#96bce3"},{"low","#6d93c8"},{"pine","#637eb0"},{"tree","#4e819c"},
  {"shrub","#639997"},{"lime","#b2bf80"},{"bud","#f7df75"},{"leaf","#95b997"},
  {"shadow","#706fa0"},{"joint","#9086b4"},{"marble","#afa1c8"},{"dust","#cdaac9"},
  {"plaster","#fae1cb"},{"rose","#e7adab"},{"gable","#b16f94"},{"tiling","#e38b8a"},
  {"gold","#fac47e"},{"blue","#727bb6"},{"ink","#524c84"},
  {"glass","#89cdf1"},{"foam","#bcf2fa"},{"metal","#a5a9df"},
  {"train","#55477c"},{"carriage","#805284"},{"pipe","#b068dc"},{"shine","#ffbafb"},
  {"mauve","#cab5da"},{"falls","#9fddec"},{"glow","#fff2b3"},{"lake","#649cd4"},
}) do p[#p+1]=v end
local function mix(a,b,t)
  local function at(i) return math.floor(.5+a[i]+t*(b[i]-a[i])) end
  return string.format("#%02x%02x%02x",at(1),at(2),at(3))
end
for j=0,64 do
  p[#p+1]={"sky"..j,mix({112,162,247},{243,222,247},j/64)}
  p[#p+1]={"blue"..j,mix({124,198,245},{17,85,157},j/64)}
end
-- Blend each row into the sky to avoid a hard rim around the halo.
for j=15,62 do
  local t=j/64
  for i=1,13 do
    p[#p+1]={"sun"..j.."."..i,mix({112+131*t,162+60*t,247},{255,222,193},i/13)}
  end
end
local s=px.sprite{w=720,h=360,palette=p}
local c=s:layer("sky")
local function hash(x,y)
  local n=(x*23884129+y*88431237+45)&0xffffffff
  n=((n ~ (n>>13))*1274126177)&0xffffffff
  return (n ~ (n>>16))%65521
end
local function round(x) return math.floor(x+.5) end
local function line(x,y,w,t) c:fill(x,y,w,1,t) end
local function oval(x,y,w,h,t) c:ellipse(x,y,w,h,t,true) end
local glow,light,gold="white","light","gold"
-- Islands of dappled sun, then the reflected sky below the high bridge.
for y=0,222 do
  local t=y<115 and y*6//10 or 21+(y-115)//3
  line(0,y,720,"sky"..math.min(64,t))
end
for y=25,104 do
  for x=41,131 do
    local d=math.sqrt((x-86)^2+(y-70)^2)
    local f=math.max(0,1-d/45)
    local j=math.min(13,round(21*f*f))
    if j>0 then c:px(x,y,"sun"..(y*6//10).."."..j) end
  end
end
oval(86,70,9,9,glow)
local function cloud(x,y,r)
  for i=-r,r,2 do
    local h=hash(i,x)
    local wave=math.sin(i*.22+x)*3+math.cos(i*.51)*1.6+math.sin(i*.073)*4
    local n=round((1-(i/r)^2)*(r*.16+wave+h%3))
    if n>1 then
      local a,b=x+i,y-i//9
      oval(a,b,5,1,"haze")
      oval(a,b-n//2,4,n//2,"cloud")
      oval(a-1,b-n+2,3,2,"pink")
      line(a-3,b-n,3+h%3,"light")
      if h%7<3 then line(a-7,b-n-2,2+h%3,"pearl") end
      if h%5==1 then line(a,b-n-2,3,glow) end
    end
  end
  for i=0,10 do
    local n=hash(x,i)
    line(x-11+n%(2*r)-r,y+4+n%4,2+n%8,"pearl")
  end
end
for _,v in ipairs({{42,43,43},{114,85,55},{186,72,61},{309,47,85},
                   {418,68,31},{481,36,53},{576,63,76},{685,25,55}}) do
  cloud(table.unpack(v))
end

c=s:layer("far")
local function peaks(base,floor,body,snow)
  for x=-20,770,42 do
    local n=hash(x,base)
    local left=x-n%25
    local y=base+n%9
    for i=-55,55 do
      local u=left+i
      local rough=math.sin(i*.29)*1.3+math.sin(i*.093)*2+hash(u//3,base)%2
      local v=y+round(math.abs(i)*.27+rough)
      if v<floor then
        c:fill(u,v,1,floor-v,body)
        local d=math.min(floor-v,1+hash(u//3,y)%(i<0 and 5 or 2))
        c:fill(u,v,1,d,snow)
      end
    end
  end
end
peaks(81,118,"far","pearl")
peaks(91,118,"ridge","cloud")
peaks(188,216,"far","haze")
peaks(196,216,"ridge","far")
c:fill(0,211,720,12,"glade")
for j=0,65 do
  local n=hash(j,89)
  local y=204+n%19
  line(208+hash(j,19)%206,y,8+n%24,n%2==0 and "mist" or "haze")
end
-- Narrow tails of sunlight on the water.
for y=223,359 do
  local t=math.min(64,(y-223)//2)
  line(0,y,720,"blue"..t)
  local x=-10
  while x<720 do
    local n=hash(x,y)
    local w=1+n%(6+t//4)
    line(x,y,w,"blue"..math.min(64,math.max(0,t+hash(x,3*y)%19-8)))
    if n%17==0 then line(x,y,w//2+1,t<32 and "foam" or "glass") end
    if math.abs(x-86)<n%22 then line(x,y,w,n%3==0 and gold or glow) end
    x=x+w+2+n%8
  end
end
local function boat(x,y,h)
  c:line(x,y-h,x,y,"shadow")
  c:poly({{x-1,y-h},{x-1,y-2},{x-h//2,y-2}},"ice")
  c:poly({{x+1,y-h+3},{x+1,y-2},{x+h//3,y-2}},"pink")
  line(x-h//2,y,h,"blue")
  for i=1,10,2 do line(x-3+hash(x,i)%4,y+i,5-i//3,"ice") end
end
boat(290,224,9)
boat(326,228,14)
boat(342,223,6)

-- Cypress, flowering orchards, red tiled gables and clock turrets.
local function tree(x,y,r)
  c:line(x,y,x,y-r,"pine")
  oval(x,y-r-1,r,r-1,"tree")
  for j=-r,r,2 do
    local a,b=x+j,y-2*r+math.abs(j)//2+hash(x+j,y)%3
    oval(a,b,2,2,"shrub")
    line(a-2,b-2,3,hash(a,b)%2==0 and "lime" or "leaf")
    if hash(a,b)%4==0 then line(a-2,b-3,2,"bud") end
  end
end
local function house(x,y,w,h)
  local n=hash(x,y)
  local b=y-h
  c:fill(x,b,w,h,"joint")
  c:fill(x,b,w-2,h,n%2==0 and "plaster" or "dust")
  c:line(x,b,x,y,light)
  for j=b+2,y-2,4 do
    for i=x+2,x+w-3,3 do c:fill(i,j,1,2,"shadow") end
  end
  c:poly({{x-1,b},{x+2,b-3},{x+w-3,b-3},{x+w,b}},n%3==0 and "blue" or "gable")
  line(x+2,b-3,w-4,n%3==0 and "metal" or "tiling")
  c:line(x-1,b,x+2,b-3,light)
  if n%3==0 then c:line(x+2,b-3,x+2,b-5,"shadow") end
end
local function turret(x,y,h,w)
  local v=y-h
  c:fill(x-w,v,2*w+1,h,"shadow")
  c:fill(x-w,v,w,h,"dust")
  c:line(x-w,v,x-w,y,light)
  line(x-w-1,v,2*w+3,gold)
  c:poly({{x-w,v-1},{x,v-4*w},{x+w,v-1}},"blue")
  c:line(x-w,v-1,x,v-4*w,light)
  c:line(x,v-4*w-3,x,v-4*w,gold)
  for j=v+2,y-4,6 do c:line(x,j,x,j+2,light) end
end
local function clock(x,y)
  for _,side in ipairs({-1,1}) do
    for j=1,4 do
      local u=x+side*(8+j*4)
      turret(u,y+25,31-j*5+hash(u,y)%6,2)
    end
  end
  turret(x,y+30,39,7)
  c:fill(x-6,y-9,13,35,"blue")
  for i=-5,5,5 do c:line(x+i,y-9,x+i,y+24,"mauve") end
  for _,u in ipairs({x-8,x+8}) do turret(u,y+25,37,2) end
  for i,t in ipairs({"shadow",gold,"blue",light}) do c:circle(x,y,9-i,t,true) end
  for j=0,11 do
    local a=j*math.pi/6
    c:px(x+round(math.cos(a)*4),y+round(math.sin(a)*4),"joint")
  end
  c:path({{x-2,y-2},{x,y},{x+3,y-2}},"ink")
  for i=-3,3,3 do c:line(x+i,y+11,x+i,y+21,light) end
end
local function garden(x,y,r)
  for i=-r,r do
    local u=x+i
    local v=y+round(12*(i/r)^2)+hash(u//3,y)%3
    c:fill(u,v,1,118-v,"pine")
  end
  for j=1,2 do
    for i=-r,r,11 do
      local u=x+i
      local v=y+round(12*(i/r)^2)+j*8
      local n=hash(u,v)
      if n%3==1 then tree(u,v,3+n%5)
      else house(u,v,9+n%5,7+n%7) end
    end
  end
end
garden(207,89,80)
garden(451,95,65)
garden(630,83,77)
turret(179,96,12,2)
turret(220,91,14,2)
clock(443,78)
cloud(138,106,38)
cloud(505,105,19)
-- Canalside terraces with descending gardens and a few bright cascades.
local function bank(x,dir,w)
  for i=0,w do
    local u=x+dir*i
    local top=210-round((i/w)^.6*59)+hash(i//4,x)%8
    local n=hash(u//3,x)
    c:fill(u,top,1,223-top,({"low","pine","high","marble"})[n%4+1])
    c:fill(u,top,1,n%6+3,"tree")
    if n%2==1 then c:line(u,top+9,u,top+17,"mist") end
    if i%3==0 then line(u,223,4,"foam") end
  end
  for i=5,w,10 do
    local u=x+dir*i
    local v=219-round((i/w)^.6*59)
    tree(u,v,5)
    if i%30==15 then house(u,v,12,12) end
  end
end
bank(257,-1,257)
bank(378,1,342)

c=s:layer("near")
-- The broad vault is cut beneath the train. Its crown leaves space for the
-- full silhouette of the little sky ferry centred at (314,161).
local function terrace(x,y,w)
  for j=-w,w do
    local u=x+j
    local b=y+round((j/w)^2*7)+hash(u//4,x)%3
    c:fill(u,b,1,223-b,hash(u//4,9)%2==0 and "joint" or "high")
    c:fill(u,b,1,3+hash(u//3,3)%6,"pine")
    c:fill(u,b-2,1,4,"shrub")
    if j%5==1 then line(u,b-2,3,"leaf") end
    if hash(u,7)%3==0 then c:line(u,b+6,u,b+10,"marble") end
    line(u,222,2,"glass")
  end
  for i=-w+6,w-6,9 do
    local v=y+round((i/w)^2*7)
    if hash(i,y)%2==0 then house(x+i,v,9,6+hash(i,x)%6)
    else tree(x+i,v+2,4+hash(i,x)%3) end
  end
end
local function cascade(x,y)
  for i=-5,5 do
    local u=x+i
    local n=hash(u,y)
    local v=223-n%11
    c:line(u,y+math.abs(i)//2,u,v,n%2==0 and "glass" or "falls")
    c:line(u,v,u,222,"lake")
    if n%3==0 then c:line(u,y+1,u,y+8+n%9,"ice") end
    if i%2==1 then c:line(u,v-3,u,v+5,"foam") end
    oval(u,221,2,1+n%3,"foam")
    if i%3==0 then line(u-2,224,6,"ice") end
  end
end
local function arcade(x,y,w,h,t)
  for i=-w,w do
    local u=x+i
    local v=y-round(h*math.sqrt(1-(i/w)^2))
    c:fill(u,114,1,v-113,"marble")
    c:fill(u,v-t,1,t,"joint")
    c:fill(u,v-3,1,4,"shadow")
    c:px(u,v-t,"dust")
  end
  local function point(a,k)
    return {x+round((w+k)*math.cos(a)),y-round((h+k)*math.sin(a))}
  end
  local count=w>40 and 39 or 9
  for j=1,count do
    local a,b=(j-1)*math.pi/count,j*math.pi/count
    c:poly({point(a,0),point(b,0),point(b,t),point(a,t)},j%3==0 and "mauve" or "marble")
    c:path({point(a,0),point(a,t)},"joint")
    c:path({point(a,t),point(b,t)},"plaster")
    c:path({point(a,0),point(b,0)},"joint")
    c:path({point(a,-2),point(b,-2)},"shadow")
  end
end
local function pier(x,y,w)
  c:fill(x-w,114,2*w+1,y-114,"shadow")
  c:fill(x-w+1,114,w+1,y-114,"dust")
  c:line(x-w+2,115,x-w+2,y,light)
  c:line(x+1,115,x+1,y,"marble")
  for _,v in ipairs({116,136,y-7}) do
    c:fill(x-w-2,v,2*w+5,4,"joint")
    line(x-w-2,v,2*w+5,"plaster")
    line(x-w-1,v+2,2*w+1,gold)
  end
end
for _,side in ipairs({-1,1}) do
  for i=0,7 do
    local u=315+side*(136+i*38)
    arcade(u,144,16,19,4)
    pier(u+side*19,222,4)
  end
end
arcade(315,190,103,71,6)
for _,side in ipairs({-1,1}) do
  local u=315+side*112
  pier(u,213,8)
  -- Exposed mana runs curl around the springings of the central vault.
  local function at(dx,dy) return {u+side*dx,dy} end
  for j=-2,2 do
    local t=({"shadow","pipe","shine","pipe","blue"})[j+3]
    c:path({at(-68,115+j),at(-66,119+j),at(-62,121+j),at(-22,121+j),
            at(-17+j,126),at(-17+j,204)},t)
  end
  for _,v in ipairs({128,145,170,193}) do
    line(u-side*17-4,v,9,"shadow")
    line(u-side*17-4,v-1,9,gold)
    line(u-side*17-3,v-2,7,light)
  end
  for _,d in ipairs({-56,-30}) do
    local x=u+d*side
    c:fill(x-2,117,4,9,gold)
    c:line(x,117,x,125,light)
  end
  for _,v in ipairs({151,164,177}) do
    for i=0,2 do
      local r=5-i
      c:path({{u-r,v},{u,v-r-1},{u+r,v},{u,v+r+1}},
             ({"shadow",gold,"pearl"})[i+1],true)
    end
  end
  -- Pairs of gold braces rise from the piers to the water line.
  for i=0,2 do
    c:path({at(-4,144+i),at(-4,138+i),at(-8,132+i),at(-12,130+i),at(-15,130+i)},
           ({"shadow",gold,"light"})[i+1])
  end
  terrace(u+side*36,183,42)
  terrace(u-side*8,202,33)
  terrace(u+side*81,208,55)
  cascade(u+side*34,191)
  cascade(u+side*116,211)
  terrace(u+side*185,201,60)
  terrace(u+side*277,179,73)
  cascade(u+side*227,185)
  for i=0,4 do
    local x=u+side*i*5
    tree(x,222,4+hash(i,u)%4)
  end
  for i=0,64 do
    local n=hash(i,u)
    line(u-41+n%72,223+hash(u,i)%25,1+n%7,n%3==0 and "mist" or "lake")
  end
end
c:poly({{306,113},{315,123},{324,113}},"joint")
c:path({{306,113},{315,123},{324,113}},gold)
c:path({{311,114},{315,119},{319,114}},light)
c:fill(0,110,720,5,"shadow")
line(0,110,720,"light")
line(0,112,720,"dust")
for x=0,719,5 do c:fill(x,108,2,4,"plaster") end
line(0,108,720,gold)
for x=0,719,9 do
  local n=hash(x,23)
  if n%5==1 then tree(x,108,3) end
  if n%7==3 then
    c:line(x,113,x-1,119,"pine")
    c:line(x+1,113,x,116,"leaf")
    c:line(x-1,114,x-2,117,"shrub")
    line(x-2,113,3,"bud")
  end
end
-- A little commuter train, three glazed coaches and a stubby engine.
for x=285,345,30 do
  c:fill(x,99,29,9,"train")
  c:fill(x+1,100,27,6,"carriage")
  line(x,99,29,"rose")
  line(x+1,105,27,gold)
  for u=x+3,x+26,4 do c:fill(u,101,2,3,"glow") end
  line(x,106,30,"ink")
end
c:fill(375,100,10,8,"train")
line(374,99,12,gold)
c:fill(376,101,5,4,"light")
c:fill(384,102,13,6,"train")
line(385,102,11,"tiling")
line(375,106,23,gold)
c:fill(392,97,3,6,"ink")
line(391,97,5,"train")
for i=0,12 do
  local u,v=391-i*4,95-i
  oval(u,v,4+i//3,1+i//4,"pearl")
  oval(u-1,v-1,3+i//3,1+i//5,"ice")
end
-- Punctuate the glazed carriage sides with little illuminated heads.
for i=0,2 do
  for j=0,5 do
    local x=288+i*30+j*4
    if hash(i,j)%3==0 then c:px(x,103,"carriage") end
  end
end
s:tag("Bridge",1,1)
s:duration(1,1000)
return s
