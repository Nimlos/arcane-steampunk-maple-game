-- Lagoon Eye, 477 x 176. White reef enclosing an undisturbed blue hole.
local palette = {table.unpack((require("palette")))}
local function ramp(name, codes)
  local r={}
  for hex in codes:gmatch("%x+") do
    r[#r+1]=name..(#r+1)
    palette[#palette+1]={r[#r],"#"..hex}
  end
  return r
end
local shell=ramp("reef","5185a6 679bb7 88b2ca a9c9d9 c6d7dc dddfdb f1eadb fff3d8 fffdf1")
local sea=ramp("lagoon","103580 064597 0759a7 036fb7 028aca 05a5cc 11bcd1 29cdd2 52dacf 87e4d7 b4f3df edffed")
local green=ramp("frond","27697a 397f76 56956e 81b36b bbd27c")
local rose=ramp("fan","aa5477 df6582 ff8b8b ffc4ae")
local s=px.sprite{w=477,h=176,palette=palette}
local c=s:layer("Reef and pool")
local sin,cos,abs,min,max=math.sin,math.cos,math.abs,math.min,math.max
local function int(n) return math.floor(n+.5) end
local function tint(r,i) return r[min(#r,max(1,int(i)))] end

-- Each pleat has two shoulders and a projecting lip. Its ribs curve
-- toward a narrower foot, with blue reflected light beneath the folds.
local function pleat(x,y,w,h,foot,lean,phase,light)
  local last={}
  for row=0,h do
    local v=row/h
    local width=w*(1-.54*v+.06*sin(v*7))
    local cx=x+(foot-x)*v+lean*sin(v*3.14)
    for i=int(cx-width),int(cx+width) do
      local u=(i-cx)/width
      local roll=(.5-.5*cos(u*3.14))*(w*.42)
      local rib=u*16+phase+sin(u*6+phase)*1.5+sin(v*8+phase)*.7
      local tooth=.65*sin(rib*2)+1.4*cos(rib)
      local drop=(roll+tooth+max(0,abs(u)-.79)^2*165)*(1-v)
      local yy=y+row+int(drop)
      local fold=sin(u*3.7+.3)
      local value=light-1.6*v-1.6*fold+.46*cos(rib)+.54*sin(2*rib)+.24*sin(v*25+rib)
      local rim=2+2*(1-u)+2*sin(u*4+phase)
      if row<rim+1 or (u<-.53 and row<rim+5+6*cos(rib)) then
        value=8.65+.55*cos(rib)-.4*u
      elseif row<rim+2 and u>.1 then value=value-1.25
      elseif u<-.84 and v<.72 then value=value+1.6
      elseif u>.91 then value=value-.7 end
      if i>=2 and i<=474 then
        for k=(last[i] or (yy-1))+1,yy do c:px(i,k,tint(shell,value)) end
        last[i]=yy
      end
    end
  end
end
for _,p in ipairs({
  {98,31,43,76,164,-6,5,5.5},{184,23,39,81,211,-9,4,5.4},
  {287,24,48,79,247,11,1,6},{369,25,41,79,322,7,5,5.8},
  {62,54,32,55,104,-4,2,6},{143,40,30,69,186,-7,4,5},
  {237,9,47,94,236,10,3,5.5},{310,14,30,93,270,19,2,6.7},
  {436,5,38,102,375,12,1,6.1},{354,36,32,68,308,10,4,5.8},
  {97,44,28,65,136,-4,4,5.8},{42,65,28,49,80,-6,3,6.9},
  {441,53,30,59,414,1,6,6.8},{23,79,20,34,41,-2,7,6.5}
}) do pleat(table.unpack(p)) end

-- Little gardens on shelves at the base of the great fan.
local function garden(x,y,w,h,bloom)
  for i=1,w do
    local xx=x+int(sin(i*47)*w*.76)
    local yy=y-int(h*(.5+.24*sin(i*12)+.24*cos(i*7))*(1-abs(x-xx)/w))
    c:ellipse(xx,yy,4,3,green[1],true)
    c:line(xx,yy,xx,y,green[1])
    c:ellipse(xx-1,yy-1,3,2,tint(green,2.7+sin(i)),true)
    c:line(xx-3,yy-2,xx-2,yy-3,green[5])
  end
  if bloom then
    local a,b=x+int(w*.24),y-6
    for i=-4,4 do
      local ex,ey=a+i*2,b-15+int(abs(i)*2+2*sin(6+i*2))
      c:line(a,b,ex,ey,rose[1])
      for j=0,2 do
        local xx,yy=ex+(j%2)*3-2,ey+j*3
        c:line(ex,yy+2,xx,yy,rose[2])
        c:ellipse(xx,yy,1,2,rose[3],true)
        c:px(xx,yy-2,rose[4])
      end
    end
  end
  for i=-w,w do
    local xx=x+i
    local top=y+int(.22*abs(i)+sin(i*.18)*1.6+cos(i*.54)*.6)
    for j=0,13 do
      local t=5.1-1.5*sin(i*.36+j*.14)-.8*sin(i*1.14)-.09*j
      if j<=1 then t=8.5+sin(i*.31) end
      c:px(xx-int(j*.4),top+j,tint(shell,t))
    end
  end
end
garden(115,81,34,17,true)
garden(283,85,38,12,false)
garden(322,79,24,16,true)
garden(400,91,36,18,false)
garden(62,94,26,13,false)
garden(437,76,23,15,true)

-- Keep the dark oval smooth. Only the shallows catch refracted sunlight.
local function wave(x,y)
  return sin(x*.14+y*.7)+.62*cos(y*2.7-x*.056)+.38*sin(x*.32-y*1.65)
end
for y=92,174 do
  for x=2,474 do
    local water=wave(x,y)
    local dx=abs(x-238)
    local coast=93+12*(dx/236)^2+sin(x*.042)+.45*water
    local rim=174-13*(dx/236)^3-abs(5*water)-4*(y%2)
    if y>=coast and y<=rim and dx<228+5*water then
      local d=math.sqrt((dx/137)^2+((y-124)/24)^2)
      local level
      if d<1+.018*water then
        level=1+3.8*d^2-.5*dx/137+.21*water*d+.14*sin(y)
        if y<113 and d>.8 and water>1.3 then level=level+1.4 end
      else
        level=6.9+min(2,(d-1)*2)+.42*water+.24*sin(x*.044+y*.26)
        if y<113 then
          level=level+(.6*cos(x*.21+water*.23)+sin(x*.065)+.38*cos(x*.43))*(113-y)/13
        end
        if y>=112 then
          local u=x+sin(y*.43+x*.2)*2.1+water*.73
          local v=y*2.7+sin(x*.15+y*.3)*3.1
          local net=sin(u*.22)+sin(v*.25)+.49*cos(u*.14-v*.17)
          if abs(net)<.28 then level=level+1.25 end
          if abs(net)<.13 and y>137 then level=level+.8 end
        end
        if y<coast+1.5 then level=10.6+water
        elseif y<coast+5+water then level=level-1.6 end
      end
      c:px(x,y,tint(sea,level))
    end
  end
end
return s
