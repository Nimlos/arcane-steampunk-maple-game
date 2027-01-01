-- Button Strand, Thread pass. All coordinates local to the offcut installation.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"ink","#503744"},{"wine","#85505a"},{"umber","#ad725f"},{"cider","#db9974"},
  {"petal","#f2c0ac"},{"rose","#e69fa5"},{"blush","#ffdfca"},{"ivory","#fff1d2"},
  {"cream","#fffbe7"},{"glare","#ffffff"},{"iris","#796786"},{"plum","#ad83ab"},
  {"orchid","#d6a5ca"},{"lily","#f5cfe3"},{"foil","#91a3c5"},{"haze","#c2cbec"},
  {"reef","#538b96"},{"glass","#81c3c6"},{"foam","#b8e4da"},{"ice","#e2fff0"},
  {"ruby","#8e182e"},{"red","#e92c25"},{"silk","#ff8554"},{"fire","#ed8342"},
  {"amber","#ffac55"},{"honey","#ffd17c"},{"butter","#fff09c"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=610,h=246,palette=palette}
local c=s:layer("Button Strand")
local curves=require("arcane.curves")
local sin,cos,floor,sqrt,abs=math.sin,math.cos,math.floor,math.sqrt,math.abs
local function shade(r,t)
  return r[math.max(1,math.min(#r,floor(t+.5)))]
end
local hues={
  {"ink","iris","plum","orchid","lily","blush","cream"},
  {"ink","iris","foil","haze","lily","ice","cream"},
  {"ink","reef","glass","foam","ice","ivory","cream"},
  {"ink","umber","cider","petal","blush","ivory","cream"},
}
local flake={"ink","wine","umber","cider","petal","blush","ivory","cream"}
-- Sheared layers run through the whole shell, fractured into short facets.
local function nacre(x,y,light)
  local v=y-.56*x
  local u=x+.63*y+4*sin(v*.067)+2*sin(x*.13+y*.15)
  local f=u+1.4*sin(v*.21+u*.36)+.9*sin(v*.48)
  local t=sin(f*.129+sin(x*.054))+.48*sin(v*.097+f*.23)
  local hue=t<-.72 and 3 or t<-.19 and 2 or t<.51 and 1 or 4
  local fold=sin(u*.179+sin(v*.07))+.35*sin(f*.42)+.2*sin(v*.36)
  light=light+.67*fold+.32*sin(u*.81)+.5*sin(v*.071+u*.11)
  if fold<-.85 then light=light-.7 elseif fold>1 then light=light+.74 end
  if sin(f*.53+v*.08)>.94 and sin(v*.25)>.36 then light=light+.91 end
  return shade(hues[hue],light)
end
local rim={{3,83},{8,67},{18,60},{20,50},{38,34},{39,29},{54,25},
  {68,12},{81,14},{90,7},{114,5},{118,2},{137,2},{150,6},{161,5},
  {181,18},{185,29},{178,45},{175,46},{173,58},{184,54},{193,54},
  {212,40},{222,39},{230,34},{241,38},{246,44},{245,61},{252,69},
  {251,82},{258,94},{250,113},{250,122},{239,139},{238,146},{244,150},
  {240,163},{223,181},{222,188},{204,201},{197,221},{205,241},
  {188,244},{129,240},{101,244},{26,244},{7,235},{11,209},{2,191},
  {2,153},{7,134},{5,117},{12,97},{3,100}}
c:poly(rim,"ink")
for y=2,244 do for x=2,258 do
  if c:get(x,y) then
    local col=nacre(x,y,3.98)
    for k=1,8 do
      local sun=not c:get(x-k,y) or not c:get(x,y-k)
      local dark=not c:get(x+k,y) or not c:get(x,y+k)
      if dark or sun then
        local n=sin(.7*x+.4*y)+.45*sin(.35*y)
        if k==1 then col="ink"
        elseif sun then
          if k<5+n then col=shade(flake,8-k*.85+n) end
        else
          col=shade(flake,2.9+n+.7*sin(x*.13+y*.08))
        end
        break
      end
    end
    c:px(x,y,col)
  end
end end
-- The lower lips of the three bores catch the light.
for _,p in ipairs({{94,74,45},{163,155,37},{45,173,33}}) do
  local cx,cy,r=table.unpack(p)
  for y=-r-5,r+5 do for x=-r-5,r+5 do
    local d=sqrt(x*x+y*y)-r
    local lit=(x+1.4*y)/r
    local col
    if d<0 then col=false
    elseif d<1.1 then col=lit>0 and "wine" or "ink"
    elseif d<3 then col=shade(flake,4+1.86*lit)
    elseif d<4.2 then col=lit<0 and "umber" or "cream"
    elseif d<5 and lit<0 then col="blush" end
    if col~=nil then c:px(cx+x,cy+y,col) end
  end end
end

local function button(cx,cy,r,a)
  for y=-r,r do for x=-r,r do
    local d=sqrt(x*x+y*y)
    local shine=-(x+1.5*y)/r
    local col
    if d<r+.4 then
      if d>r-.8 then col="ink"
      elseif d>r-2 then col=shine>-.54 and "cream" or "cider"
      elseif d<r-6.8 then col=nacre(x,y,5.25+.4*shine)
      elseif d<r-4.9 then col=shade(flake,5-1.6*shine)
      else col=nacre(2*x,2*y,5+.4*shine) end
      c:px(cx+x,cy+y,col)
    end
  end end
  for i=0,3 do
    local t=a+i*math.pi*.5
    local x,y=cx+7*cos(t),cy+7*sin(t)
    c:circle(x,y,3.7,"cream",true):circle(x,y-.8,3.3,"umber",true)
    c:circle(x,y-1.2,2.4,"ink",true)
  end
end
local function silk(parts)
  local line=curves.contour(parts,84)
  for k,col in ipairs({"ruby","red","silk"}) do
    for i,p in ipairs(line) do
      if k<3 then c:circle(p[1],p[2],3.2-k,col,true)
      elseif i%7<5 then c:px(p[1],p[2]-1,col) end
    end
  end
end
silk({{{76,228},{38,221},{41,179},{75,171}},{{75,171},{119,163},{93,103},{164,105}},
      {{164,105},{201,106},{197,84},{220,84}},{{220,84},{253,84},{190,162},{213,195}},
      {{213,195},{223,210},{230,208},{259,221}}})
-- An oak drill jig. The brass hand wheel sits just above the shelf.
local function beam(x,y,w,h)
  c:fill(x,y,w,h,"ink"):fill(x+1,y+1,w-2,h-2,"leather")
  c:fill(x+1,y+1,w-3,h-4,"leather_l")
  c:fill(x+1,y+1,w-4,1,"skin_l"):fill(x+1,y+2,1,h-5,"cider")
  for i=1,math.max(w,h)-8,5 do
    local col=i%3==0 and "cider" or "leather"
    local g=3+i%4
    if w<h then c:line(x+g,y+i+2,x+g+1,y+i+5,col)
    else c:line(x+i+2,y+g,x+i+5,y+g+1,col) end
  end
end
local function pin(x,y,r)
  c:circle(x,y,r,"ink",true):circle(x,y,r-1,"brass_d",true)
  c:circle(x-.5,y-.5,r-1.6,"brass",true):px(x-1,y-1,"butter")
end
beam(325,216,98,11)
beam(332,151,12,90)
beam(329,151,85,11)
beam(406,146,12,95)
for _,x in ipairs({338,411}) do
  -- Brass shoes meet the path on row 246, behind the silk.
  c:fill(x-8,239,17,7,"ink"):fill(x-7,240,15,4,"brass_d")
  c:fill(x-7,240,10,3,"brass"):fill(x-6,240,9,1,"brass_l")
  c:fill(x-10,243,21,3,"ink"):fill(x-9,243,18,1,"leather_l")
  for _,y in ipairs({156,221}) do pin(x,y,3) end
end
local crank={{417,155},{422,155},{424,157},{424,169},{427,172},{432,172},
             {435,169},{435,160},{440,160}}
for k,col in ipairs({"ink","brass","butter"}) do
  for _,d in ipairs(k==1 and {-2,-1,0,1,2} or k==2 and {-1,0,1} or {-1}) do
    local points={}
    for _,p in ipairs(crank) do points[#points+1]={p[1]+d,p[2]+d} end
    c:path(points,col)
  end
end
c:poly({{440,157},{454,154},{458,156},{459,161},{456,165},{451,165},{440,163}},"ink")
c:poly({{441,158},{454,155},{457,157},{458,161},{455,164},{441,162}},"hair_l")
c:line(443,159,454,157,"cider"):line(450,157,454,156,"skin_l")
pin(440,160,3)
c:fill(385,167,5,39,"ink"):fill(386,168,2,38,"iron_l")
for y=190,205,4 do c:line(385,y+2,389,y,"ink") end
c:fill(381,174,13,16,"ink"):fill(382,175,10,14,"brass_d")
c:fill(383,175,6,14,"brass"):fill(384,175,2,13,"brass_l")
for y=176,187,11 do c:line(382,y,391,y,"butter"):line(382,y+1,391,y+1,"leather") end
for i=0,5 do
  local a=i*math.pi/3+.5
  for k,col in ipairs({"ink","brass","brass_l"}) do
    for r=3,16 do
      c:circle(387+r*cos(a),156+r*sin(a),2.5-k*.73,col,true)
    end
  end
end
for y=-19,19 do for x=-19,19 do
  local d=sqrt(x*x+y*y)
  if d>=14 and d<19.2 then
    local t=4-.083*(x+y)+sin(x*.38+y*.21)
    local col=shade({"leather","brass_d","brass","brass_l","honey","butter"},t)
    if d>18.1 or d<15 then col="ink" elseif d<16 then col="brass_d" end
    c:px(387+x,156+y,col)
  end
end end
pin(387,156,6)
pin(387,156,3)
button(78,227,17,.51)
button(267,220,24,.94)
silk({{{74,233},{121,221},{90,161},{164,144}},{{164,144},{184,140},{206,92},{222,85}}})
silk({{{271,226},{298,241},{311,238},{337,231}},{{337,231},{368,222},{394,247},{437,234}},
      {{437,234},{462,225},{471,225},{490,221}}})

-- The shell opens towards the viewer. Radiating flutes scallop the lip.
local shell={"ink","wine","umber","cider","rose","petal","blush","ivory","cream"}
local function chamber(front)
  for x=488,606 do
    local u=(x-547)/59
    local h=sqrt(1-u*u)
    local axis=202-u*18
    local high=axis-h*31
    local lip=axis+h*21
    local low=axis+h*38
    for y=140,244 do
      local a=math.atan(x-555,257-y)
      local rib=sin(a*39+sin(a*7))
      local roll=sin(a*16)+rib
      local top=(front and lip or high)-1.4*roll
      local bottom=(front and low or lip+3)-roll
      if y>=top and y<=bottom then
        local d,b=y-top,bottom-y
        local n=sin(y*.42+x*.21)+.41*sin(x*.52)
        local f=1.1*rib+.36*sin(a*79)+.29*n
        local col
        if d<1.4 or b<1.3 then col="ink"
        elseif d<3.6 then col=d<2.8 and "cream" or "ivory"
        elseif d<4.8 then col=shade(shell,4.7+f)
        elseif front then
          col=shade(shell,4.5+f-u+.6*sin(y*.88)-d*.058)
        else
          local t=4.4+f+.05*d+.5*u
          if b<10 then t=t-1.6 end
          col=shade(shell,t)
          if d<16 and sin(a*7.5)>.54 then col=shade(hues[1],t-1.6) end
        end
        c:px(x,y,col)
      end
    end
  end
end
chamber(false)
silk({{{490,221},{510,217},{509,213},{544,225}}})
-- A single uncut pearl, with gold reflected up from its bed.
local pearl={"wine","umber","fire","amber","skin_l","honey","blush","ivory","cream"}
for y=-23,23 do for x=-23,23 do
  local d=sqrt(x*x+y*y)
  if d<23.5 then
    local radius=sqrt((x+7)^2+(y+9)^2)
    local t=8.9-radius*.193+.19*sin(x*.27+y*.36)
    if y>5 then t=t-1 end
    if y>0 and d>17 then t=t+2.6*(1-abs(d-20)*.23) end
    local col=shade(pearl,t)
    if d>22.3 then col="wine"
    elseif d>20.7 then col=(x+y>0) and "amber" or "cream"
    elseif d>19 and x+y<0 then col="amber" end
    c:px(553+x,205+y,col)
  end
end end
c:ellipse(546,196,6,5,"glare",true):circle(554,194,1.8,"glare",true)
c:ellipse(565,200,2,1.6,"cream",true):circle(568,204,1,"ivory",true)
c:path({{539,204},{539,208},{541,211}},"ivory")
chamber(true)
return s
