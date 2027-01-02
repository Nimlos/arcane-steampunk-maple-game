-- Veyra's tea lift. A chipped cup goes up, a hot one slips onto the counter.
-- Visual target: veyra-v3
-- Side elevation, 96 × 64. The game moves the deck and rider together.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#21182f"},     {"plum","#492337"},    {"umber","#80312c"},
  {"bronze","#a64c1d"},  {"copper","#d87522"},  {"amber","#f99b21"},
  {"gold","#ffbf2c"},    {"honey","#ffda57"},   {"wax","#fff396"},
  {"sun","#fffce3"},     {"milk","#fffef8"},    {"china","#e7f2ff"},
  {"shadow","#aac1e2"},  {"blue","#5475b1"},    {"pitch","#18234b"},
  {"deep","#163e6c"},    {"marine","#116187"},  {"turquoise","#089495"},
  {"mint","#34d9be"},    {"lagoon","#82ffde"},  {"sky","#4298fa"},
  {"glass","#71dcff"},   {"ice","#c1faff"},     {"cobalt","#314cb6"},
  {"cherry","#8b1636"},  {"sash","#ed225a"},    {"rose","#ff6876"},
  {"mana","#381277"},    {"iris","#9650fe"},    {"lilac","#deb1ff"},
  {"mist","#fff9e885"},  {"steam","#fffcf3dc"},
}) do palette[#palette+1]=colour end
local s = px.sprite{w=96,h=64,palette=palette}
local metal = require("arcane.materials")
local motion = require("arcane.motion")
local brass = {"umber","bronze","copper","amber","gold","wax"}
local key = {
  i="ink", b="plum", u="umber", c="bronze", o="copper", a="amber",
  g="gold", h="honey", w="wax", f="sun", m="milk", p="china",
  l="shadow", k="blue", n="pitch", d="deep", e="turquoise",
  v="mint", j="lagoon", G="glass", I="ice", B="cobalt",
  R="cherry", r="sash", P="rose", V="mana", A="iris",
}

-- Two open legs, a velvet pennant and a pair of brass-rimmed casters.
-- Keep the twenty-pixel counter level with each hatch at the handoff.
local function trolley(c,f)
  c:grid(0,22,{
    "iiiiiiiiiiiiiiiiiiii",
    "ifwwhffffffhhggaaoci",
    "igaoghaaaaaacoogooci",
    ".iugibbbbbbbbbigubi.",
    "..ibcb........ibci..",
    "..ihob........igoi..",
    "..iwcb........iaoi..",
    "..iwcb........iaci..",
    "..ihob........iaci..",
    "..igob........iaoi..",
    "..igob........iaci..",
    ".iwhacb......iagobi.",
    ".ifwwwwwhhhgggghgoi.",
    ".ighocaaaaaaaooocui.",
    ".iuuubbbbbbbbbuuubi.",
  },key)
  local cloth={
    "whhffffwhgga",
    "bugggggaaoub",
    "igPPrrrrRRgi",
    ".grPrrrrRRa.",
    ".igrrrrRRab.",
    "..igrrRRab..",
    "...igRRab...",
    "....igoi....",
    ".....ii.....",
  }
  -- The free corner drifts in the draught on the empty return.
  local flutter=f>26 and motion.pulse((f-26)/15) or 0
  for line,row in ipairs(cloth) do
    local dx=math.floor(math.max(0,line-4)*flutter*.4+.5)
    c:grid(4+dx,22+line,{row},key)
  end
  for _,x in ipairs({1,12}) do
    c:grid(x,37,{
      "..iii..",
      ".iwhgi.",
      "iwnnnoi",
      "ihnfngi",
      "ignnnoi",
      ".iooci.",
      "..iii..",
    },key)
  end
end

-- The chipped cup faces the stall. The fresh one has a cobalt flower
-- and its gilded handle turned towards the rider.
local worn = {
  "......iiiii..iiiii.",
  "..iiiiwhfffiihhhgai",
  ".ifwhgimmmmubmmpli.",
  "iwhibiimmmcmmmplki.",
  "ighb..immmommmplki.",
  "iagii..immuomplki..",
  ".ioghghiimmpplki...",
  "..iibbbiibbbbi.....",
}
local hot = {
  ".iiiiiiiiiiii......",
  "ihffhggggghgaiiiii.",
  ".immmmmmmmpliwhgai.",
  ".immmBBmmplibii.hoi",
  ".immBggBmpli...igoi",
  "..impBBmplki..ihoci",
  "...ilmpplkiihhgoci.",
  "....ibbbiibbbiii...",
}

-- A crosswind carries the curl clear of the brass post behind the rim.
local function steam(c,x,f)
  local phase=(f-19)/8
  local h=math.min(10,6+(f-19)*2)
  for j=0,h-1 do
    local offset=1.6*math.sin(phase*math.pi*2+0.65*j)
    local u=x+7+offset+j*.57
    c:px(u+1,10-j,"mist")
    c:px(u,10-j,j<h-2 and "steam" or "mist")
    if j>1 and j<h-3 then c:px(u-1,10-j,"mist") end
    if j<6 then c:px(x+11+offset*.5+j*.48,10-j,j<4 and "steam" or "mist") end
  end
end

local function cup(c,x,f,filled)
  c:grid(x,11,filled and hot or worn,key)
  c:grid(x+(filled and 0 or 4),19,{
    "....ihwwgoi.....",
    "ifmmmppppppplkki",
    ".iiiillkkklliii.",
  },key)
  if filled then
    steam(c,x,f)
    if f==20 then
      c:line(x+12,9,x+12,15,"wax")
      c:line(x+9,12,x+15,12,"wax")
      c:fill(x+11,11,3,3,"milk")
    elseif f==21 then
      c:line(x+14,11,x+14,13,"milk")
      c:line(x+13,12,x+15,12,"milk")
    end
  end
end

-- The saucers pass behind the left edge of the hatch. The fresh one
-- pauses long enough for the curl to lift before it goes to the counter.
local function serve(c,f)
  if f<16 then
    cup(c,0,f,false)
  elseif f<18 then
    cup(c,f==16 and -4 or -9,f,false)
  elseif f>=19 and f<=24 then
    local slide={-7,0,0,0,-1,-8}
    cup(c,slide[f-18],f,true)
  elseif f==25 then
    c:line(0,6,2,4,"mist")
    c:line(2,3,1,2,"mist")
  elseif f==40 then
    cup(c,-9,f,false)
  end
end

-- Rolled brass tread. Four short plates share one unbroken walking edge.
local function tread(c)
  for i,tone in ipairs({"wax","gold","amber","copper","umber","ink"}) do
    c:fill(0,43+i,96,1,tone)
  end
  for i,shine in ipairs({5,11,7,6}) do
    local x=24*(i-1)
    c:fill(x,44,1,5,"plum")
    c:fill(x+1,44,1,3,"honey")
    c:fill(x+1,44,shine+4,1,"sun")
    c:fill(x+2,45,shine+4,1,"honey")
    c:fill(x+shine+1,45,6,1,"wax")
    c:fill(x+shine,46,6,1,"honey")
    c:fill(x+shine+1,46,2,1,"sun")
    c:fill(x+1,47,19,1,"amber")
    c:fill(x+shine,47,4,1,"gold")
    c:fill(x+22,45,1,3,"copper")
    c:fill(x+23,45,1,3,"bronze")
    for _,dx in ipairs({3,19}) do metal.rivet(c,x+dx,46,brass,true) end
  end
  c:fill(95,44,1,5,"ink")
  c:fill(1,44,17,1,"honey")
  c:fill(2,44,6,1,"amber")
  c:fill(13,44,6,1,"amber")
end

-- Enamel wings and the rolled return under them. The face darkens where
-- the front lip blocks the skylight.
local function casting(c)
  local profile={1,1,2,3,5,8,12,15,18,22,27,33,40,44}
  for depth,x in ipairs(profile) do
    local y=49+depth
    local inner=profile[depth+3]
    local rim=profile[depth+1]
    c:fill(x,y,96-2*x,1,"ink")
    if rim then
      c:fill(rim,y,96-2*rim,1,"bronze")
      c:fill(rim,y,48-rim,1,"copper")
    end
    if inner then
      local a=profile[depth+2]
      c:fill(a,y,96-2*a,1,"honey")
      c:fill(48,y,48-a,1,"amber")
      c:fill(inner,y,96-2*inner,1,"deep")
      local tone=depth==1 and "pitch" or depth<3 and "marine" or "turquoise"
      c:fill(inner+2,y,92-2*inner,1,tone)
    end
  end
  c:fill(15,52,66,2,"turquoise")
  c:fill(18,52,59,1,"mint")
  c:fill(21,52,7,1,"lagoon")
  c:fill(72,52,2,1,"lagoon")
  c:fill(16,54,10,1,"mint")
  c:fill(72,54,3,1,"mint")
  c:fill(33,58,8,1,"marine")
  c:fill(54,58,9,1,"marine")
  c:fill(28,58,4,1,"wax")
  c:fill(58,59,5,1,"gold")

  -- Fixed guides surround the seven-pixel posts in the building layer.
  for _,x in ipairs({0,87}) do
    c:grid(x,49,{
      ".iiiiiii.",
      "ifhhgaaci",
      "igaooocui",
      ".iwhacbi.",
      ".iggaoui.",
      ".iggaoui.",
      ".iaaocui.",
      "iwhhgaaci",
      "iahgacoci",
      "ioccccbbi",
      ".iiiiiii.",
    },key)
    metal.rivet(c,x+3,53,brass,true)
  end
end

-- An ivory pin in each dark flywheel makes its travel legible at 10 fps.
-- Keep the bearings and reflection stationary around the turning spokes.
local function roller(c,x,phase)
  local y=55
  c:grid(x-6,y-6,{
    "....iiiii....",
    "..iiwwhggii..",
    ".ifhgggaaooi.",
    ".iwabbbbbcoi.",
    "ihgbnnnnnboci",
    "igobnnnnnboci",
    "iaobnnnnnboci",
    "iaobnnnnnboci",
    "iocbnnnnnbagi",
    ".icobbbbbaoi.",
    ".iocaagggooi.",
    "..iicccccii..",
    "....iiiii....",
  },key)
  for spoke=0,2 do
    local a=2*math.pi*(spoke/3+phase)
    local ax,ay=math.cos(a),math.sin(a)
    c:line(x,y,x+ax*4,y+ay*4,spoke==0 and "wax" or "amber")
    c:px(x+ax*4,y+ay*4,spoke==0 and "sun" or "honey")
  end
  c:grid(x-1,y-1,{
    "fhb",
    "goc",
    "bcb",
  },key)
end

-- Liquid mana runs in towards the central lock through little glass tubes.
local function tube(c,x,f,reverse)
  c:grid(x,51,{
    ".ii........ii.",
    "iwhinnnnnnihgi",
    "igcIGIIIIGGaoi",
    "iacGAAAAAAGoci",
    "iocAVVVVVVAoci",
    "iuckAAAAAAkoci",
    ".ibbbbbbbbbbi.",
  },key)
  local p=(f//2)%6
  local a=x+(reverse and 9-p or 4+p)
  c:px(a,54,"lilac")
  if p>0 then c:px(a+(reverse and 1 or -1),55,"iris") end
end

-- An enamel sign set in the heavy lower bezel. The second arrow brightens
-- first as the tray leaves. When the lock seats, both settle into a gem.
local function indicator(c,f)
  c:grid(36,47,{
    "...iiiiiiiiiiiiiiiiii...",
    "..ifwwwffffffwhhhggaai..",
    ".iwggggooooooooggaaacci.",
    "iwhobddddddddddddddboaci",
    "ihobddddddddddddddddboci",
    "igobddddddddddddddddboci",
    ".iobddddddddddddddddbci.",
    ".igobddddddddddddddbooi.",
    "..iabddddddddddddddboi..",
    "..iaobddddddddddddbooi..",
    "...iocbddddddddddbcoi...",
    "....iocbddddddddbcoi....",
    ".....ioobddddddbcoi.....",
    "......icoohhhhaoci......",
    ".......iiicoociii.......",
    "....iiiiiiiiiiiiiiii....",
  },key)
  local stopped=f>=16 and f<=25
  local down=f>=26
  if stopped then
    c:grid(43,50,{
      "....II....",
      "...IffI...",
      "..IffGjI..",
      ".IfGjvvGI.",
      "IffjvvvevI",
      ".IGvvvevI.",
      "..IveevI..",
      "...IevI...",
      "....II....",
    },key)
    if f==16 then
      c:line(41,54,54,54,"ice")
      c:line(44,54,51,54,"milk")
    end
  else
    local glow={"sky","glass","ice","milk","milk","ice","glass","sky"}
    for i=0,1 do
      for row=0,3 do
        local y=50+4*i+row
        if down then y=58-4*i-row end
        local colour=glow[1+(f+4*i+row//2+2)%8]
        c:fill(46-row,y,2,1,colour)
        c:fill(48+row,y,2,1,colour)
        if row>0 then
          c:px(48-row,y,"sky")
          c:px(47+row,y,"sky")
        end
      end
    end
  end
end

-- Pose numbers are zero based. The return ends back at the idle pose.
for frame=0,41 do
  local c=s:cel("lift",frame+1)
  local f=frame==41 and 0 or frame
  local turn=motion.ease(math.min(f,42-f)/16)
  casting(c)
  tube(c,24,f,false)
  tube(c,58,f,true)
  roller(c,13,-turn)
  roller(c,82,turn)
  tread(c)
  indicator(c,f)
  trolley(c,f)
  serve(c,f)
end
s:duration(100)
s:tag("TeaTray",1,42)
return s
