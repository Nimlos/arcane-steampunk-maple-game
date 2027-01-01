-- Split Lagoon, 588 × 245. The two shell drums tension the upper rope.
local palette = {table.unpack((require("palette")))}
local function ramp(name,colours)
  local shades={}
  for hex in colours:gmatch("%x+") do
    local key=name..(#shades+1)
    shades[#shades+1]=key
    palette[#palette+1]={key,"#"..hex}
  end
  return shades
end
local sun=ramp("reef","604055 805066 96574c b26b46 cd884d e69f53 f6b960 ffcf7b ffe297 fff0b5 fff9da")
local moon=ramp("grotto","282345 32315c 414375 53518a 69619c 8274ad a18bc4 bfa3d5 dbb7da f4d4d7 ffe7cc")
local fan=ramp("fan","69294e 9a315d cc3d63 e95172 ff7384 ff9a94 ffd9ac")
local metal=ramp("wheel","372336 593338 834631 af632e d38938 f7ae45 ffd471 fff1ac fffbe1")
local cup=ramp("cup","553455 794465 a45c6f c97970 e2896d f8a169 ffc17b ffd99e fff2cc")
local s=px.sprite{w=588,h=245,palette=palette}
local c=s:layer("towers and span")
local floor,abs,min,max,sqrt,sin,cos=math.floor,math.abs,math.min,math.max,math.sqrt,math.sin,math.cos
local function round(x) return floor(x+.5) end
local function colour(r,v) return r[max(1,min(#r,round(v)))] end
local function dot(x,y,r,v) c:px(round(x),round(y),colour(r,v)) end

-- Each shelf is cut by a sea arch. Tiny hollows in the upper lip have
-- closed backs, while the tall flutes open clear through the limestone.
local function cliff(side,r,pores)
  local function at(u) return side==1 and u or 587-u end
  local h=side==1 and 61 or 74
  local function relief(x,y)
    local function oval(cx,cy,a,b,k)
      return (1-sqrt(((x-cx+(y-cy)*(k or 0))/a)^2+((y-cy)/b)^2))*min(a,b)
    end
    local d=max(oval(81,119,57,104,.09),oval(87,212,78,27,-.28),
      oval(63,189,42,51),oval(122,h+21,73,21,.63),
      oval(116,h+46,41,49,.55),oval(172,h+23,15,20,.4))
    if side==1 then
      d=max(d,oval(95,26,47,19,.3),oval(64,57,42,28),oval(122,45,11,30,.5))
      d=min(d,-oval(114,125,10,26,.42),-oval(67,66,8,11,.3),-oval(36,162,6,16,-.05))
    else
      d=max(d,oval(55,83,42,76,-.26),oval(96,65,58,27,.56),oval(117,180,22,44,-.36))
      d=min(d,-oval(108,158,9,24,-.03),-oval(63,180,13,27,.21),-oval(48,85,5,14,-.38))
    end
    return min(d,-oval(174,h+72,45,39,.2),-oval(12,132,22,52,.1))
  end
  for u=1,218 do
    for v=1,243 do
      local x=u+1.9*sin(v*.145+u*.06)+.82*sin(v*.37-u*.22)+.38*sin(v*.82+u*.62)
      local y=v+1.25*cos(u*.16+v*.08)+.71*sin(u*.56+v*.19)+.31*cos(u*.82-v*.73)
      local d=relief(x,y)
      if d>=0 then
        local light=(d-relief(x-2*side,y-3))*.52
        local ripple=sin(x*.28+y*.19+sin(y*.19)*1.6)+.41*cos(x*.5-y*.42)+.56*sin(y*.41+x*.09)
        local fold=sin(x*.132+y*.041+2*sin(y*.064)+.4*ripple)
        local t=6.9+light+.86*ripple+1.32*fold+.56*sin(x*.073-y*.13)
        if side==-1 then t=t-1.6 end
        local under=y-h-28-(x-141)^2*.004
        if under>0 and under<45 and x>88 then t=t-2.1+under*.04 end
        for _,p in ipairs(pores) do
          local a,b=(x-p[1]+(y-p[2])*p[5])/p[3],(y-p[2])/p[4]
          local distance=(sqrt(a*a+b*b)-1)*min(p[3],p[4])
          if distance<0 then t=t*.29+1.35+1.45*b+.85*a*side+.35*ripple
          elseif distance<2 then t=t+1.45-.64*b end
        end
        if d<1.15 then t=2.7+light*1.6
        elseif d<3 then t=t+light+.9 end
        dot(at(u),v,r,t)
      end
    end
  end
end
cliff(1,sun,{
  {92,31,20,11,.32},{124,22,6,5,.3},{61,46,9,5,.5},{42,83,8,17,-.41},
  {159,73,7,5,.5},{177,72,5,4,.54},{135,76,8,7,.51},{103,87,16,10,.62},
  {87,100,5,5,.4},{69,165,11,21,.37},{91,165,6,14,.32},{124,213,14,9,.62},
  {51,208,13,8,-.4},{107,193,5,7,-.3},{70,224,5,4,.15}})
cliff(-1,moon,{
  {53,48,18,24,.21},{82,67,6,8,.35},{115,77,18,11,.23},{141,85,5,6,.47},
  {160,88,7,6,.4},{175,91,5,6,-.2},{96,112,18,19,-.22},{120,116,4,7,-.29},
  {60,130,13,16,-.42},{88,151,6,12,.25},{133,189,6,11,-.22},{92,211,12,8,.42},
  {53,219,8,7,.1},{151,214,5,4,.3}})

-- The fossil moulds and the brass winches share the same fluted shell.
local function shell(x,y,r,p)
  for i=-r,r do
    for j=-r,r do
      local d=sqrt(i*i+j*j)
      if d<=r then
        local a=math.atan(j,i)
        local t=6.5-(i+j)*1.9/r+1.64*sin(16*a-d*.37)
        if d>r-1.2 then t=1.35
        elseif d>r-2 then t=t-1
        elseif d<r*.93 and (a*.159+d/r*1.72)%1<.125 then t=t-3 end
        dot(x+i,y+j,p,t)
      end
    end
  end
end
shell(66,128,18,sun)
shell(505,94,15,moon)

-- Staghorn fans grow in forks, with a warm ridge on the lit side.
local function coral(x,y,len,angle,depth)
  local width=.65+depth*.56
  local a,b=x+len*sin(angle),y-len*cos(angle)
  for n=0,round(len*2) do
    local f=n/round(len*2)
    local xx=x+(a-x)*f+sin(f*3.14)*cos(angle)*len*.12
    local yy=y+(b-y)*f
    for i=-4,4 do for j=-4,4 do
      if i*i+j*j<(width+.68)^2 then
        dot(xx+i,yy+j,fan,2.96-(i+j)*1.78/width+(5-depth)*.54)
      end
    end end
  end
  if depth>1 then
    coral(a,b,len*.77,angle*.72-.61,depth-1)
    coral(a,b,len*.83,angle*.72+.71,depth-1)
    if depth>3 then coral(a,b,len*.92,angle*.37-.07,depth-1) end
  end
end
coral(60,77,18,.27,5)
coral(50,72,14,-1.03,4)
coral(39,225,17,.4,5)
coral(115,227,10,-.27,4)
coral(550,154,17,-.74,5)
coral(551,147,14,.13,4)
coral(515,226,16,-.41,5)
coral(491,62,12,-.91,4)

-- Fluted cups spread horizontally from their narrow stalks.
local function colony(x,y,w)
  for i=-w,w do
    local f=i/w
    local top=round(4*f*f+sin(i*.28)+.66*cos(i*.83))
    local base=round(5+w*.71*(1-abs(f)^.38))
    for j=top,base do
      local t=4.46+1.26*sin(i*.86/(1-j/w)+.52)-f+3.1*min(0,.15-j/w)
      if j==top then t=9 elseif j==top+1 then t=7.6 elseif j==base then t=2 end
      dot(x+i,y+j,cup,t)
    end
  end
end
colony(37,76,30)
colony(61,89,16)
colony(87,194,21)
colony(106,202,15)
colony(539,66,21)
colony(526,76,14)
colony(551,142,30)
colony(562,158,17)
colony(485,211,18)

local function band(x,y,w,h,v)
  for i=0,w-1 do for j=0,h-1 do
    local t=j==0 and v+2 or (j==h-1 and 1 or v)
    dot(x+i,y+j,metal,(i==0 or i==w-1) and 1 or t)
  end end
end
for _,p in ipairs({{166,61,1},{421,74,-1}}) do
  local x,y,k=table.unpack(p)
  band(x-12,y-3,26,6,4)
  band(x-8,y-15,5,12,5)
  band(x+4,y-15,5,12,5)
  shell(x,y-16,12,metal)
  band(x-4,y-20,9,9,5)
  band(x-2,y-18,5,5,7)
  band(x+10*k-6,y-18,13,5,4)
  band(x+16*k-2,y-19,5,7,6)
end
local function rope(x)
  local f=(x-182)/223
  return round(45+13*f+104*f*(1-f))
end
for x=182,405 do
  local y=rope(x)
  dot(x,y,metal,2)
  dot(x,y-1,metal,x%4==0 and 4 or 7)
  if (x-182)%20==0 or x==405 then
    for j=1,16 do
      dot(x,y+j,metal,3)
      dot(x+1,y+j,metal,6)
    end
    band(x-1,y-1,4,4,5)
  end
  local k=(x-182)%10
  for j=0,5 do
    local t=({7,8,6,5,3,1})[j+1]
    if k==0 then t=1 elseif k==1 then t=t+1 elseif k==9 then t=t-1 end
    dot(x,y+15+j,metal,t)
  end
end
return s
