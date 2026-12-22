-- Founders' Plaza. Native 640 x 360, at street depth. Sun from upper left.
-- The two brass plates are the exits. Keep the centre clear for the
-- fountain and party. Shop staff and visitors are separate scene layers.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"ink","#251c37"},{"wine","#522639"},{"oak","#713844"},{"wood","#925042"},
  {"copper","#b56036"},{"bronze","#db8842"},{"gold","#ffb744"},{"foil","#ffdc75"},
  {"spark","#fff4b1"},{"lit","#fffbe7"},{"shade","#423451"},{"plum","#5f435e"},
  {"grout","#5c4563"},{"wet","#645376"},{"cool","#776586"},{"ash","#917993"},
  {"lilac","#a98b9c"},{"stone","#c09a9f"},{"wall","#e0b2aa"},{"sand","#f6c7ae"},
  {"dawn","#ffdcbd"},{"ivory","#fff1d2"},{"rose","#cc7990"},{"salmon","#ee9f8c"},
  {"navy","#252654"},{"indigo","#392d70"},{"blue","#394a87"},{"tile","#4965a3"},
  {"sky","#71a7cf"},{"glaze","#a3d8ed"},{"air","#deecff"},{"sea","#164063"},
  {"port","#12638b"},{"wave","#238fac"},{"crest","#45becd"},{"foam","#86e8fa"},
  {"iris","#6241ae"},{"mauve","#9366d5"},{"violet","#b655fb"},{"amethyst","#d188ff"},
  {"pink","#ffadfc"},{"flash","#fffaff"},{"root","#233d3a"},{"fir","#365d42"},
  {"leaf","#729038"},{"lime","#b2c33b"},{"sun","#ffdd25"},{"shoot","#fff462"},
  {"ruby","#9e244b"},{"berry","#d8396f"},{"red","#e34946"},{"petal","#fd78be"},
  {"pearl","#ffdef4"},{"clay","#db7e64"},{"turquoise","#329496"},
}) do palette[#palette+1]=p end
local s=px.sprite{w=640,h=360,palette=palette}
local c=s:cel("structures",1)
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
local function arc(x,y,r,h,a,b,col)
  local n=int(abs(a-b)*math.max(r,h))+1
  local u,v=x+r*cos(a),y+h*sin(a)
  for i=1,n do
    local t=a+(b-a)*i/n
    local j,k=x+r*cos(t),y+h*sin(t)
    line(u,v,j,k,col)
    u,v=j,k
  end
end
local metal={"wine","bronze","foil","gold","copper","wood","ink"}
local wall={"shade","grout","wet","cool","ash","lilac","stone","wall","sand","dawn","ivory"}
local function band(x,y,w,ramp)
  for i,col in ipairs(ramp) do c:fill(x,y+i-1,w,1,col) end
end
local function shaft(x,y,h,ramp)
  for i,col in ipairs(ramp) do c:fill(x+i-1,y,1,h,col) end
end
local function masonry(x,y,w,h,tone)
  local j=0
  while h>0 do
    local v=math.min(8,h)
    local u=x
    while u<x+w do
      local n=hash(u,y)
      local d=math.min(x+w-u,u==x and j%2==1 and 6 or 11+n%6)
      local m=tone+n%3-1
      c:fill(u,y,d,v,tint(wall,m))
      line(u,y,u+d-1,y,tint(wall,m+2))
      line(u,y,u,y+v-1,tint(wall,m+1))
      line(u+d-1,y,u+d-1,y+v-1,tint(wall,m-2))
      line(u,y+v-1,u+d-1,y+v-1,tint(wall,m-3))
      if d>6 and v>5 then line(u+2,y+2,u+2+n%4,y+2,tint(wall,m+1)) end
      u=u+d
    end
    y,h,j=y+v,h-v,j+1
  end
end
local function stoneArch(x,y,r,w)
  for a=-r-w,r+w do
    for b=-r-w,0 do
      local d=int(math.sqrt(a*a+b*b))
      if d>=r and d<=r+w then
        local joint=math.atan(b,a)*15/pi
        local m=7+hash(math.floor(joint),x)%2
        if joint%1<.1 or d==r+w then m=2
        elseif joint%1<.2 or d==r+w-1 then m=10
        elseif d==r then m=1
        elseif d<r+3 then m=4 end
        c:px(x+a,y+b,wall[m])
      end
    end
  end
end
local function lily(x,y,r)
  for i=-2,2 do
    local a=x+int(i*r*.51)
    local b=y-r+abs(i)*2
    line(x,y,a,b,"wine")
    line(x,y-1,a,b-1,"gold")
    line(a,b-2,a+(i<0 and -1 or 1),b,"foil")
  end
  disk(x,y+1,1,"foil")
end
local function trail(x,y,n)
  for j=0,n do
    local a=x+int(sin(j*.3))
    c:px(a,y+j,"root")
    local k=j%2==0 and 1 or -1
    line(a,y+j,a+k,y+j+2,j%3==0 and "leaf" or "fir")
    if j%4==0 then c:px(a+k,y+j,"lime") end
  end
end
local function garland(x,y,w,depth,bloom)
  for a=x,x+w,2 do
    local n=hash(a,y)
    local b=y+n%4-2
    local d=1+n%depth
    if n%3~=2 then trail(a,b,d*2) end
    disk(a,b,4,"root")
    disk(a-1,b-2,3,"fir")
    line(a-2,b-2,a-1,b-4,"lime")
    if n%4~=3 and bloom then
      disk(a,b,2,"ruby")
      disk(a-1,b-1,2,"petal")
      line(a-2,b-1,a,b-3,"pearl")
      if n%5==1 then
        for j=1,d+2,2 do
          disk(a,b+j,1,"mauve")
          c:px(a-1,b+j-1,"pink")
        end
      end
    end
  end
end
-- Continuous slab and a darker wall below the player's foot line.
masonry(0,272,640,16,8)
for x=0,639 do
  local n=hash(x//7,19)
  c:px(x,272,n%6==0 and "sand" or "ivory")
  c:px(x,273,n%3==0 and "wall" or "dawn")
end
band(0,283,640,{"grout","cool","shade","bronze","foil","copper","wine"})
masonry(0,290,640,34,4)
for x=0,640,160 do
  shaft(x-5,290,33,{"grout","stone","wall","stone","wall","stone","lilac","ash","cool","wet","shade"})
  band(x-8,290,17,{"copper","gold","bronze","rose","shade"})
  band(x-7,316,15,{"wall","stone","lilac","cool","cool","wet","shade"})
  if x<640 then
    lily(x+37,310,13)
    lily(x+123,310,13)
  end
end
for x=80,560,160 do
  disk(x,311,15,"ink")
  c:fill(x-15,311,31,13,"ink")
  stoneArch(x,311,15,5)
  for d=-1,1,2 do
    c:fill(x+18*d-2,311,5,12,"cool")
    line(x+18*d-2,311,x+18*d-2,322,"stone")
  end
  oval(x,309,9,3,"port")
  band(x-4,290,9,{"gold","foil","bronze","wood","grout"})
  for i=-8,8 do
    local n=hash(x,i)
    line(x+i,307+n%3,x+i,323,n%3==1 and "sky" or "port")
    line(x+i,309+n%3,x+i,317+n%6,n%3==0 and "flash" or "crest")
  end
end
garland(0,279,44,12,true)
garland(592,280,48,13,true)
garland(202,290,20,8,false)
garland(367,289,14,7,false)
-- Quay reflections drift towards blue away from the face of the bridge.
c:fill(0,323,640,37,"port")
for i=0,2850 do
  local h=hash(i,8)
  local x,y=h%640,323+(h//640)%37
  local t=(x+int(5*sin(y*.62)))%160
  local col=h%2==1 and "sea" or "wave"
  if h%5==1 then col="crest" end
  if t<15 or t>146 then col=h%3==0 and "foil" or "wave" end
  if abs(t-80)<89-y*.206 then col=h%2==0 and "foam" or "wave" end
  if h%29==1 then col="air" end
  line(x,y,x+1+(h//23)%9,y,col)
end
for x=80,560,160 do
  for i=0,40 do
    local h=hash(i,x)
    local j=x+h%37-18
    local y=322+h%6
    line(j,y,j+3,y,h%2==1 and "foam" or "flash")
    if i<17 then c:px(j,y-3,"air") end
  end
end

local function lamp(x,y)
  c:fill(x-1,y-12,3,22,"wine")
  oval(x,y,6,7,"copper")
  oval(x,y,5,6,"gold")
  oval(x,y,4,5,"spark")
  oval(x-1,y,2,4,"lit")
  for i=-1,1,2 do line(x+3*i,y-4,x+2*i,y+4,"bronze") end
  band(x-6,y-7,13,{"wine","gold","copper"})
  band(x-4,y+5,9,{"copper","foil","wine"})
  disk(x,y-9,2,"wood")
  c:px(x-1,y-10,"foil")
  c:px(x,y+9,"foil")
end
local function rail(x,y,w)
  for i=0,w-10,10 do
    line(x+i,y-1,x+i+10,y-11,"wood")
    line(x+i,y-11,x+i+10,y-1,"bronze")
    c:px(x+i+5,y-6,"foil")
  end
  band(x,y-13,w,{"foil","bronze","wine"})
  for i=0,w,20 do
    shaft(x+i-2,y-14,15,{"wine","bronze","foil","wood","shade"})
    disk(x+i,y-16,3,"wine")
    disk(x+i,y-17,2,"gold")
    c:px(x+i-1,y-18,"lit")
  end
end
local function awning(x,y,w)
  c:fill(x,y+4,w,12,"wine")
  for i=0,w-11,11 do
    local a=x+i
    local col=i%2==0 and "berry" or "ruby"
    c:poly({{a+5,y},{a+15,y},{a+10,y+11},{a,y+11}},col)
    line(a+5,y,a,y+10,"petal")
    line(a+6,y+1,a+1,y+10,"red")
    disk(a+5,y+11,5,"gold")
    disk(a+5,y+10,5,col)
    line(a+1,y+10,a+9,y+10,"red")
    c:px(a+5,y+16,"foil")
  end
  band(x+4,y-2,w,{"wine","gold","wood"})
end
-- Market steps stop at a gallery. The opening under the red awning
-- is the route back to the station.
for i=0,17 do
  local x=104+i*3
  local y=200+i*4
  band(73,y,x-73,{"wall","lilac","ash","cool"})
  if i%4==0 then
    shaft(x-2,y-15,17,{"grout","bronze","sand","wood"})
    disk(x,y-16,2,"bronze")
  end
  line(x,y-13,x+3,y-9,"wood")
  line(x,y-14,x+3,y-10,"bronze")
end
-- Lanterns frame the open water without crossing the recovery point.
for _,x in ipairs({157,390}) do
  shaft(x-2,210,61,{"wine","bronze","foil","wood","shade"})
  band(x-4,258,9,{"gold","foil","bronze","wine"})
  band(x-5,267,11,{"wood","gold","bronze","wine"})
  lamp(x,203)
end
rail(151,270,10)
masonry(0,102,49,71,7)
c:poly({{0,79},{54,103},{0,103}},"wine")
for i=0,6 do
  line(0,80+i*3,48-i*6,101,i%2==1 and "red" or "copper")
end
band(0,102,53,{"gold","wood","stone","lilac","grout"})
for x=8,43,16 do
  disk(x,118,5,"shade")
  c:fill(x-5,118,11,18,"shade")
  c:fill(x-3,118,7,18,"gold")
  line(x,114,x,132,"wine")
  line(x-4,120,x+4,120,"wine")
end
garland(0,100,34,10,true)
masonry(0,158,99,48,7)
awning(12,128,55)
c:fill(22,146,3,16,"wood")
c:fill(62,146,3,16,"wood")
rail(0,159,100)
for x=32,84,24 do
  disk(x,148,3,"oak")
  c:fill(x-3,151,7,5,"navy")
end
masonry(0,187,103,83,7)
for _,x in ipairs({3,48,85}) do
  disk(x,198,19,"ink")
  c:fill(x-19,198,39,73,"ink")
  stoneArch(x,198,19,6)
  line(x,179,x,191,"bronze")
end
for _,x in ipairs({3,86}) do
  c:fill(x-10,219,18,30,"navy")
  for i=-1,1 do
    c:fill(x+i*5-1,220,4,22,"bronze")
    c:fill(x+i*5-1,223,3,14,"sand")
  end
end
c:fill(26,202,45,68,"oak")
for i=0,6 do
  local r=20-i*2
  local a=210+i*4
  local col=({"ink","shade","plum","cool","stone","sand","ivory"})[i+1]
  disk(48,a,r,col)
  c:fill(48-r,a,r*2+1,270-a,col)
end
for j=0,7 do
  local y=242+j*4
  band(41-j*2,y,14+j*4,{"dawn","stone","lilac","ash"})
end
garland(0,156,62,18,true)
garland(80,159,19,12,true)
awning(-5,196,99)
lamp(48,224)
for _,x in ipairs({25,71}) do
  shaft(x-3,211,60,metal)
  band(x-4,218,9,{"gold","bronze","wine"})
  band(x-5,262,11,{"foil","bronze","wood"})
end
-- The traveller arrives at x96. A lit linen screen separates their
-- dark coat from the shop interior.
for x=76,104 do
  line(x,214,x,271,x%6==0 and "stone" or x%6<3 and "sand" or "dawn")
end
band(76,214,29,{"wood","bronze","foil"})
for _,x in ipairs({-4,66}) do
  c:fill(x,255,25,16,"oak")
  band(x,254,25,{"foil","bronze","wine"})
  band(x,267,25,{"wood","copper","ink"})
  lily(x+12,265,6)
  for j=0,19 do
    local n=hash(j,x)
    local a=x+n%21+2
    local b=249+n%5
    disk(a,b,2,n%2==0 and "red" or "gold")
    c:px(a-1,b-1,"spark")
  end
end
-- High branches frame the sunlit bridge without obscuring the clock.
local function branch(x,y,u,v,r)
  for k=0,2 do
    for i=0,70 do
      local j=i/70
      local a,b=x+(u-x)*j,y+(v-y)*j-7*sin(pi*j)
      local d=int(r*(1-.82*j))
      if k==0 then disk(a,b,d,"shade")
      elseif k==1 and d>1 then disk(a,b-1,d-1,"oak")
      elseif k==2 and d>2 then
        local n=int(sin(i*.3)*1.5)
        line(a,b-d,a+2,b-d,"clay")
        if i%20<12 then line(a,b+n,a+1,b+n-1,"wine") end
      end
    end
  end
end
branch(-9,84,82,21,13)
branch(0,51,36,-10,8)
branch(47,25,142,8,6)
branch(19,47,105,47,5)
branch(87,13,137,35,3)
branch(126,10,190,22,4)
branch(0,79,47,83,4)
local function leaves(x,y,r)
  for i=0,r*2 do
    local n=hash(x+i,y)
    local a=x+n%(r*2)-r
    local b=y+(n//61)%r-r//2+int(2*sin(a*.29))
    disk(a,b,3+n%3,n%3==0 and "root" or "fir")
  end
  for i=0,r*6 do
    local n=hash(x+i,y+4)
    local a=x+n%(r*2)-r
    local b=y+(n//61)%r-r//2+int(3*sin(a*.28))
    local l=3.55+(y-b)*.24+n%3-1
    local col=tint({"fir","leaf","lime","sun","shoot"},l)
    line(a-2,b,a+1,b-1,col)
    line(a,b-2,a+1,b+1,col)
    if n%4==0 then c:px(a-1,b-2,"shoot") end
  end
end
for _,v in ipairs({{18,7,27},{47,3,21},{89,2,35},{140,3,28},
  {179,21,21},{132,32,14},{79,23,19},{37,34,11},{106,47,15},
  {58,41,12},{42,82,12}}) do leaves(table.unpack(v)) end

-- Gilt glass pavilions share a family of ribs and fanlights. The
-- Commission's broad counter sits in front of its shaded window bank.
local function dome(x,y,r,h)
  local glass={"indigo","blue","tile","sky","glaze","air"}
  for a=-r,r do
    local height=int(h*math.sqrt(1-(a/r)^2))
    for j=0,height do
      local m=3+sin(a*.14+j*.13)+j/h
      if a<0 then m=m+1 end
      if (a+j)%33<3 then m=6 end
      if j%11==0 then m=1 end
      c:px(x+a,y-j,tint(glass,m))
    end
  end
  for i=1,4 do
    local w=int(i*r/4)
    arc(x,y,w,h,pi,pi*2,"wood")
    arc(x-1,y,w,h+1,pi,pi*2,i%2==0 and "gold" or "bronze")
    if i%2==0 then arc(x-2,y,w,h+1,pi,pi*2,"spark") end
  end
  shaft(x-2,y-h,h,{"wine","gold","foil","copper","wood"})
  band(x-r-3,y-1,r*2+7,metal)
  local tip=y-h-1
  oval(x,tip,8,2,"wood")
  line(x-7,tip-1,x+7,tip-1,"gold")
  disk(x,tip-5,4,"wine")
  disk(x,tip-6,3,"bronze")
  line(x,tip-13,x,tip-5,"gold")
  c:px(x-1,tip-7,"lit")
end
local function pane(x,top,bottom,r,purple)
  disk(x,top,r+2,"ink")
  c:fill(x-r-2,top,2*r+5,bottom-top,"ink")
  local glass=purple and {"indigo","iris","mauve","pink","pearl"} or {"blue","tile","sky","glaze","air"}
  for i=-r,r do
    local h=int(math.sqrt(r*r-i*i))
    for y=top-h,bottom do
      local m=2+(y-top)/(bottom-top)*2.5
      if (i+y)%17<3 then m=m+1 end
      c:px(x+i,y,tint(glass,m))
    end
  end
  arc(x,top,r+1,r+1,pi,pi*2,"bronze")
  arc(x,top,r,r,pi,pi*2,"foil")
  for i=-1,1 do line(x,top,x+i*r,top-(1-abs(i))*(r-1),"wood") end
  line(x,top,x,bottom,"wood")
  line(x-r,top,x+r,top,"bronze")
  line(x+1,top,x+1,bottom,"bronze")
end
masonry(398,156,101,114,7)
dome(448,160,50,33)
for x=410,486,19 do pane(x,179,210,8,x%2==1) end
for x=400,495,19 do
  shaft(x-2,165,44,{"wine","copper","gold","bronze","wood"})
  band(x-4,164,9,{"gold","foil","wood"})
end
band(396,202,105,{"wall","sand","lilac","ash","grout","stone","wall","lilac","shade"})
c:fill(405,211,85,58,"shade")
for x=416,480,16 do pane(x,224,255,6,false) end
for _,x in ipairs({402,494}) do
  shaft(x-6,210,61,{"grout","ash","stone","wall","sand","dawn","wall","stone","lilac","cool","wet","grout"})
  band(x-8,207,17,metal)
  band(x-8,259,17,{"stone","dawn","wall","lilac","cool","stone","ash","cool","grout","wet","grout"})
end
garland(400,200,25,8,true)
garland(475,200,21,9,true)
c:fill(430,194,37,21,"wood")
c:rect(430,194,37,21,"wine")
c:rect(431,195,35,19,"gold")
c:fill(432,196,33,17,"indigo")
lily(448,209,11)
lamp(413,223)
lamp(483,223)
c:fill(422,247,52,22,"wood")
band(420,245,56,{"wine","foil","bronze","wood"})
for x=424,469,15 do shaft(x,249,21,{"wine","gold","copper"}) end
for x=430,460,15 do lily(x,264,7) end
band(422,268,52,{"gold","copper","wine"})
c:fill(436,243,9,3,"ivory")
line(441,242,445,236,"air")
rail(388,270,10)
-- The closed lift runs on a visible violet riser. Its closed double
-- doors end on the stone paving without an exit plate.
shaft(503,151,87,{"wine","wood","bronze","indigo","iris","violet","pink","amethyst","iris","indigo","copper","wine"})
for _,y in ipairs({148,231}) do
  band(508,y,17,{"wine","bronze","iris","violet","pink","violet","iris","wood"})
end
for y=157,228,22 do band(502,y,13,{"wine","foil","copper","wine"}) end
c:fill(514,122,29,148,"ink")
for i=0,22 do
  local ramp={"indigo","iris","mauve","violet","amethyst","pink"}
  local col=tint(ramp,5-abs(i-9)*.39)
  line(517+i,122,517+i,239,col)
end
for y=137,200,21 do
  c:path({{528,y-6},{533,y},{528,y+6},{523,y},{528,y-6}},"pink")
  line(528,y-8,528,y+8,"flash")
  line(526,y,530,y,"flash")
end
for _,x in ipairs({515,541}) do shaft(x-2,119,150,{"wine","bronze","foil","copper","wine"}) end
for y=124,200,25 do band(511,y,34,{"wine","gold","bronze","wood"}) end
dome(528,118,17,16)
dome(528,217,17,11)
pane(522,232,264,5,true)
pane(534,232,264,5,true)
shaft(526,222,44,{"wine","bronze","gold","wood"})
for i=-1,1,2 do
  c:fill(527+i*4,247,2,6,"wine")
  line(527+i*4,246,527+i*4,250,"foil")
end
band(513,264,31,{"wood","bronze","grout","wet","ash","cool","shade","grout"})

-- Ferry walk. Two stone vaults, a hanging koi insignia, and a warm
-- open passage distinguish the arch from the glass lift next door.
masonry(552,115,89,156,7)
dome(604,111,52,54)
for x=563,639,20 do pane(x,131,160,8,x%3==0) end
for x=553,640,20 do shaft(x-2,115,44,{"oak","bronze","foil","copper","wine"}) end
rail(553,158,87)
band(550,158,90,{"stone","dawn","wall","lilac","ash","grout"})
disk(592,206,29,"ink")
c:fill(563,206,59,65,"ink")
stoneArch(592,206,29,10)
for j=0,6 do
  local r=27-j*3
  local y=206+j*6
  local col=({"ink","navy","plum","wet","ash","wall","sand"})[j+1]
  disk(592,y,r,col)
  c:fill(592-r,y,2*r+1,271-y,col)
  arc(592,y,r,r,pi,2*pi,j<3 and "bronze" or "wall")
  for d=-1,1,2 do
    line(592+d*r,y,592+d*r,270,j<3 and "wood" or "stone")
  end
end
for i=0,7 do
  local y=247+i*3
  band(584-i*2,y,17+i*4,{"dawn","stone","lilac"})
end
for _,x in ipairs({558,626}) do
  shaft(x-5,207,64,{"grout","lilac","wall","dawn","wall","stone","stone","ash","cool","grout"})
  band(x-6,205,13,metal)
  band(x-7,262,15,{"wall","sand","stone","ash","grout","lilac","cool","grout"})
  lamp(x,222)
end
garland(550,154,20,10,true)
garland(619,155,22,12,true)
garland(617,261,23,4,true)
lamp(592,218)
-- The golden fish points towards the ferry. A forked tail and arched
-- dorsal match the vessel. The cloth ends above traveller head height.
for _,x in ipairs({559,625}) do
  c:fill(x-4,252,9,16,"wood")
  band(x-6,251,13,{"wine","gold","bronze"})
  line(x-2,254,x-2,264,"bronze")
  garland(x-5,249,10,3,true)
end
band(572,162,41,{"wine","gold","bronze","wood"})
for _,x in ipairs({571,613}) do
  disk(x,164,3,"wine")
  disk(x,163,2,"gold")
  c:px(x-1,162,"lit")
end
for _,x in ipairs({48,592}) do
  band(x-20,272,41,{"spark","gold","bronze","copper","wood"})
  line(x-15,273,x+15,273,"foil")
  for i=-1,1,2 do c:px(x+18*i,274,"lit") end
end
s:tag("Plaza",1,1)
s:duration(1,1000)
return s
