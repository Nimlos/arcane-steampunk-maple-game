-- Keelward. A passenger steamer at rest, side elevation, 480 × 124.
-- Indigo planking and burnished gold in winter sunlight. The hoist and
-- plumes move independently. Visual target: keelward-v1.
local curves = require("arcane.curves")
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#211d37"}, {"rim","#33223b"}, {"ironBlue","#2b274a"},
  {"navy","#252848"}, {"bilge","#2c3057"}, {"keel","#353969"},
  {"indigo","#40457c"}, {"smalt","#4a5495"}, {"slate","#6069a6"},
  {"haze","#838ac1"}, {"sky","#b8c5e0"}, {"ice","#f1fbff"},
  {"umber","#623344"}, {"oxide","#914338"}, {"rust","#b85b37"},
  {"patina","#995143"}, {"bronze","#c77546"}, {"peach","#ffc284"},
  {"copper","#ce6a35"}, {"apricot","#e99842"}, {"gold","#ffba54"},
  {"honey","#ffde8a"}, {"milk","#fffcdf"},
  {"hot","#ff8b38"}, {"amber","#ffae36"}, {"wax","#ffd652"},
  {"flame","#fff28e"}, {"shine","#ffffcf"},
  {"velvet","#241743"}, {"royal","#37248c"}, {"silk","#4e38b0"},
  {"wine","#783955"}, {"rose","#bc6060"}, {"blush","#ffa97b"},
}) do palette[#palette+1] = colour end

local s = px.sprite{w=480, h=124, palette=palette}
s:tag("Moored",1,1)
local c = s:cel("hull", 1)
local abs, floor, min, max = math.abs, math.floor, math.min, math.max
local function round(x) return floor(x+.5) end
local function dot(x,y,k) c:px(x,y,k) end
local function line(x,y,u,v,k) c:line(x,y,u,v,k) end
local function box(x,y,w,h,k) c:fill(x,y,w,h,k) end
local function poly(k,points) c:poly(points,k) end
local function arc(k,x,y,a,b,d,e,u,v)
  c:path(curves.cubic({x,y},{a,b},{d,e},{u,v},24),k,false)
end
local function shape(k,sections)
  c:poly(curves.contour(sections,28),k)
end
-- Profiles at stations along the vessel. Integer samples keep the many
-- layers of the gunwale together even where the bow turns almost upright.
local function profile(points)
  local p = {}
  for i=2,#points do
    local x,y = table.unpack(points[i-1])
    local u,v = table.unpack(points[i])
    for n=x,u do p[n] = round(y + (n-x)*(v-y)/(u-x)) end
  end
  return p
end
local rail = profile{
  {24,34},{29,43},{35,50},{43,56},{52,61},{64,65},{79,69},
  {99,72},{122,75},{148,77},{175,78},{412,78},{439,77},{466,77},{471,78}
}
local bottom = profile{
  {22,65},{23,70},{25,76},{28,82},{32,88},{40,97},{50,105},
  {63,113},{76,119},{88,122},{402,122},{409,119},{418,114},
  {432,110},{444,105},{454,99},{462,93},{467,88},{470,83}
}

-- Long cambered strakes. Shadow under the deck and a winter sky reflection
-- across their shoulders. Stagger the butt joints away from the straps.
local board = {"ink","navy","bilge","keel","indigo","smalt","slate","haze"}
local finish = {4,5,5,4,4,3,3,2}
local shift = {12,46,22,57,1,39,13,51}
for x=24,470 do
  local y0 = rail[x]
  local rise = max(0, x-422)
  for y=y0,bottom[x] do
    local d = y-y0
    local height = d + round((max(135-x,0)/121)^2*d*.19 + (rise/48)^2*d*.4)
    local j = min(8,1+height//6)
    local v = height%6
    local grain = math.sin(x*.13+j*3.1)+math.sin(x*.47-j*3.3+v*.75)*.26
    local joint = (x+shift[j]+(v>=4 and 1 or 0))%68
    local tone = finish[j]
    if v==0 then tone = tone-2
    elseif v==1 then tone = tone+1
    elseif grain>1.13 then tone = tone+1
    elseif v==5 or grain<-.96 and v>=3 then tone = tone-1 end
    if y>=bottom[x]-1 or d<6 then tone=1
    elseif y>=bottom[x]-3 then tone=tone-1
    elseif x<50 or x>=445 then tone=tone-1
    elseif joint==0 and v<=3 then tone=tone-1
    elseif joint==1 and v==2 then tone=tone+1 end
    dot(x,y,board[max(tone,1)])
  end
end
for _,glint in ipairs({{49,17,5},{65,11,8},{86,14,9},{114,8,7},
  {145,10,5},{158,13,9},{192,9,10},{235,8,5},{261,11,6},{274,9,10},
  {311,9,6},{345,13,12},{372,9,8},{415,10,4},{436,9,8}}) do
  local x,y,w = table.unpack(glint)
  for t=x,x+w do dot(t,rail[t]+y,"slate") end
  dot(x-2,rail[x-2]+y,"smalt")
end

-- Portholes, each with a recessed shadow, a gold lip and a hot
-- interior. Preserve a clear bay on either side of the lifting chains.
local port = {
  "..ddd..", ".dtood.", "dtglwod", "dolwwgd", "drcwlgd", ".drcod.", "..bbb..",
}
local portColours = {d="ink",b="smalt",t="honey",o="copper",r="oxide",
                     c="apricot",g="amber",l="flame",w="milk"}
for _,x in ipairs({128,141,154,167,194,205,232,244,269,280,
                   306,317,341,352,375,387,415}) do
  c:grid(x-3,93,port,portColours)
end
-- A little brass flourish on the rising stern.
arc("umber",427,107,442,103,443,94,462,92)
arc("apricot",427,106,442,102,443,93,462,91)
line(456,92,458,87,"gold")
line(458,87,458,90,"rust")
line(459,90,464,87,"apricot")
line(450,88,452,87,"gold")
line(452,87,455,91,"apricot")
dot(456,92,"honey")
dot(442,97,"gold")

-- Each brass strap rolls forward round the belly. Its specular band
-- narrows and drops into the shadow where the ship meets the cradle.
local function strap(x,bend,shade)
  local y0 = rail[x]-1
  for d=0,122-y0 do
    local y = y0+d
    local u = x-round(bend*(max(d-6,0)/38)^2)
    if y <= bottom[u] then
      local face,lip = "bronze","gold"
      if d<=8 then face,lip = "oxide","rust"
      elseif d<=11 then face,lip = "rust","apricot"
      elseif d<=15 and not shade then face,lip = "gold","milk"
      elseif d<=21 then face,lip = "apricot","honey"
      elseif d>35 then face,lip = "oxide","bronze"
      elseif d>28 or shade then face,lip = "patina","apricot" end
      line(u-4,y,u+4,y,"ink")
      line(u-3,y,u+2,y,face)
      dot(u-3,y,lip)
      dot(u+2,y,d<20 and "rust" or "oxide")
      dot(u+3,y,d>33 and "rim" or "umber")
      if d==13 or d==19 then line(u-2,y,u+1,y,"peach") end
      if d==16 or d==22 then dot(u-2,y,"honey") end
      if d==11 or d==24 or d==34 then
        dot(u,y,"oxide")
        dot(u-1,y-1,d<=24 and "honey" or "apricot")
      end
    end
  end
end
local straps = {184,221,255,293,329,364,428}
for i,x in ipairs(straps) do strap(x,({19,17,16,15,15,14,17})[i],i==7) end

-- Exposed fastening at the foot of the stem.
shape("rim",{
  {{21,38},{15,76},{34,106},{88,122}},
  {{88,122},{100,122},{118,122},{130,121}},
  {{130,121},{63,111},{22,87},{28,44}},
})
shape("oxide",{
  {{22,37},{15,81},{45,107},{91,121}},
  {{91,121},{103,121},{110,120},{117,120}},
  {{117,120},{51,108},{21,83},{27,43}},
})
arc("rust",23,39,15,81,48,108,95,120)
arc("apricot",26,43,20,85,54,110,117,119)
arc("copper",25,42,19,87,57,111,113,119)
arc("gold",25,43,22,68,31,82,47,94)
arc("umber",24,63,29,92,60,109,91,117)
for _,a in ipairs({{23,60},{25,71},{30,81},{36,89},{45,97},
                   {55,103},{67,109},{80,114},{95,117}}) do
  local x,y=table.unpack(a)
  dot(x,y,"umber")
  dot(x-1,y-1,"gold")
end

-- The Bridge Company's gilt fan. Five chased leaves flare from a tiny
-- diamond. The outer pair curl over the shafts of the inner pair.
local function fan(x,y)
  for _,dir in ipairs({-1,1}) do
    local function plume(k,dx,dy,a,b,d,e,u,v)
      arc(k,x+dx*dir,y+dy,x+a*dir,y+b,x+d*dir,y+e,x+u*dir,y+v)
    end
    for v=3,0,-1 do
      plume(({"honey","apricot","rust","ink"})[v+1],
            0,20,3,11+v,11,4+v,15,11+v)
      plume(({"gold","copper","rust","ink"})[v+1],
            0,18,1,7+v,6,0+v,8,5+v)
    end
    dot(x+11*dir,y+8,"milk")
    dot(x+10*dir,y+9,"gold")
    dot(x+6*dir,y+4,"honey")
    dot(x+4*dir,y+5,"milk")
  end
  poly("ink",{{x,y},{x-3,y+3},{x,y+25},{x+3,y+3}})
  poly("gold",{{x,y-1},{x-2,y+2},{x,y+22},{x+2,y+2}})
  line(x+1,y+2,x+1,y+9,"copper")
  line(x-1,y+2,x-1,y+5,"milk")
  line(x,y+3,x,y+14,"honey")
  dot(x,y,"milk")
  line(x,y+22,x,y+26,"copper")
  dot(x,y+23,"honey")
end
fan(65,75)
arc("copper",30,61,33,66,42,69,55,72)
arc("gold",31,62,34,65,41,68,46,69)
line(47,69,47,67,"gold")
line(48,69,49,68,"gold")

-- The outer edge of the deck overlaps the bottom of each saloon.
local function gunwale()
  for x=26,471 do
    local y = rail[x]-1
    local shine = x<=65 or (x>=118 and x<178) or (x-32)%69<13
    local lit = x<365
    local colours = {
      "rim",shine and "milk" or "honey",lit and "gold" or "apricot",
      shine and "apricot" or "bronze",lit and "bronze" or "patina",
      "oxide","rim","ink",
    }
    for j,k in ipairs(colours) do dot(x,y+j-1,k) end
    if (x+3)%14==0 then
      dot(x,y+3,"oxide")
      dot(x-1,y+3,"honey")
      dot(x,y+4,"apricot")
    elseif (x+19)%51==0 then
      line(x,y+2,x,y+4,"oxide")
      dot(x+1,y+3,"honey")
    end
  end
  for i,x in ipairs(straps) do
    local y = rail[x]-2
    poly("rim",{{x-4,y},{x+3,y},{x+5,y+5},{x+4,y+11},{x-4,y+11}})
    box(x-3,y+1,7,9,"rust")
    box(x-2,y+2,5,7,"apricot")
    box(x-1,y+3,4,5,"oxide")
    box(x-1,y+4,3,3,"copper")
    line(x-3,y+1,x+2,y+1,"honey")
    line(x-3,y+2,x-3,y+5,"milk")
    line(x-2,y+2,x+1,y+2,"gold")
    line(x-1,y+4,x,y+4,"milk")
    dot(x+1,y+5,"gold")
    dot(x+2,y+6,"rust")
    line(x-3,y+8,x+3,y+8,"gold")
    line(x-2,y+9,x+1,y+9,"honey")
    line(x-3,y+10,x+3,y+10,"oxide")
    dot(x-3,y+9,"milk")
    dot(x+3,y+3,"gold")
    dot(x+3,y+7,"honey")
  end
end

-- The bow is one folded sheet of copper. A high sail rolls to starboard
-- and a hollow scroll on the stem returns in the other direction.
local function prow()
  shape("rim",{
    {{4,33},{0,13},{34,-1},{57,8}},
    {{57,8},{75,14},{71,27},{62,24}},
    {{62,24},{56,21},{64,17},{62,21}},
    {{62,21},{74,23},{59,6},{46,18}},
    {{46,18},{31,31},{40,49},{57,61}},
    {{57,61},{46,60},{29,52},{25,42}},
    {{25,42},{24,37},{24,35},{21,33}},
    {{21,33},{16,23},{5,31},{10,36}},
    {{10,36},{11,31},{17,35},{14,38}},
    {{14,38},{10,42},{5,38},{4,33}},
  })
  shape("oxide",{
    {{5,33},{3,14},{34,-1},{57,9}},
    {{57,9},{73,14},{69,26},{62,23}},
    {{62,23},{70,24},{67,11},{54,13}},
    {{54,13},{32,16},{33,50},{57,60}},
    {{57,60},{46,59},{31,49},{26,40}},
    {{26,40},{23,34},{24,28},{16,27}},
    {{16,27},{9,26},{3,35},{11,38}},
    {{11,38},{7,38},{5,37},{5,33}},
  })
  shape("copper",{
    {{5,31},{5,13},{34,-1},{57,9}},
    {{57,9},{63,11},{66,14},{67,18}},
    {{67,18},{62,10},{47,11},{40,19}},
    {{40,19},{32,27},{31,37},{42,51}},
    {{42,51},{26,43},{31,26},{17,25}},
    {{17,25},{12,25},{7,27},{5,31}},
  })
  -- Wide sunlit shoulder, broken into plates by the rolled ribs.
  shape("apricot",{
    {{6,26},{13,11},{41,1},{56,9}},
    {{56,9},{37,9},{30,21},{32,34}},
    {{32,34},{24,18},{12,22},{6,26}},
  })
  shape("gold",{
    {{9,21},{23,10},{35,9},{50,9}},
    {{50,9},{36,10},{29,18},{27,25}},
    {{27,25},{21,18},{13,19},{9,21}},
  })
  arc("milk",7,24,14,9,38,3,53,7)
  arc("honey",15,16,24,9,38,6,46,7)
  arc("rust",11,20,21,15,27,15,31,16)
  arc("honey",11,21,19,17,27,17,30,18)
  arc("oxide",17,19,20,12,29,9,35,8)
  arc("milk",18,18,21,13,28,11,33,9)
  arc("oxide",25,22,28,14,35,10,46,8)
  arc("milk",26,22,29,14,39,9,46,9)
  arc("oxide",32,30,33,13,49,8,55,9)
  arc("gold",34,27,36,16,46,11,53,10)
  arc("apricot",42,16,51,10,63,11,66,17)
  arc("gold",53,7,65,10,69,14,69,19)
  arc("copper",68,18,69,23,63,25,61,21)
  dot(61,20,"gold")
  line(20,18,23,19,"milk")
  line(31,16,33,15,"milk")
  dot(38,13,"honey")
  dot(49,11,"milk")
  -- Shadow inside the curl meets the broad polished skirt.
  arc("rim",5,32,8,22,24,19,28,35)
  arc("rust",5,32,8,21,24,17,30,35)
  arc("gold",6,28,13,18,25,21,29,31)
  arc("milk",8,25,13,20,21,21,25,25)
  arc("copper",5,30,3,39,14,41,13,36)
  arc("gold",5,29,5,36,9,39,12,38)
  dot(12,35,"honey")
  shape("apricot",{
    {{24,29},{29,30},{37,56},{68,65}},
    {{68,65},{71,68},{71,70},{71,71}},
    {{71,71},{45,65},{26,56},{24,29}},
  })
  arc("rim",24,31,25,55,45,65,72,72)
  arc("rust",25,33,28,55,46,64,70,70)
  arc("gold",29,39,37,55,51,62,70,67)
  arc("milk",33,42,41,54,52,60,67,65)
  arc("honey",29,38,33,45,36,49,42,53)
  arc("oxide",30,45,39,57,51,62,64,66)
  arc("apricot",23,33,23,44,21,49,22,57)
  arc("rust",24,35,23,47,22,51,23,61)
  arc("honey",24,34,23,37,23,41,23,47)
  arc("honey",29,42,36,55,49,61,57,63)
  arc("gold",33,49,38,55,44,58,50,61)
  for _,p in ipairs({{31,44},{35,51},{41,57},{49,62},{58,66},{68,69}}) do
    dot(p[1],p[2],"oxide")
    dot(p[1]-1,p[2]-1,"milk")
  end
end


-- The top deck stands clear of the glasswork. Opposite rail visible
-- through the gaps between three slightly raked copper funnels.
c = s:cel("roof deck",1)
local function handrail(x0,x1,y,spacing,h)
  for x=x0,x1,spacing do
    box(x-1,y,3,h,"rim")
    line(x-1,y+1,x-1,y+h-1,"oxide")
    line(x,y+1,x,y+h-3,"smalt")
    box(x-1,y+1,2,2,"copper")
    dot(x-1,y,"honey")
    dot(x,y+2,"gold")
    dot(x+1,y+h-1,"apricot")
  end
  line(x0-1,y+1,x1+1,y+1,"ink")
  line(x0-1,y,x1+1,y,"umber")
  line(x0-1,y-1,x1+1,y-1,"gold")
  if h>=8 then line(x0,y+4,x1,y+4,"umber") end
  for x=x0+2,x1-5,21 do line(x,y-1,x+4,y-1,"milk") end
end
handrail(213,333,37,8,9)
local function chimney(x,y,r)
  for row=y,47 do
    local depth=row-y
    local cx=x-round(.12*depth)
    local reach=r+floor(max(depth-7,0)/7)
    for k=-reach,reach do
      local u=(k+reach)/(2*reach)
      local top = depth<=6 or depth>=14
      local colour
      if abs(k)==reach then colour="rim"
      elseif u<.12 then colour="rust"
      elseif u<.23 then colour=top and "copper" or "apricot"
      elseif u<.38 then colour=top and "apricot" or "gold"
      elseif u<.47 then colour=top and "rust" or "copper"
      elseif u<.58 then colour="rust"
      elseif u<.72 then colour="oxide"
      elseif u<.89 then colour="umber"
      else colour="rose" end
      dot(cx+k,row,colour)
    end
    if depth==12 then
      line(cx-reach-1,row,cx+reach+1,row,"rim")
      line(cx-reach,row-1,cx+reach,row-1,"apricot")
      line(cx-reach+2,row-1,cx-1,row-1,"milk")
    end
  end
  line(x-r+4,y+6,x-r+3,y+10,"honey")
  box(x-r-2,y+1,2*r+5,4,"rim")
  box(x-r-1,y+1,2*r+3,3,"oxide")
  box(x-r,y+2,r+2,2,"apricot")
  line(x-r-1,y+1,x+r,y+1,"gold")
  line(x-r,y,x+r,y,"rim")
  line(x-r,y,x-1,y,"honey")
  line(x-r,y+1,x-3,y+1,"milk")
  dot(x-r+3,y+2,"milk")
  dot(x-r+2,y+3,"honey")
  dot(x+r,y+3,"rose")
  dot(x+r-2,y+1,"honey")
  dot(x+1,y+3,"gold")
end
chimney(251,24,8)
chimney(288,27,7)
chimney(319,28,6)
box(210,42,128,5,"rim")
line(211,42,336,42,"gold")
line(219,43,261,43,"oxide")
handrail(217,334,39,13,5)
for i=218,332,13 do
  line(i,35,i,42,"rim")
  line(i-1,36,i-1,41,"oxide")
  line(i-1,35,i,35,"apricot")
  dot(i-1,35,"honey")
  dot(i,38,"peach")
  dot(i-2,41,"ice")
end

-- Five folded steering fins. Top edges catch the light, lower membranes
-- reflect the dark roof. The sockets step down toward the stern.
local function vane(x,y,w,rise)
  local u,v=x+w,y-rise
  shape("rim",{
    {{x,y},{x+4,y-rise*.7},{u-18,v+1},{u,v}},
    {{u,v},{u-8,v+4},{u-14,y-1},{x+8,y+1}},
  })
  shape("indigo",{
    {{x+2,y-1},{x+7,y-rise*.7},{u-15,v+2},{u-4,v+1}},
    {{u-4,v+1},{u-13,v+6},{u-14,y-2},{x+8,y}},
  })
  shape("slate",{
    {{x+5,y-2},{x+11,y-rise*.7},{u-16,v+2},{u-6,v+2}},
    {{u-6,v+2},{u-15,v+5},{x+18,y-5},{x+8,y-2}},
  })
  arc("haze",x+7,y-3,x+14,y-rise*.72,u-22,v+3,u-7,v+2)
  arc("sky",x+5,y-3,x+12,y-rise*.7,u-14,v+2,u-5,v+1)
  arc("copper",x+1,y-1,x+5,y-rise*.7,u-15,v+1,u-2,v)
  arc("honey",x,y-1,x+4,y-rise*.7,u-18,v,u-1,v)
  arc("gold",x+9,y,u-17,y-2,u-12,v+6,u-2,v+1)
  arc("bronze",x+7,y-1,x+13,y-1,u-13,v+5,u-7,v+2)
  line(x+6,y-2,x+10,y-2,"peach")
  arc("milk",x+6,y-rise*.43,x+9,y-rise*.55,x+13,y-rise*.67,x+18,y-rise*.77)
  dot(u-1,v,"milk")
  dot(x+4,y-3,"honey")
end
-- A shaded web connects the folded tips at the base.
poly("ironBlue",{{349,43},{363,36},{363,41},{376,35},{375,41},{388,40},{410,45}})
for _,p in ipairs({{333,43,37,19},{350,43,36,17},{370,43,40,15},
                   {390,44,37,13},{408,45,33,11}}) do vane(table.unpack(p)) end
for _,p in ipairs({{366,28},{377,34},{422,35}}) do dot(p[1],p[2],"rim") end
box(339,42,93,5,"rim")
line(341,42,429,42,"apricot")
line(352,43,403,43,"umber")
for _,x in ipairs({347,370,392,413}) do
  local r = x==347 and 5 or 2
  c:circle(x,42,r,"rim",true)
  c:circle(x,41,r-1,"copper",true)
  if r>2 then
    c:circle(x,42,r-1,"oxide",true)
    c:circle(x,42,r-2,"indigo",true)
    c:circle(x,42,r-3,"gold",true)
    dot(x,42,"umber")
    dot(x-1,41,"milk")
    line(x-2,38,x+1,38,"honey")
  else dot(x-1,40,"honey") end
end

-- Lantern glass, with simple silhouettes against open sky.
local function lantern(x,y,h)
  box(x-1,y+4,3,h-3,"rim")
  line(x,y+5,x,y+h-1,"indigo")
  line(x-1,y+6,x-1,y+h-4,"copper")
  line(x-2,y+h-2,x+2,y+h-2,"rim")
  line(x-2,y+h-3,x+1,y+h-3,"gold")
  c:grid(x-3,y-3,{
    "...a...", "...g...", "..gro..", ".gmhgo.", "ruuuuur",
    ".owmgo.", ".ogwgo.", ".agwgo.", "..ror..", ".rahhr.", "..uru..",
  },{a="apricot",o="oxide",g="gold",h="honey",m="milk",w="wax",r="rim",u="umber"})
end

-- Crown and gleaming rolled eaves of the wheelhouse.
local function crown(x,y)
  box(x-5,y+5,11,7,"rim")
  box(x-4,y+6,9,5,"oxide")
  for i=x-4,x+4,4 do
    box(i,y+6,1,4,"gold")
    dot(i,y+7,"milk")
  end
  line(x-6,y+5,x+6,y+5,"rim")
  line(x-5,y+4,x+4,y+4,"apricot")
  line(x-4,y+4,x,y+4,"honey")
  line(x-2,y+3,x+2,y+3,"copper")
  line(x,y-2,x,y+3,"umber")
  dot(x,y-2,"apricot")
  line(x-1,y+1,x+1,y+1,"gold")
  dot(x-1,y,"milk")
end
local function eave(x,y,w)
  box(x,y,w,4,"rim")
  line(x,y,x+w-2,y,"honey")
  line(x+1,y+1,x+w-2,y+1,"copper")
  line(x+1,y+2,x+w-2,y+2,"umber")
  for i=x+2,x+w-5,8 do
    dot(i,y+2,"apricot")
    line(i+1,y+1,i+2,y+1,"gold")
    dot(i,y,"milk")
    dot(i+2,y+3,"oxide")
  end
end
local function bridge(x,y,w,h)
  box(x+3,y,w-6,h,"ink")
  for j=x+5,x+w-6,7 do
    box(j,y+2,5,h-3,"oxide")
    box(j,y+3,4,h-4,"gold")
    box(j+1,y+3,2,h-5,"flame")
    line(j-2,y+1,j-2,y+h-1,"indigo")
    line(j-1,y+2,j-1,y+h-2,"copper")
    dot(j+1,y+4,"milk")
    if j%3==0 then line(j+3,y+3,j+3,y+h-2,"rust") end
    line(j,y+6,j+4,y+6,"rust")
  end
  eave(x+1,y+h,w-2)
  local r=w*.5
  for i=0,w-1 do
    local q=(i-r)/r
    local u,v=x+i,y-1-round((1-q*q)*5)
    line(u,v,u,y+1,"rim")
    line(u,v+1,u,y,"indigo")
    if i%7<2 then line(u,v+1,u,y,"umber") end
    dot(u,v,"apricot")
    if i<w*.76 then dot(u,v-1,"honey") end
    if i<w*.46 or i%13<3 then dot(u,v-1,"ice") end
    if v<y-3 and i%7>=2 then dot(u,v+1,"smalt") end
    if i%7==1 then dot(u,y,"gold") end
  end
  line(x+1,y+1,x+w-2,y+1,"rim")
  line(x+4,y+1,x+round(r),y+1,"apricot")
end
crown(185,16)
bridge(157,34,60,10)
lantern(221,23,21)
crown(97,39)
box(91,64,28,12,"ironBlue")
box(94,65,21,3,"indigo")
for u=94,115,7 do
  line(u,65,u,73,"umber")
  dot(u,67,"gold")
  dot(u+2,68,"sky")
end
bridge(88,50,37,12)
lantern(53,45,19)
lantern(76,36,32)
lantern(133,32,14)
lantern(463,57,23)

-- Blue glazed bonnets cover the smaller salons. The two across the bow
-- overlap the base of the bridge and leave a narrow promenade.
local function salon(x,y,w,depth,bays)
  local base = y+depth
  box(x+3,base,w-5,79-base,"ink")
  box(x+4,base+2,w-8,77-base,"indigo")
  local step=(w-9)/bays
  for i=0,bays-1 do
    local a,b=x+5+round(i*step),x+2+round((i+1)*step)
    local top=base+6
    local m=(a+b)//2
    box(a,top+1,b-a+1,74-top,"rim")
    box(a+1,top-1,b-a-1,4,"umber")
    box(a+2,top-2,b-a-3,3,"copper")
    box(a+1,top+1,b-a-1,71-top,"copper")
    box(a+2,top,b-a-3,71-top,"amber")
    box(a+3,top-1,b-a-5,8,"wax")
    box(m-1,top,3,7,"flame")
    line(a+1,top+3,b-1,top+3,"oxide")
    line(m,top-1,m,72,"oxide")
    line(a-1,base+3,a-1,72,"rust")
    line(a,top+1,a,69,"oxide")
    line(a+1,top,a+2,top-1,"honey")
    dot(a+2,top+4,"milk")
    line(a+3,top+5,a+3,top+7,"flame")
    dot(m+1,top+2,"milk")
    dot(b,top+2,"apricot")
    line(a,72,b,72,"copper")
    line(a,73,b,73,"umber")
  end
  -- Arch only the shoulders, leaving a broad horizontal ridge.
  local r=min(20,w*.413)
  local function at(u)
    local q=1-min(r,u,w-1-u)/r
    return base-round(math.sqrt(1-q*q)*depth)
  end
  for i=0,w-1 do
    local u=x+i
    local v=at(i)
    line(u,v,u,base,"rim")
    if base-v>1 then
      line(u,v+1,u,base-1,"slate")
      line(u,v+1,u,v+2,"smalt")
      if base-v>=5 then line(u,base-3,u,base-1,"haze") end
    end
    if i<w*.8 then dot(u,v,"gold") end
    if i<w*.42 or i%23<4 then dot(u,v-1,"milk") end
    if i<w*.32 and base-v>5 then line(u,base-2,u,base-1,"sky") end
    if base-v>6 and (i+2)%9==0 then
      line(u+1,base-5,u,base-3,"sky")
      dot(u,base-2,"ice")
    end
  end
  for i=5,w-4,9 do
    local foot=x+i
    local top=foot+round((.5-i/w)*8)
    local v=at(top-x)
    line(top+1,v+1,foot+1,base,"rim")
    line(top,v+1,foot,base,"oxide")
    dot(top,v+1,"gold")
    if i<w*.6 then dot(foot,base-1,"honey") end
  end
  eave(x,base,w)
  for j=x+6,x+w-5,12 do
    dot(j,base+3,"apricot")
    line(j,base+4,j,base+7,"gold")
    dot(j,base+5,"milk")
  end
end
salon(115,40,58,11,3)
salon(342,45,110,8,7)
handrail(57,119,57,10,14)
handrail(83,166,69,9,10)
handrail(363,468,70,10,9)
for _,p in ipairs({{63,57},{98,57},{118,69},{145,69},{383,70},{451,70}}) do
  local x,y=table.unpack(p)
  line(x,y,x+2,y,"sky")
  dot(x+1,y-1,"ice")
  dot(x+4,y,"peach")
end
-- A few bright flowers behind the low rail.
for _,p in ipairs({{114,69},{122,71},{125,69},{132,71},{135,68},{141,69},{149,70},{152,69}}) do
  local x,y = table.unpack(p)
  box(x-1,y,4,3,"wine")
  line(x-1,y+2,x+1,y+2,"iron")
  line(x,y-1,x+1,y-1,"rose")
  line(x+1,y,x+2,y,"blush")
  dot(x-1,y,"milk")
  dot(x+2,y+1,"honey")
end


-- The five bays of the glass winter garden are the brightest feature.
-- A bank of interior light spans the clerestories, each with a small
-- suspended two-armed pendant. Keep the low shapes behind the glazing.
c = s:cel("winter garden",1)
local function bay(x,i)
  local y = 55
  box(x,54,36,25,"rim")
  for u=2,34 do
    local mid=abs(18-u)
    local f=mid<=8 and 0 or ({0,1,1,2,2,3,5,7})[mid-8]
    local t=y+f
    local k=x+u
    line(k,t,k,76,"copper")
    line(k,t+1,k,73,"hot")
    if mid<=14 then
      line(k,t+2,k,71,"amber")
      line(k,t+3,k,69,"wax")
      if mid<=12 then
        line(k,t+5,k,67,"flame")
        if mid<=8 and i~=1 then line(k,61,k,65,"flame") end
      end
      if mid>=14 then line(k,t+1,k,t+2,"gold") end
    end
    dot(k,t,mid>10 and "oxide" or "rust")
    if u<9 then dot(k,t+1,"honey") end
  end
  for _,u in ipairs({x+8,x+27}) do
    line(u,y+1,u,75,"copper")
    line(u+1,60,u+1,70,"flame")
    dot(u+1,y+2,"honey")
  end
  line(x+4,60,x+32,60,"oxide")
  line(x+5,61,x+31,61,"gold")
  line(x+8,61,x+13,61,"flame")
  line(x+17,55,x+17,59,"oxide")
  line(x+18,55,x+18,59,"gold")
  line(x+2,61,x+2,74,"oxide")
  line(x+3,61,x+3,74,"rust")
  line(x+33,61,x+33,74,"copper")
  line(x+34,60,x+34,74,"umber")
  line(x+4,61,x+4,73,"gold")
  line(x+23,61,x+23,68,"gold")
  line(x+12,57,x+12,67,"gold")
  dot(x+22,58,"gold")
  dot(x+15,57,"honey")
  -- Warm side reflections off the jambs.
  line(x+5,63,x+5,69,"honey")
  line(x+31,64,x+31,70,"wax")
  dot(x+6,63,"milk")
  dot(x+26,61,"milk")
  if i%2==0 then line(x+20,62,x+18,66,"shine")
  else line(x+15,63,x+14,65,"shine") end
  -- The pendant sits just above the rail line in each bay.
  c:grid(x+12,57,{
    ".....oa......",
    ".....ro......",
    "....oga......",
    "..rogwgaor...",
    "..wmwwmmwa...",
    "..mwfwmhwm...",
    "..ga.hmaag...",
    ".....wm......",
    ".....af......",
  },{o="rust",r="oxide",a="apricot",g="amber",m="milk",w="shine",h="honey",f="wax"})
end
box(173,50,189,29,"ink")
for i=1,5 do bay(176+(i-1)*36,i) end

-- Hints of heads and shoulders, lamps, leaves and linen on the other
-- side of the glass. All silhouettes disappear behind the rail.
local function shadow(x,y,dir,shade)
  local k=shade or "ironBlue"
  y=y-1-(x%4==0 and 1 or 0)
  line(x-1,y,x+1,y,"wine")
  box(x-1,y+1,3,3,k)
  dot(x+dir,y+2,"rose")
  dot(x+dir*2,y+2,"blush")
  line(x,y+3,x,y+5,k)
  box(x-2,y+5,5,70-y,k)
  line(x-3*dir,y+6,x-3*dir,74,"umber")
  line(x-1,y+4,x+1,y+4,k)
  dot(x-2*dir,y+4,"rose")
  dot(x+dir,y+4,"gold")
  dot(x-2*dir,y+5,"wine")
  line(x+dir*2,y+5,x+dir*4,y+7,"wine")
  dot(x-dir*2,y+1,"wine")
  dot(x+dir*3,y+6,"rust")
  dot(x+dir,y+6,"rose")
  dot(x-1,y,"blush")
end
for _,p in ipairs({
  {201,67,-1},{219,68,1,"wine"},{229,67,1},{239,68,-1,"velvet"},
  {256,66,1},{266,68,-1,"wine"},{276,67,-1},{291,68,1},{303,67,1,"velvet"},
  {312,68,-1,"wine"},{328,66,1},{341,68,-1,"wine"},{348,68,-1},
}) do shadow(table.unpack(p)) end
for _,x in ipairs({191,233,260,307,334}) do
  line(x-4,73,x+5,73,"rose")
  line(x-3,72,x+4,72,"blush")
  line(x-1,72,x+2,72,"milk")
  line(x,70,x,71,"copper")
  dot(x,69,"milk")
  dot(x+3,71,"flame")
end
for _,p in ipairs({{186,66},{247,69},{320,68}}) do
  local x,y=table.unpack(p)
  for _,dir in ipairs({-1,1}) do
    line(x,y+4,x+dir*2,y,"iron_d")
    line(x+dir*2,y,x+dir*4,y+2,"iron")
    line(x,y+6,x+dir*3,y+2,"ironBlue")
    dot(x+dir,y+4,"slate")
  end
  box(x-2,y+5,5,70-y,"rust")
  dot(x-1,y+6,"gold")
end

-- Roof of bent glass. Silver-blue reflections sit in the upper panes
-- and catch the steel ribs above the gold transom.
local function skylight()
  for x=176,356 do
    local d=min(x-176,356-x)
    local y = 44+(({8,6,5,4,3,2,2,1,1,1})[d+1] or 0)
    line(x,y,x,55,"rim")
    if d>2 then
      line(x,y+1,x,53,"indigo")
      dot(x,y+1,"oxide")
      if d>5 then
        line(x,y+2,x,52,"slate")
        line(x,49,x,51,"haze")
        dot(x,50,"sky")
        dot(x,52,"honey")
        dot(x,53,"rust")
      end
    end
    if d>6 then dot(x,y-1,x%27<9 and "milk" or "gold") end
  end
  for i=0,4 do
    local x=176+i*36
    for j=1,3 do
      local u=x+9*j
      local v=u+((j-2)*2)
      line(v,46,u,52,"umber")
      line(v+1,47,u+1,51,"smalt")
      dot(u,53,"gold")
    end
    for _,q in ipairs({4,12,16,24,30}) do
      local u=x+q
      if u>184 and u<348 then
        line(u+2,48,u,50,(q==12 or q==30) and "sky" or "ice")
        dot(u-1,51,"honey")
        if q==24 then line(u+3,49,u+2,50,"sky") end
      end
    end
    line(x+9,47,x+29,47,"apricot")
    line(x+15,47,x+22,47,"honey")
    line(x+4,54,x+32,54,"copper")
    line(x+6,54,x+13,54,"honey")
    dot(x+27,54,"gold")
  end
end
skylight()

local function hoop(x,lean)
  for d=0,10 do
    local u=x+round(lean*(1-d/10)^2)
    local y=45+d
    line(u-1,y,u+1,y,"ink")
    dot(u,y,d>1 and "oxide" or "apricot")
    if d<=6 then dot(u-1,y,d<=3 and "honey" or "gold") end
    if d>=3 and d<=6 then dot(u+1,y,"indigo") end
  end
  box(x-1,55,3,23,"rim")
  line(x-1,55,x-1,76,"indigo")
  line(x,56,x,76,"oxide")
  line(x,59,x,69,"apricot")
  box(x-2,54,5,3,"umber")
  line(x-1,54,x+1,54,"gold")
  dot(x-1,55,"honey")
  dot(x,55,"apricot")
  line(x-1,70,x+1,70,"copper")
  dot(x-1,70,"gold")
end
for i=0,5 do hoop(176+36*i,({8,-4,-4,-4,-4,-7})[i+1]) end
handrail(176,356,74,12,5)
for u=179,352,6 do
  line(u,76,u+4,76,"ironBlue")
  dot(u,76,"slate")
  dot(u+1,76,"rose")
end

-- Indigo standards repeat the fan cut into the prow.
local function standard(x)
  poly("rim",{{x-7,48},{x+7,48},{x+7,76},{x,82},{x-7,76}})
  poly("gold",{{x-6,49},{x+6,49},{x+6,76},{x,81},{x-6,76}})
  poly("royal",{{x-5,49},{x+5,49},{x+5,74},{x,78},{x-5,74}})
  line(x-5,51,x-5,73,"silk")
  line(x+4,50,x+4,74,"velvet")
  line(x+5,61,x+5,73,"royal")
  line(x-3,51,x-3,58,"silk")
  line(x+1,70,x+1,76,"silk")
  c:grid(x-4,58,{
    "....h....",
    "...hga...",
    "..hagag..",
    ".a.ag.aa.",
    "hgaggg.ah",
    "..a.g.a..",
    "...aga...",
    "....g....",
    "....a....",
    "....a....",
  },{g="gold",h="honey",a="apricot"})
  dot(x-4,75,"honey")
  dot(x-2,77,"honey")
  dot(x+3,76,"honey")
  line(x-8,48,x+8,48,"rim")
  line(x-7,47,x+7,47,"apricot")
  line(x-6,47,x,47,"honey")
  box(x-8,46,3,3,"copper")
  dot(x-8,46,"milk")
  dot(x-7,47,"gold")
  dot(x-6,48,"rust")
  line(x-5,49,x+4,49,"velvet")
  for i=x-4,x+4,4 do dot(i,49,"copper") end
  dot(x,80,"milk")
end
c = s:cel("gunwale",1)
gunwale()
prow()
standard(170)
standard(363)
return s
