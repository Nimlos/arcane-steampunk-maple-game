-- Flood Line tank outlet and pierced bracket, behind the horn.
local p={table.unpack((require("palette")))}
p[#p+1]={"amethyst","#d490e6"}
local s=px.sprite{w=168,h=192,palette=p}
local c=s:cel("cistern",1)
local floor,sin,cos=math.floor,math.sin,math.cos
local metal={"outline","leather_d","leather","brass_d","brass","brass_l","linen_l"}
local function put(x,y,t,aged)
  local r=sin(.37*x+y*.22)+cos(x*.56-y*.37)+.6*sin(.82*y+.93*x)
  local col=metal[math.min(7,math.max(1,floor(t+.5+(aged and r*.39 or 0))))]
  if aged and r>1.55 then col=t<4 and "iron_d" or t<5.4 and "iron" or "iron_l" end
  c:px(x,y,col)
end
local function stud(x,y,r)
  for i=-r,r do
    for j=-r,r do
      local a=math.sqrt(i*i+j*j)
      if a<=r then
        put(x+i,y+j,a>r-.8 and 1 or a>r-1.6 and 4-(i+j)/r*2 or
          i+j>r*.4 and 3 or i+j<-.45*r and 6 or 5)
      end
    end
  end
  put(x-1,y-2,7)
end

-- Forged lower arch opens out to meet the wall.
for x=45,145 do
  local t=(x-52)/80
  local top=floor(100+4*t-17*t^3)
  local foot=floor(110+48*(1-t)^4-10*t^6)
  local hole=floor(105+31*(1-t)^3)
  for y=top,foot do
    local a,b=y-top,foot-y
    local d=math.min(a,b)
    if a<=8 or y>=hole then
      local z=d==0 and 1 or a==1 and 6 or b==1 and 3 or b==2 and 5
          or a==8 and 2 or y==hole and 6 or 3.8
      put(x,y,z,d>2 and a~=8 and y~=hole)
    end
  end
end
stud(124,101,7)
-- Barrel feed behind the upright.
for y=47,87 do
  for x=43,56+floor(((y-67)/7)^2) do
    local v=math.abs(y-67)
    put(x,y,v==20 and 1 or y<54 and 5 or y<61 and 4 or 2.4,true)
  end
end
for x=31,52 do
  local i=x-31
  local stop=185-floor(math.abs(i-11)*.32)
  for y=31,stop do
    local z=i==0 and 1 or i<4 and 2 or i<6 and 3 or i==6 and 2
      or i==7 and 6 or i==8 and 5 or i==20 and 6 or i==21 and 1
      or i<15 and 4 or 4.7
    put(x,y,y==stop and 1 or y==stop-1 and 5 or z,i>8 and i<20)
  end
end
for _,mid in ipairs({46,83}) do
  for x=27,56 do
    local off=floor(((x-40)/9)^2)
    for j=-4,5 do
      local i=x-27
      put(x,mid+off+j,j==5 and 1 or j==4 and 2 or j==-4 and 5 or i==0 and 1
        or i==9 and 6 or i<7 and 2 or i<14 and 4 or 3,j>-4 and j<4)
    end
  end
end
for _,y in ipairs({103,172}) do stud(45,y,6) end
for _,y in ipairs({66,141}) do
  for j=-10,10 do
    for i=-5,5 do
      local d=math.abs(j)+2*math.abs(i)
      if d<=10 then
        c:px(45+i,y+j,d>=9 and "leather_d" or d>=8 and "brass_l"
          or j==0 and "amethyst" or i<0 and (j<0 and "amethyst" or "coat_l")
          or j<0 and "coat" or "coat_d")
      end
    end
  end
  put(44,y-4,7)
end

-- Broad rolled lip, then the recessed courses underneath it.
for x=0,128 do
  local u=(x-13)/115
  local rim=14+floor(13*u*u+10*u^8)
  local light=4.4+.62*sin(.092*x)+1.2*math.exp(-((x-89)^2)/180)
  local bottom=math.min(rim+26,44+floor(x*.04),rim+floor((128-x)*.85))
  for y=0,bottom do
    local d=y-rim
    local z=d==0 and 1 or d==-1 and 3 or d==-2 and light+1 or d<0 and light
       or d<=4 and 2 or d==15 and 4 or d==16 and 1 or d>16 and 2.4 or 2.8
    if d< -16 then z=light-.7 end
    if d==-16 then z=light+1 end
    if d==-15 then z=3 end
    if x>=126 and d< -15 then z=1 end
    if y==bottom then z=1 end
    put(x,y,z,(d< -16 or d> -15 and d< -2 or d>4 and d~=16) and y~=bottom)
  end
end
for _,q in ipairs({{5,6},{52,7},{80,11},{115,19}}) do stud(q[1],q[2],5) end
return s
