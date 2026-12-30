-- Fern Pools, 138 × 76. A shaded, forked bough seen side-on under a ledge.
-- The two tips seat at (5,4) and (55,3). Hide the heel in the tree to the right.
local palette={table.unpack((require("palette")))}
local function ramp(name,colours)
  for i,rgb in ipairs(colours) do palette[#palette+1]={name..i,"#"..rgb} end
end
ramp("bark",{"191831","28213d","352c49","4b3b51","65505a","8c655d","b58463","e8aa64","ffdb80"})
ramp("lichen",{"253233","394224","576520","939523","c2c728","f1ec46"})
local w,h=138,76
local s=px.sprite{w=w,h=h,palette=palette}
local c=s:cel("structures",1)
local floor,sin,sqrt=math.floor,math.sin,math.sqrt
local function hash(x,y)
  local v=(x*0x38deed13+y*0x65fe5671+0x798bb09a)&0xffffffff
  v=((v~(v>>16))*0x5bd1e995)&0xffffffff
  return ((v~(v>>14))%173)/173
end

-- Sweep radius controls as in fern-pools/arch. The nearest centre gives
-- each pixel a position along the grain and a signed depth across it.
local function sweep(a,b,c,d,t)
  return b+t*.5*((c-a)+t*((2*a-5*b+4*c-d)+t*(3*(b-c)+d-a)))
end
local function limb(points,brightness,moss)
  local field={}
  local u=0
  for i=1,#points-1 do
    local a,b,d,e=points[math.max(i-1,1)],points[i],points[i+1],points[math.min(#points,i+2)]
    local length=sqrt((b[1]-d[1])^2+(b[2]-d[2])^2)
    local steps=math.ceil(length*2)
    for j=0,steps do
      local function p(axis,t) return sweep(a[axis],b[axis],d[axis],e[axis],t) end
      local t=j/steps
      local x,y,r=p(1,t),p(2,t),p(3,t)
      local vx,vy=p(1,t+.002)-x,p(2,t+.002)-y
      for yy=math.ceil(y-r-1),floor(y+r+1) do
        for xx=math.ceil(x-r-1),floor(x+r+1) do
          local dx,dy=xx-x,yy-y
          local dst=(dx*dx+dy*dy)/(r*r)
          local key=yy*w+xx
          local old=field[key]
          if dst<1+2/r+1/(r*r) and (not old or old[1]>dst) then
            field[key]={dst,dx/r,dy/r,u+t*length,r,(vx*dy-vy*dx>=0 and 1 or -1)}
          end
        end
      end
    end
    u=u+length
  end
  for key,f in pairs(field) do
    local x,y=key%w,key//w
    local rr,dx,dy,l,r,side=table.unpack(f)
    local v=sqrt(rr)
    local n,islands=hash(x,y),hash(x//3,y//3)
    local edge=r*(1-v)+.55*(islands-.4)+.35*(n-.5)
    if edge>-.28 then
      local light=-dx*.66-dy*.74
      local grain=v*side*(.72*r+1.6)+.63*sin(l*.118+v*3)+1.2*sin(l*.057)+.21*sin(l*.39)
      local ridges=sin(grain*1.35)+.55*sin(grain*2.7+.23*sin(l*.2))
      local chips=sin(2.15*grain+l*.07)+.65*islands+n*.5
      local tone=3.45+light*2+brightness+1.1*ridges+1.25*(n-.55)+.65*(islands-.5)
      if chips<-.28 then tone=tone-1.6 end
      if chips>1.3 and ridges>.8 then tone=tone+1.8 end
      if edge<.65 then tone=1 end
      if edge>.5 and edge<1.6 and light>.45 then tone=5+2*light+n*1.6 end
      local name="bark"..math.max(1,math.min(9,floor(tone+.5)))
      if moss and dy<-.25 and edge<1.45*sin(l*.22)+.85*sin(l*.65)+2.4*islands then
        local m=2.6-.6*edge+2*islands+2.6*(n-.3)+light+sin(l*.3)
        name="lichen"..math.min(6,math.max(1,floor(m)))
      end
      c:px(x,y,name)
    end
  end
end

-- The slender rear fork curls around an old spur.
limb({{55,3,1.9},{62,7,2.4},{63,14,2.9},{57,21,3.8},{61,29,4.7},
      {76,35,5.4},{91,44,4}},-.1,true)
limb({{60,25,2.9},{56,18,2.1},{51,17,1.6},{49,20,1.5},{51,22,1}},-.4)
-- Bend the weight back toward the trunk at the knot.
limb({{5,4,2.4},{14,9,3.4},{25,18,4},{44,24,5.1},{63,34,6.6},
      {83,38,7.3},{94,43,9},{109,57,6.6},{129,65,7.4}},-.2,true)
limb({{25,18,1},{44,27,2.2},{60,36,3.6},{77,38,3.1},{89,42,3.6},
      {104,55,3.6},{118,63,3.1},{130,67,1.2}},-.3)
limb({{76,36,1},{86,41,2},{93,43,3.3},{97,40,2.6},{95,37,2},{92,38,1}},.5)

-- Short broken slivers of exposed wood along the curves.
local cubic=require("arcane.curves").cubic
local function scar(a,b,d,e)
  for _,p in ipairs(cubic(a,b,d,e)) do
    local x,y=p[1],p[2]
    local n=hash(x,y)
    if n>.1 then c:px(x,y+1,"bark2") end
    if n>.28 then c:px(x,y,n>.85 and "bark9" or "bark7") end
  end
end
scar({19,12},{26,20},{36,17},{44,23})
scar({57,22},{58,31},{69,32},{74,32})
scar({48,28},{57,34},{62,37},{67,36})
scar({72,37},{82,36},{88,44},{94,43})
scar({98,44},{106,48},{107,56},{118,58})
scar({105,57},{110,61},{115,62},{120,64})
return s
