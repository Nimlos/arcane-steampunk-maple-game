-- Bridge Company standard, Keelward. Indigo cloth and a bronze lamp on
-- the walk, 48 × 94, side elevation. Visual target: keelward-v1
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#211d37"}, {"rim","#33223b"}, {"umber","#623344"},
  {"oxide","#914338"}, {"rust","#b85b37"}, {"copper","#ce6a35"},
  {"apricot","#e99842"}, {"gold","#ffba54"}, {"honey","#ffde8a"},
  {"milk","#fffcdf"}, {"orange","#ff8b38"}, {"wax","#ffd652"},
  {"flame","#fff28e"}, {"shine","#ffffcf"},
  {"velvet","#241743"}, {"fold","#2d206d"}, {"royal","#37248c"},
  {"silk","#4e38b0"}, {"glaze","#6657c4"},
  {"aura","#ff9c2c14"}, {"glow","#ff9d3425"}
}) do palette[#palette+1] = colour end
local s = px.sprite{w=48,h=94,palette=palette}
local motion = require("arcane.motion")
local lighting = require("arcane.lighting")
lighting.glow(s:layer("lamplight"),{{24,9}},{{7.8,"aura"},{5.4,"glow"}})
local c = s:layer("structures")
local function round(x) return math.floor(x+.5) end
local function wave(t) return math.sin(2*math.pi*t) end
local dyes = {
  i="ink",r="rim",u="umber",b="rust",c="copper",a="apricot",g="gold",
  h="honey",H="milk",l="orange",f="wax",y="flame",w="shine",
}
local function stamp(y,rows)
  for n,row in ipairs(rows) do
    assert(#row%2==1,row)
    c:grid(24-#row//2,y+n-1,{row},dyes)
  end
end

-- The post continues behind the cloth. Taper the socket into a square
-- shoe on row 93. Winter light runs down one flute and the turned lips.
c:fill(22,12,5,73,"ink")
c:fill(23,13,1,69,"gold")
c:fill(24,13,1,69,"copper")
c:fill(25,13,1,69,"umber")
c:fill(23,53,1,12,"oxide")
c:fill(24,53,2,12,"umber")
stamp(70,{
  "ihggbui",
  "iHhhggaabui",
  "icabbbuii",
  "ihagcui",
  "ihggcui",
  "ihhggacbi",
  "ihgacbbui",
  "iuuuuubui",
  "iHhhgggaabbui",
  "igagaaaabbbui",
  "iruuubbuuri",
  "ihgacburi",
  "ihgacburi",
  "iggacburi",
  "iagacburi",
  "icgaacbuuri",
  "iggaacbuuri",
  "iuubbbbuuri",
  "iihhgaacbbuii",
  "iHHhgggaaaabbui",
  "ihgaaaaaaabbbui",
  "icbuurrruubbuii",
  "ihgaacccbbbbuui",
  "iiiiiiiiiiiiiii",
})

-- Scrolls turn out beneath the lantern. Three stitched loops take the
-- weight of the banner on the crossbar.
for _,dir in ipairs({-1,1}) do
  for v,row in ipairs({
    "...iiiiiiii",
    "..iHhhgggai",
    ".ihgabbbuui",
    ".iguiiiirri",
    "..iaui.....",
    "...ii......",
  }) do
    for u=1,#row do
      local k=dyes[row:sub(u,u)]
      if k then c:px(24+dir*(13-u),9+v,k) end
    end
  end
end
stamp(1,{
  "iii",
  "ihabi",
  "iugui",
  "iuhgbui",
  "iHgabbcui",
  "iHhhgaabubi",
  "iublflbui",
  "iafyyyfbi",
  "iafywyfbi",
  "iaywwwybi",
  "iafyyyfbi",
  "iubaabbui",
  "iHhggaaabbi",
  "iubbbui",
  "ihgbbui",
})
c:fill(11,17,27,4,"ink")
c:fill(12,18,25,1,"honey")
c:fill(12,19,25,1,"copper")
for _,x in ipairs({12,36}) do
  c:grid(x-2,16,{
    ".iii.",
    "iHgai",
    "ihgbi",
    "igbui",
    ".iii.",
  },dyes)
end
for _,x in ipairs({16,24,32}) do
  c:grid(x-2,16,{
    ".iii.",
    "ihgbi",
    "iHgbi",
    "ihabi",
    "iagui",
    "iuuii",
  },dyes)
end

-- Five fanning leaves sewn into the shield, matching the gate and prow.
-- Heavy stitching keeps this patch taut above the loose hem.
local function embroidery()
  stamp(28,{
    "......hhh......",
    "...hhh...ggg...",
    "Hhh.........ggg",
    "h......h......g",
    "h.....hga.....a",
    "h..hh..g..gg..a",
    "h...hg.g.ga...a",
    "h....hgaga....a",
    "g..hh.aga.gg..a",
    "g.hggh.g.gaag.a",
    "g....h.g.a....a",
    ".g....hga....a.",
    ".g.....g.....a.",
    "..g....g....a..",
    "...g...a...a...",
    "....g.....a....",
    ".....gg.aa.....",
    ".......g.......",
  })
end

-- One roll travels down from the suspension loops. The lighter point
-- drops behind the outer corners when the gust dies away.
local function breeze(t)
  return .4+.91*wave(t)+.24*wave(2*t+.06)
end
local function cloth(frame,t)
  c = s:cel("cloth",frame)
  c:clear()
  local swing = breeze(t-.16)
  local point = breeze(t-.27)
  local tip = round(1.6*point)
  local rise = math.max(0,round(point))
  local lift = math.max(0,round(1.5*swing))
  for v=0,45 do
    local depth=math.min(1,math.max(0,(v-17)/16))
    local x=24+round(1.6*depth^2*breeze(t-.16*depth))
    local roll=wave(t-.01*v)
    local fold=round(1.4*roll)
    for u=-9,9 do
      local dist=math.abs(u-tip)
      local corner = u<tip and 9+tip or 9-tip
      local height=8-rise+(u>tip and lift or 0)
      local drop=43-rise-round(height*dist/corner)
      local edge=drop-v
      local k
      if edge<0 then
        if edge==-1 and dist%2==0 then k="apricot" end
        if edge==-2 and dist==0 then k="gold" end
      elseif edge<=2 then
        if edge==0 then k=dist%2==0 and "gold" or "copper"
        elseif edge==2 then k=u<tip and "honey" or "gold"
        else k=u<tip and "gold" or "apricot" end
      elseif u==-9 then k=(v<9 or v>=30) and "honey" or "gold"
      elseif u==9 then k=v<16 and "copper" or "apricot"
      elseif v<1 or (v<3 and math.abs(u)%8<2) then k="velvet"
      elseif u==-8 or u==8 then k="fold"
      elseif u<=-6+fold then k=(v<=7 and u==-7) and "glaze" or "silk"
      elseif u>=5+fold then k="fold"
      elseif v>22 and u>=fold and u<=fold+2 then k="silk"
      elseif v<8 and u==2 then k="silk"
      else k="royal" end
      c:px(x+u,21+v,k)
    end
  end
  embroidery()
  c:outline("ink")
end

-- The flame draws in, leans and recovers within the fixed glass.
-- A faint amber reflection stays on the crossbar below.
local function draw(frame,t)
  cloth(frame,t)
  local glass = s:cel("wick",frame)
  glass:clear()
  local heat = wave(5*t)+.55*wave(9*t+.15)+.25*wave(3*t-.2)
  local lean = round(.68*wave(3*t))
  glass:px(24+lean,8,heat>.38 and "shine" or "flame")
  glass:px(24,7,heat>.68 and "flame" or "wax")
  glass:px(24+lean,9,heat<-.75 and "flame" or "shine")
  glass:px(24,9,heat<-.25 and "flame" or "shine")
  glass:px(25,10,heat<-.62 and "flame" or "shine")
  glass:px(24,11,heat>0 and "shine" or "flame")
  glass:px(24,12,heat>.52 and "gold" or "apricot")
end
draw(1,0)
motion.loop(s,"Standard",32,100,draw)
return s
