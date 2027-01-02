-- Veyra's hanging garden. A yellow-green crown leans over the florist's bench.
-- One static side elevation, 248 × 236 at the western end of the market.
-- Visual target: veyra-v3
local palette = {table.unpack((require("palette")))}
local function ramp(name, colours)
  local shades = {}
  for hex in colours:gmatch("%x+") do
    local tone = name..(#shades+1)
    shades[#shades+1] = tone
    palette[#palette+1] = {tone,"#"..hex}
  end
  return shades
end

-- Keep the marble, brass and rose petals close to the fruit exchange.
local stone = ramp("marble", "241e39 323058 424676 5a6093 777db0 989dc4 b9bbda d8cdd9 ead6cf ffe5ce fff3d4 fffef1")
local gold = ramp("gilt", "402039 743639 a85229 d97a24 fba825 ffda58 fff399 ffffdf")
local wood = ramp("lacquer", "2b1d3e 552943 793940 a94f33 cd7340 ef994e ffc06a ffe5a6")
local glass = ramp("jade", "172740 18375e 105672 027f82 02ab99 3dd4af 9ff5bd e6ffdf")
local dusk = ramp("recess", "221c39 322846 3e3654 4b4569 5e5477 7e6386 967184")
local bark = ramp("bole", "231b35 382942 51354c 704454 95585a c78066 efa674 ffde90")
local green = ramp("leaves", "152645 123d4c 185349 326f34 669726 9bc112 d7e311 f5f40f fff949 ffffb5")
local rose = ramp("rose", "412455 703788 ac50b3 e66dcb ffb0dd ffe3f1 fffcf2")
local red = ramp("poppy", "672040 98254a d63057 fb4a60 ff855f ffce74 fff3ce")
local honey = ramp("honey", "662934 a44324 d9641d ff9612 ffcc29 ffee7e fffdd2")
local s = px.sprite{w=248,h=236,palette=palette}
local c = s:layer("structures")
local curves = require("arcane.curves")
local ink = stone[1]
local floor, abs, sqrt, cos, sin = math.floor, math.abs, math.sqrt, math.cos, math.sin
local min, max = math.min, math.max
local function round(x) return floor(x+.5) end
local function tone(r,k) return r[min(#r,max(1,round(k)))] end
local function rows(x,y,w,r,t)
  for i,v in ipairs(t) do c:fill(x,y+i-1,w,1,r[v]) end
end
local function cols(x,y,h,r,t)
  for i,v in ipairs(t) do c:fill(x+i-1,y,1,h,r[v]) end
end

-- A spray has a dark underside and paired leaves that turn towards the sun.
local function spray(x,y,k,flip)
  local d = flip and -1 or 1
  c:line(x-d,y,x+2*d,y+1,tone(green,k-2))
  c:line(x,y-1,x+d,y,tone(green,k-1))
  c:line(x-d,y,x-2*d,y+1,tone(green,k-1))
  c:line(x+d,y-2,x+2*d,y-1,tone(green,k))
  c:line(x,y-1,x+2*d,y-2,tone(green,k+1))
  c:line(x,y-1,x-2*d,y-2,tone(green,k))
  c:line(x-d,y-1,x-2*d,y-1,tone(green,k))
  c:line(x-d,y-2,x-2*d,y-3,tone(green,k+1))
end

-- Layered fans. Keep the warmest leaf pairs on the broken upper face.
local function fan(x,y,w,h,light)
  local seed = x*7+y*31+w*17
  local function scatter(n)
    seed = (seed*48271)%2147483647
    return seed%n
  end
  for i=0,8 do
    local u = (i-4)/5
    local v = sqrt(1-u*u)
    local ax,ay = x+round(w*u),y+scatter(4)-1
    c:ellipse(ax,ay,w*.25,h*v,tone(green,light-6+scatter(2)),true)
    c:ellipse(ax-1,ay-h*v*.4,w*.25,h*v*.68,tone(green,light-4+scatter(2)),true)
  end
  for j=h+1,-h-1,-3 do
    local size = round(w*sqrt(max(0,1.15-(j/(h+1))^2)))
    local a = -size+scatter(4)
    while a<=size+1 do
      local b = j+scatter(4)-1
      local k = light-2.6-3.1*b/h-a/w+scatter(3)-1
      if j>0 and scatter(5)==0 then k=k+2 end
      spray(x+a,y+b,min(k,light+1),scatter(2)==1)
      a = a+3+scatter(4)
    end
  end
  -- Small groups of sunlit leaves lie across the larger cool masses.
  for i=1,w//2+1 do
    local a,b = scatter(w*2)-w,scatter(h+4)-h
    local k = light-.2-b/h+scatter(3)-1
    if i%3==0 then k=k-2 end
    if abs(a)/w+abs(b)/h < 1.65 then
      local ax,ay = x+a,y+b
      local dir = i%2==0 and 1 or -1
      for j=0,scatter(3)+1 do
        spray(ax,ay,k-j*.6,dir==1)
        ax=ax+dir*(2+scatter(3))
        ay=ay+scatter(4)-1
      end
    end
  end
end

local function fans(list)
  for _,p in ipairs(list) do fan(table.unpack(p)) end
end

-- The narrower branches taper into forks in the canopy. Lay a warm glint
-- along the ridges of the thicker limbs where light comes through the leaves.
local function bough(a,b,d,e,r,t)
  local p = curves.cubic(a,b,d,e,100)
  for j=0,2 do
    for i,q in ipairs(p) do
      local u=(i-1)/100
      local w=r*(1-u)+t*u
      if j==0 then c:circle(q[1],q[2],w,bark[1],true)
      elseif j==1 and w>=1.15 then c:circle(q[1],q[2],w-.95,bark[3],true)
      elseif j==2 and w>=1.8 then
        local k=round(w*.38)
        c:circle(q[1]-k,q[2]-k,max(.1,w*.26),tone(bark,4.7+sin(u*14)),true)
      end
    end
  end
end
-- Broad sun-facing leaf clusters give a yellow rim to the tallest shoots.
local function glints(x,y,k)
  c:grid(x-5,y-3,{
    "...bb...a..",
    "aa..bb.aa..",
    ".ac..cc..aa",
    "..dd.bbaabc",
    ".aabc.cdd..",
    "abdd..cbba.",
    ".....d..ca."},
    {a=tone(green,k+1),b=tone(green,k),c=tone(green,k-1),d=tone(green,k-4)})
end

local function tree()
  fans({
    {38,56,22,14,6},{51,42,21,11,6},{77,67,30,11,5},
    {88,46,26,13,6},{107,43,23,11,6},{131,38,25,11,5},
    {159,40,26,12,6},{172,53,18,8,5},{203,43,20,10,6},
    {50,105,19,10,5},{30,92,16,10,6},{93,103,23,9,5},
    {119,89,22,11,5},{153,98,25,10,6}
  })
  bough({43,156},{29,122},{36,96},{16,85},6,1)
  bough({31,113},{28,99},{50,95},{51,76},3,1)
  bough({58,124},{90,74},{148,96},{176,99},6,1)
  bough({97,94},{127,81},{123,67},{134,60},3,1)
  bough({128,90},{147,89},{152,75},{169,78},3,1)
  bough({59,109},{56,88},{40,61},{17,51},5,1)
  bough({45,73},{44,53},{42,55},{28,34},3,1)
  bough({67,94},{71,65},{99,34},{90,18},5,1)
  bough({78,65},{64,52},{75,41},{67,33},3,1)
  bough({90,37},{112,24},{111,29},{131,16},3,1)
  bough({117,58},{156,33},{198,58},{224,45},5,1)
  bough({169,46},{177,44},{179,33},{194,33},3,1)
  bough({139,49},{153,33},{132,27},{156,10},3,1)
  bough({92,68},{108,47},{117,48},{119,26},4,1)

  -- Twisted bole with an open fork and long planes of split bark.
  local function plane(k,p) c:poly(p,bark[k]) end
  plane(1,{{10,209},{25,196},{35,178},{30,144},{36,122},{52,95},{61,71},{65,59},
    {82,45},{71,64},{67,81},{89,64},{119,53},{145,43},{127,57},{100,69},
    {85,82},{72,101},{68,114},{90,108},{113,93},{144,89},{121,98},{99,113},
    {87,123},{68,136},{59,156},{61,172},{73,191},{98,204},{102,214},{19,214}})
  plane(3,{{18,207},{28,195},{37,177},{32,145},{37,124},{54,96},{62,74},{66,60},
    {77,51},{69,64},{65,86},{94,64},{131,51},{105,64},{83,81},{69,107},
    {65,118},{91,109},{110,97},{128,92},{97,113},{79,125},{65,138},{57,156},
    {60,175},{72,192},{94,204},{74,205},{52,195},{42,202}})
  plane(5,{{34,168},{33,143},{39,124},{54,100},{64,75},{60,97},{46,119},{39,142}})
  plane(6,{{36,148},{39,125},{51,109},{42,125},{39,138}})
  plane(4,{{39,137},{47,118},{66,87},{83,75},{65,95},{54,118},{51,129},{50,113}})
  plane(5,{{63,96},{82,76},{96,65},{116,58},{90,72},{71,92},{62,110},{55,117}})
  plane(2,{{50,144},{56,121},{63,111},{60,125},{70,119},{57,131}})
  plane(5,{{49,141},{67,118},{85,113},{98,106},{86,117},{66,126},{57,132}})
  plane(4,{{43,164},{54,139},{67,127},{87,117},{67,133},{57,151},{57,158},{53,147}})
  plane(2,{{56,156},{61,177},{77,197},{91,203},{74,203},{62,195},{52,182}})
  plane(5,{{48,164},{51,149},{53,169},{59,183},{72,197},{63,192},{54,182}})
  plane(4,{{24,202},{37,181},{39,145},{42,134},{43,163},{38,188}})
  plane(6,{{31,194},{37,180},{39,163},{40,174},{37,185}})
  plane(2,{{34,202},{42,182},{45,161},{47,181},{44,191},{51,184},{62,197},{48,193}})
  plane(5,{{34,203},{43,191},{47,172},{52,187},{46,184},{45,193}})
  plane(6,{{69,88},{87,72},{79,81}})
  plane(6,{{56,135},{66,122},{81,117},{70,123}})
  c:path({{43,148},{46,139},{45,133},{42,140},{41,151}},bark[2])
  c:path({{47,129},{49,120},{56,107}},bark[2])
  c:path({{40,201},{47,195},{61,202}},bark[1])
  c:path({{51,163},{54,178},{64,191}},bark[3])
  c:path({{34,166},{32,148},{36,133}},bark[7])
  c:path({{61,131},{70,125},{79,122}},bark[7])
  c:path({{51,160},{52,170},{56,178}},bark[7])
  c:path({{41,134},{46,122},{51,116}},bark[7])

  -- Raised grain, small knots and a few patches of direct sun.
  plane(2,{{45,182},{48,160},{47,149},{50,142},{48,157},{51,165},{48,161}})
  plane(2,{{35,177},{36,158},{38,148},{39,137},{41,129},{40,141},{37,151}})
  plane(2,{{64,141},{59,152},{58,164},{57,151}})
  plane(2,{{48,156},{52,146},{60,137},{51,148}})
  plane(2,{{65,100},{74,87},{93,70},{71,94}})
  plane(6,{{54,107},{60,97},{58,103}})
  plane(6,{{66,84},{69,68},{71,64}})
  plane(6,{{77,84},{85,76},{91,73}})
  plane(6,{{40,137},{49,119},{50,124},{44,129}})
  plane(4,{{35,181},{38,171},{41,168},{38,174}})
  plane(3,{{40,190},{42,186},{45,175},{44,185}})
  plane(6,{{49,175},{48,170},{49,165},{51,179}})
  plane(6,{{61,179},{65,185},{74,193},{66,184}})
  c:path({{43,148},{42,145},{44,139},{44,143},{43,145}},bark[6])
  c:path({{38,151},{37,163},{38,166}},bark[5])
  c:path({{44,162},{44,154},{49,137}},bark[4])
  c:path({{41,168},{44,172},{47,169}},bark[2])
  c:path({{46,163},{47,168},{45,176}},bark[5])
  c:path({{61,145},{69,133},{78,128}},bark[4])
  c:path({{52,146},{55,142},{61,136}},bark[5])
  c:path({{51,138},{54,130},{63,119}},bark[3])
  c:path({{58,176},{63,186},{61,181}},bark[4])
  c:path({{57,160},{57,165},{60,174}},bark[2])
  c:path({{49,114},{60,95},{62,85}},bark[4])
  c:path({{90,117},{97,111},{103,106}},bark[5])
  c:path({{95,68},{102,65},{108,60}},bark[6])
  c:path({{42,131},{48,124},{49,120}},bark[7])
  c:path({{61,125},{60,128},{65,122}},bark[7])
  c:path({{36,188},{38,182},{38,178}},bark[7])
  c:path({{33,156},{34,148},{36,144}},bark[6])
  c:path({{34,147},{36,143},{39,132}},bark[7])
  c:path({{35,144},{36,141},{38,136}},bark[8])
  c:path({{39,188},{39,190},{37,193}},bark[6])
  c:path({{49,175},{51,180},{55,185}},bark[6])
  c:path({{49,169},{51,177},{52,177}},bark[7])
  c:path({{63,94},{70,86},{76,82}},bark[7])
  bough({94,68},{122,53},{130,72},{163,50},2,.4)
  bough({128,61},{139,63},{152,51},{148,38},2,.7)
  bough({169,46},{178,62},{190,61},{204,58},3,.8)
  bough({82,121},{106,94},{141,106},{166,93},3,.5)
  bough({33,144},{47,102},{16,102},{15,85},2,.8)
  bough({64,132},{83,104},{55,102},{62,80},2,.8)
  bough({52,141},{73,115},{92,125},{117,117},2,.7)
  bough({93,121},{107,120},{112,110},{120,103},1,.5)
  bough({28,112},{9,106},{16,98},{10,87},1,.5)
  bough({42,58},{23,84},{25,58},{11,51},2,.5)
  fans({
    {23,89,13,8,8},{21,81,10,7,9},{35,85,11,6,7},
    {49,73,13,8,7},{64,63,12,6,7},{34,54,18,9,7},{25,44,12,7,9},
    {40,37,18,9,8},{61,43,19,9,7},{75,27,19,10,8},{58,26,15,7,9},
    {97,27,16,11,8},{119,31,18,9,7},{116,18,16,8,9},{87,16,14,7,9},
    {139,21,18,9,8},{156,32,14,8,7},{173,25,19,10,8},{154,15,13,7,9},
    {194,34,17,11,7},{187,24,12,6,9},{213,39,14,7,8},{223,48,13,7,8},
    {137,65,13,6,7},{146,72,16,7,8},{161,80,15,7,8},{175,91,14,6,9},
    {100,88,18,9,8},{81,95,11,7,8},{115,84,11,6,9},
    {96,118,7,4,6},{111,116,6,4,7},
    {53,116,11,6,6},{38,112,12,7,8},{32,106,11,6,9}
  })
  for _,p in ipairs({
    {38,38,8},{54,28,8},{68,21,8},{82,17,9},{106,17,8},
    {117,16,9},{151,10,9},{159,14,9},{172,22,9},{186,20,9},
    {192,23,9},{198,29,8},{214,33,8},{223,40,9},{228,44,9},{232,48,8},
    {206,37,8},{180,87,9},{152,69,8},{141,62,9},{130,62,8},
    {96,84,8},{81,91,9},{32,81,8},{23,78,9},{25,107,9}
  }) do glints(table.unpack(p)) end
  for _,p in ipairs({
    {67,113,4},{69,111,6},{72,110,7},{65,114,4},
    {40,129,4},{40,126,5},{34,136,3},{34,134,5},{35,135,6},
    {58,154,4},{61,152,5},{63,151,6},{60,148,6},
    {23,194,5},{24,192,6},{27,194,7},{51,192,5},
    {70,67,4},{73,65,6},{77,65,5},
    {195,59,3},{191,57,4},{200,57,4}
  }) do spray(p[1],p[2],p[3],p[1]%2==0) end
end

-- Slender strings of blossoms and scattered blooms with sunlit upper petals.
local function flower(x,y,r,k)
  c:grid(x-2,y-2,{".aa..","abbaa","bcsba",".bca.",".aa.."},
    {a=tone(r,k-3),b=tone(r,k),c=tone(r,k-1),s=gold[6]})
  c:px(x-1,y-2,tone(r,k+1))
  c:px(x+1,y-1,tone(r,k+1))
end
local function buds(x,y,r,k)
  c:grid(x-1,y-1,{".ab","bac",".c."},
    {a=tone(r,k),b=tone(r,k-1),c=tone(r,k-3)})
end
local function strand(x,y,h,r,dir)
  local p=curves.cubic({x,y},{x+dir*6,y+h*.25},{x-dir*3,y+h*.6},{x+dir*2,y+h},h)
  c:path(p,r and rose[2] or green[2])
  for i=h,1,-2 do
    local u,v=table.unpack(p[i])
    local d = ((i//2)%2==0 and 1 or -1)
    local k = round(6.7-i/h*3+(d<0 and .7 or 0))
    if r then
      if i<h*.52 and i%4<2 then flower(u+d,v,r,k)
      else buds(u+d,v,r,k) end
    else
      if i<h*.75 then spray(u+d,v,k-1,d>0)
      else c:line(u,v,u+d,v+1,tone(green,k)) end
    end
  end
  if r then buds(x+dir*2,y+h,r,5) end
end
local function garland(x,y,w,r)
  for a=-w,w,2 do
    local b=round(2*cos(a*.32+y)+a*a/(w*w)*3)
    spray(x+a,y+b+2,3+((a+y)%3),a>0)
    spray(x+a-1,y+b-1,5+((a+x)%3),a<0)
    if a%5~=0 then
      local k=5+(a+y)%3
      if a%3==0 then flower(x+a,y+b-1,r,k)
      else buds(x+a,y+b-2,r,k) end
    end
  end
end
local function cascade(x,y,w,h,r)
  strand(x-w+3,y,floor(h*.6),nil,-1)
  strand(x+w-4,y,floor(h*.72),nil,1)
  strand(x-3,y,round(h*.56),r,1)
  strand(x+3,y,round(h*.64),r,-1)
  strand(x-w//2,y,round(h*.75),r,-1)
  strand(x,y,h,r,1)
  strand(x+w//2,y,round(h*.53),r,1)
  garland(x,y,w,r)
  for a=-w+2,w-1,4 do
    local b=round(2*cos(a*.32+y)+a*a/(w*w)*3)
    flower(x+a,y+b-1,r,6+((a+w)//4)%2)
    if a%3~=2 then buds(x+a-1,y+b+2,r,6) end
  end
end

-- Enamel cradles on thin brass chain. Each planter has a little drain at
-- the bottom, a rolled brass lip and two loops for the sling.
local function basket(x,y,top,bloom,metal)
  local split=top+8
  cols(x-1,top,9,gold,{1,6,2})
  c:circle(x,top,3,gold[1],true)
  c:circle(x,top,2,gold[5],true)
  c:circle(x,top,1,gold[2],true)
  c:line(x-1,top-2,x+1,top-2,gold[8])
  for j=top+2,split,3 do c:fill(x-1,j,3,1,gold[3]) end
  for _,d in ipairs({-1,1}) do
    local endX=x+13*d
    c:line(x,split,endX,y,gold[1])
    c:line(x+1,split,endX+1,y,gold[6])
    c:line(x+2,split,endX+2,y,gold[2])
    c:circle(endX,y,2,gold[1],true)
    c:circle(endX,y,1,gold[6],true)
  end
  c:circle(x,split,3,ink,true)
  c:circle(x,split,2,gold[5],true)
  c:circle(x,split,1,gold[2],true)
  c:px(x-1,split-1,gold[8])
  c:circle(x,y+15,2,gold[1],true)
  c:circle(x,y+14,1,gold[6],true)
  rows(x-3,y+10,7,gold,{1,6,4,1})
  for j=0,10 do
    local w=round(sqrt(1-(j/11)^2)*12)
    for i=-w,w do
      local u=i/w
      local k=round(6-(u+.34)^2*3-j*.27)
      local t=tone(metal,k)
      if abs(i)==w then t=ink
      elseif abs(i)==w-1 or i==0 or abs(i)==round(.59*w) then t=tone(gold,k+1)
      elseif i==1 or i==round(.59*w)+1 then t=gold[2] end
      c:px(x+i,y+j,t)
    end
  end
  rows(x-13,y-1,27,gold,{1,6,4,1})
  c:fill(x-12,y,8,1,gold[8])
  fan(x,y-5,10,5,7)
  cascade(x-9,y-2,6,18,bloom)
  strand(x+10,y-4,15,nil,1)
  garland(x+4,y-5,7,bloom)
  flower(x-3,y-9,bloom,7)
  buds(x+6,y-8,bloom,7)
end

-- Cut flowers in cloudy blue-green glass.
local function bunch(x,y,r,h)
  for i=-2,2 do
    local u=x+i*3
    local v=y-h+i*i+(x+i)%3
    c:line(x,y-5,u,v,green[3])
    spray(u,v+3,5,i<0)
    flower(u,v,r,6+((i+x)%2))
  end
  buds(x-1,y-h+5,r,7)
  buds(x+4,y-h+5,r,6)
  c:ellipse(x,y-4,5,4,ink,true)
  c:ellipse(x,y-4,4,3,glass[3],true)
  c:ellipse(x-1,y-4,3,3,glass[5],true)
  c:fill(x-3,y-5,2,2,glass[7])
  rows(x-4,y-10,9,gold,{1,6,3,1})
  rows(x-3,y-2,7,gold,{1,5,1})
end

-- Downward clusters of flowering vines collect at the ends of the boughs.
-- Break up each hanging fringe with an occasional clear length of stem.
local function floweringBoughs()
  cascade(31,56,11,19,rose)
  garland(76,38,10,rose)
  strand(69,39,14,rose,-1)
  strand(74,38,10,rose,-1)
  strand(80,40,9,nil,1)
  garland(92,35,7,rose)
  buds(88,31,rose,7)
  buds(60,37,rose,6)
  strand(17,54,10,rose,-1)
  garland(48,50,7,rose)
  strand(51,51,13,rose,1)
  buds(43,56,rose,6)
  buds(39,44,rose,7)
  cascade(180,33,12,17,rose)
  garland(161,32,8,rose)
  strand(157,33,12,rose,-1)
  buds(145,31,rose,7)
  buds(150,29,rose,6)
  buds(189,28,rose,6)
  cascade(118,87,9,25,rose)
  strand(105,118,12,rose,1)
  garland(106,116,5,rose)
  buds(99,115,rose,7)
  buds(95,117,rose,6)
  strand(98,120,7,nil,1)
  strand(103,87,15,rose,1)
  garland(106,86,7,rose)
  strand(127,90,10,rose,1)
  buds(98,89,rose,6)
  buds(113,81,rose,6)
  cascade(166,99,10,22,rose)
  garland(150,96,7,rose)
  strand(151,96,13,rose,1)
  strand(160,94,14,nil,1)
  buds(140,90,rose,7)
  strand(42,114,20,rose,-1)
  garland(44,113,8,rose)
  strand(53,115,10,rose,1)
  buds(37,111,rose,6)
end

local function wall(x,y,w,h)
  c:fill(x,y,w,h,stone[3])
  for j=0,h//8 do
    local v=y+j*8+1
    local l=min(7,y+h-1-v)
    for i=0,w//16+1 do
      local u=x+16*i-(j%2)*8
      local a,b=max(x+1,u),min(x+w-2,u+14)
      if b>=a and l>0 then
        local k=7+(i+j)%2
        if j==0 then k=5 end
        c:fill(a,v,b-a+1,l,stone[k])
        c:fill(a,v,b-a+1,1,stone[k+1])
        c:fill(a,v,1,l,stone[k+2])
        c:fill(b,v,1,l,stone[k-1])
        if b>a+7 and l>4 then
          c:fill(a+2,v+1,4,1,stone[k+1])
          c:fill(b-4,v+l-1,4,1,stone[k-1])
        end
      end
    end
  end
end
local function course(x,y,w)
  rows(x,y,w,stone,{1,11,9,7,6,4,2})
  for i=x+1,x+w-5,15 do
    cols(i,y+1,5,stone,{5,9})
    c:fill(i+1,y+1,min(x+w-2-i,10),1,stone[12])
    c:fill(i+2,y+2,min(x+w-3-i,6),1,stone[10])
  end
  c:fill(x,y,1,7,ink)
  c:fill(x+w-1,y,1,7,ink)
end
local function bead(x,y,w)
  rows(x,y,w,gold,{1,6,4,2,1})
  c:fill(x+1,y+1,w//3,1,gold[8])
  c:fill(x+2,y+2,w//4,1,gold[6])
  for _,u in ipairs({x,x+w-1}) do c:fill(u,y,1,5,ink) end
end

-- Each fanlight opens like a flower. Pale streaks on the green panes come
-- from the bright sky. Warm glass surrounds the open serving window.
local function arch(x,y,r,base,centre)
  local width=centre and 8 or 5
  local span=r-width
  local petals=centre and 7 or 5
  local panes=centre and honey or glass
  for i=-r,r do
    for j=-r,base-y do
      local d=sqrt(i*i+min(0,j)^2)
      if d<=r+.4 then
        local a=math.atan(i,max(0,-j))/math.pi
        local b=j<0 and a*(centre and 19 or 11) or (j+5)/10
        local seam=abs(b-round(b))
        local t=9-(i>0 and 1 or 0)+(i<-r*.56 and 1 or 0)
        local m
        if d>=span then
          if d>r-.75 or d<span+1 then t=1
          elseif d>=r-1.6 then t=t+2
          elseif seam>.43 then t=4
          elseif d<span+2 then t=t-3
          elseif seam>.32 then t=t-1 end
          if j<0 and abs(b)<.5 then m=tone(gold,t-3)
          else m=tone(stone,t) end
        elseif d>=span-1 then m=gold[i<0 and 6 or 4]
        elseif d>=span-2 then m=gold[1]
        elseif d>=span-4 then m=dusk[i<0 and 2 or 4]
        elseif d>=span-5 then m=gold[i<0 and 6 or 3]
        elseif d>=span-6 then m=gold[1]
        elseif j<0 then
          local jn=abs(a*petals-round(a*petals))
          local rib=abs(.5-jn)*d
          local petal=d/(span-6)+jn^2*1.25
          local light=6-floor(2*d/(span-6))
          if petal>.95 then light=3
          elseif petal>.88 then light=1
          elseif petal>.81 then light=6 end
          if i<0 and (i+j*2)%17<3 then light=light+1 end
          m=tone(panes,light)
          if rib<.24 then m=gold[1]
          elseif rib<.56 then m=gold[i<0 and 7 or 4] end
        elseif centre then
          local depth=abs(i)>span-10 and 1 or 0
          local k=3-depth+((i+4)//9)%2
          if (i-4)%9==0 then k=k-1 end
          if i+2*j<8 or j<5 then k=k-1 end
          m=tone(dusk,k)
        else
          local k=4+(j+i)//7%2
          if (i+j*2)%15<4 then k=k+1 end
          m=glass[k]
          if i==0 or j%15==1 then m=gold[1]
          elseif i==-1 or j%15==2 then m=gold[6] end
        end
        c:px(x+i,y+j,m)
      end
    end
  end
  bead(x-span+3,y-2,span*2-5)
  for _,u in ipairs({x-r,x+span}) do
    course(u-2,y-4,width+5)
    bead(u-1,y+2,width+3)
    course(u-2,base-6,width+5)
  end
  if centre then
    -- Sun on the seven arched brass ribs of the stained-glass daisy.
    for i=-3,3 do
      local a=i*math.pi/7
      local xx,yy=sin(a),cos(a)
      local u,v=x+round(xx*29),y-round(yy*29)
      c:line(x+xx*19,y-yy*19,u,v,gold[6])
      c:circle(x+xx*24,y-yy*24,1,gold[8],true)
      c:px(u,v,gold[7])
      c:line(x+xx*32,y-yy*32,x+xx*34,y-yy*34,gold[6])
    end
    for i=-3,2 do
      local a=(i+.5)*math.pi/7
      local u,v=x+round(sin(a)*27),y-round(cos(a)*27)
      c:circle(u,v,2,gold[2],true)
      c:circle(u,v,1,gold[5],true)
      c:px(u-1,v-1,gold[8])
    end
  else
    c:circle(x,y-4,4,gold[1],true)
    c:circle(x,y-4,3,gold[6],true)
    c:circle(x,y-4,2,glass[3],true)
    c:line(x-1,y-5,x,y-6,glass[7])
  end
end
local function roundel(x,y,r)
  for i,k in ipairs({1,6,3,1}) do c:circle(x,y,r-i+1,gold[k],true) end
  c:circle(x,y,r-4,glass[2],true)
  for i=1,5 do
    local a=i*math.pi*.4
    local u,v=x+round(sin(a)*4),y-round(cos(a)*4)
    c:circle(u,v,2,rose[2],true)
    c:circle(u,v,1,rose[6],true)
    c:px(u-1,v-1,rose[7])
    c:line(u,v,x,y,rose[5])
  end
  c:circle(x,y,2,gold[2],true)
  c:circle(x,y,1,gold[6],true)
  c:px(x-1,y-1,gold[8])
end
local function booth()
  wall(74,157,160,79)
  course(72,152,164)
  course(72,229,164)
  for _,x in ipairs({92,214}) do
    arch(x,183,18,226,false)
    course(x-20,219,41)
    bead(x-18,225,37)
  end
  arch(153,177,47,228,true)
  roundel(153,171,10)
  for _,x in ipairs({111,195}) do
    cols(x-4,184,47,stone,{1,8,10,9,11,9,7,6,1})
    cols(x-5,184,47,gold,{1,5,1})
    cols(x+3,184,47,gold,{1,4,1})
    bead(x-7,219,15)
    course(x-9,223,19)
    course(x-10,229,21)
  end
  -- Paired shelves stop before the florist's head and the lifted spray.
  for _,x in ipairs({121,177}) do
    rows(x-3,194,12,wood,{2,5,3,1})
    rows(x-3,190,10,dusk,{3,5,6,5})
    c:fill(x-2,188,2,2,dusk[5])
    c:fill(x+3,187,3,3,dusk[5])
  end
end
local function bench()
  -- The open edge from local x112 to 193 meets the vendor at row 212.
  c:fill(114,212,78,24,ink)
  for i=0,5 do
    local x=117+i*12
    cols(x,217,16,wood,{2,4,5,5,5,5,4,5,5,4,3,2})
    c:line(x+3,221,x+3,226,wood[6])
    c:line(x+8,226,x+8,231,wood[3])
    c:fill(x+2,218,8,1,wood[3])
    c:fill(x+4,219,6,1,wood[4])
    c:fill(x+2,228,7,1,wood[6])
  end
  rows(115,229,76,wood,{2,6,4,3,2,1,1})
  for _,x in ipairs({114,136,165,187}) do
    cols(x,217,17,gold,{1,6,4,2,1})
    c:fill(x+1,220,1,5,gold[7])
    bead(x-1,229,7)
    bead(x-1,217,7)
  end
  rows(112,212,82,wood,{1,8,6,5,3,1})
  c:fill(114,213,29,1,stone[12])
  c:fill(164,213,18,1,gold[7])
  for _,x in ipairs({112,188}) do bead(x,212,6) end
  c:poly({{140,214},{165,214},{165,224},{153,233},{140,224}},gold[2])
  c:poly({{141,214},{164,214},{164,224},{153,232},{141,224}},gold[6])
  c:poly({{142,214},{163,214},{163,223},{153,230},{142,223}},glass[4])
  c:poly({{145,214},{161,214},{161,222},{153,228},{145,222}},glass[3])
  spray(151,224,6,false)
  spray(155,224,6,true)
  flower(153,220,rose,7)
  bunch(121,211,red,16)
  bunch(132,211,honey,12)
  bunch(184,211,rose,17)
  c:line(166,211,179,208,green[4])
  spray(170,210,6,true)
  buds(174,209,rose,7)
  flower(179,208,rose,6)
end

local function terrace()
  wall(8,209,99,27)
  course(6,205,100)
  course(8,229,97)
  for _,x in ipairs({10,96}) do
    cols(x,211,18,stone,{1,9,10,9,7,5,1})
    bead(x-2,211,11)
    bead(x-2,224,11)
  end
  -- More vines tumble from the tree bed than the shallow window boxes.
  fan(25,198,13,7,6)
  fan(41,202,15,7,7)
  fan(78,203,19,6,6)
  fan(95,202,8,6,7)
  garland(22,199,13,rose)
  cascade(34,204,10,26,rose)
  strand(45,205,16,nil,1)
  garland(49,203,11,honey)
  strand(56,206,10,honey,-1)
  strand(77,202,11,nil,-1)
  cascade(87,203,13,18,rose)
  garland(99,205,8,rose)
end
local function windowBoxes()
  for _,x in ipairs({92,214}) do
    fan(x,149,14,7,7)
    garland(x-6,146,11,rose)
    strand(x+2,150,9,nil,1)
    garland(x+8,149,9,honey)
    cascade(x-12,151,8,18,rose)
    fan(x,217,14,6,6)
    garland(x-9,216,8,honey)
    garland(x+9,216,9,rose)
  end
  strand(225,150,17,nil,1)
  strand(231,153,13,rose,1)
  buds(221,143,honey,7)
  strand(226,219,10,rose,-1)
  strand(202,218,8,nil,-1)
end

booth()
windowBoxes()
tree()
floweringBoughs()
basket(205,102,47,rose,glass)
basket(21,164,103,red,wood)
terrace()
bench()
return s
