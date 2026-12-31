-- Kelp beds, 380 x 250. Backlit wrack on wet basalt behind the shingle.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"deep","#193732"},{"reef","#28513a"},{"weed","#46652f"},{"fern","#687e20"},
  {"leaf","#91a01d"},{"lime","#b9c821"},{"wax","#e1dc24"},{"lemon","#ffef38"},
  {"sun","#fff88b"},{"glint","#fffce3"},{"amber","#d78c14"},{"honey","#ffbc15"},
  {"wet","#222437"},{"slate","#33374c"},{"blue","#48516c"},{"facet","#686981"},
  {"pearl","#b5a2a3"},{"shell","#f3bd82"},{"berry","#753195"},{"iris","#be68f4"},
  {"lilac","#ffc5fb"}
}) do p[#p+1]=v end
local s=px.sprite{w=380,h=250,palette=p,frames=12}
local sin,cos,floor,min,max=math.sin,math.cos,math.floor,math.min,math.max
local function round(x) return floor(x+.5) end
local greens={"deep","reef","weed","fern","leaf","lime","wax","lemon","sun","glint"}

-- Stations from the holdfast to the curl. Each section gives the windward
-- edge, midrib and trailing edge followed by the two faces' exposure.
local west={
  {138,219,141,219,145,219,3,2},{127,194,144,191,148,185,6,3},
  {125,177,142,171,149,164,7,5},{115,167,136,153,146,147,4,3},
  {103,154,124,141,132,129,5,6},{83,151,110,131,129,113,8,7},
  {71,139,92,118,124,106,7,6},{66,118,84,100,127,95,5,5},
  {67,104,82,84,117,82,4,6},{70,89,80,74,108,66,8,4},
  {64,73,74,65,88,60,4,3},{53,65,65,60,74,50,3,6},
  {42,65,52,57,57,47,3,8},{32,69,34,60,39,55,5,4},
  {28,75,24,66,19,62,7,3},{19,79,16,74,12,71,8,4},
  {14,88,12,85,10,81,7,6},{14,97,12,96,10,94,5,8},
  {19,102,18,103,17,104,6,5},{26,104,26,105,26,106,7,5},
  {30,109,29,109,28,109,6,6},{26,115,26,115,26,115,8,6}}
local crown={
  {148,203,151,203,155,203,4,3},{151,168,158,168,161,170,5,4},
  {149,144,162,144,170,146,4,4},{139,129,165,129,177,128,6,4},
  {136,111,170,111,192,111,8,6},{142,96,176,96,199,99,8,5},
  {151,80,185,80,212,90,5,6},{149,64,195,66,222,77,4,8},
  {159,49,207,54,242,69,5,7},{172,37,217,43,251,57,4,8},
  {186,34,227,31,250,42,3,5},{196,24,238,23,257,31,5,7},
  {210,18,246,18,271,29,7,8},{226,6,255,15,277,24,7,7},
  {241,4,264,16,282,16,4,6},{257,8,276,12,288,13,3,5},
  {270,11,286,7,294,14,3,7},{285,6,293,8,298,16,6,5},
  {299,9,300,13,300,18,6,7},{304,18,303,19,301,20,5,6},
  {302,27,301,26,300,25,6,7},{295,30,295,29,295,28,6,7},
  {292,26,292,26,292,26,8,7}}
local east={
  {154,222,157,222,161,222,4,2},{169,187,172,188,176,190,6,4},
  {177,165,184,167,188,172,5,4},{181,151,191,151,201,165,6,5},
  {191,136,201,136,214,161,7,4},{202,118,216,124,222,152,5,5},
  {222,110,230,119,229,140,6,3},{235,98,243,116,242,135,8,4},
  {246,86,255,113,256,139,7,6},{263,78,268,107,272,138,6,7},
  {279,78,281,96,286,130,4,7},{290,75,295,91,293,119,3,5},
  {302,78,306,89,306,113,3,4},{316,83,316,87,312,100,2,3},
  {325,78,325,83,325,90,7,4},{334,71,334,82,336,91,8,3},
  {343,71,347,85,350,93,7,4},{354,78,356,85,361,91,6,6},
  {365,77,367,81,371,86,7,6},{370,68,372,70,375,72,5,6},
  {368,61,370,60,372,59,5,4},{360,58,360,57,360,56,7,6},
  {356,63,355,63,354,63,6,7},{360,65,360,65,360,65,6,7}}

local function blade(c,stations,phase,dir)
  local nodes={}
  for i,node in ipairs(stations) do
    local x,y=node[3],node[4]
    local reach=math.sqrt((x-150)^2+(y-210)^2)/265
    local surge=phase-reach*3.1
    -- Wind bends the stalk first, then lifts the lighter rolled edge.
    local flex=max(0,(reach-.14)/.86)
    local dx=4.4*flex^2*sin(surge)
    local dy=6*flex^2*cos(surge-.5)
    if stations==crown then dy=dy+4*reach end
    if stations==east then dx=dx-3*reach end
    local out={}
    for k=1,5,2 do
      out[k]=node[k]+dx
      out[k+1]=node[k+1]+dy+flex*(k-3)*sin(surge-.9)*.54
    end
    out[7],out[8]=node[7],node[8]
    nodes[i]=out
  end
  local rib={}
  for i=1,#nodes-1 do
    local a,b=nodes[i],nodes[i+1]
    local prior,after=nodes[max(1,i-1)],nodes[min(#nodes,i+2)]
    local steps=1
    for k=1,6 do steps=max(steps,math.ceil(2.4*math.abs(a[k]-b[k]))) end
    for j=0,steps do
      local t=j/steps
      local function at(k)
        local d,e=b[k]-prior[k],after[k]-a[k]
        return a[k]+t*t*(3-2*t)*(b[k]-a[k])+.5*t*(1-t)*((1-t)*d-t*e)
      end
      local x,y,u=at(3),at(4),i+t
      rib[#rib+1]={round(x),round(y),u}
      for side=1,2 do
        local edge=side==1 and 1 or 5
        local dx,dy=at(edge)-x,at(edge+1)-y
        local w=math.sqrt(dx*dx+dy*dy)
        local count=max(1,math.ceil(w*1.65))
        local light=at(6+side)
        local sun=side==1 or dir==-1 and u>8 and u<16
        for n=0,count do
          local v=n/count
          local fold=u-1.6*v+.17*sin(v*4+u*1.7)
          local grain=v*min(31,w)*.91+.92*sin(2*fold+v*5)
          local wave=sin(4.5*fold+v*2)+.55*sin(fold*8-2.6*v)
          local tone=light+wave*.47+.6*sin(grain*.81+u)+.2*sin(grain*1.8+u*3)
          if side==2 then tone=tone-1.6*v^4 end
          if wave>1.31 and v>.3 then tone=tone+1 end
          local col=greens[min(9,max(1,round(tone)))]
          -- A curved secondary vein branches into each broad lobe.
          local branch=(u-3.1*v+.38*sin(v*4)+side*.97)%3.62
          if v<.74 and u>3.7 and u<12.5 and w>10 and branch<.12-.06*v then
            col=branch<.045 and "brass" or "lemon"
          elseif w*(1-v)<.8 then
            col=sun and (sin(3*u)>.64 and "sun" or "brass") or "weed"
          elseif w*(1-v)<1.9 and wave>.25 and sun then
            col=wave>1 and "glint" or "lemon"
          elseif v>.55 and wave>1.46 and light>6 then col="glint" end
          c:px(round(x+v*dx),round(y+v*dy),col)
        end
      end
    end
  end
  -- Drops swell under the hanging lip, then accelerate away.
  local function dew(i,k,offset)
    local x,y=round(nodes[i][k]),round(nodes[i][k+1])
    local t=(phase/(2*math.pi)+offset)%1
    if t<.35 then return end
    if t>.7 then y=y+round((t-.7)^2*260) end
    c:px(x,y+1,"rune_l")
    if t>.5 then
      c:line(x-1,y+1,x,y+2,"glint")
      c:px(x+1,y+2,"iron_l")
      c:px(x,y+3,"rune_l")
    end
  end
  if stations==west then dew(22,3,.12)
  elseif stations==crown then dew(13,5,.25) dew(22,3,.7)
  else dew(9,5,.36) dew(16,5,.95) end
  -- Stroke the whole keel before adding the narrow line of reflected sky.
  for pass=1,3 do
    for _,pt in ipairs(rib) do
      local x,y,u=table.unpack(pt)
      local r=max(0,round(3.2-.245*u))
      if pass==1 and r>0 then
        c:circle(x,y,r,u<4 and "leather_d" or "brass_d",true)
      elseif pass==2 and r>1 then
        c:circle(x,y,r-1,u>3 and "amber" or "brass_d",true)
      elseif pass==3 then
        if r>0 then
          c:px(x-dir*(r-1),y-1,sin(u*2.3)>.4 and "sun" or "honey")
        else
          c:px(x,y,u>18 and "honey" or "brass")
        end
      end
    end
  end
end

-- Broken planes on basalt. The warm rim faces the morning sky.
local function basalt(c,x,y,w,h)
  local function plane(tone,path)
    local pts={}
    for i,pt in ipairs(path) do
      pts[i]={x+round(w*pt[1]/64),y-round(h*pt[2]/32)}
    end
    c:poly(pts,tone)
  end
  plane("wet",{{0,0},{4,11},{12,19},{25,28},{32,31},{47,29},{59,18},{64,4},{62,0}})
  plane("slate",{{1,2},{6,13},{16,23},{31,31},{47,29},{57,20},{52,15},
    {55,5},{47,3},{45,8},{42,3},{23,1},{16,6},{7,2}})
  plane("blue",{{3,6},{7,15},{16,22},{31,31},{45,29},{54,22},
    {38,24},{27,20},{19,12},{17,14},{9,7},{11,12}})
  plane("facet",{{7,14},{18,24},{31,31},{43,29},{33,27},{22,20},{14,18}})
  plane("pearl",{{11,18},{24,28},{35,31},{24,26},{20,22},{15,21}})
  plane("shell",{{18,24},{25,29},{29,29},{24,27}})
  plane("wet",{{26,3},{34,19},{41,23},{36,17},{35,12},{39,15},{33,9},{30,3}})
  plane("facet",{{30,10},{33,18},{40,23},{35,18}})
  plane("blue",{{47,8},{49,20},{54,18},{52,14},{52,8}})
  plane("slate",{{58,8},{57,17},{61,12},{62,5}})
end

-- Old ribbons hanging from the holdfast. Every station carries the
-- underside radius and the tilt of the reflective upper face.
local function strap(c,points)
  for pass=1,3 do
    for i=2,#points do
      local a,b=points[i-1],points[i]
      local steps=max(math.abs(b[1]-a[1]),math.abs(b[2]-a[2]))
      for n=0,steps do
        local function at(k) return a[k]+(b[k]-a[k])*n/steps end
        local x,y,r=round(at(1)),round(at(2)),round(at(3))
        if pass==1 and r>0 then
          c:circle(x,y,r,"leather_d",true)
        elseif pass==2 and r>1 then
          c:circle(x,y,r-1,at(4)>0 and "brass_d" or "weed",true)
        elseif pass==3 then
          local b=at(4)
          if r>2 then c:px(x,y,b>1 and "amber" or "deep") end
          c:px(x,y-r+1,b>1.75 and "sun" or b>1 and "honey" or b>0 and "brass" or "fern")
        end
      end
    end
  end
end

local function bed(c)
  basalt(c,28,246,86,28)
  basalt(c,116,247,114,42)
  basalt(c,192,248,84,29)
  basalt(c,3,248,80,31)
  basalt(c,71,248,69,21)
  strap(c,{{5,245,0,0},{15,229,4,1},{29,222,4,2},{61,219,3,1},{72,226,5,-1},{85,242,1,1}})
  strap(c,{{27,227,0,0},{46,213,3,2},{53,212,4,2},{64,216,3,1},{77,231,4,0},{90,239,1,-1}})
  strap(c,{{68,247,0,-1},{61,230,4,-1},{53,224,4,1},{40,223,2,2},{30,228,0,1}})
  strap(c,{{62,221,0,0},{79,215,4,1},{87,217,3,2},{96,225,2,-1},{115,221,4,1},{132,225,4,1}})
  strap(c,{{151,226,5,-1},{175,212,4,2},{187,210,3,1},{211,219,5,0},{224,243,1,1}})
  strap(c,{{191,217,0,1},{215,217,3,2},{238,222,4,-1},{244,240,1,1},{254,246,0,0}})
  strap(c,{{154,228,3,1},{138,201,4,0},{129,199,3,2},{116,207,3,1},{111,222,2,1},{104,226,0,1}})
end

-- Gas bladders grow alternately from the stipes. The lower ones hide
-- the stems crossing beneath the blades.
local function bladders(c)
  local function sprig(x,y,k,j,d)
    local mx=round((x+k)/2)-d
    local my=round((y+j)/2)-2
    for side=0,2 do
      c:path({{x-side,y},{mx-side,my},{k-side,j}},({"leather_d","brass_d","honey"})[side+1])
    end
    local function fill(tone,shape)
      local pts={}
      for i,pair in ipairs(shape) do pts[i]={k+pair[1]*d,j+pair[2]} end
      c:poly(pts,tone)
    end
    fill("brass_d",{{0,1},{-2,-1},{-2,-6},{1,-10},{5,-12},{6,-14},{6,-6},{3,-1}})
    fill("amber",{{0,-1},{-1,-5},{2,-10},{5,-11},{5,-6},{3,-3}})
    fill("honey",{{0,-3},{0,-7},{3,-10},{4,-8},{2,-4}})
    c:line(k+d,j-7,k+3*d,j-10,"lemon")
    c:px(k+d,j-8,"glint")
    c:px(k+3*d,j-9,"sun")
  end
  sprig(146,191,139,185,1)
  sprig(146,171,140,159,-1)
  sprig(128,142,126,133,-1)
  sprig(164,132,162,120,-1)
  sprig(157,157,174,138,1)
  sprig(159,157,169,154,1)
  sprig(179,147,197,137,1)
  sprig(169,193,191,181,1)
  sprig(174,190,183,190,1)
end

local function holdfast(c)
  strap(c,{{158,222,5,-1},{178,219,3,0},{193,222,4,1},{201,240,3,-1},{211,245,0,-1}})
  strap(c,{{151,224,4,0},{169,222,4,1},{179,227,3,0},{183,240,4,-1},{194,246,0,1}})
  strap(c,{{168,185,1,0},{154,202,4,2},{142,213,5,1},{132,225,4,0},{129,242,2,1},{124,246,0,0}})
  strap(c,{{146,201,4,-1},{135,216,5,2},{122,220,4,2},{113,228,3,1},{110,238,0,1}})
  strap(c,{{155,221,3,2},{143,225,4,1},{143,234,3,-1},{150,242,1,1},{149,247,0,1}})
  strap(c,{{159,220,4,1},{166,233,4,-1},{163,241,2,1},{157,246,0,0}})
  strap(c,{{166,203,3,1},{155,217,5,0},{149,222,4,-1},{141,232,0,1}})
  strap(c,{{137,209,0,1},{126,212,3,1},{118,225,2,2},{104,229,2,1},{94,240,0,-1}})
  -- Crusts of pale shells interrupt the basalt seams.
  for _,pt in ipairs({{44,236},{48,234},{51,237},{88,230},{96,228},
      {121,235},{124,231},{199,243},{204,242},{229,234},{233,236},{255,240}}) do
    c:grid(pt[1],pt[2],{".ss..","plp..","bbbp.","..wb."},
      {s="shell",p="pearl",l="slate",b="facet",w="wet"})
  end
  -- Violet roe follows the weight of the sagging strand.
  c:path({{139,213},{145,220},{158,226},{168,224},{176,213}},"coat")
  for _,egg in ipairs({{141,215,2},{145,220,3},{151,223,3},{158,225,4},
      {166,224,3},{172,220,3},{175,214,2},{174,210,1}}) do
    local x,y,r=table.unpack(egg)
    c:circle(x,y,r,"berry",true)
    if r>1 then c:circle(x,y-1,r-1,"iris",true) end
    c:px(x-1,y-1,"lilac")
    c:px(x,y-r+1,"glint")
    if r>2 then c:line(x+1,y+1,x+2,y,"lilac") end
  end
end

for f=1,12 do
  local c=s:cel("Wrack",f)
  local phase=math.pi*(f-1)/6
  bed(c)
  blade(c,west,phase,-1)
  blade(c,crown,phase-.85,1)
  blade(c,east,phase-1.7,1)
  bladders(c)
  holdfast(c)
end
s:duration(200)
s:tag("Loop",1,12)
return s
