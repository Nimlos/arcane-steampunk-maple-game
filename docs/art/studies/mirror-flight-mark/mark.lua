-- Above the Mirrors. The right-hand signal mirror in side elevation.
-- The beam sweeps over the silver, while the wing and carriage stay fixed.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#392739"}, {"umber","#603a38"}, {"bronze","#945437"},
  {"ochre","#c27b3f"}, {"amber","#ea9e4f"}, {"gold","#ffcb79"},
  {"silk","#ffe7a7"}, {"sun","#fff9d8"}, {"white","#fffff4"},
  {"slate","#554457"}, {"steel","#857487"}, {"tin","#ad99aa"},
  {"silver","#dccad6"}, {"pearl","#fff1df"},
  {"peak","#817cb0"}, {"crag","#a19bca"}, {"blue","#bfbce4"},
  {"mist","#d6d3f0"}, {"rose","#efdfef"}, {"pink","#ffd5cf"},
  {"dawn","#ffebce"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=254,h=235,palette=palette}
local c=s:layer("Signal mirror")
local curves=require("arcane.curves")
local sin,cos,abs,sqrt=math.sin,math.cos,math.abs,math.sqrt
local function round(x) return math.floor(x+.5) end
local brass={"ink","umber","bronze","ochre","amber","gold","silk","sun","white"}
local metal={"ink","slate","steel","tin","silver","pearl","white"}
local function shade(t,ramp)
  ramp=ramp or brass
  return ramp[math.min(#ramp,math.max(1,round(t)))]
end
local function boss(x,y,r)
  for j=-r,r do
    for i=-r,r do
      local a=sqrt(i*i+j*j)
      local t=5-(i+j)*2/r
      if a>r-.8 then t=1 elseif a>r-2 then t=t-.7
      elseif a>r-3 then t=2 elseif i+j<0 then t=t+1 end
      if a<r+.25 then c:px(x+i,y+j,shade(t)) end
    end
  end
end
local function arm(a,b,d,e,r)
  local path=curves.cubic(a,b,d,e,110)
  for j=r,0,-1 do
    for k,p in ipairs(path) do
      local t=4.4+.8*sin(k*.13)
      if j==r then t=1 elseif j==r-1 then t=3 elseif j==r-2 then t=6.5+sin(k*.1) end
      c:circle(p[1]-(j==0 and 1 or 0),p[2],j,shade(t),true)
    end
  end
end

-- Far struts pass behind the bowl.
arm({147,124},{170,151},{190,175},{217,221},5)
arm({150,130},{140,175},{146,203},{184,217},4)
arm({38,216},{41,183},{62,151},{75,147},5)
for _,p in ipairs({{210,209},{198,190},{50,178}}) do boss(p[1],p[2],2) end

-- Oblique disc. Distance to the local tangent keeps the bezel even at the poles.
local co,si=cos(.387),sin(.387)
local function disc(x,y)
  local u,v=(x*co+y*si)/45, (y*co-x*si)/111
  local r=sqrt(u*u+v*v)
  local edge=(1-r)*r/math.max(.00001,sqrt((u/45)^2+(v/111)^2))
  return edge,u,v
end
local function glass(x,y)
  local h=y+.57*(x-51)
  local ripple=sin(x*.26+y*.13)*2+sin(x*.65+y*.28)
  local haze=h+ripple
  local col=haze<69 and "blue" or haze<86 and "mist" or "rose"
  if haze>90 and haze<111 then col="pink" end
  if abs(haze-101)<6 then col="dawn" end
  if abs(h-101)<1.8 and x<103 then col="sun" end
  -- Inverted slivers of the distant ridgeline between two banks of fog.
  local ridge=139+sin(x*.24)*5+sin(x*.56)*2+ripple
  for _,p in ipairs({{52,133},{68,131},{79,115},{96,110},{120,122},{140,104}}) do
    ridge=math.min(ridge,p[2]+abs(x-p[1])*1.5+ripple*.75)
  end
  if h>ridge and haze<159 then
    col=sin(x*.44+y*.15)+sin(x*.89+y*.52)>.45 and "blue" or "crag"
    if h-ridge<8 and sin(x*.4)>.4 then col="peak" end
    if h-ridge<2 and sin(x*.4)<0 then col="pink" end
  end
  if haze>145 then col=haze>177 and "mist" or "blue" end
  if abs(haze-151)<2 or abs(haze-168)<4 then col="rose" end
  local band=x*.89+y*.62+sin(y*.17)*.37
  if abs(band-137)<2 or abs(band-145)<1 or abs(band-171)<1.6 then col="pearl"
  elseif abs(band-151)<1.5 or abs(band-165)<2 then col="rose" end
  return col
end
for y=0,218 do
  for x=26,172 do
    local d,u,v=disc(x-95,y-106)
    local back=disc(x-107,y-110)
    local light=-u-v*.6
    local gleam=sin(v*11)+sin(v*34)*.35
    local col
    if d>6 then col=glass(x,y)
    elseif d>=0 then
      local t=5.3+light+gleam
      if d<1 then col="ink"
      elseif d<2 then col=shade(t+1)
      elseif d<3.6 then col=shade(t+1,metal)
      elseif d<5 then col=shade(t,metal)
      else col=shade(3-light,metal) end
    elseif back>=0 then
      local t=3.6-1.6*v+gleam*.65
      if back<1 or d> -1 then col="ink"
      elseif back<3 then col=shade(t+.5)
      elseif back<4 then col="umber"
      elseif d> -2 then col=shade(t+1,metal)
      else col=shade(t,metal) end
    end
    if col then c:px(x,y,col) end
  end
end

-- Hammered flight feathers. The vane curves away from its quill and
-- narrows to a sharp tip. The short coverts overlap the roots.
local function feather(x,y,X,Y,r,bend)
  local length=sqrt((X-x)^2+(Y-y)^2)
  local co,si=(X-x)/length,(Y-y)/length
  for j=math.min(y,Y)-r-bend,math.max(y,Y)+r+bend do
    for i=math.min(x,X)-r-bend,math.max(x,X)+r+bend do
      local u=((i-x)*co+(j-y)*si)/length
      if u>=0 and u<=1 then
        local v=(j-y)*co-(i-x)*si-bend*4*u*(1-u)
        local width=r*(1-u)^.61*(.62+u*2.35)
        local edge=width-abs(v)
        if edge>0 then
          local t=4.2+u*2.1-.55*sin(u*11)-v/r+.24*sin(u*51+v*.45)
          if edge<1.1 then t=1.35
          elseif edge<2.1 and v<0 then t=7.6
          elseif edge<2 then t=3.4
          elseif abs(v)<.65 and u<.88 then t=3.4
          elseif abs(v+1)<.76 then t=7.1
          elseif u<.32 then t=t-1.6 end
          c:px(i,j,shade(t))
        end
      end
    end
  end
end
local vanes={{164,185},{176,181},{187,176},{198,169},{210,161},
  {220,151},{230,139},{237,124},{243,107},{247,85},{245,61},{236,35}}
for k,p in ipairs(vanes) do
  feather(154,139-2*k,p[1],p[2],11,3+math.floor(k*.8))
end
for k,p in ipairs(vanes) do
  feather(154,136-k,round(153+(p[1]-153)*.47),round(133+(p[2]-133)*.53),7,3)
end

-- Swivel and fore leg.
arm({151,37},{169,74},{150,92},{155,130},4)
arm({155,130},{148,177},{118,204},{96,218},6)
arm({156,131},{185,124},{152,109},{193,88},4)
boss(151,38,4)
boss(151,130,15)
boss(155,130,10)
boss(157,129,6)
for _,p in ipairs({{141,125},{144,138},{150,119},{136,181},{110,208}}) do
  boss(p[1],p[2],2)
end

-- Carriage, riveted fishplates and open spokes.
c:fill(20,212,208,15,"ink")
c:fill(22,213,204,12,"slate")
c:fill(22,213,204,5,"ochre")
c:line(23,213,225,213,"silk")
c:line(22,219,225,219,"umber")
c:line(22,224,225,224,"steel")
for _,x in ipairs({25,93,125,218}) do
  c:fill(x-7,211,15,16,"ink")
  c:fill(x-6,212,13,13,"bronze")
  c:fill(x-6,213,12,8,"ochre")
  c:line(x-6,212,x+4,212,"gold")
  boss(x,218,4)
end
for _,x in ipairs({25,218}) do
  c:fill(x-5,226,11,7,"ink")
  c:fill(x-3,227,6,4,"steel")
  c:fill(x-12,231,25,4,"ink")
  c:line(x-10,232,x+9,232,"tin")
end
local function wheel(x,y,r)
  for n=0,7 do
    local a=n*math.pi/4
    local X,Y=x+round(cos(a)*(r-2)),y+round(sin(a)*(r-2))
    for k=2,0,-1 do
      local col=({"gold","bronze","ink"})[k+1]
      for i=-k,k do
        c:line(x+i,y,X+i,Y,col)
        c:line(x,y+i,X,Y+i,col)
      end
    end
  end
  for j=-r,r do
    for i=-r,r do
      local d=r-sqrt(i*i+j*j)
      if d>=-.3 and d<6 then
        local t=4.3-(i+j)*1.5/r
        local col=shade(t)
        if d<.8 or d>4.8 then col="ink"
        elseif d<2 then col=shade(t+1,metal)
        elseif d>3.7 then col="umber" end
        c:px(x+i,y+j,col)
      end
    end
  end
  boss(x,y,7)
  boss(x,y,4)
end
wheel(61,218,16)
wheel(179,215,19)
return s
