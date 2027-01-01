-- Keelward. A stationary shoulder beam under the Vanguard yard's gallery.
-- 384 × 176, side elevation. Warm glass and oiled oak in winter sun.
-- Visual target: keelward-v1
local palette = {table.unpack((require("palette")))}
local function ramp(name,shades)
  local colors = {}
  for i,hex in ipairs(shades) do
    colors[i] = name..i
    palette[#palette+1] = {colors[i],"#"..hex}
  end
  return colors
end
local oak = ramp("oak",{
  "241c32","382237","522d40","73404a","8d4e4a",
  "a9634b","c47d56","de965e","fcb475","ffdc9c"
})
local steel = ramp("steel",{
  "221e36","2b2b48","343856","41496b","515c82","6879a0","94acd0","d3e2ec"
})
local indigo = ramp("indigo",{
  "1c1933","262452","302e76","3c3b93","5354b5","838ce2"
})
local brass = ramp("gilt",{
  "623344","914338","b85b37","ce6a35","e99842","ffba54","ffde8a","fffcdf"
})
local glass = ramp("daylight",{
  "572b42","81404b","b8563b","e47936","fca340","ffcc63","ffea94","fffbce"
})
local snow = ramp("snow",{
  "565d98","7f94c7","a7c3ec","d2e7ff","eef9ff","fffefa"
})
local s = px.sprite{w=384,h=176,palette=palette}
local c = s:layer("structures")
local ink = oak[1]
local sides = {-1,1}
local abs,min,max = math.abs,math.min,math.max
local function round(x) return math.floor(x+.5) end
local function rows(x,y,w,...)
  for n,t in ipairs({...}) do c:fill(x,y+n-1,w,1,t) end
end
local function peg(x,y,lit)
  c:fill(x-1,y-1,3,3,ink)
  c:fill(x-1,y-1,2,2,lit and brass[5] or oak[5])
  c:px(x-1,y-1,lit and brass[8] or oak[9])
  c:px(x,y,brass[1])
end

-- Crown of the open gallery. A shallow bowed window screens the upper
-- lookout from the wind. Its centre light stays clear at head height.
local function gallery()
  for x=112,272 do
    local u=x-192
    for y=3,63 do
      local r=math.sqrt((u*.72)^2+(y-58)^2)
      if r<=55 then
        local tone
        if r>45 then
          local side = u<15 and 0 or 1
          tone = r>54 and ink or r>52 and steel[6-side] or
            r>51 and ink or r>50 and oak[9-side] or r>47 and oak[6-side] or
            r>46 and oak[4-side] or ink
        else
          local t=math.floor(7.8-r/10)
          if abs(u)>=19 then t=t-1 end
          if abs(u)>=36 then t=t-1 end
          if r>42 then t=t-1 end
          if y>36 and y<41 then t=t-1 end
          if abs(u)>=20 and abs(u)<=32 and y>40 then t=t+1 end
          if abs(u)<16 and y<33 and y>=17 then
            t=max(t,4)
            if (u*.55)^2+(y-35)^2<175 then t=5 end
            if (u*.75)^2+(y-35)^2<53 then t=6 end
          end
          t=max(1,min(7,t))
          tone=glass[t]
        end
        c:px(x,y,tone)
      end
    end
  end
  for _,dir in ipairs(sides) do
    c:line(192+dir*11,25,192+dir*14,22,glass[5])
    c:line(192+dir*10,28,192+dir*14,24,glass[5])
    -- Narrow lights on the curved transom, with the hot panes below.
    for i=0,2 do
      local x=192+dir*(18*i+9)
      for y=37,53 do
        local width=round(math.sqrt(1-(max(0,46-y)/9)^2)*7)
        local bright=({8,7,5})[i+1]
        c:fill(x-width,y,2*width+1,1,glass[bright-1])
        if y>39 then
          c:fill(x-width+1,y,2*width-1,1,glass[bright])
          c:fill(x+width-2,y,2,1,glass[bright-1])
        end
        if y>46 then c:fill(x-width+2,y,3,1,glass[bright-1]) end
      end
      c:line(x-4,46,x,42,glass[8-i])
      c:line(x-4,48,x+3,41,glass[8-i])
      c:fill(x-1,37,2,17,glass[3])
      c:fill(x-1,39,1,14,glass[5])
      if i>0 then
        c:line(x-3,33,x+4,26,glass[5-i])
        c:line(x-5,33,x+2,26,glass[5-i])
      end
    end
    for _,offset in ipairs({18,36,52}) do
      local x=192+offset*dir
      local y=58-round(math.sqrt(46^2-(offset*.72)^2))
      c:fill(x-2,y,5,64-y,oak[2])
      c:fill(x-1,y,2,64-y,oak[6])
      c:fill(x-1,y,1,64-y,oak[8])
      c:fill(x+1,y+2,1,51-y,oak[5])
      rows(x-2,49,5,brass[6],oak[5],oak[3],brass[5])
      rows(x-3,36,7,oak[2],oak[6],oak[4])
      c:fill(x-2,39,1,8,brass[6])
      c:fill(x+2,39,1,8,brass[3])
    end
  end
  c:fill(191,36,3,18,oak[3])
  c:fill(192,36,1,16,brass[5])
  rows(128,33,129,oak[3],oak[7],oak[5],oak[2])
  for _,x in ipairs({140,156,174,210,228,244}) do
    c:fill(x-3,32,7,6,oak[2])
    rows(x-2,33,5,brass[6],brass[4],oak[6],oak[4])
    peg(x,35,true)
  end
  for x=161,225,18 do c:fill(x,34,7,1,brass[6]) end
  c:fill(124,54,137,19,oak[3])
  rows(124,53,137,ink,brass[5],oak[6],oak[4],ink)
  c:fill(171,54,44,1,brass[7])
  c:fill(187,54,13,1,brass[8])
  for x=128,256,7 do
    c:fill(x,58,1,6,oak[2])
    c:fill(x+1,58,1,6,oak[5])
    if x%4<2 then c:fill(x+2,60,2,4,oak[4]) end
  end
end

local function cornice()
  -- The snowy lip turns down over the ends of the curved window.
  local function upper(x) return 58-round(math.sqrt(55^2-((x-192)*.72)^2)) end
  for x=121,263 do
    local y=upper(x)
    local ripple=round(.9*math.sin(x*.31)+.45*math.cos(x*.88))
    local top=max(1,y-4+ripple)
    local base=y+round(.6*math.cos(x*.44))
    c:fill(x,top,1,base-top+1,snow[3])
    c:fill(x,top,1,base-top,snow[5])
    c:fill(x,top,1,max(1,base-top-(x>206 and 2 or 1)),snow[6])
    c:px(x,base+1,snow[x<208 and 2 or 1])
    if x%19<7 then c:px(x,base,snow[4]) end
    if x%17<8 then c:px(x,y+5,oak[x<208 and 9 or 8]) end
    if x%13<5 then c:px(x,y+7,oak[x<185 and 7 or 6]) end
  end
  for _,ice in ipairs({{139,7},{142,5},{145,4},{231,5},{233,8},{249,9},{252,6}}) do
    local x,h=table.unpack(ice)
    local y=upper(x)-2
    c:fill(x,y,2,h,snow[2])
    c:fill(x,y,1,h+1,snow[4])
    c:fill(x,y,1,h//2,snow[6])
    c:px(x-1,y+1,snow[4])
  end
  for _,x in ipairs({134,154,174,210,230,250}) do
    local y=upper(x)+6
    peg(x,y,x<200)
  end
  -- Bronze key in the arch. It stops short of the lookout's cap.
  for i=0,11 do
    local r=6-i//4
    c:fill(192-r,1+i,2*r+1,1,ink)
    c:fill(193-r,1+i,2*r-1,1,brass[i<3 and 5 or 3])
    c:px(193-r,1+i,brass[6])
  end
  c:circle(192,6,5,ink,true)
  c:circle(192,6,4,brass[4],true)
  c:circle(191,5,3,brass[7],true)
  c:circle(192,6,3,brass[2],true)
  peg(192,6,true)
end

local function lantern(x)
  c:fill(x-8,43,17,19,ink)
  c:fill(x-7,44,15,17,steel[4])
  c:fill(x-6,45,13,15,indigo[2])
  c:fill(x-7,44,1,16,brass[4])
  c:fill(x+7,45,1,16,brass[2])
  c:grid(x-8,29,{
    ".......iii.......",
    "......ihgbi......",
    "......igabi......",
    ".......ibi.......",
    "......ihgbi......",
    ".....ihagabi.....",
    "....iHgagbabi....",
    "...iHhgahgagbi...",
    ".iHhgagahabagabi.",
    "igggggagaaabababi",
    "irrrrrrrrrrrrrrri",
    "ihHHhhgggggggaaai",
    ".ibbbrrrrrrrbbbi.",
    ".ibgffaofoaffabi.",
    ".ibyyaoywyoayabi.",
    ".ibyyaoywyoayabi.",
    ".ibyyaywwwyafabi.",
    ".ibyyaHwwwyafabi.",
    "..byfaywwwyafab..",
    "..byfaywwwyafab..",
    "..bofaHwwyyaoab..",
    "..bafoyyyyfooab..",
    "..ibboofffoobbi..",
    "..ihhhggggaabai..",
    "..iHgaggaabbabi..",
    "...irrbrrrbrri...",
    "....irbbabbri....",
    ".....irbabri.....",
    "......ihabi......",
    "......igrbi......",
    ".......iri.......",
    "........i........"
  },{i=ink,b=brass[3],r=brass[1],a=brass[5],g=brass[6],h=brass[7],
     H=brass[8],o=glass[4],f=glass[6],y=glass[7],w=glass[8]})
end

local function collar(x,y,r)
  c:fill(x-r,y,r*2+1,7,ink)
  rows(x-r+1,y+1,r*2-1,brass[5],oak[6],oak[5],oak[4],oak[3])
  c:fill(x-r+1,y+1,1,4,brass[6])
  c:fill(x-r+2,y+1,3,1,brass[7])
  c:fill(x+r-2,y+2,2,3,oak[3])
  peg(x,y+3,true)
end

local function post(x,y,large)
  local r=large and 7 or 4
  c:fill(x-r,y,r*2+1,175-y,ink)
  c:fill(x-r+1,y+1,r*2-2,171-y,oak[4])
  c:fill(x-r+1,y+1,r+1,171-y,oak[6])
  c:fill(x-r+1,y+1,1,160-y,oak[8])
  c:fill(x+r-1,y+1,1,171-y,oak[2])
  if large then
    c:fill(x-r+3,y+1,1,166-y,oak[5])
    c:fill(x+r-4,y+1,1,166-y,oak[3])
    collar(x,61,9)
    collar(x,107,9)
  else
    c:fill(x-3,124,7,10,oak[3])
    c:fill(x-3,124,1,10,oak[5])
    c:fill(x-2,143,1,5,oak[5])
    c:fill(x-1,151,1,5,oak[7])
    c:fill(x+1,144,1,8,oak[5])
    c:fill(x-3,148,1,4,oak[9])
    collar(x,136,6)
  end
  collar(x,158,r+2)
  c:fill(x-r-1,165,2*r+3,11,ink)
  c:fill(x-r,165,2*r+1,6,steel[4])
  c:fill(x-r,165,3,6,steel[5])
  c:fill(x-r,165,1,6,steel[6])
  c:fill(x+r-1,165,2,6,steel[3])
  c:fill(x-r,165,2*r+1,1,steel[3])
  rows(x-r-3,170,2*r+7,ink,steel[6],steel[4],steel[3],steel[2],ink)
  c:fill(x-r-2,171,r,1,steel[7])
  c:fill(x+r,172,3,2,steel[2])
end

local function knee(x,y,dir,r)
  for i=0,r do
    for j=0,r do
      local d=math.sqrt((r-i)^2+(r-j)^2)
      if d<=r+4 and d>=r-4 then
        local t=d<r-3 and ink or d<r-2 and steel[5] or d<r and steel[3] or
                d<r+1 and oak[3] or d<r+2 and oak[5] or d<r+3 and oak[7] or ink
        c:px(x+i*dir,y+j,t)
      end
    end
  end
end

local function outrigger(x,dir)
  for j=0,23 do
    local y=123+j
    local u=x+dir*(20-j*7//8)
    c:fill(u-3,y,7,1,ink)
    c:fill(u-2,y,4,1,oak[j<6 and 4 or 5])
    c:px(u-2,y,oak[j<5 and 5 or dir<0 and 8 or 7])
    if j>10 then c:px(u+2,y,oak[3]) end
  end
end
gallery()
cornice()
for _,x in ipairs({10,86,298,374}) do
  local dir=(x==10 or x==298) and 1 or -1
  knee(x,130,dir,30)
  if x==86 or x==298 then outrigger(x,-dir) end
  post(x,122,false)
end
for _,dir in ipairs(sides) do
  local x=192+72*dir
  knee(x,77,-dir,45)
  post(x,44,true)
  lantern(x)
end

-- Lower gallery transom. Three projecting shoes line up with the
-- separate walkway at the top. The outer two carry the drum shafts.
rows(122,73,141,ink,oak[7],oak[5],oak[4],oak[3],ink)
rows(121,82,143,ink,brass[5],oak[6],oak[4],oak[3],ink)

-- Iron racks keep each end level as the beam comes down. Every fourth
-- mark is longer. The sliding shoes cover the two lowest positions.
local function guide(x,dir)
  c:fill(x-5,86,11,71,ink)
  c:fill(x-4,87,9,69,steel[4])
  c:fill(x-4,87,1,69,steel[6])
  c:fill(x+3,87,2,69,steel[2])
  c:fill(x-2,89,5,65,steel[2])
  for n=0,15 do
    local y=91+4*n
    c:line(x-dir*2,y,x+dir*(n%4==0 and 2 or 0),y,
      n%4==0 and brass[6] or steel[6])
  end
  for _,y in ipairs({85,153}) do
    rows(x-6,y,13,ink,steel[5],steel[4],steel[3],ink)
    peg(x,y+2,false)
  end
  c:fill(x-6,124,13,19,ink)
  c:fill(x-5,125,11,17,steel[3])
  c:fill(x-5,126,2,15,steel[5])
  rows(x-8,120,17,ink,steel[7],steel[5],steel[4],steel[2],ink)
  rows(x-8,141,17,ink,steel[6],steel[4],steel[3],ink)
  peg(x,132,true)
end

local function ratchet(x,dir)
  -- A short fixed pawl bears on the outer tooth. The hinge pin goes
  -- through the shoulder of the arch, clear of the vertical chain.
  local y=95
  c:fill(x-7,83,15,16,ink)
  c:fill(x-6,84,12,15,steel[4])
  for n=0,9 do
    local t=n*math.pi/5
    local a,b=x+round(10*math.cos(t)),y+round(10*math.sin(t))
    c:fill(a-2,b-2,5,5,ink)
    c:fill(a-1,b-1,3,3,oak[4])
    c:fill(a-1,b-1,2,1,brass[5])
  end
  c:circle(x,y,10,ink,true)
  c:circle(x,y,9,brass[3],true)
  c:circle(x-1,y-1,8,brass[6],true)
  c:circle(x,y,7,brass[2],true)
  c:circle(x,y,6,oak[2],true)
  for n=0,5 do
    local t=n*math.pi/3
    local a,b=x+round(6*math.cos(t)),y+round(6*math.sin(t))
    c:line(x,y+1,a,b+1,brass[2])
    c:line(x,y,a,b,brass[5])
  end
  c:path({{x-8,y-2},{x-7,y-5},{x-4,y-8},{x-1,y-8}},brass[7])
  c:line(x-7,y-5,x-5,y-7,brass[8])
  c:line(x+5,y+7,x+7,y+5,brass[5])
  c:circle(x,y,4,ink,true)
  c:circle(x,y,3,brass[3],true)
  c:circle(x-1,y-1,2,brass[6],true)
  peg(x,y,true)
  local p=x+dir*16
  for j=0,10 do
    c:line(p-2*dir,86+j,p-8*dir,98+j,({ink,ink,steel[6],steel[5],
      steel[4],steel[4],steel[3],steel[3],steel[2],ink,ink})[j+1])
  end
  c:circle(p-dir,90,5,ink,true)
  c:circle(p-dir,90,4,steel[5],true)
  c:circle(p-dir,90,3,steel[3],true)
  peg(p-dir,90,true)
end

local function chain(x)
  local colors = {i="outline",d=brass[1],b=brass[3],a=brass[5],
                  g=brass[6],h=brass[7],s=brass[8]}
  for y=101,113,12 do
    c:grid(x-4,y,{
      "..iiiii..",".ihhggai.","isaiiibgi","isbi..iai","igi...iai",
      "iai...igi","igi..iiai","ibgiiigbi",".ibagabi.","..iiiii.."
    },colors)
  end
  for y=97,121,12 do
    c:grid(x-1,y,{
      "iii","ihi","igi","ihi","iai","igi","ibi","iii"
    },colors)
  end
end

-- Two bronze drums weight the ends. Their outer lips sit over the
-- guide shoes. The inner straps hold the timber directly under each run.
local function load(x)
  c:fill(x-11,123,23,20,ink)
  c:fill(x-9,121,19,24,ink)
  rows(x-9,123,19,brass[2],brass[4],brass[5],brass[6],brass[6],
    brass[7],brass[6],brass[5],brass[5],brass[4],brass[4],
    brass[3],brass[3],brass[2],brass[2],brass[1],oak[3],oak[4],
    brass[3],brass[2],brass[1])
  c:fill(x-5,128,5,1,brass[8])
  c:fill(x+3,128,3,1,brass[6])
  c:fill(x-4,130,2,1,brass[6])
  c:fill(x+2,134,3,1,brass[4])
  c:line(x-4,142,x+2,142,brass[4])
  for _,u in ipairs({x-8,x+8}) do
    c:fill(u-2,120,5,26,ink)
    rows(u-1,121,3,brass[6],brass[5],brass[5],brass[5],brass[6],
      brass[7],brass[8],brass[7],brass[6],brass[6],brass[5],brass[5],
      brass[4],brass[3],brass[2],brass[2],brass[3],brass[3],brass[3],
      brass[2],brass[1],brass[1],brass[3],brass[2])
    c:fill(u-1,121,1,6,brass[7])
    c:fill(u-1,130,1,6,brass[6])
    c:fill(u+1,129,1,13,brass[2])
    peg(u,132,true)
    peg(u,140,false)
  end
  rows(x-5,120,11,ink,brass[6],brass[3],brass[1])
  c:fill(x-5,121,4,1,brass[7])
  peg(x-2,135,true)
  peg(x+3,135,false)
end
local function strap(x)
  c:fill(x-4,120,9,22,ink)
  c:fill(x-3,121,7,20,brass[2])
  c:fill(x-3,121,5,18,brass[4])
  c:fill(x-3,121,1,14,brass[6])
  rows(x-3,121,7,brass[6],brass[4],brass[2],brass[1],brass[5],brass[6],brass[7])
  c:fill(x-3,125,1,3,brass[8])
  rows(x-3,136,7,brass[3],brass[2],oak[3],oak[4])
  peg(x,131,true)
end
for _,dir in ipairs(sides) do
  guide(192+dir*72,dir)
  local x=192+dir*40
  ratchet(x,dir)
  chain(x)
end

-- The training face is plain, dark oiled wood between two pale leather
-- wraps. Leave the grain quiet behind the student's head.
rows(124,124,137,ink,oak[9],oak[7],oak[6],oak[6],oak[5],oak[5],oak[5],
  oak[4],oak[4],oak[4],oak[3],oak[3],oak[2],ink)
for _,run in ipairs({{158,126,11},{163,129,8},{175,127,11},{193,126,14},
    {211,126,14},{215,130,10},{177,133,4},{203,132,9}}) do
  local x,y,w=table.unpack(run)
  c:fill(x,y,w,1,y<128 and oak[8] or oak[4])
  c:fill(x+2,y+1,w//2,1,y<128 and oak[7] or oak[5])
end
for _,dir in ipairs(sides) do
  load(192+dir*55)
  strap(192+dir*40)
  local x=192+dir*21
  for i=0,2 do
    local a=x-5+i*4
    rows(a,123,4,oak[2],oak[8],oak[9],oak[10],oak[9],oak[8],
      oak[8],oak[7],oak[7],oak[6],oak[6],oak[5],oak[5],oak[4],oak[4],oak[3],ink)
    c:fill(a,124,1,14,oak[4])
    c:fill(a+1,127,1,5,oak[8])
  end
end

-- The five-leaf fan of the Bridge Company chased into the enamel shield.
local function escutcheon(x)
  for i=-16,16 do
    local u,v=x+i,abs(i)
    local top=87+v//4
    local bottom=120-v//2-max(0,v-10)-max(0,(v-14)*2)
    c:fill(u,top,1,bottom-top+1,ink)
    if v<16 then
      c:fill(u,top+1,1,bottom-top-1,brass[i<0 and 5 or 3])
      c:px(u,top+1,brass[i<3 and 7 or 6])
      c:px(u,bottom-1,brass[2])
      c:px(u,bottom-2,brass[i<1 and 5 or 6])
    end
    if v<14 then
      c:fill(u,top+3,1,bottom-top-5,indigo[1])
      if v<13 then
        c:fill(u,top+4,1,bottom-top-7,indigo[i<0 and 4 or 3])
        c:fill(u,top+4,1,3,indigo[i<0 and 5 or 4])
        c:px(u,bottom-4,indigo[2])
      end
    end
  end
  c:fill(x-12,96,1,8,indigo[5])
  c:fill(x-11,96,1,5,indigo[6])
  c:fill(x+11,97,2,8,indigo[2])
  c:grid(x-10,93,{
    "..........h..........",
    ".........hga.........",
    "........shgab........",
    "....hh..hggaa..gh....",
    "...hgga..hga..ghga...",
    "...a.agb.hga.bg.a....",
    ".....hgb.hga.agb.....",
    ".....agb.hgb.gb......",
    ".hgga.ag.hgb.ga.agg..",
    "sgghga.gb.g.bg.agggga",
    "a...aga.b.g.b.aga...b",
    ".....bga..g..agb.....",
    "......bga.g.agb......",
    ".......bag.gab.......",
    "........bgggb........",
    ".........hga.........",
    "..........g..........",
    "..........a..........",
    "..........b.........."
  },{b=brass[3],a=brass[5],g=brass[6],h=brass[7],s=brass[8]})
  for _,u in ipairs({x-14,x+14}) do peg(u,93,true) end
  peg(x,117,true)
end
escutcheon(192)

-- A soft practice head is stitched over each long ash shaft. All four
-- shafts pass behind the retaining bar, with their heels in the shoe.
local function staff(x,y,dir)
  c:fill(x-2,y+9,5,97-y,ink)
  c:fill(x-1,y+10,3,95-y,oak[6])
  c:fill(x-1,y+10,1,95-y,oak[9])
  c:fill(x+1,y+10,1,95-y,oak[4])
  local cap={
    "...iii...",
    "..ihwai..",
    "..iswai..",
    ".ihhwali.",
    ".ishwabi.",
    "ishwwalbi",
    "ishwwalbi",
    "ihwwallbi",
    "iwwallbdi",
    ".iaalbdi.",
    "..iaabi..",
    "..ibddi..",
    ".ihhggai.",
    ".igrabbi.",
    "..irbbi..",
    "..ihgbi..",
    "..iairi.."
  }
  if dir~=0 then
    for i,row in ipairs({
      "..iii....",
      ".ihgbi...",
      ".igabi...",
      "..ibbiii.",
      ".ihaahhhi",
      ".ihwhaalb",
      ".igwballd",
      ".ibaballa",
      ".ibbbllla",
      "..iiillla",
      "..igaiill",
      "..iabdiii",
    }) do
      cap[i]=row
    end
  end
  local colors={i=ink,s=brass[8],h=brass[7],w=oak[9],a=oak[7],l=oak[6],
    b=oak[5],d=oak[3],g=brass[5],r=brass[2]}
  if dir==0 then
    c:grid(x-4,y,cap,colors)
    c:line(x-1,y+2,x-1,y+8,oak[8])
    c:line(x-2,y+7,x,y+6,oak[6])
  else
    for i,row in ipairs(cap) do
      for j=1,#row do
        local t=colors[row:sub(j,j)]
        if t then c:px(x+(j-4)*dir,y+i-1,t) end
      end
    end
    for i=0,4 do
      c:fill(x+dir*(6+i),y+3-(i//2),1,10+i,ink)
      c:fill(x+dir*(6+i),y+4-(i//2),1,8+i,oak[8-i])
      c:px(x+dir*(6+i),y+4-(i//2),oak[10])
      c:px(x+dir*(6+i),y+11+(i+1)//2,oak[3])
    end
    c:fill(x+dir*9,y+3,1,10,oak[8])
    c:fill(x+dir*8,y+5,1,6,oak[7])
    c:fill(x+dir*6,y+6,1,4,oak[5])
  end
  for j=0,2 do
    c:line(x-1,y+18+j*2,x+1,y+17+j*2,indigo[3])
    c:line(x-1,y+19+j*2,x+1,y+18+j*2,indigo[5])
  end
end
local function rack(x,w,y)
  for _,u in ipairs({x+4,x+w-5}) do
    c:fill(u-3,y-3,7,115-y,ink)
    c:fill(u-2,y-2,5,113-y,oak[5])
    c:fill(u-2,y-2,1,113-y,oak[8])
    c:fill(u+2,y,1,111-y,oak[3])
    c:circle(u,y-1,4,ink,true)
    c:circle(u,y-1,3,brass[3],true)
    c:circle(u-1,y-2,2,brass[6],true)
    c:line(u-2,y-3,u-1,y-4,brass[8])
  end
  for _,v in ipairs({y,104}) do
    rows(x,v,w,ink,oak[8],oak[6],oak[6],oak[5],oak[4],oak[3],ink)
    for _,u in ipairs({x+4,x+w-5}) do
      c:fill(u-3,v,7,8,ink)
      rows(u-2,v+1,5,brass[7],brass[5],brass[4],brass[3],brass[3],brass[2])
      peg(u,v+4,true)
    end
  end
end
local function buckler(x,y,r)
  c:circle(x,y,r,ink,true)
  c:circle(x,y,r-1,brass[3],true)
  c:circle(x-1,y-1,r-2,brass[6],true)
  c:circle(x,y,r-3,indigo[1],true)
  c:circle(x,y,r-4,indigo[3],true)
  c:circle(x-1,y-1,r-5,indigo[4],true)
  for n=0,7 do
    local t=n*math.pi/4
    local u,v=round((r-5)*math.cos(t)),round((r-5)*math.sin(t))
    c:line(x,y,x+u,y+v,indigo[5])
    c:px(x+u,y+v,brass[6])
  end
  c:line(x-r+3,y-4,x-4,y-r+3,brass[8])
  c:circle(x,y,5,ink,true)
  c:circle(x,y,4,brass[3],true)
  c:circle(x-1,y-1,3,brass[5],true)
  c:circle(x-1,y-1,2,brass[6],true)
  c:line(x-2,y-2,x,y-3,brass[8])
  c:line(x+1,y+2,x+2,y+1,brass[4])
end
local function kite(x,y)
  for i=-10,10 do
    local u,v=x+i,abs(i)
    local a,b=y+v//4,y+25-v-max(0,v-7)*2
    c:fill(u,a,1,b-a+1,ink)
    if v<10 then
      c:fill(u,a+1,1,b-a-1,brass[i<0 and 5 or 3])
      c:px(u,a+1,brass[i<0 and 7 or 6])
    end
    if v<8 then
      c:fill(u,a+3,1,b-a-5,indigo[2])
      c:fill(u,a+4,1,b-a-7,indigo[i<0 and 4 or 3])
    end
  end
  c:fill(x,y+5,1,15,brass[5])
  for _,dir in ipairs(sides) do
    c:line(x,y+12,x+dir*6,y+6,brass[6])
    c:line(x,y+13,x+dir*6,y+7,brass[3])
    c:line(x,y+12,x+dir*5,y+7,brass[7])
    c:line(x,y+17,x+dir*6,y+11,brass[6])
  end
  c:line(x,y+7,x,y+12,brass[7])
  peg(x,y+3,true)
end
for i,y in ipairs({54,48,48,54}) do
  staff(53+i*11,y,({-1,0,0,1})[i])
end
rack(51,58,75)
buckler(69,94,11)
kite(91,81)

-- Slotted iron weights. Each can be lifted by its own carry eye and
-- hooked onto the practice beam. Smallest pair nests on the lower step.
local function weight(x,y,r,marks)
  c:circle(x,y-5,6,ink,true)
  c:circle(x,y-5,5,brass[3],true)
  c:circle(x-1,y-6,4,brass[6],true)
  c:circle(x,y-5,4,brass[1],true)
  c:circle(x,y-5,3,nil,true)
  c:line(x-4,y-8,x-2,y-10,brass[8])
  for j=0,r-2 do
    local w=r-1-max(0,4-j)
    c:fill(x-w,y-2+j,w*2+1,1,ink)
    if j>0 then
      c:fill(x-w+1,y-2+j,w*2-1,1,steel[3])
      c:fill(x-w+1,y-2+j,w-1,1,steel[4])
      c:fill(x-w+2,y-2+j,2,1,steel[5])
      c:px(x-w+1,y-2+j,steel[j<4 and 7 or 6])
      c:px(x+w-1,y-2+j,steel[j<4 and 5 or 2])
    end
  end
  rows(x-r,y+r-3,2*r+1,ink,brass[5],brass[3],brass[2],ink)
  c:fill(x-r+1,y+r-2,5,1,brass[7])
  c:fill(x+r-3,y+r-2,2,1,brass[4])
  c:fill(x-3,y-2,7,2,brass[2])
  c:fill(x-3,y-2,5,1,brass[6])
  for j=0,marks-1 do
    local i=j*3-(marks-1)*3//2
    c:fill(x+i,y+2,2,3,steel[2])
    c:fill(x+i,y+2,1,2,brass[6])
  end
end
rows(280,105,59,ink,oak[8],oak[6],oak[5],oak[4],oak[3],ink)
rows(280,99,27,ink,oak[7],oak[5],oak[4],oak[4],oak[3],ink)
for _,u in ipairs({284,304,334}) do
  rows(u-3,105,7,ink,brass[7],brass[5],brass[3],brass[2],brass[1],ink)
  peg(u,108,true)
end
weight(293,86,11,3)
weight(313,94,9,2)
weight(330,95,8,1)
return s
