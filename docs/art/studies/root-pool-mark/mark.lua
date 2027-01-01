-- Root Pool. A gnarled riverwood on the left bank, 332 × 250 at 1×.
local palette = {table.unpack((require("palette")))}
local function ramp(name, colours)
  local r = {}
  for hex in colours:gmatch("%x+") do
    r[#r+1] = name..(#r+1)
    palette[#palette+1] = {r[#r], "#"..hex}
  end
  return r
end
local bark = ramp("bark","302332 422831 59322d 77402b 94512c b66b32 d88d41 f4b653 ffd680 fff1b6")
local moss = ramp("moss","1b3835 28513d 407040 679138 9eb43c cdd84f ffef8e")
local seed = ramp("seed","57202b 852031 b4242d e53b2c ff6e37 ffc574")
local gold = ramp("gold","50292b 945020 c88022 f4b532 ffdf6c fff7c5")
local rope = ramp("rope","45272a 7a4633 b17b4a e3ac6b ffdb9a fff4c6")
local s = px.sprite{w=332,h=250,palette=palette}
local c = s:layer("riverwood")
local sin,cos,floor,sqrt,abs = math.sin,math.cos,math.floor,math.sqrt,math.abs
local function round(x) return floor(x+.5) end
local function shade(r,t) return r[math.max(1,math.min(#r,round(t)))] end
local function cubic(a,b,d,e,t)
  local u=1-t
  return u^3*a + 3*t*u*u*b + 3*t*t*u*d + t^3*e
end

-- Sweep the section of a root along its spine. Each strip of grain runs
-- around the bend, splitting into ridges as it approaches the water.
local water=179
local function limb(x,y,a,b,d,e,u,v,r,h,light,limit)
  local strips={}
  if limit then
    -- Stretch only the submerged fork to meet the scene waterline.
    local function lower(p) return 40+(p-40)*(water-40)/97 end
    y,b,e,v=lower(y),lower(b),lower(e),lower(v)
  end
  local n=math.ceil(abs(x-a)+abs(a-d)+abs(d-u)+abs(y-b)+abs(b-e)+abs(e-v))
  for i=0,n do
    local t=i/n
    local xx,yy=cubic(x,a,d,u,t),cubic(y,b,e,v,t)
    local dx,dy=cubic(x,a,d,u,t+.001)-xx,cubic(y,b,e,v,t+.001)-yy
    local len=sqrt(dx*dx+dy*dy)
    local w=r+(h-r)*t+math.min(r,h)*(.085*sin(t*9)+.05*sin(t*20))
    for j=math.max(1,math.ceil(yy-w)), math.min(limit or 249,floor(yy+w)) do
      local row=strips[j] or {}
      strips[j]=row
      local span=sqrt(w*w-(j-yy)^2)
      for k=math.max(1,math.ceil(xx-span)), math.min(330,floor(xx+span)) do
        local z=w-sqrt((k-xx)^2+(j-yy)^2)
        if not row[k] or z>row[k][1] then
          row[k]={z, ((j-yy)*dx-(k-xx)*dy)/(len*w),t,w,(dy-dx)/len}
        end
      end
    end
  end
  for j,row in pairs(strips) do
    for k,data in pairs(row) do
      local z,q,t,w,tilt=table.unpack(data)
      local f=q*w+.86*sin(21*t+4*q)+1.4*sin(8*t+q*7)
      local crack=sin(f*.84+sin(f*.51))
      local grain=.55*sin(f*1.54)+.6*crack+.44*sin(17*t+q*4)
      if crack<-.93 and sin(14*t-f*.4)>.1 then grain=grain-1.6 end
      local l=light+grain+q*tilt*2.35-.8*q*q+.5*sin(7*t)
      if z<1 then l=1 elseif z<2.1 and q*tilt>.1 then l=light+3
      elseif z<3.6 and q*tilt>.5 then l=l+1.6 end
      if limit and j>water-8+2*sin(k*.5) then l=l-1.5 end
      c:px(k,j,shade(bark,l))
    end
  end
end
-- High knees, descending in two ranks with glimpses of open water.
limb(189,95,210,103,198,130,216,141,7,4,4,water)
limb(236,111,270,120,278,132,285,140,6,3,5,water)
limb(99,60,159,116,270,90,324,145,17,5,6,water)
limb(206,107,263,108,253,135,270,142,5,7,6,water)
limb(160,94,214,100,237,124,231,141,7,8,6,water)
limb(143,91,177,106,179,128,188,144,12,6,4,water)
limb(102,74,134,115,176,77,206,145,18,8,6,water)
limb(93,72,109,106,144,101,149,146,17,10,5,water)
limb(69,37,96,98,152,87,172,146,18,8,7,water)
limb(84,39,73,81,123,105,125,144,30,17,6,water)
-- The near bole and buttresses frame a second, larger opening.
limb(62,95,108,149,15,209,93,260,28,17,3)
limb(76,174,75,218,122,208,156,256,11,7,5)
limb(82,93,124,142,53,191,124,261,19,13,5)
limb(63,89,40,164,88,209,17,256,24,14,4)
limb(46,111,31,162,20,196,10,256,15,8,5)
limb(52,86,66,33,8,57,14,15,18,7,4)
limb(196,13,112,7,45,43,54,132,10,37,5)
limb(46,88,54,42,99,15,177,13,18,7,6)
limb(70,102,57,154,8,166,35,256,26,12,5)
limb(75,115,50,175,42,206,76,254,21,12,6)

-- Bark curls in tight whorls where old branches broke off.
local function knot(x,y,w,h,lean)
  for j=-h,h do
    for i=-w,w do
      local a,b=i/w,j/h
      local d=sqrt(a*a+b*b)
      if d<=1 then
        local tone=4.6-.9*(a+b)+1.4*cos(13*d)
        if d<.32 then tone=2 end
        c:px(x+i+round(lean*j),y+j,shade(bark,tone))
      end
    end
  end
end
knot(46,125,5,11,-.36)
knot(106,105,4,9,.5)
knot(70,49,3,7,-.75)
knot(55,211,4,7,.16)

-- Lichen encrusts the knees at the high water mark.
for _,p in ipairs({{124,176,7},{136,178,4},{117,169,4},{127,165,3},{145,175,3},
                    {166,174,6},{173,168,3},{202,177,4},{233,174,5},{228,170,3},
                    {267,178,4},{264,174,2},{308,177,3}}) do
  local x,y,r=table.unpack(p)
  for j=-r,r do
    for i=-r,r do
      local dist=sqrt(i*i+j*j)+sin(i*2+j)*.87
      if dist<=r and y+j<=water and c:get(x+i,y+j) then
        local t=3-(i+j)*1.6/r+.47*sin(i+j*3)
        if dist>r-1 then t=t-1 end
        c:px(x+i,y+j,shade({"leather","brass_d","linen_d","linen","linen_l"},t))
      end
    end
  end
end

-- Folded, glossy leaves with a bent midrib.
local function leaf(x,y,dx,dy,w,lit)
  local length=sqrt(dx*dx+dy*dy)
  local ridge={}
  for i=0,round(length*2) do
    local t=i/round(length*2)
    local xx,yy=x+t*dx,y+t*dy-1.3*w*sin(t*3.14)
    local width=w*sin(math.pi*t)^.8
    for p=-round(width*2),round(width*2) do
      local q=p*.5
      local tone=lit+sin(t*3.14)+(q*dx<0 and 1 or -1)+.57*sin(t*24-abs(q)*.65)
      if abs(q)>width-1 then tone=1 end
      c:px(round(xx-q*dy/length),round(yy+q*dx/length),shade(moss,tone))
    end
    ridge[#ridge+1]={round(xx),round(yy)}
  end
  c:path(ridge,shade(moss,lit+2))
end
for _,l in ipairs({
  {16,22,16,-7,7,3},{15,23,-12,-6,5,4},{17,26,34,11,11,2},{16,23,-12,29,8,3},{19,22,32,-10,8,4},
  {59,38,-42,25,10,3},{67,35,-11,32,8,4},{98,21,-40,3,7,3},
  {125,15,-32,23,11,4},{145,17,-20,28,8,3},{172,16,24,18,8,4},
  {188,15,54,24,12,4},{192,15,28,42,10,3},{183,14,47,1,7,3},
  {192,128,26,2,6,3},{192,128,15,-9,4,4},{192,128,-6,-12,4,4},
  {121,110,15,-8,5,3},{121,110,18,6,5,4},
  {34,239,-31,-13,7,3},{34,239,17,-21,6,3},{34,239,-21,-28,8,4},
  {103,227,31,-13,8,4},{103,227,12,-27,6,3},{99,236,36,3,7,3},
  {85,246,14,-24,7,4},{85,246,-19,-10,6,3}
}) do leaf(table.unpack(l)) end

-- Scarlet husks split around a drop of hot amber.
local function pod(x,y,r)
  c:line(x,14,x-2,y,"leather_d")
  c:line(x+1,14,x-1,y,"brass")
  for i=0,3*r do
    local t=i/(3*r)
    local w=round(r*sin(math.pi*t)^.78*(1.17-.38*t))
    local gap=round(r*.42*math.max(0,sin(math.pi*(t-.38)/.58)))
    for k=-w,w do
      local q=k/(w+.01)
      local l=3.7-q*1.6-1.6*t+.6*sin(8*q+3*t)
      local col=shade(seed,l)
      if abs(k)==w or abs(k)==gap then col=seed[1]
      elseif abs(k)<gap then col=shade(gold,5.5-q*3-abs(t-.7)*7)
      elseif abs(k)==gap+1 and t>.4 then col=seed[5] end
      c:px(x+k,y+i,col)
    end
  end
  c:line(x-4,y+5,x-6,y+9,seed[6])
  c:line(x-1,y+2*r,x,y+2*r+2,gold[6])
end
pod(163,34,10)
pod(140,32,11)
pod(190,25,11)
pod(164,16,12)

-- Two chased brass rims, the mounting boss and a coiled hawser.
local function ring(x,y,r,width)
  for j=-r,r do
    for i=-r,r do
      local d=r-sqrt(i*i+j*j)
      if d>=0 and d<width then
        local light=3.3-(i+j)/r+1.3*sin(5*d/width)
        if d<1 or d>=width-1 then light=1
        elseif d<2 then light=5-(i+j)/r end
        c:px(x+i,y+j,shade(gold,light))
      end
    end
  end
end
leaf(82,100,-53,18,17,3)
ring(83,100,13,16)
ring(86,128,20,7)
ring(85,104,8,6)
c:fill(82,102,7,11,gold[1])
c:fill(83,102,5,10,gold[3])
c:fill(84,102,2,9,gold[5])
local function cord(x,y,a,b,d,e,u,v)
  local points=require("arcane.curves").cubic({x,y},{a,b},{d,e},{u,v},120)
  local distance={}
  local travelled=0
  for i,p in ipairs(points) do
    local prev=points[i-1] or p
    travelled=travelled+sqrt((p[1]-prev[1])^2+(p[2]-prev[2])^2)
    for j=-3,3 do
      for k=-3,3 do
        local x1,y1=p[1]+k,p[2]+j
        local ds=k*k+j*j
        local key=y1*332+x1
        if ds<=10 and (distance[key] or 11)>ds then
          distance[key]=ds
          local t=4-.48*(k+j)+sin(travelled*1.35+k*.95-j*.55)
          if ds>=8 then t=1 end
          c:px(x1,y1,shade(rope,t))
        end
      end
    end
  end
end
cord(83,146,69,219,16,183,25,154)
cord(82,147,73,230,106,223,94,144)
cord(91,145,85,198,115,208,99,141)
cord(81,150,79,137,93,136,92,151)
c:outline("outline")
return s
