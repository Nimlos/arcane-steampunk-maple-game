-- Alder Bank · 472 × 260, healthy riverside wood in side elevation.
-- The fork and the root arch point towards town. Local floor y260.
local palette = {table.unpack((require("palette")))}
local function ramp(name, colours)
  local names = {}
  for i, colour in ipairs(colours) do
    names[i] = name .. i
    palette[#palette+1] = {names[i], "#" .. colour}
  end
  return names
end
local wood = ramp("grain", {"211e32","302838","43343b","594243","775444","936844",
                             "b5824a","df9e4f","ffc569","ffe296","fff4bd"})
local wet = ramp("pool", {"202134","2a303d","364040","46514a","566359","74826a","99a77a"})
local green = ramp("alder", {"133435","164834","246132","457923","69931c",
                             "92b01b","b9cd20","e2e934","fff66e","ffffaa"})
local W,H = 472,260
local s = px.sprite{w=W,h=H,palette=palette}
local c = s:layer("Crooked alder")
local floor, ceil, sin, sqrt = math.floor, math.ceil, math.sin, math.sqrt
local min, max = math.min, math.max
local function round(a) return floor(a+.5) end
local function value(colours, k) return colours[max(1,min(#colours,round(k)))] end

-- Like the Fern Route trunk, measure bark grooves along the centreline.
-- The last control on each point is the radius of that section of wood.
local function limb(points, sun, moss)
  local field, length = {},0
  for i=1,#points-1 do
    local a,b,d,e=points[max(i-1,1)],points[i],points[i+1],points[min(i+2,#points)]
    local function curve(j,t)
      local u,v,w,z=a[j],b[j],d[j],e[j]
      return v+.5*t*(w-u+t*(2*u-5*v+4*w-z+t*(3*v-3*w+z-u)))
    end
    local n=ceil(1.6*sqrt((d[1]-b[1])^2+(d[2]-b[2])^2))
    for j=0,n do
      local t=j/n
      local x,y,r=curve(1,t),curve(2,t),curve(3,t)
      local vx,vy=curve(1,t+.001)-x,curve(2,t+.001)-y
      length=length+sqrt(vx*vx+vy*vy)*1000/n
      for row=max(0,ceil(y-r)),min(H-1,floor(y+r)) do
        for col=max(0,ceil(x-r)),min(W-1,floor(x+r)) do
          local dx,dy=(col-x)/r,(row-y)/r
          local dist=dx*dx+dy*dy
          local id=row*W+col
          if dist<=1 and (not field[id] or field[id][1]>dist) then
            field[id]={dist,dx,dy,length,r,vx*dy>vy*dx and 1 or -1}
          end
        end
      end
    end
  end
  for id,p in pairs(field) do
    local x,y=id%W,id//W
    local dist,dx,dy,u,r,side=table.unpack(p)
    local v=sqrt(dist)*side
    local edge=r*(1-math.abs(v))
    local light=-.71*dx-.71*dy
    local grain=v*(.75*r+2.6)+.82*sin(u*.14+3*v)+1.2*sin(.066*u)+.21*sin(.51*u+v)
    local ridge=sin(grain)+.56*sin(2.42*grain+.07*u)
    local crack=sin(grain*2.7+.13*u)+.36*sin(.66*u-1.6*grain)
    local fleck=sin(.91*x-.73*y)*sin(.31*y+.62*x)
    local sunspot=max(0,sin(.081*x-.037*y)+.55*sin(.33*grain+.12*u)+.2*fleck)
    local k=4.94+sun+3.16*light+1.12*ridge+.63*fleck+.57*sin(.39*u+grain)
    if crack<-.93 then k=k-1.6 end
    if light>.18 then k=k+2.55*sunspot*(ridge+.83) end
    if edge<.8 then k=light>.52 and k+.5 or 1.4 end
    local colour=value(wood,k)
    -- Cool reflected river light falls across the lower plane of the arm.
    if light<-.32 and edge>.8 and ridge>-.65 then
      colour=value(wet, k+.92+1.4*max(0,dx))
    end
    if moss and light>.18 and edge<moss+1.4*sin(u*.22)+sin(u*.52)+1.6*fleck then
      colour=value(green,3.8+sun+2.75*light-.55*edge+1.3*fleck+sin(u*.32))
    end
    c:px(x,y,colour)
  end
end

-- Crown branches and the long arm carrying the water.
limb({{119,121,17},{170,94,15},{243,84,12},{291,46,9},{339,17,7},
      {362,15,5},{382,9,3},{423,15,1}},-.85,2)
limb({{317,30,4},{326,17,3},{321,-8,2}},-.9)
limb({{341,16,5},{351,25,3},{371,34,2},{391,28,1}},-.6)
limb({{66,240,26},{110,166,35},{133,121,26},{166,104,17},{209,111,12},
      {248,110,10},{289,114,9},{332,122,8},{360,119,6},{400,109,5},
      {432,113,3},{465,122,1}},-.56,5)
limb({{150,55,14},{185,35,12},{213,29,9},{242,14,7},{264,14,4},{281,-6,2}},-.26,2)
limb({{237,16,4},{255,19,3},{268,29,2},{280,31,1}},-.8)
limb({{167,46,12},{151,29,6},{120,18,4},{92,15,2},{50,10,1}},-.3,1)

-- Interwoven roots surround the bright opening beneath the far buttress.
limb({{59,274,18},{114,231,32},{159,242,22},{201,263,7}},-1.07,2)
limb({{128,153,13},{140,191,16},{176,227,12},{203,238,8},{225,264,4}},-.68,4)
limb({{48,270,5},{65,241,16},{81,195,17},{77,148,19},{103,107,17},
      {136,72,16},{168,25,14},{195,-20,11}},.1,5)
limb({{6,266,3},{20,254,9},{36,235,10},{64,216,9},{71,192,6},{70,147,1}},.23,2)
limb({{77,271,20},{105,223,31},{96,162,36},{114,110,30},{150,58,25},
      {183,9,18},{204,-24,14}},.14,4)
limb({{91,103,1},{77,124,7},{70,148,11},{84,173,10},{94,218,14},{74,261,8}},.46,2)
limb({{211,269,4},{184,250,10},{160,232,13},{127,197,17},{115,158,17},
      {127,120,14},{163,103,7},{195,109,1}},-.27,4)
limb({{114,173,3},{136,214,11},{169,242,8},{174,265,3}},-.37,2)
limb({{172,270,3},{142,241,9},{117,203,17},{95,151,15},{106,113,11},
      {141,75,7},{156,39,1}},.38,1)
limb({{90,140,1},{106,171,8},{119,209,13},{109,233,14},{83,246,11},{52,265,5}},.6,4)
limb({{113,227,3},{118,249,8},{116,261,4}},-.42,1)
limb({{84,247,2},{69,250,4},{44,262,2}},.24,2)
-- The level shelf is a separate overlay. Carry its weight back into the bole.
limb({{9,170,2},{35,176,7},{64,177,10},{91,187,12},{101,204,9},{98,226,1}},-.15,2)
limb({{47,173,1},{27,183,3},{9,182,1}},-.24)

-- Broad, serrated leaves. The far half folds away from the light at
-- the midrib. Give larger blades a broken line of paired secondary veins.
local function leaf(x,y,dx,dy,light)
  local length=sqrt(dx*dx+dy*dy)
  local radius=.36*length
  for row=floor(min(0,dy)-radius),ceil(max(0,dy)+radius) do
    for col=floor(min(0,dx)-radius),ceil(max(0,dx)+radius) do
      local t=(col*dx+row*dy)/(length*length)
      if t>=0 and t<=1 then
        local v=(row*dx-col*dy)/length-.065*length*sin(t*math.pi)
        local width=radius*(sin(math.pi*t)^.65)*(1.08-.32*t)
        local rib=(t*4.5-2*math.abs(v)/radius)%1
        local edge=width+.65*rib-math.abs(v)
        if edge>0 then
          local side=(dx-dy)*v<0 and 1 or -1
          local k=light+.77*side+.62*sin(t*math.pi)
          if edge<.85 then k=k+side*1.1-.72
          elseif math.abs(v)<.53 then k=light+1.85-3*t
          elseif rib<.25 and length>12 then k=k+.93 end
          c:px(x+col,y+row,value(green,k))
        end
      end
    end
  end
end

-- Bend a leafy shoot through its joints. Each node carries a pair of
-- leaves that becomes shorter towards the tip.
local function shoot(light,size,points)
  c:path(points,wood[2])
  for i=2,#points do
    local x,y=table.unpack(points[i])
    local dx,dy=x-points[i-1][1],y-points[i-1][2]
    local scale=size*(1.15-.39*i/#points)/sqrt(dx*dx+dy*dy)
    local u,v=dx*scale,dy*scale
    local k=light+sin(x*.22+y*.16)
    leaf(x,y,.37*u-.89*v,.37*v+.89*u,k)
    leaf(x,y,.58*u+.79*v,.58*v-.79*u,k+.7)
    if i==#points then leaf(x,y,u,v,k+1.4) end
  end
end
-- Crown spills in from above the crop. Leave daylight between the forks.
shoot(4,17,{{15,-13},{12,8},{7,26},{14,43},{6,58},{15,78},{30,87}})
shoot(5,16,{{49,-4},{40,10},{47,24},{49,37},{64,51}})
shoot(4,21,{{5,2},{24,6},{47,12},{61,9},{86,16}})
shoot(4,16,{{61,9},{64,26},{75,35}})
shoot(5,18,{{124,18},{104,12},{88,2},{76,-8}})
shoot(6,14,{{152,29},{135,12},{121,4},{106,11}})
shoot(4,17,{{43,9},{23,19},{12,32},{15,48}})
shoot(6,15,{{46,16},{37,36},{26,50},{34,65}})
shoot(5,17,{{208,30},{215,10},{233,6},{245,-5}})
shoot(5,15,{{264,12},{281,14},{297,5},{314,6}})
shoot(4,15,{{257,19},{265,30},{278,36}})
shoot(5,17,{{321,4},{339,0},{354,5},{366,-5}})
leaf(242,11,8,-14,5)
leaf(381,8,-10,-11,5)
shoot(5,13,{{356,27},{370,32},{385,22}})
shoot(4,17,{{380,9},{395,2},{412,8},{427,5},{447,9}})
shoot(5,15,{{397,11},{408,23},{422,30},{444,27},{455,36}})
shoot(5,12,{{414,26},{420,42}})
-- Small shoots hang below the long branch, clear of the player's head.
shoot(4,11,{{157,114},{164,124},{166,133}})
shoot(4,11,{{251,116},{264,122},{271,131},{279,132}})
shoot(4,13,{{353,121},{366,126},{384,133},{398,132},{409,141}})
shoot(4,12,{{369,126},{375,143}})
shoot(3,10,{{364,125},{358,137}})
shoot(4,10,{{421,112},{434,122},{447,124}})
shoot(5,10,{{40,176},{26,184},{16,191},{11,199}})
-- New growth around the foot.
shoot(3,11,{{176,240},{187,228},{199,228},{209,218}})
shoot(3,12,{{193,251},{206,241},{218,242},{227,236}})
shoot(3,10,{{156,226},{161,211},{171,207},{175,202}})
shoot(2,13,{{83,247},{90,233},{87,225},{93,218}})
shoot(3,11,{{145,259},{149,248},{161,243},{169,245}})
shoot(3,9,{{111,258},{119,247},{128,242}})
shoot(3,9,{{53,258},{48,250},{52,243}})

-- Wet moss grows in staggered pads along the ledges. Short strands drape
-- around each one, exposing chips of the bark between clumps.
local function pad(x,y,r,slope,drop,sun)
  for i=-r,r do
    local h=1-(i/r)^2
    local u=x+i
    local v=y+round(i*slope-h*2+sin(u*.9)+.6*sin(i*2.7))
    local tail=round(h*(3+drop*(.5+.5*sin(u*1.73+.24*y))^4))
    c:line(u,v,u,v+tail+1,green[1])
    for j=0,tail do
      local k=5.1+sun+sin(u*2.7-j*.8)+.68*sin(u*.63+j)-3.4*j/(tail+1)
      c:px(u,v+j,value(green,k))
      if j%4==2 then c:px(u-1,v+j-1,value(green,k+.83)) end
    end
    if i%3==0 then c:line(u-1,v,u,v-1,value(green,6.6+sun+sin(u))) end
  end
end
pad(77,119,6,-1.2,12,.6)
pad(90,112,4,-.92,16,-.3)
pad(133,66,8,-.81,5,.3)
pad(153,45,6,-.64,4,-.1)
pad(155,97,11,-.34,6,.45)
pad(178,93,13,.1,11,1.1)
pad(211,101,9,.03,4,-.4)
pad(243,103,12,-.06,5,-.4)
pad(273,106,11,.12,4,.02)
pad(303,112,7,.25,3,.2)
pad(357,115,8,-.22,5,-.4)
pad(397,107,4,-.08,3,-.6)
pad(137,193,7,.88,7,-.6)
pad(147,201,7,.82,8,-.1)
pad(179,234,9,.65,6,-.7)
pad(89,241,12,-.39,4,1.1)
pad(64,251,9,-.45,3,.5)
pad(122,238,3,.92,6,-.46)
pad(31,233,6,-.68,3,.52)
-- Folded leaflets catch light on the two oldest pads.
shoot(5,7,{{180,93},{176,96},{175,101}})
shoot(5,7,{{79,115},{75,119},{73,126}})
shoot(4,8,{{149,202},{152,208},{159,211}})
return s
