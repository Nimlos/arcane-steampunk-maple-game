-- Flood Line, overflow bell. Scene offset (52,4).
local s = px.sprite{w=200,h=126,palette=require("palette")}
local c = s:cel("horn",1)
local sin,cos,floor,sqrt = math.sin,math.cos,math.floor,math.sqrt
local metal = {"outline","leather_d","leather","brass_d","brass","brass_l","linen_l"}
local function brass(x,y,t)
  c:px(x,y,metal[math.max(1,math.min(7,floor(t+.5)))])
end

-- Broken sunlight and flaking copper on the expanding sheets.
local function skin(x,y,v)
  local ripple = sin(x*.24+y*.19)+.6*cos(.67*x-.42*y)+.4*sin(y*.93+x*.81)
  local wear = cos(x*.39+y*.12)+sin(.23*x+.33*y)+.55*ripple+.38*cos(x*1.3-y*.74)
  local z = v+.02*ripple
  local t = z<-.92 and 6 or z<-.79 and 5 or z<-.68 and 6
      or z<-.58 and 7 or z<-.43 and 6 or z<-.18 and 5
      or z<-.07 and 4 or z<.29 and 2 or z<.54 and 3
      or z<.73 and 4 or z<.81 and 5 or z<.91 and 3 or 2
  if wear>.92 and z>-.87 and z<.4 then
    c:px(x,y,z<-.46 and (wear>1.85 and "iron_l" or "iron")
      or z<.13 and wear>1.3 and "rune_d" or "iron_d")
  else
    brass(x,y,t+.32*ripple)
  end
end

-- The feed and brace tuck under the neck. Each band bows to the left.
for x=1,151 do
  local flare = math.max(0,x-65)
  local r = 22+.00535*flare^2+2*math.max(0,1-x/56)
  local mid = 65-x*.025
  for y=1,124 do
    local v = (y-mid)/r
    if math.abs(v)<=1 and x>=1+floor(10*v*v) then
      if math.abs(v)>1-1/r or x<2+floor(10*v*v) then
        brass(x,y,1)
      else
        skin(x,y,v)
      end
    end
  end
end
local function band(x,mid,r,curve,width)
  for y=mid-r,mid+r do
    local v=(y-mid)/r
    local a=x+floor(curve*(1-sqrt(1-v*v))+.5)
    local shine = v<-.91 and 6 or v<-.73 and 5 or v<-.51 and 6
        or v<-.31 and 5 or v<.06 and 4 or v<.58 and 2 or v<.77 and 4 or 3
    for i=-1,width+3 do
      local t = i<0 and 1 or i==0 and 3 or i==1 and shine+2
            or i==2 and shine+1 or i==width-1 and shine+1
            or i==width and 2 or i==width+1 and 1
            or i>width and 2 or shine
      brass(a+i,y,math.abs(v)==1 and 1 or t)
    end
  end
end
band(4,64,31,17,12)
band(25,64,27,13,7)
band(53,64,23,11,3)
band(75,63,25,10,3)
band(94,63,31,17,5)

-- Ten pressed flutes curl over a heavy, double-bevelled rim.
for y=1,124 do
  for x=110,198 do
    local v = (y-62.5)/64.2
    local u = (x-156+v*v*3)/42.45
    local a = math.atan(v,u)
    local fold = math.abs(cos(5*a+.18*v+.065*sin(a*3)))
    local radius = sqrt(u*u+v*v)
    local d = (1-.085*(1-fold)^1.4-radius)*48
    if d>=0 then
      local light = -.57*cos(a)-.82*sin(a)
      local t
      if d<1 or y==1 or y==124 then t=1
      elseif d<2 then t=4+3*light
      elseif d<3 then t=6+light
      elseif d<5 then t=4.5+fold+light+.32*sin(26*a)
      elseif d<6 then t=5.8-light+.5*fold
      elseif d<7 then t=3.5-light*2
      else
        local dx,dy=(x-132)/61,(y-63)/52
        local depth=sqrt(dx*dx+dy*dy)
        local phi=math.atan(dy,dx)
        local facet = .39*cos(14*phi+2*depth)+.29*sin(37*phi+depth*4)
        t=.74+depth^1.65*3.34+dy*1.16+facet*depth+.18*cos(22*depth+9*phi)
        if fold<.16 and depth>.47 then t=t-.95 end
        if d<12 and v>0 then t=t+1.35 end
      end
      brass(x,y,t)
    end
  end
end
return s
