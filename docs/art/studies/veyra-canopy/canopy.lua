-- Veyra. A balcony tree over the fruit exchange, 220 × 180 in side view.
-- Visual target: veyra-v3
local motion = require("arcane.motion")
local palette = {table.unpack((require("palette")))}
local function ramp(name, codes)
  local shades = {}
  for hex in codes:gmatch("%x+") do
    local tone = name..(#shades+1)
    palette[#palette+1] = {tone,"#"..hex}
    shades[#shades+1] = tone
  end
  return shades
end

-- Keep the hanging garden's split bark and the arcade's climbing flowers.
local bark = ramp("bole", "231b35 382942 51354c 704454 95585a c78066 efa674 ffde90")
local green = ramp("leaf", "152645 123d4c 175748 377434 629926 90c31e c8df14 edf31e fff94f fffda5")
local bloom = ramp("bloom", "402657 763579 af4ea8 e76dc9 ffb1e0 ffe6f3 fffdf3")
local s = px.sprite{w=220,h=180,palette=palette}
local c = s:layer("structures")
local function round(x) return math.floor(x+.5) end
local function leaf(k) return green[math.min(10,math.max(1,round(k)))] end

-- Overlapping leaf pairs. A folded lip separates the two planes.
local plumes = {
  {"..aa.b.","..bbbc.","abbccbb",".ccbb.c","..d.bbc",".....d."},
  {".ab....",".bbc..b","..cbabb","abbcc.d","bc.bcd.","...cd.."},
  {"....ab.","aa.bbb.",".bbac..","..ccbb.","..d.bbc",".....c."},
  {"..a....","..bbb..","abcc.ba",".bcbbbc","..cd.cc","..d...d"},
}
local function pair(x,y,k,i)
  c:grid(x-3,y-2,plumes[i],{
    a=leaf(k+1),b=leaf(k),c=leaf(k-1.6),d=leaf(k-3.5)})
end

-- Build each patch from the hanging edge up to its broken sunlit crest.
local function spray(x,y,r,h,light)
  local seed = x*13+y*71
  local function nextInt(n)
    seed = seed*48271%2147483647
    return seed%n
  end
  c:ellipse(x,y+1,r-2,h-1,leaf(light-6),true)
  c:ellipse(x-1,y-1,r-1,h-1,leaf(light-4),true)
  for j=h-1,-h,-3 do
    local w = round(r*math.sqrt(1-(j/(h+1))^2))
    local a = -w+nextInt(3)
    while a<=w do
      local b = j+nextInt(3)-1
      local k = light-1.6-3.1*b/h-.8*a/r+(nextInt(4)-1)*.86
      pair(x+a,y+b,math.min(light+1,k),1+nextInt(4))
      a = a+4+nextInt(4)
    end
  end
end
local function crown(patches)
  for _,p in ipairs(patches) do spray(table.unpack(p)) end
end

-- Cool, more distant leaves, with sky showing through the fork.
crown({
  {44,28,12,6,6},{66,21,11,7,5},{77,30,9,5,6},{97,24,17,8,5},
  {117,33,10,6,5},{137,21,10,6,6},{156,15,12,6,5},{180,23,9,5,6},
  {186,21,9,5,6},{145,49,11,6,6},{164,53,9,5,5},
  {126,70,8,5,6},{152,69,11,5,5},{179,79,8,5,6},
})

-- Slender forks and twigs keep their attachment points in the gaps.
local function fork(p)
  c:path(p,bark[1])
  for i=2,#p-1 do
    local a,b = p[i-1],p[i]
    c:line(a[1]-1,a[2]-1,b[1]-1,b[2]-1,bark[3])
    c:line(a[1],a[2]+1,b[1],b[2]+1,bark[1])
  end
end
for _,p in ipairs({
  {{91,50},{70,36},{58,35},{50,33},{38,32},{23,39}},
  {{71,36},{52,31},{46,22}},
  {{84,40},{78,29},{88,16}},
  {{70,34},{65,23},{54,19}},
  {{95,54},{91,37},{76,24},{77,15}},
  {{108,56},{109,36},{101,22},{109,13}},
  {{130,34},{139,23},{134,15}},
  {{142,33},{165,28},{177,31},{190,25},{202,24},{210,31}},
  {{161,29},{170,22},{186,18},{193,13}},
  {{167,27},{163,17},{157,9}},
  {{130,54},{149,49},{169,49},{184,57}},
  {{118,66},{133,48},{132,39}},
  {{106,84},{116,68},{124,50},{143,44}},
  {{94,103},{118,87},{134,82},{149,74},{172,76},{184,81}},
  {{132,83},{140,80},{147,77},{155,73},{167,69}},
  {{166,74},{188,79},{193,85}},
  {{107,91},{122,74},{134,66},{146,61}},
  {{149,73},{158,61},{174,55}},
  {{154,72},{175,73},{188,81}},
}) do fork(p) end

-- The leading bough bends over the cupola. The lowest fork comes forward
-- over the pink awning, leaving an opening above the brass finial.
local function plane(k,p) c:poly(p,bark[k]) end
local function grain(k,p) c:path(p,bark[k]) end
plane(1,{{73,138},{82,130},{82,116},{89,99},{96,88},{96,72},{90,51},
  {79,41},{63,34},{41,29},{66,31},{83,37},{96,46},{105,61},{111,49},
  {128,35},{140,31},{155,20},{167,14},{158,24},{141,36},{124,45},
  {116,54},{115,62},{128,53},{147,46},{143,50},{131,56},{121,65},
  {113,68},{108,78},{106,86},{121,80},{134,75},{148,72},{168,69},
  {159,73},{139,77},{122,84},{111,96},{103,107},{95,121},{96,131},
  {106,139},{90,135},{85,139}})
plane(3,{{81,134},{84,129},{84,117},{91,100},{98,88},{98,71},{94,56},
  {89,47},{79,40},{65,33},{80,37},{95,47},{105,64},{114,49},{129,36},
  {141,32},{155,22},{141,34},{123,44},{115,53},{112,66},{131,53},
  {143,48},{127,57},{120,64},{112,67},{106,78},{104,89},{124,80},
  {139,75},{150,73},{131,79},{115,87},{107,98},{99,110},{93,120},
  {94,131},{99,136},{91,132},{86,136}})
plane(5,{{84,126},{85,115},{92,99},{99,87},{100,75},{102,81},{100,92},
  {91,105},{87,116}})
plane(4,{{102,81},{98,64},{91,48},{76,38},{92,46},{102,61},{105,69}})
plane(5,{{105,70},{112,53},{123,42},{137,35},{124,44},{114,54}})
plane(2,{{101,90},{107,67},{118,53},{110,70},{106,80}})
plane(4,{{88,126},{89,112},{99,98},{112,89},{127,80},{114,86},{100,95},
  {91,105},{89,113}})
plane(5,{{90,108},{101,93},{120,83},{133,77},{111,89},{98,101}})
plane(4,{{89,134},{90,117},{97,105},{92,119},{93,132},{97,135}})
plane(2,{{84,134},{87,122},{86,115},{89,122},{88,130}})
grain(6,{{85,120},{86,114},{91,102},{95,96}})
grain(7,{{87,111},{90,104}})
grain(7,{{99,87},{100,79},{99,73}})
grain(6,{{99,73},{98,65},{92,51}})
grain(6,{{94,102},{102,93},{115,86}})
grain(7,{{115,86},{123,82}})
grain(6,{{91,119},{94,111}})
grain(2,{{83,133},{85,128},{84,118}})
grain(2,{{87,114},{89,109},{98,97}})
grain(3,{{94,94},{97,89},{98,79}})
grain(6,{{117,49},{127,40},{137,35}})

-- Cuts and amber light in the planes of the bark.
plane(2,{{93,120},{97,109},{109,95},{126,84},{114,92},{104,102},{97,114}})
plane(4,{{96,112},{103,101},{116,91},{103,104}})
plane(5,{{104,72},{102,61},{97,52},{105,63}})
plane(3,{{84,124},{89,109},{85,119},{86,127}})
grain(6,{{91,130},{91,122},{95,112}})
grain(5,{{86,133},{88,125},{87,121}})
grain(2,{{105,91},{110,85},{114,76}})
grain(6,{{109,85},{114,76}})
grain(7,{{108,61},{111,55},{114,52}})
grain(6,{{131,37},{141,33},{146,32}})
grain(5,{{121,86},{132,82},{138,80}})
grain(5,{{61,34},{70,35},{79,40}})
grain(7,{{97,99},{102,94},{105,92}})

-- Knots where the trunk spirals above the rail. Broken gold rims catch
-- the light between the lower forks.
grain(3,{{84,119},{87,109},{93,99},{97,90}})
grain(5,{{96,107},{94,111},{90,113},{89,120}})
grain(8,{{92,107},{95,102}})
grain(6,{{88,124},{89,118},{91,114}})
grain(4,{{87,119},{88,114},{91,109}})
grain(8,{{89,117},{90,115}})
grain(2,{{93,104},{105,93},{110,87}})
grain(6,{{101,99},{110,90},{119,87}})
grain(8,{{104,96},{108,92}})
grain(4,{{97,114},{102,106},{109,97}})
grain(6,{{96,115},{101,106}})
grain(5,{{94,128},{93,122},{95,116}})
grain(6,{{86,131},{83,134},{80,135}})
grain(5,{{98,135},{95,131},{94,128}})
grain(7,{{91,124},{91,127}})
grain(4,{{99,82},{98,77},{97,76},{96,68},{92,58}})
grain(7,{{100,86},{101,80},{100,73}})
grain(6,{{103,77},{105,71},{106,67}})
grain(2,{{101,73},{100,67},{94,55}})
grain(5,{{104,69},{102,61},{99,58}})
grain(7,{{100,64},{97,58}})
grain(7,{{104,64},{102,60}})
grain(5,{{112,78},{115,74},{119,60}})
grain(6,{{140,31},{152,24}})

-- The crown rises gradually over the blue glass, then spreads towards the sun.
crown({
  {22,37,8,4,8},{35,29,10,5,9},{48,21,13,7,8},{60,26,10,6,8},
  {69,16,10,6,9},{87,14,12,7,9},{104,11,15,7,8},{119,11,13,6,8},
  {135,11,10,6,9},{153,10,9,5,9},{167,15,11,7,9},{185,11,7,4,9},
  {189,16,8,5,9},{204,26,6,4,9},{182,24,6,4,7},
  {74,27,9,6,7},{88,35,11,6,8},{105,25,11,6,9},{120,23,8,4,9},
  {139,22,7,5,7},{99,44,7,4,8},
  {114,46,9,5,7},{130,39,12,5,9},{147,43,9,5,8},
  {158,46,7,5,9},{174,54,9,5,8},{185,60,6,4,7},
  {112,72,8,5,7},{124,67,9,5,8},{137,63,9,5,9},
  {150,65,8,5,7},{162,68,9,4,9},{178,75,10,5,8},{190,82,6,4,8},
})

-- Young clusters are sparse enough to show the distance between forks.
local function accents(list)
  for _,p in ipairs(list) do pair(table.unpack(p)) end
end
accents({
  {17,38,7,3},{29,33,8,1},{40,34,6,4},{44,32,8,2},{55,26,6,1},
  {58,31,9,4},{68,34,7,2},{81,35,7,1},{104,34,6,4},
  {91,30,9,1},{116,11,9,3},{127,18,8,2},{151,13,9,1},
  {158,25,6,3},{164,27,5,4},{180,27,7,1},{192,22,7,3},
  {111,48,8,3},{120,52,7,2},{122,42,9,1},{136,46,8,3},{164,55,7,4},
  {171,55,9,1},{182,60,8,4},{104,72,8,3},{113,71,9,2},{122,74,7,4},
  {132,68,8,3},{140,71,7,4},{157,72,8,3},{175,73,9,2},{188,82,8,1},
})

-- Wisteria trails across the stone coping and curls around the east fork.
local function petals(x,y,k)
  c:grid(x-2,y-2,{"..h...",".htth.","ttppps",".plds.","...s.."},{
    h=bloom[k+2],t=bloom[k+1],p=bloom[k],l=bloom[k-1],d=bloom[2],s=bloom[1]})
end
spray(89,138,10,4,7)
spray(99,139,7,4,7)
pair(80,138,7,3)
pair(84,135,9,2)
pair(92,138,7,4)
pair(105,139,7,1)
petals(87,138,5)
petals(94,136,5)
petals(99,140,4)
petals(107,138,5)

spray(114,91,7,4,6)
pair(122,89,6,3)
pair(125,87,7,1)
pair(116,86,8,3)
petals(109,92,4)
petals(115,89,5)
petals(120,90,4)
petals(123,87,5)

-- A breeze passes from the nurseries to the falls. The tips trail their
-- stems. Give the sprays two pixels of travel and the heavier flowers one.
local function gust(t,reach)
  local wind = motion.pulse(math.min(1,(t%1)/.82))
  return round(wind*reach)
end
local function flutter(frame,t)
  t = t+10/16  -- Pass through the quiet pose at the loop boundary.
  c = s:cel("new growth",frame)
  c:clear()
  local function shoot(x,y,dx,dy,k)
    local phase = t-x/360-y/560
    local u,v=x,y
    for i=1,3 do
      local a = phase-i*.035
      local d = gust(a,i*.64)
      local e = -gust(a-.14,i*.29)
      local p,q = x+round(dx*i/3)+d, y+round(dy*i/3)+e
      c:line(u,v,p,q,green[2])
      pair(p,q,k-i+1,(x+i)%4+1)
      u,v=p,q
    end
  end
  for _,p in ipairs({
    {20,35,-10,8,8},{40,31,-6,6,6},{52,24,3,11,7},
    {61,30,-5,9,8},{86,38,-8,3,7},{98,25,6,9,7},
    {152,19,6,9,8},{175,23,-7,11,7},{189,16,7,6,9},
    {205,24,7,7,9},{177,55,2,10,7},{185,60,8,6,8},
    {122,43,-5,11,8},{145,47,10,5,7},{115,68,-2,10,8},
    {129,70,7,7,7},{159,69,2,8,8},{174,78,3,9,7},
    {189,80,10,7,8},
  }) do shoot(table.unpack(p)) end

  local function pendant(x,y,n,dir)
    local u,v=x,y
    for i=1,n do
      local z=i/n
      local p = x+round(dir*(2*z-z*z))+gust(t-x/375-y/560-.1-z*.16,z*1.02)
      local q = y+3*i
      c:line(u,v,p,q,bloom[1])
      if i<n then
        local side = i%2==0 and 1 or -1
        petals(p+side,q,z<.5 and 5 or 4)
      else
        c:line(p-1,q,p,q+1,bloom[3])
        c:px(p-1,q-1,bloom[5])
      end
      u,v=p,q
    end
  end
  pendant(109,92,3,2)
  pendant(116,90,7,-2)
  pendant(121,89,4,2)
  pendant(127,87,4,-1)
  pendant(89,138,4,-2)
  pendant(96,139,6,3)
  pendant(104,139,3,2)
end
flutter(1,0)
motion.loop(s,"Leaves",16,100,flutter)
return s
