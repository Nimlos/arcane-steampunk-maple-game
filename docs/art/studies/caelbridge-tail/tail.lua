-- Passenger koi at berth. The fork moves behind the brass collar.
-- Each cel is 160 x 192, placed at (64,88) in the 960 x 306 ferry.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"grape","#9561c8"},{"orchid","#c382e4"},{"rose","#f1a1e2"},
  {"pearl","#ffdbfa"},{"flash","#fffaff"},{"wisp","#c4acfb"},
  {"tide","#6f54ce"},{"mask","#010101"},
  {"fin_air","#efb3ffcb"},{"fin_fold","#a578facf"},{"fin_ray","#8672e1da"},
  {"fin_dawn","#ffc9e6d9"},{"fin_lit","#f8b5f5ee"},
  {"rust","#9e492d"},{"apricot","#f3ac66"},{"gold","#ffbd45"},{"spark","#fff4b1"},
}) do palette[#palette+1]=p end

-- Draw the approved glass in hull coordinates once. Its seams and
-- facets must flex together so their reflected light stays registered.
local blank=px.sprite{w=224,h=280,palette=palette}
local c=blank:cel("glass",1)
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
local function dot(x,y,col) c:px(int(x),int(y),col) end
local function line(x,y,u,v,col) c:line(int(x),int(y),int(u),int(v),col) end
-- Connected cubic spans share their endpoints, including the veins of a fin.
local function curve(path)
  local x,y=path[1],path[2]
  local p={{x,y}}
  for i=3,#path,6 do
    local u,v,j,k,m,n=table.unpack(path,i,i+5)
    local count=math.max(8,abs(x-u)+abs(y-v)+abs(u-j)+abs(v-k)+abs(j-m)+abs(k-n))
    for step=1,count do
      local b=step/count
      local a=1-b
      local X=int(x*a^3+3*u*b*a*a+3*j*a*b*b+m*b^3)
      local Y=int(y*a^3+3*v*b*a*a+3*k*a*b*b+n*b^3)
      if p[#p][1]~=X or p[#p][2]~=Y then p[#p+1]={X,Y} end
    end
    x,y=m,n
  end
  return p
end
local function stroke(points,col,dx,dy)
  if not dx then c:path(points,col) return end
  local shifted={}
  for i,p in ipairs(points) do shifted[i]={p[1]+dx,p[2]+dy} end
  c:path(shifted,col)
end
local function sparkle(x,y,col)
  line(x-2,y,x+2,y,col)
  line(x,y-2,x,y+2,col)
  dot(x,y,"flash")
end
local function fillShape(path,fn)
  local p=curve(path)
  local x0,y0,x1,y1=960,360,0,0
  for _,q in ipairs(p) do
    x0,y0=math.min(q[1],x0),math.min(q[2],y0)
    x1,y1=math.max(q[1],x1),math.max(q[2],y1)
  end
  c:poly(p,"mask")
  c:path(p,"mask",true)
  for y=y0,y1 do
    for x=x0,x1 do
      if c:get(x,y)=="mask" then c:px(x,y,fn(x,y)) end
    end
  end
  return p
end

-- Iridescent cast glass. Thin lead seams bow with the wider brass spars.
local glass={"tide","fin_ray","fin_fold","fin_air","fin_lit","fin_dawn"}
local function fin(path,rays,x0,x1,y0,y1,slant)
  local edge=fillShape(path,function(x,y)
    local u,v=(x-x0)/(x1-x0),(y-y0)/(y1-y0)
    local a=y-slant*(x-x0)+3*sin(x*.046)+3*sin(v*4)
    local b=x+.82*a+1.5*sin(y*.75)
    local i=4.4-3.1*u+.7*sin(.235*a)+.8*cos(.064*b)
    local col=tint(glass,i)
    if a%11<1 and b%31<25 then col=i>3 and "pearl" or "wisp"
    elseif (b+math.floor(a/11)*11)%23<1.1 then col=i>2 and "pearl" or "orchid"
    elseif (x+y*2)%73<3 then col="fin_dawn" end
    if hash(x,y)%301==0 then col="flash" end
    return col
  end)
  stroke(edge,"rust",0,1)
  stroke(edge,"gold")
  stroke(edge,"pearl",0,-1)
  for i,ray in ipairs(rays) do
    local p=curve(ray)
    stroke(p,"grape",0,1)
    stroke(p,i%2==0 and "apricot" or "rose")
    stroke(p,i%2==0 and "spark" or "pearl",0,-1)
  end
end
-- Both lobes belong to the same fork, attached behind the collar.
fin({209,163,187,154,176,91,76,112,117,117,104,161,144,176,
  171,186,164,195,139,205,109,217,111,250,76,252,
  161,274,180,215,211,211,219,201,218,181,209,163},{
  {93,111,157,113,166,164,207,173},{138,113,171,122,181,160,209,169},
  {103,124,145,124,169,150,185,164},{116,149,154,147,178,177,207,178},
  {139,173,172,166,191,177,207,182},{161,189,175,187,191,184,208,186},
  {136,207,162,210,182,193,207,190},{95,248,144,246,171,197,208,194},
  {109,234,138,238,167,213,181,204},{133,254,166,240,185,205,209,200},
  {167,242,182,227,191,210,209,205}
},77,212,109,256,.05)
sparkle(123,135,"pearl")
sparkle(159,221,"pearl")

-- The root leads the tips. Only the free ends of the fork move
-- independently, with the lower lobe following the upper one.
local s=px.sprite{w=160,h=192,frames=48,palette=palette}
for f=0,47 do
  local tail=s:cel("fork",f+1)
  local phase=2*pi*f/48
  for x=64,223 do
    local reach=math.max(0,196-x)/120
    local split=math.max(0,148-x)/72
    local travel=.45*(1-reach)
    local function lift(lead)
      local t=phase+(travel+lead*split)*(1-cos(phase))
      return int(-9*reach^1.25*sin(t))
    end
    local upper,lower=lift(.17),lift(-.22)
    for y=88,279 do
      local color=c:get(x,y)
      if color then
        local dy=y<190 and upper or lower
        tail:px(x-64,y-88+dy,color)
      end
    end
  end
  s:duration(f+1,100)
end
s:tag("Fork",1,48)
return s
