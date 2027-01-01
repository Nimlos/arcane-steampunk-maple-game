-- Two sea posts, a cast shell bracket and the remnant of a hawser.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"pitch","#352633"},{"char","#49383c"},{"storm","#635053"},
  {"grain","#84665b"},{"ash","#a68a72"},{"salt","#cfad83"},
  {"clay","#702e33"},{"rust","#9e3930"},{"lead","#cc4b31"},
  {"paint","#ef7945"},{"chip","#ffa663"},
  {"blackened","#492a2b"},{"cast","#763f29"},{"umber","#9c5e33"},
  {"bronze","#c48340"},{"rim","#efa954"},{"straw","#ffd284"},
  {"flare","#ffefac"},{"sun","#fff7d4"},
  {"reef","#284147"},{"green","#356361"},{"patina","#558377"},
  {"bloom","#89a782"},{"foam","#c6d5aa"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=540,h=226,palette=palette}
local c=s:layer("Moorings")
local sin,cos,abs,sqrt=math.sin, math.cos, math.abs, math.sqrt
local function round(v) return math.floor(v+.5) end
local function shade(r,t)
  return r[math.min(#r,math.max(1,round(t)))]
end
local wood={"pitch","char","storm","grain","ash","salt","linen_l","sun"}
local red={"blackened","clay","rust","lead","paint","chip","straw","flare"}
local brass={"blackened","cast","umber","bronze","rim","straw","flare","sun"}
local oxide={"pitch","reef","green","patina","bloom","foam","flare"}
local function corrosion(x,y)
  return sin(x*.42+sin(y*.35))+sin(y*.71+x*.6)+.56*cos(x*2-y*1.1)
end

-- Grain, deep splits and flaking paint follow the lean of each timber.
local function post(x0,top,lean,w,band,gap)
  for y=top,225 do
    local mid=round(x0-(y-top)*lean)
    for k=-w,w do
      local x=mid+k
      local u=k/w
      local grain=k+.5*sin(.093*y+k*.24)+.85*sin(y*.041+k*.56)
      local knot=sin(grain*.46)+.45*sin(grain*1.7)
      local edge=top+round(7*u^4+1.8*abs(knot)+sin(k*2))
      if y>=edge then
        local crack=(grain+.6*sin(y*.088))%12
        local wear=sin(grain*3)+cos(y*.32+k*.08)+sin(.057*y+k*.7)
        local tide=(y-band-k*lean-5*u^2+round(wear))%gap
        local coat=tide<gap*.43 and wear<2.5
        local light=4.8-2*u+.74*knot+.35*wear
        if crack<1.1 then light=1+.44*knot
        elseif crack<2 then light=light+1.3
        elseif wear<-1.8 then light=light-.7 end
        if y<=edge+1 or k==1-w then light=7.8
        elseif y<=edge+3 then light=light+1 end
        if y>194 then light=light-(y-194)/25 end
        local ink=shade(coat and red or wood,light)
        if abs(k)==w or y==edge then ink="outline" end
        c:px(x,y,ink)
      end
    end
  end
end
post(42,14,.11,15,62,43)
post(496,2,.315,34,32,63)

-- Round rope with a dark trough between diagonal ridges.
local function rope(a,b,d,e,r)
  local steps=round((abs(a[1]-e[1])+abs(a[2]-e[2])+60)*2)
  local function at(t,i)
    return (1-t)^3*a[i]+3*t*(1-t)^2*b[i]+3*t^2*(1-t)*d[i]+t^3*e[i]
  end
  for i=0,steps do
    local t=i/steps
    local x,y=at(t,1),at(t,2)
    local dx,dy=at(t+.001,1)-x,at(t+.001,2)-y
    local len=sqrt(dx*dx+dy*dy)
    for j=-2*r,2*r do
      local k=j/2
      local twist=(i/3+k*.8)%6
      local v=5.1-2*k/r-k*k/(r*r)
      if twist<1.1 then v=v-2.7 elseif twist<2 then v=v+1 end
      c:px(round(x-k*dy/len),round(y+k*dx/len),abs(k)==r and "pitch" or shade(brass,v))
    end
  end
end
rope({52,36},{151,117},{246,111},{349,31},4)
for y=33,43,10 do
  rope({21,y+6},{25,y-6},{48,y-6},{57,y+4},4)
end
rope({46,29},{54,31},{54,37},{53,49},3)

-- Tilted eye. Shade the round section separately from its raised lip.
for y=10,180 do
  for x=296,458 do
    local v=y-95
    local u=(x-377+v*.19)*1.12
    local radius=sqrt(u*u+v*v)
    local t=radius-71
    if abs(t)<=10 then
      local a=math.atan(v,u)
      local light=-(u+v*1.14)/108
      local wear=corrosion(x,y)
      local n=3.55+.67*light+t*.31*light+.44*wear
      if abs(t)>8.5 then n=1.5+light*t*.18
      elseif abs(t)>7 then n=n+1.2
      elseif abs(t)<1.5 then n=n+1.85+1.2*light
      elseif abs(t)<2.6 then n=n-.9 end
      local tarnish=sin(9*a+.4*t)+sin(17*a-.25*t)+wear*.73>.92
      local seam=(a+.1)%(math.pi/6)
      if seam<.016 then n=n-1.6 elseif seam<.031 then n=n+1.35 end
      c:px(x,y,abs(t)>8.95 and "outline" or shade(tarnish and oxide or brass,n))
    end
  end
end

-- Cast shell on a backing plate. Each scallop crests over a fluted rib.
for y=9,102 do
  for x=414,496 do
    local u,v=x-457+(y-60)*.28,60-y
    local radius=sqrt(u*u+v*v)
    local a=math.atan(u,v)
    local lobe=math.cos(a*18)
    local rim=40-11*a*a+1.6*lobe-radius
    if abs(a)<1.22 and rim>=0 then
      local light=3.55+1.3*cos(a*18+.98)-a*.72+.3*corrosion(x,y)
      if rim<1 or abs(a)>1.18 then light=0
      elseif rim<2.2 then light=7.1-a
      elseif rim<3.4 then light=2.2 end
      local tarnish=rim>4 and sin(a*8+radius*.17)+corrosion(x,y)*.42>1
      c:px(x,y,light==0 and "outline" or shade(tarnish and oxide or brass,light))
    elseif v<=2 and v>=-37 and abs(u)<7+v*.08 then
      c:px(x,y,shade(brass,(abs(u)>5.5+v*.08) and 1 or 3-u*.47))
    end
  end
end
-- Raised hinge strap and nested bosses.
for x=416,466 do
  for y=48,101 do
    local u=x-443+(y-73)*.21
    local v=y-73+u*.36-.013*u*u
    local dist=math.min(19-abs(u),9-abs(v))
    if dist>=0 then
      local n=3.7+.36*corrosion(x,y)+1.55*cos((u+6)*.32)-v*.11
      if dist<1 then n=0
      elseif dist<2.2 then n=6.9-.11*v
      elseif dist<3.4 then n=2.3 end
      local verdigris=dist>4 and sin(.52*u)+corrosion(x,y)*.5>1
      c:px(x,y,n==0 and "outline" or shade(verdigris and oxide or brass,n))
    end
  end
end
local function boss(x,y,r)
  for j=-r,r do
    for i=-r,r do
      local d=sqrt(i*i+j*j)
      if d<=r then
        local n=4.2-4*(i+j)/r
        if d>r-1 then n=0
        elseif d>r-2 then n=n+1
        elseif d>r*.53 then n=n-2.7 end
        c:px(x+i,y+j,n==0 and "outline" or shade(brass,n))
      end
    end
  end
end
boss(457,58,4)
boss(438,47,4)
boss(484,46,4)
boss(449,93,6)
boss(423,82,5)
boss(455,70,10)

-- A frayed, windblown tail. Shadow first, then a short upturned light.
local curve=require("arcane.curves")
for _,p in ipairs({
  {{191,155},{235,133},{257,164},{315,148}},
  {{220,167},{250,161},{264,132},{309,146}},
  {{239,180},{274,149},{281,163},{309,146}},
  {{258,177},{278,153},{287,173},{311,148}}
}) do
  local points=curve.cubic(table.unpack(p))
  for _,ink in ipairs({"flare","rim","cast"}) do
    c:path(points,ink,false)
    for _,q in ipairs(points) do q[2]=q[2]+1 end
  end
end
rope({251,145},{274,140},{290,159},{322,146},3)
rope({270,166},{283,151},{302,156},{320,146},3)
rope({306,153},{315,148},{316,135},{331,134},4)
rope({310,154},{324,156},{331,137},{341,137},4)
rope({321,156},{334,154},{341,136},{348,145},3)
return s
