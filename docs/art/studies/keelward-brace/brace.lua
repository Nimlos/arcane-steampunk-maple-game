-- Keelward. A blue iron trestle carries the ship lift over the quay.
-- Visual target: keelward-v1
-- 128 × 256, one still elevation. Both towers stand in the same sunlight.
local palette = {table.unpack((require("palette")))}
local function ramp(name,shades)
  local colors = {}
  for i,hex in ipairs(shades) do
    colors[i] = name..i
    palette[#palette+1] = {colors[i],"#"..hex}
  end
  return colors
end
local steel = ramp("blue",{
  "221e36","2b2b48","343856","41496b","515c82","6879a0","94acd0","d3e2ec"
})
local wood = ramp("timber",{
  "33223b","502d40","73404a","98534c","b66a4f","d48c5a","f0b976"
})
local bronze = ramp("bronze",{
  "623344","914338","b85b37","ce6a35","e99842","ffba54","ffde8a","fffcdf"
})
local ice = ramp("snow",{
  "525a91","7f94c7","a7c3ec","d2e7ff","eef9ff","fffefa"
})
local beam = ramp("beam",{"38344b","544458","785456","ab7054"})
local light = ramp("glass",{"d65427","ff862b","ffc046","ffe975","ffffcf"})
local s = px.sprite{w=128,h=256,palette=palette}
local c = s:layer("structures")
local ink = steel[1]
local sides = {-1,1}
local function round(v) return math.floor(v+.5) end
local function side(d,x) return d<0 and x or 127-x end
local function rows(x,y,w,...)
  for n,t in ipairs({...}) do c:fill(x,y+n-1,w,1,t) end
end
local function stud(x,y,bright)
  c:fill(x-1,y-1,3,3,ink)
  c:fill(x-1,y-1,2,2,bright and bronze[5] or wood[4])
  c:px(x-1,y-1,bright and bronze[8] or wood[7])
  c:px(x,y,bronze[1])
end

-- A small drift builds up against the back of a raised lip. The lower
-- blue edge breaks away into icicles of unequal length.
local function drift(x,y,heights)
  for i,h in ipairs(heights) do
    local u=x+i-1
    c:fill(u,y-h,1,h+1,ice[4])
    c:fill(u,y-h,1,math.max(1,h-1),ice[u>80 and 5 or 6])
    c:px(u,y,h<3 and ice[3] or ice[4])
    if h>=4 then c:px(u,y+1,ice[2]) end
  end
end
local function drip(x,y,h)
  c:fill(x-1,y,3,2,ice[3])
  c:fill(x,y+1,2,h-2,ice[2])
  c:fill(x,y,1,h,ice[4])
  c:fill(x,y,1,h//2,ice[6])
  if h>=7 then
    c:px(x-1,y+2,ice[1])
    c:px(x+1,y+3,ice[3])
    c:px(x,y+h-3,ice[6])
  end
end

-- The long oak cross ties pass behind the two main stanchions.
for _,d in ipairs(sides) do
  for y=54,140 do
    local x=side(d,43+(y-54)*6//11)
    c:fill(x-5,y,11,1,ink)
    c:fill(x-4,y,8,1,wood[2])
    c:fill(x-4,y,6,1,wood[y<65 and 3 or 4])
    c:px(x-4,y,wood[d>0 and 5 or 6])
    if y>76 and y<102 then c:px(x-3,y,wood[5]) end
    if y>107 and y<117 then c:px(x,y,wood[3]) end
  end
end

-- Curved seats cast beneath the outboard ends of the top bearer.
-- The inner rib leaves two small windows above the spring of the arch.
local function knee(d)
  for j=0,23 do
    local x = side(d,19+j)
    local y = 12+j*2//3
    rows(x,y,1,ink,wood[5],wood[4],wood[3],wood[3],wood[2],ink)
  end
  for y=16,59 do
    for u=2,43 do
      local dist=math.sqrt((u+6)^2+(y-60)^2)
      if dist>=36 and dist<=46 then
        local tone = dist<37 and ink or dist<38 and steel[5] or
          dist<40 and steel[3] or dist<41 and steel[1] or dist<42 and wood[5] or
          dist<44 and wood[3] or dist<45 and wood[2] or ink
        c:px(side(d,u),y,tone)
        if dist>41 and dist<=42 and y>24 and y<=34 then
          c:px(side(d,u),y,wood[d<0 and 7 or 6])
        end
      end
    end
  end
  stud(side(d,19),25,true)
  stud(side(d,32),39,false)
end
for _,d in ipairs(sides) do knee(d) end

-- The arch over the walk is narrow at the crown and opens towards the
-- feet. The lower edge catches the pale colour of the snow on the ground.
for y=136,186 do
  for x=33,94 do
    local r=math.sqrt((x-63.5)^2+(math.min(y-173,0)*.85)^2)
    if y>173 then r=r-(y-173)*.25 end
    if r>=18 and r<28 then
      local tone = r<19 and ink or r<20 and steel[5] or r<21 and steel[3] or
        r<23 and steel[2] or r<24 and wood[6] or r<26 and wood[3] or ink
      c:px(x,y,tone)
    end
  end
end
local function post(d)
  for y=8,234 do
    local x=side(d,46-y//14)
    c:fill(x-9,y,19,1,ink)
    local shade = y<32 or y>=145 and y<161 or y>=69 and y<78
    c:fill(x-8,y,16,1,steel[shade and 2 or 3])
    c:fill(x-8,y,3,1,steel[shade and 4 or 5])
    c:px(x-8,y,steel[shade and 5 or d<0 and 7 or 6])
    c:px(x-5,y,ink)
    c:fill(x-4,y,9,1,wood[2])
    c:fill(x-4,y,7,1,wood[shade and 3 or 4])
    c:px(x-4,y,wood[shade and 4 or 6])
    if y%31<18 then c:px(x-3,y,wood[shade and 3 or 5]) end
    if y%39>19 then c:px(x+1,y,wood[3]) end
    c:px(x+5,y,ink)
    c:px(x+6,y,steel[shade and 3 or 5])
    c:px(x+7,y,steel[shade and 2 or 4])
    if y%59<8 then c:px(x-8,y,steel[6]) end
    if y%64>=41 and y%64<46 then c:px(x-7,y,steel[6]) end
    if y%64>39 and y%64<50 then c:px(x,y,wood[5]) end
    if y>145 and y<216 then
      local q=side(d,31-(y-146)//4)
      if y>=183 then q=side(d,22-(y-182)*3//10) end
      c:fill(q-6,y,13,1,ink)
      c:fill(q-5,y,9,1,steel[3])
      c:fill(q-5,y,2,1,steel[5])
      c:px(q-5,y,steel[d<0 and 7 or 6])
      c:px(q-3,y,ink)
      c:px(q+3,y,steel[5])
      if y<157 then
        c:fill(q-4,y,7,1,steel[2])
      elseif y<178 then
        c:px(q+5*d,y,wood[6])
        c:px(q+4*d,y,wood[4])
        c:px(q+3*d,y,wood[3])
      elseif y>=190 then
        c:fill(q-2,y,3,1,steel[4])
        c:px(q-2,y,steel[5])
        if y>=198 and y<=206 then c:px(q-1,y,steel[5]) end
      end
    end
  end
end
for _,d in ipairs(sides) do post(d) end

-- Slivers of fresh timber in the rebates show where the paint has worn.
for _,p in ipairs({{42,24,7},{83,30,9},{38,81,8},{87,78,6},{39,112,5},
                   {91,115,8},{32,161,10},{92,159,6},{30,199,8},{95,196,10}}) do
  local x,y,h=table.unpack(p)
  c:line(x,y,x,y+h,wood[5])
  c:line(x,y+3,x,y+h-2,wood[6])
  c:line(x+1,y+h-3,x+1,y+h+2,wood[5])
end

-- The tie below the cross carries a pair of pendant lamps.
local function tie(x,y,w)
  rows(x,y,w,ink,steel[6],steel[4],steel[2],wood[2],wood[3],wood[4],wood[3],
    wood[2],ink,steel[5],steel[3],steel[2],ink)
  for _,u in ipairs({x,x+w-5}) do
    rows(u,y,5,ink,bronze[6],bronze[3],wood[2],wood[4],wood[4],wood[3],
      wood[3],wood[3],wood[2],bronze[4],bronze[3],bronze[1],ink)
    c:fill(u+1,y+2,1,8,wood[6])
    c:fill(u+4,y,1,13,ink)
    c:fill(u,y,1,13,ink)
    stud(u+2,y+5,true)
  end
end
tie(30,52,68)
tie(9,132,110)
for _,d in ipairs(sides) do
  stud(side(d,55),58,false)
  stud(side(d,52),138,false)
  stud(side(d,19),138,true)
  c:fill(side(d,57),54,3,1,steel[6])
  c:fill(side(d,52),134,4,1,steel[6])
  c:fill(side(d,44)-(d>0 and 5 or 0),145,6,2,ink)
end
-- Centre key driven through the iron hoop at the head of the arch.
rows(59,130,10,ink,bronze[6],bronze[4],bronze[2],wood[2])
c:fill(59,135,10,14,ink)
c:fill(60,135,8,13,wood[3])
c:fill(61,135,2,11,wood[5])
c:fill(66,135,1,10,wood[2])
rows(60,144,8,bronze[5],bronze[3],bronze[1])
c:circle(63.5,139,3,ink,true)
c:circle(63.5,139,2,bronze[3],true)
stud(63,139,true)
rows(61,149,6,wood[2],ink)

-- The two crossing timbers are locked with a square bolt. A thin copper
-- seam runs around the edge of the bevelled iron plate.
local function lock(x,y,r)
  for v=-r,r do
    local w=math.min(r,r*2-4-math.abs(v))
    for u=-w,w do
      local edge=math.min(w-math.abs(u),r-math.abs(v))
      local lit=u+v<=0
      local t=edge<1 and ink or edge==1 and bronze[lit and 6 or 2] or
              edge==2 and bronze[lit and 4 or 1] or edge==3 and ink or
              edge==4 and steel[lit and 2 or 5] or steel[lit and 4 or 3]
      c:px(x+u,y+v,t)
    end
  end
  for _,d in ipairs(sides) do
    stud(x+(r-4)*d,y-r+4,false)
    stud(x+(r-4)*d,y+r-4,false)
  end
  c:grid(x-4,y-4,{
    "...iii...", "..iHlbi..", ".iHhgabi.", "ihhgggari", "ihgaaaari",
    "igarrbrri", ".iarbbri.", "..irrri..", "...iii..."
  },{i=ink,b=bronze[2],r=bronze[1],a=bronze[4],g=bronze[5],
     h=bronze[6],l=bronze[7],H=bronze[8]})
end
lock(63,92,9)
local function band(x,y,w)
  c:fill(x,y,w,7,ink)
  rows(x+1,y+1,w-2,bronze[5],wood[5],wood[3],wood[3],wood[2])
  c:fill(x+1,y+1,1,5,bronze[5])
  c:fill(x+2,y+2,3,2,bronze[3])
  c:fill(x+3,y+1,5,1,bronze[7])
  c:fill(x+3,y+2,2,1,bronze[5])
  c:fill(x+w-4,y+2,3,3,wood[2])
  c:fill(x+w-2,y+1,1,4,wood[4])
  stud(x+5,y+3,true)
  stud(x+w-6,y+3,false)
end
for _,d in ipairs(sides) do
  for _,y in ipairs({58,138}) do
    local x=side(d,46-y//14)
    band(x-11,y-14,23)
    band(x-11,y+8,23)
    if y==58 then
      lock(x,y,9)
    else
      c:fill(x-11,y-8,23,17,ink)
      c:fill(x-10,y-7,21,15,steel[3])
      c:fill(x-10,y-7,1,14,steel[6])
      c:fill(x-9,y-6,2,12,steel[4])
      c:fill(x+8,y-6,2,13,steel[2])
      c:fill(x-8,y+7,17,1,steel[5])
      c:circle(x,y,8,ink,true)
      c:circle(x,y,7,bronze[2],true)
      c:circle(x-1,y-1,6,bronze[6],true)
      c:circle(x,y,5,bronze[3],true)
      c:circle(x,y,4,ink,true)
      c:circle(x,y,3,wood[3],true)
      c:circle(x-1,y-1,2,wood[6],true)
      stud(x,y,true)
      c:line(x-6,y-3,x-3,y-6,bronze[8])
      c:line(x+4,y+5,x+5,y+4,bronze[5])
    end
  end
  band(side(d,39)-10,100,21)
  band(side(d,33)-10,186,21)
end

-- Twin caged work lamps hang just clear of the sloping buttresses.
-- Light picks out the iron edge behind the glass.
local function lamp(x)
  c:grid(x-7,145,{
    "....iiiiiii....",
    "....ihggabi....",
    ".....irbri.....",
    "......igi......",
    ".....ihgbi.....",
    "....iHgagri....",
    "...ihgahgbri...",
    "..ihgahhgabrri.",
    ".ihggahhgabbri.",
    "ihhhggggaaabbri",
    "irrbbbrrrbbbrri",
    ".ihhggghhgabi..",
    ".ibgorrooobrri.",
    ".ibglagffgarri.",
    ".ibggafYfgabri.",
    "..rglgYYYfari..",
    "..rglgYYYfari..",
    "..rglgYYYfari..",
    "..rgllfYflari..",
    "..rggagflggri..",
    "..irrggggbbri..",
    "..ihhhhgggabi..",
    "..irbbbbbbari..",
    "...irraaabri...",
    ".....irbri.....",
    "......igi......",
    ".....ihgbi.....",
    "......iri......",
  },{
    i=ink, r=bronze[1], b=bronze[3], a=bronze[5],
    g=light[3], h=bronze[7], H=bronze[8],
    o=light[1], l=light[2], f=light[4], Y=light[5],
  })
end
for _,d in ipairs(sides) do
  local x=side(d,12)
  lamp(x)
  c:line(x-4,159,x-4,164,bronze[4])
  c:line(x+3,158,x+3,164,bronze[3])
  c:line(x-1,158,x-1,164,light[1])
end

-- The dry dock girder overlaps the iron lip and continues onto timber
-- where the full length of the bearer is visible from outside the lift.
rows(6,9,116,beam[2],beam[4],beam[3],beam[2],beam[1],"pants_d",
  steel[4],steel[3],steel[2],ink)
for _,d in ipairs(sides) do
  local x=side(d,9)
  c:fill(x-5,7,11,14,ink)
  c:fill(x-4,8,9,12,bronze[2])
  c:fill(x-4,8,7,9,bronze[4])
  c:fill(x-4,8,1,9,bronze[6])
  rows(x-4,8,9,bronze[7],bronze[5],bronze[3])
  rows(x-4,17,9,bronze[6],bronze[3],bronze[1])
  stud(x,13,true)
end
c:fill(40,0,48,21,ink)
c:fill(41,0,46,19,steel[3])
c:fill(43,0,42,18,steel[5])
c:fill(44,0,40,17,steel[3])
c:fill(48,0,32,18,ink)
c:fill(49,0,30,17,wood[3])
c:fill(49,10,30,1,wood[6])
for _,d in ipairs(sides) do
  local x=side(d,44)
  c:fill(x-2,0,5,16,wood[2])
  c:fill(x-1,0,3,14,wood[4])
  c:fill(x-1,0,1,13,wood[6])
  rows(x-3,13,7,ink,bronze[6],bronze[3],bronze[1],wood[2],ink)
  stud(x,7,true)
end

-- At the head the load bears on a deep, eight-ribbed iron casting.
-- Its bronze axle sits directly above the opening in the upper frame.
for y=0,30 do
  for x=48,79 do
    local u,v=x-63.5,y-14
    local r=math.sqrt(u*u+v*v)
    if r<16 then
      local lit=u+v<0
      local rib=math.min(math.abs(u),math.abs(v),math.abs(math.abs(v)-math.abs(u))*.7)
      local tone = r>15 and ink or r>14 and bronze[lit and 7 or 2] or
        r>12 and bronze[lit and 4 or 1] or r>11 and ink or
        r>10 and steel[lit and 3 or 6] or rib<.8 and steel[lit and 6 or 5] or
        rib<2 and steel[3] or steel[2]
      c:px(x,y,tone)
    end
  end
end
for i=0,7 do
  local a=(i+.5)*math.pi/4
  stud(round(63.5+13*math.cos(a)),round(14+13*math.sin(a)),i>3)
end
c:circle(63.5,14,7,ink,true)
c:circle(63.5,14,6,bronze[2],true)
c:circle(62.5,13,5,bronze[6],true)
c:circle(63.5,14,4,bronze[3],true)
c:circle(63.5,14,3,wood[2],true)
c:line(58,12,61,9,bronze[8])
c:line(50,9,52,5,bronze[8])
c:line(69,26,72,24,bronze[5])
stud(63,14,true)

-- Snow catches on the upper stops and the exposed crossheads.
drift(4,8,{1,2,2,3,3,3,4,4,4,3,3,2,2,1})
drift(27,10,{1,2,2,2,2,3,2,2,1})
drift(111,8,{1,2,2,3,3,3,4,4,4,4,3,2,2})
drip(5,8,7)
drip(122,8,10)
drift(31,45,{1,2,3,3,3,2,2,1,1})
drift(73,45,{1,1,2,2,1,2,2,2,2,1})
drift(86,45,{1,2,2,3,3,4,4,4,3,2,1})
drip(94,45,8)
drift(8,133,{1,1,2,3,4,4,3,3,2,2,2,3,3,3,4,5,5,4,4,3,2,2,1})
drift(91,125,{1,2,2,3,3,2,2,2,1})
drift(101,133,{1,2,2,3,3,4,4,4,5,5,4,4,3,3,3,2,1,1})
drip(9,133,10)
drip(12,134,6)
drip(22,134,5)
drip(105,134,6)
drip(113,133,9)
drip(117,133,10)

-- Footings and flared shoes at the level of the quay.
local function foot(d)
  local x=side(d,25)
  c:fill(x-20,230,41,26,ink)
  c:fill(x-19,231,39,19,steel[4])
  c:fill(x-19,232,39,4,steel[2])
  c:fill(x-19,236,39,1,steel[3])
  c:fill(x-19,234,2,15,steel[6])
  c:fill(x+14,234,5,15,steel[3])
  c:fill(x+18,234,1,15,steel[2])
  for u=x-12,x+12,12 do
    c:fill(u-4,236,9,13,steel[2])
    c:fill(u-3,236,7,12,steel[5])
    c:fill(u-2,237,6,10,steel[3])
    c:fill(u-3,237,1,8,steel[4])
    c:fill(u-1,240,3,6,steel[2])
    stud(u,240,false)
  end
  rows(x-21,249,43,ink,steel[7],steel[5],steel[4],steel[3],steel[2],ink)
  c:fill(x-21,250,1,5,ink)
  c:fill(x+21,250,1,5,ink)
  c:fill(x-19,251,5,1,steel[6])
  c:fill(x+9,251,9,2,steel[3])

  -- The spread casting is strapped with a thick rolled collar.
  c:fill(x-19,216,39,17,ink)
  c:fill(x-18,217,37,15,bronze[2])
  c:fill(x-18,217,29,13,bronze[3])
  c:fill(x-17,221,2,8,bronze[5])
  c:fill(x-13,221,5,8,bronze[4])
  c:fill(x-13,221,3,7,bronze[5])
  c:fill(x+15,221,2,8,bronze[1])
  c:fill(x+17,221,1,8,wood[5])
  rows(x-18,217,37,bronze[7],bronze[5],bronze[3],bronze[1])
  rows(x-18,229,37,bronze[6],bronze[3],bronze[1])
  c:fill(x-15,217,10,1,bronze[8])
  c:fill(x-14,218,6,1,bronze[7])
  c:fill(x-13,229,7,1,bronze[7])
  c:fill(x-3,221,9,1,bronze[2])
  c:fill(x-4,226,11,1,bronze[4])
  for u=x-12,x+12,12 do
    c:circle(u,225,3,wood[2],true)
    c:circle(u,225,2,bronze[4],true)
    stud(u,225,true)
  end
  rows(x-21,232,43,ink,steel[6],steel[4],steel[2],ink)
end
for _,d in ipairs(sides) do foot(d) end
drift(6,217,{1,2,3,4,4,4,3,3,2,1,1})
drift(36,217,{1,2,2,3,3,2,2,1,1})
drift(88,217,{1,2,2,1,1})
drift(108,217,{1,2,2,3,4,4,5,4,4,4,3,3,2,1})
drip(7,217,6)
drip(41,217,9)
drip(119,217,7)
drift(4,233,{2,3,2,2,2,1,1})
drift(81,233,{1,2,3,3,2,2,1})
drift(115,233,{1,1,2,2,3,3,3,2,1})
drip(5,233,11)
drip(8,234,6)
drip(83,233,7)
drip(120,233,13)
drip(123,233,8)
drift(4,250,{1,2,1,1,2,2,2,3,4,3,3,2,1})
drift(28,250,{1,1,2,2,3,3,2,1,1})
drift(81,250,{1,1,2,2,3,3,2,2,2,1,1})
drift(103,250,{1,2,3,3,4,3,3,3,2,2,1,2,2,2,1,1,1})

return s
