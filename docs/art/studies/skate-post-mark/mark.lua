-- Night Skate. The cloth tucks behind the ring at (43,10).
local p = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"oak","#ba6734"}, {"sap","#f0aa59"}, {"oxide","#814128"},
  {"amber","#da7f20"}, {"gold","#ffc343"}, {"shine","#ffec90"},
  {"flash","#fffddc"}, {"depth","#30599e"}, {"blue","#5289d7"},
  {"shade","#82b3ed"}, {"frost","#b1d9ff"}, {"snow","#ddf4ff"},
  {"white","#f6ffff"}
}) do p[#p+1] = colour end
local s = px.sprite{w=86, h=104, palette=p}
local c = s:layer("shore marker")

-- A wind-scoured bank, rising sharply upwind then trailing out to the right.
local function ridge(colour, points)
  c:poly(points, colour)
  c:path(points, colour, true)
end
ridge("depth", {{1,103},{9,100},{16,99},{25,94},{29,94},{36,90},{43,89},
                {51,91},{61,96},{69,97},{75,100},{84,103}})
ridge("shade", {{3,102},{17,99},{25,94},{29,94},{36,90},{43,89},{51,91},
                {61,96},{69,97},{75,100},{83,102}})
ridge("frost", {{3,102},{17,99},{25,94},{29,94},{36,90},{43,89},{51,91},
                {61,96},{69,97},{78,101},{62,99},{55,96},{44,95},{29,99}})
ridge("white", {{7,101},{17,99},{25,94},{29,94},{36,90},{43,89},{50,91},
                {56,94},{50,93},{40,93},{33,96},{25,96},{18,100}})
ridge("blue", {{40,93},{52,94},{59,98},{53,97},{44,97}})

-- The varnished edge catches a broken stripe of light between the cuffs.
c:fill(41,6,5,85,"outline")
c:fill(42,7,3,83,"leather_d")
c:fill(42,7,1,83,"sap")
c:fill(43,7,1,83,"oak")
c:line(42,19,42,22,"oxide")
c:line(42,36,42,48,"shine")
c:line(43,49,43,59,"sap")
c:line(42,60,42,72,"oak")
c:line(44,61,44,74,"leather")

local brass = {["#"]="outline", b="oxide", a="amber", g="gold",
               l="shine", w="flash", d="leather_d"}
c:grid(39,1,{
  "...###...",
  "..#llg#..",
  ".#lwwga#.",
  ".#lwggb#.",
  ".#ggabb#.",
  "..#abd#..",
  "...###...",
  "...#g#...",
}, brass)
local function cuff(y)
  c:grid(40,y-1,{
    ".#####.",
    "#lwggb#",
    "#agbdb#",
    ".#####.",
  }, brass)
end
cuff(10)
cuff(17)
cuff(76)
c:grid(37,84,{
  "...#######...",
  "...#llgag#...",
  "...#agdab#...",
  "..##bbdbd##..",
  "..#wllggab#..",
  ".#glgggaabb#.",
  ".#laggaaadb#.",
  "#lgbgaaabdbb#",
  "#aadaabbbddb#",
  "#gllggaabgaa#",
  "#############",
},brass)

-- Snow curls around the foot and buries the lower corners of the socket.
ridge("snow", {{15,102},{25,99},{32,98},{38,92},{41,92},{47,96},{53,96},
               {65,101},{55,100},{50,98},{44,98},{36,101},{28,100}})
ridge("white", {{22,100},{31,98},{38,92},{41,92},{44,94},{39,94},{35,98}})
ridge("frost", {{32,100},{40,96},{46,97},{43,98},{38,100}})
ridge("white", {{44,96},{50,94},{54,94},{60,97},{53,96}})
c:line(51,102,64,102,"blue")
c:line(64,101,70,101,"blue")
return s
