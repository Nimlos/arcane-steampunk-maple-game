-- Tide Glass. Looking through the cross-section of a brass-jointed walkway
-- into sunlit water, red sea fans and fluted giant clams. 640 x 112 repeat.
local pal = {table.unpack((require("palette")))}
local function ramp(prefix, hex)
  local colors = {}
  for h in hex:gmatch("%x+") do
    local name=prefix..(#colors+1)
    pal[#pal+1]={name,"#"..h}
    colors[#colors+1]=name
  end
  return colors
end
local sea=ramp("sea","152640 163950 174b5f 1e5c70 217484 288e95 3aa89e 5cc3ac 88dabb b6ebc6 e4f7d4 fffddc")
local fan=ramp("fan","39253f 652940 963341 c8433c ef603b ff8450 ffb87a ffe2a2")
local plum=ramp("plum","211e39 3b2c52 594074 78599a 9b77bb b48ccd cfa5da e8bedf fadbdc ffeeda")
local gold=ramp("foil","382431 76412f af6334 e59a48 ffd277 ffeab2 ffffea")
local s=px.sprite{w=640,h=112,palette=pal}
local c=s:layer("terrain")
local sin,cos,abs,pi=math.sin,math.cos,math.abs,math.pi
local function int(t) return math.floor(t+.5) end
local function pick(r,t) return r[math.max(1,math.min(#r,int(t)))] end
local seed=121
local function rand()
  seed=(seed*48271)%2147483647
  return seed/2147483647
end
local function dot(x,y,color) c:px(int(x)%640,int(y),color) end

-- Two lattices of light bent by surface ripples. Use whole cycles across a tile.
local function glimmer(x,y)
  local u=x*pi/320
  return abs(sin(u*9+.13*y+.7*sin(u*13-.3*y))+.65*cos(u*16-.31*y+sin(u*5+y*.28)))
end
for y=0,111 do
  for x=0,639 do
    local u=(x-.47*y)*pi/320
    local a=sin(u*8)+.53*cos(u*17)+.25*sin(u*39)
    local light=10.5-y*.092+.73*a+sin(y*.17+u*5)*.24
    local glow=glimmer(x,y)
    if glow<.28 then light=light+math.max(0,2.5-y*.049) end
    if glow<.115 then light=light+math.max(0,5-y*.11) end
    dot(x,y,pick(sea,light))
  end
end

-- Tapered sea fan stems. Each fork carries a smaller side spray and pale buds.
local function twig(x,y,angle,len,r,n,shade)
  local bend=(rand()-.5)*.65
  local a,b=x,y
  for i=1,3 do
    local t=angle+bend*i/3
    local u,v=a+sin(t)*len/3,b-cos(t)*len/3
    local w=math.max(1,int(r*(1-.12*i)))
    for k=0,int(len) do
      local xx=a+(u-a)*k/int(len)
      local yy=b+(v-b)*k/int(len)
      for j=-w,w do
        for l=-w,w do
          if l*l+j*j<=w*w then
            local light=5.1-(l+j)*1.6/w-yy*.023+shade
            if l*l+j*j==w*w then light=light-1.1 end
            dot(xx+l,yy+j,pick(fan,light))
          end
        end
      end
    end
    if i==2 and n>=2 then
      local dir=rand()<.5 and -1 or 1
      twig(u,v,t+dir*(.66+.4*rand()),len*.54,r*.52,n-2,shade+.38)
    end
    a,b=u,v
  end
  if n>0 then
    for _,dir in ipairs({1,-1}) do
      twig(a,b,angle+bend*.55+dir*(.29+rand()*.32),len*(.57+rand()*.2),r*.69,n-1,shade+.32)
    end
  else
    dot(a,b,pick(fan,6+shade))
    dot(a-1,b-1,pick(fan,7+shade))
  end
end
local function spray(x,y,dir,shade)
  twig(x,y,dir*.14,25,6,4,shade)
  twig(x,y-10,dir*.71,29,4,4,shade+.3)
  twig(x,y-4,dir*1.13,36,4,4,shade+.5)
  twig(x,y-4,dir*1.48,30,4,4,shade-.4)
end
twig(194,94,-.04,28,5,3,-.25)
twig(446,89,-.04,28,5,3,-.3)
spray(213,82,1,.25)
spray(424,81,-1,.52)
twig(4,98,.1,33,6,4,0)

-- The free edge undulates across the mantle. Growth ridges run from the
-- scallops back down to the hinge and darken in the shadow of the lip.
local function shell(cx,w,dir,phase)
  local edge={}
  for x=cx-w,cx+w do
    local u=dir*(x-cx)/w
    local crown=math.sqrt(1-u*u)
    local wave=phase+u*10.4+sin(u*4)*.43
    local lip=int(39+11*u+9*u*u-crown*(7*cos(wave)+5*cos(3*u)))
    edge[x]={lip,wave}
    local top=int(lip-(24-4*cos(wave)+4*sin(u*5))*crown)
    local base=int(lip+(61-8*cos(wave)-14*u)*crown)
    for y=top,base do
      local d=y-lip
      local ink
      if d<0 then
        local t=d/(lip-top)
        local f=wave+t*(1.3*sin(4*u)+.7)
        local l=6.9+1.5*cos(f-.85*dir)+.8*sin(t*4)+.48*sin(f*4)+.29*sin(f*9)-dir*u*.8
        local ray=glimmer(x,y)
        if ray<.143 and sin(x*.071+y*.06)>-.3 then l=l+3.1 end
        ink=pick(plum,l)
        if ray<.095 and sin(x*.071+y*.06)>.15 then ink=gold[6] end
        if y==top then ink=plum[3]
        elseif y==top+1 then ink=plum[9] end
      else
        local t=d/math.max(1,base-lip)
        local f=wave+(t+.26*t*t)*(9*u+4.4)
        local l=4.5+1.66*cos(f-dir*.75)+.48*sin(f*4)+.45*sin(f*8)
        l=l+.3*sin(t*39+cos(f))+1.2*sin(5*t)-t*.96
        if d<6 then l=l-2.4+d*.25 end
        ink=pick(plum,l)
        if y==base then ink=plum[1] end
      end
      dot(x,y,ink)
    end
  end
  for x=cx-w,cx+w do
    local lip,wave=table.unpack(edge[x])
    for j,k in ipairs({6,7,5,2}) do
      dot(x,lip+j-3,pick(gold,k+.6*sin(wave*2)+.55*cos(wave*5)))
    end
  end
end
shell(113,102,1,.7)
shell(536,94,-1,2.4)

-- Reef rubble and low sprays close the bottom edge.
for row=0,2 do
  for i=0,55 do
    local x=rand()*640
    local y=int(91+row*11+rand()*12-10*cos(x*pi/80))
    local w,h=int(7+rand()*18),int(7+rand()*13)
    for j=-h,h do
      for k=-w,w do
        local q=k/w
        local z=j/h+.07*sin(k*.62)
        if q*q+z*z<1 then
          local t=2.4-q-2*z-row+.25*sin(k*.5+j*.21)
          if (q+.1)^2+(z+.2)^2>1 then t=1 end
          dot(x+k,y+j,pick(i%4==0 and plum or sea,t))
        end
      end
    end
  end
end
for _,p in ipairs({{4,103,.38,23},{16,102,1,18},{632,103,-.42,19},{163,112,.32,17},{464,106,-.7,14}}) do
  twig(p[1],p[2],p[3],p[4],5,3,-1)
end

-- Glass deck, brass rails and panel clamps.
for y,k in ipairs({gold[6],gold[3],sea[12],sea[10],sea[8],sea[6],gold[5],gold[2],sea[3]}) do
  c:fill(0,y-1,640,1,k)
end
for x=0,639 do
  local g=(x+sin(x*pi/40)*8)%64
  if g<17 then
    for y=2,5 do dot(x-y*2,y,g<4 and sea[12] or sea[11-y//3]) end
  end
  if sin(13*pi*x/320)+cos(27*pi*x/320)>.55 then dot(x,6,gold[6]) end
end
for x=30,639,80 do
  for y=0,6 do
    for j,k in ipairs({2,5,7,3,2}) do dot(x+j-3+(6-y)//2,y,gold[k]) end
  end
  c:circle(x,6,3,gold[1],true)
  c:circle(x,6,2,gold[4],true)
  c:line(x-1,5,x,5,gold[7])
  dot(x+1,7,gold[2])
end
return s
