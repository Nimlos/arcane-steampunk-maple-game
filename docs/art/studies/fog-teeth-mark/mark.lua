-- Twin Teeth, side view. Rose silk on brass reeds above a bank of wet slate.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"depth","#262035"},{"joint","#463145"},{"rust","#73423a"},
  {"bronze","#a76038"},{"honey","#de9149"},{"gleam","#ffc978"},{"sun","#fff2b6"},
  {"slate","#383349"},{"cleft","#484256"},{"stone","#59556a"},
  {"rain","#73738b"},{"wet","#9492a3"},{"mist","#c0adb3"},
  {"spruce","#223344"},{"tarnish","#245159"},{"teal","#397572"},
  {"sea","#69998a"},{"foam","#aad1ae"},
  {"wine","#84203b"},{"ruby","#ad1e3c"},{"silk","#cd3349"},
  {"pink","#ec5561"},{"rose","#ff8582"},{"thread","#ffb29c"},
  {"peat","#414138"},{"lichen","#737245"},{"moss","#ad984d"},{"dew","#e4c87a"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=330,h=212,palette=palette}
local c=s:layer("wind comb")
local floor,sin,abs=math.floor,math.sin,math.abs
local function round(x) return floor(x+.5) end
local function shade(r,t) return r[math.min(#r,math.max(1,round(t)))] end
local brass={"depth","joint","rust","bronze","honey","gleam","sun"}
local rock={"depth","slate","cleft","stone","rain","wet","mist"}
local enamel={"spruce","tarnish","teal","sea","foam"}
local silk={"wine","ruby","silk","pink","rose","thread"}
local function stud(x,y,r)
  c:circle(x,y,r,"outline",true)
  c:circle(x,y,r-1,"bronze",true)
  c:circle(x,y-1,r-1,"honey",true)
  c:px(x-1,y-1,"sun")
  c:px(x+1,y,"rust")
end

-- Split, leaning sheets of rock. Each fracture changes the light on its face.
local function ridge(x) return round(128-.29*(x-205)) end
for y=92,210 do
  for x=161,328 do
    local h=y-ridge(x)
    local u=x+.38*h+2*sin(y*.16)+1.2*sin(x*.38+y*.21)
    local left=203+4*sin(y*.17)+2*sin(y*.29)
    if h>=0 and u>=left then
      local a=u+6*sin(u*.07)+3*sin(y*.08+x*.09)+4*sin(.033*x+y*.063)
      local plane=floor(a/18)
      local edge=a%18
      local b=(y+.63*x+11*sin(plane*4.3)+4*sin(.08*x+.1*y)+2*sin(.41*u))%31
      local light=3.6+sin(plane*2.7)+sin(.23*u)*.52+.45*sin(.47*a+y*.09)
      if edge<1.6 or b<1 then light=light-2
      elseif edge<4 or b<3 then light=light+1.4
      elseif edge>13 then light=light-1.1 end
      if h<11 or y>191 then light=light-1 end
      if sin(x*.043+y*.066)+sin(y*.19+x*.12)>.95 then light=light-1 end
      if u<left+3 then light=light+2 end
      c:px(x,y,shade(rock,light))
    end
  end
end
-- Timber sill and the feet below the arch.
for _,x in ipairs({221,251,278,298,315}) do
  local y=ridge(x)
  c:fill(x-3,y-17,7,18,"depth")
  c:fill(x-2,y-14,2,14,"rust")
  c:line(x-2,y-5,x+2,y-9,"bronze")
  c:fill(x-5,y-3,11,3,"joint")
  c:fill(x-4,y-3,6,1,"honey")
end
for x=207,328 do
  local y=ridge(x)
  for k=0,9 do
    local t=({5,3,2,2,2,1,2,2,1,1})[k+1]
    c:px(x,y+k,shade(brass,t+.5*sin(x*.18+k)))
  end
  if (x-211)%32<6 then
    local i=(x-211)%32
    c:line(x,y-1,x,y+13,shade(brass,({1,6,4,3,2,1})[i+1]))
    c:px(x,y-1,"gleam")
  end
end
for x=214,310,32 do stud(x,ridge(x)+5,2) end
for x=199,328 do
  local y=ridge(x)+round(2*sin(x*.23)+sin(x*4.1))
  if x<212 or x>279 then
    for j=0,round(5+3*sin(.27*x)+2*sin(2*x)),1 do
      c:px(x,y+j,shade({"depth","peat","lichen","moss","dew"},4.2-j*.57+sin(x*.63)))
    end
  end
end

-- An arched lacquered sound box with gold piping.
local function crown(x)
  local t=(x-217)/86
  return round(110-67*t+31*t*t)
end
local function depth(x) return round(10+(x-217)*.13) end
for i=0,13 do
  local root=219+6*i
  local x=root+round((i-6)*1.6)
  local y=round(69-3.5*i-.11*i*i)
  local h=crown(root)-y+2
  for j=0,h do
    local t=j/h
    local a=round(x+(root-x)*t+(i-4)*1.9*t*(1-t))
    local light=.62*sin(.14*j+i*.45)
    if j<4 or j>h-6 then light=light-1 end
    c:px(a-1,y+j,shade(brass,5.75+light))
    c:px(a,y+j,shade(brass,3.8+light))
    c:px(a+1,y+j,"joint")
    if i>=9 then c:px(a+2,y+j,"depth") end
  end
  c:line(x-8,y+1,x,y,"ruby")
  stud(x,y,i>10 and 3 or 2)
  c:fill(x-3,y+1,4,2,"wine")
  c:fill(x-3,y+1,3,1,"pink")
end
stud(307,85,11)
c:circle(307,85,7,"depth",true)
stud(311,86,4)
for x=217,303 do
  local y=crown(x)
  local h=depth(x)
  for j=0,h do
    local edge=math.min(j,h-j)
    local t=sin(x*.27)+.48*sin(x*.49)
    local col
    if j<4 then
      col=shade(brass,({3,6,5,3})[j+1]+.83*t)
    elseif edge<5 then
      col=shade(brass,({1,2,3,5,2})[edge+1]+.5*t)
    else
      local diamond=abs((x-217)%16-8)+abs(j-h*.5)
      col=shade(enamel,3.2-.17*(j-h*.5)+.57*sin(x*.61+j*.43))
      if diamond<2 then col="foam"
      elseif diamond>5 and diamond<6.2 then col="honey" end
    end
    c:px(x,y+j,col)
  end
end
stud(218,115,6)
stud(218,115,3)
for x=229,280,10 do stud(x,crown(x)+1,2) end
-- Leaf wheel on the tall end.
stud(290,86,13)
c:circle(290,86,10,"spruce",true)
for i=0,4 do
  for j=1,8 do
    local a=i*math.pi*.4+j*.087
    local x,y=round(290+j*math.cos(a)),round(86+j*sin(a))
    c:circle(x,y,j<7 and 2 or 1,"bronze",true)
    c:line(x-1,y-1,x,y,"gleam")
  end
end
stud(290,86,3)

-- Knots describe the centre and half-width of a strip of twisting silk.
-- The two selvedges cross in value at each turn.
local function ribbon(knots,phase)
  for i=1,#knots-1 do
    local a,b=knots[i],knots[i+1]
    local p,q=knots[i-1] or a,knots[i+2] or b
    for x=a[1],b[1]-1 do
      local t=(x-a[1])/(b[1]-a[1])
      local function curve(j)
        local m=(b[j]-p[j])*.5
        local n=(q[j]-a[j])*.5
        return a[j]+t*(m+t*(3*(b[j]-a[j])-2*m-n+t*(2*(a[j]-b[j])+m+n)))
      end
      local y,r=curve(2),math.max(.5,curve(3))
      for j=round(y-r),round(y+r)-1 do
        local v=(j+.5-y)/r
        local fold=sin(x*.085+phase+v*.63)
        local tone=3.1+.94*fold-.3*v+.33*sin(.21*x+v*5)
        if v<-.8 then tone=tone-.8
        elseif v>.76 then tone=tone-1.1
        elseif abs(v+.42+.29*sin(x*.13))<.2 then tone=tone+1.1 end
        if x<knots[1][1]+40 then tone=tone+1 end
        c:px(x,j,shade(silk,tone))
      end
    end
  end
end
ribbon({{181,8,.5},{199,7,1},{216,9,1.3},{238,7,2},
        {267,14,2.7},{291,6,2.6},{307,7,1}},1)
ribbon({{2,48,.5},{30,44,2.5},{65,29,3.8},{110,48,4.5},
        {146,22,8},{170,20,7},{208,34,4.5},{241,28,5.5},{269,36,1.5}},2)
ribbon({{67,75,.5},{99,64,2.8},{140,71,2},{176,51,4},
        {195,52,3.3},{218,45,2.6},{246,51,1.4}},.5)
ribbon({{140,83,.5},{169,72,2},{197,76,1.9},{224,64,1}},2)
c:path({{9,51},{24,46},{33,45},{47,37}},"pink")
c:path({{75,72},{86,66},{94,64}},"rose")
c:path({{129,26},{138,23},{153,20}},"rose")

-- Wet lichen follows the rim of two broken slabs.
for _,p in ipairs({{257,174,27},{297,136,30},{184,195,18}}) do
  for i=0,p[3] do
    local x=p[1]+i
    local y=p[2]-round(i*.65+2*sin(.24*i)+sin(i*1.6))
    local length=round((4+3*sin(.44*i)+2*sin(i*1.9))*sin(math.pi*i/p[3]))
    for j=0,length do
      c:px(x-floor(j*.33),y+j,shade({"depth","peat","lichen","moss"},3-j*.54+.67*sin(x)))
    end
  end
end
return s
