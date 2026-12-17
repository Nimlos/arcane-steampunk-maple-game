-- Professions 03. Study-local palette shared with the Inventory goods study.
local s = px.sprite{w=24, h=24, palette={
  {"k","#190f24"}, {"s","#422137"}, {"m","#743835"}, {"b","#ae5c37"},
  {"r","#de8750"}, {"o","#875024"}, {"g","#d79337"}, {"y","#ffcc65"},
  {"l","#ffedaa"}, {"w","#fffbdf"}, {"i","#31224e"}, {"v","#543289"},
  {"p","#8b53d7"}, {"h","#c38cff"}, {"a","#f4d0ff"}, {"n","#373450"},
  {"d","#505171"}, {"e","#808ab3"}, {"t","#a1cbec"}, {"f","#cef5ff"},
  {"u","#4dc9d6"}, {"j","#16769c"}, {"R","#ec3543"}, {"C","#920e35"},
  {"P","#ff9192"}, {"G","#43bb72"}, {"L","#b3ed79"}, {"D","#177057"},
  {"B","#114347"}, {"A","#397ff7"}, {"I","#283799"}, {"H","#78ddff"},
  {"M","#9d427c"}, {"F","#ed73aa"}, {"S","#ffc3df"},
}}
local c, frame = nil, 0
local function start(name)
  if c then c:outline("k") end
  frame = frame + 1
  c = s:cel("tools", frame)
  s:tag(name, frame, frame)
end

local function stamp(x,y,rows,ramp)
  for row in rows:gmatch("%S+") do
    for i=1,#row do
      local key = row:sub(i,i)
      local n = tonumber(key)
      if n then key = ramp:sub(n,n) end
      if key ~= "." then c:px(x+i-1,y,key) end
    end
    y = y+1
  end
end
local function mark(name,rows)
  start(name)
  stamp(5,5,rows)
end

mark("rose",[[
  ....SSS.FF
  ..SFSSSFSSF
  .SSFMMSFMFFS
  SFMSFSMFSFSF
  FFSFSMMFSFMF
  .FFMFFFSMMF
  ..MFFFFMM...LG
  LLGMMMMM..LGGD
  .LGGGDG.LGGDD
  ..DDGGGLGDD
  .....DGDD
  .....GD
  ....GD
  ....D
]])
mark("river",[[
  ........ff
  ......ffwft
  ....ffHHffH
  ...fffHHHHHt
  ..fwfuuuuHut
  ..Hfuuuuujjt
  .tHHuuujjjj
  .tHuuujjjjt
  .tuuuujjjt
  ..ujjjjjt
  ...utttt
  ....uu
]])
mark("shard",[[
  ........aa
  ......aaah
  .....awhhhp
  ....aahhhhp
  ...ahhhphpp
  ..ahhpppppv
  .aahppppvvv
  .hhppppvvv
  .hppppvvvh
  .hpppvvvh
  ..hppvvh
  ..hvvph
  ..hvph
  ..ph
]])
mark("sunstone",[[
  ....lyyyy
  ...lllyyyg
  ..lwwllyygg
  .lwllyyyyygr
  llllyyyyyygrb
  lyyggggggggrb
  .yygggrrrgrb
  ..ygggrrrrb
  ...ygrrrrb
  ....yrrrb
  .....yrb
  ......b
]])
mark("ore",[[
  ......ttte
  ....tteeyre
  ...teeyyyrbd
  ..eyyregrrbd
  .eyrrbdgbbde
  .errbddddete
  tetddeeyreyyd
  eeddeyrrdegrd
  eddeyrrrbdbbd
  edndrrbbddnd
  .dnnbbddnnn
  ..ddnnnndd
]])
mark("reed",[[
  ...lyyyyyg
  ...ggggggo
  ....fftej
  ...fffttuj
  ...ttuuffj
  ...fffftuj
  ...fttuufj
  ...uuffftj
  ...ffftuuj
  ...ttuuffj
  ...uuffttj.GG
  ...lyyyyyg.GD
  ...ggggggoGD
  ........DDD
]])

-- Each bottle carries an enamel sign and a distinct neck band.
local function flask(name,ramp,sign,band)
  start(name)
  stamp(3,1,[[
    ......lyyyyg
    ......grrrbo
    .......rbbm
    .....ffffffte
    ......tenned
    ......lyyygo
    ......ggggoo
    .....ftenndde
    ...fftendnnndee
    ..ftennnnnnnnned
    .ft333332222233ed
    .tw223333333222ed
    tfw2222222222222de
    tf22222222222221de
    te32222222222221de
    .t22222222222211d
    .te2222222222113d
    ..te12222221113d
    ...ee111111133d
    .....ettteeed
    .......dddd
  ]],ramp)
  stamp(11,6,band)
  stamp(9,13,sign)
end
flask("tonic","CRP",".ww.ww wwwwww wwwwww .wwww ..ww","ll")
flask("draught","IAH","..ww .wwww wwwwww .wwww ..ww","ft")
flask("elixir","DGL","...www ..wwww .ww.ww .w.ww w.ww","LG")
flask("cordial","vph","..w ..w wwwww ..w ..w","ah")
flask("balm","DGL","..ww ..ww wwwwww ..ww ..ww","LL LG")
flask("mist","IAH","....ww .www w...ww .www w","ff fH")
flask("ember","CRP","...w ..ww .wwww ww.ww .www","ly yg")
flask("twilight","vph","..www .ww .ww..w .wwww ..www","aa ah")

local function jewel(x,y,r,ramp)
  for n=1,3 do
    c:circle(x+1-n,y+1-n,r+1-n,ramp:sub(n,n),true)
  end
  stamp(x-3,y-3,".w www .w")
end
start("bead")
jewel(12,12,8,"juH")
stamp(12,8,".ftt fjnnd tnnnd .edd")

start("ring")
for i=0,2 do
  c:circle(11,14-i,7,({"o","g","y"})[i+1],false)
end
jewel(13,7,5,"vph")
stamp(7,7,"ly gy")
stamp(17,7,"ly gy")

start("pendant")
for i=0,7 do
  for _,x in ipairs({3+i,20-i}) do stamp(x,3+i,"ly go") end
end
stamp(6,10,[[
  .....ly
  ....lyyg
  ...lyhhyg
  ..lyhaahyg
  .lyhawhhpyg
  lyhhhhhppvyg
  .yppppppvvg
  ..yppppvvg
  ...yppvvg
  ....yvvg
  .....yg
  .....go
]])

local function gear(x,y)
  stamp(x,y,[[
    .....lyy
    .ly..yyg..yg
    .yyyyyyyyyyg
    ..yggoooogg
    ..ygo...lyo
    lyygo...lyggg
    ygggo...yggoo
    ..ygo...gyo
    ..yglyyyggo
    .ygyggggggoo
    .go..ggo..oo
    .....ggo
  ]])
end
start("gears")
gear(9,2)
c:outline("k")
gear(2,10)

start("goggles")
stamp(1,7,[[
  ...lyyyg......lyyyg
  ..lygggyg....lygggyg
  .lyofffogyggyyoHHHogo
  gyoHfuujoggggoHfuujogo
  gyoHfuujobbbboHfuujogo
  ggoHuuujommmmoHuuujooo
  .gojuujoo....ojuujooo
  ..gojjoo......gojjoo
  ...oggo........oggo
]])
start("glow")
jewel(12,12,8,"bgy")
stamp(9,9,"...w ..wlw .wlglw wlggglw .wlglw ..wlw ...w")
start("tide")
stamp(5,3,[[
  .....fftt
  ...fftuuute
  ..ftujjjjuue
  .ftujjjjjjuue
  ftujjjjjjjjuue
  ftjjjjjjjjjjue
  tujjjjjfffjjue
  tujjjffjjffjue
  tujjffjjjjfjue
  tujjffjjjjjjue
  tujffffjjffjue
  tujffffffffjue
  tujjjjjjjjjjue
  tujjjjjjjjjjue
  .ujjjjjjjjjue
  ..uuuuuuuuue
  ...eeeeeeee
]])
start("wrap")
stamp(3,5,[[
  ....fffffffttt
  ...ftttttttttte
  ..fttfffftttttde
  .ftfftuuufftttdee
  ftfftuujjuufttedde
  tfftuufffjufttedde
  tfftufujujufttedde
  etftufuuujufttedde
  .ettuffffuftttede
  ..ettuuuufftttee
  ...ettttttttttttf
  ....eeeeeeeeettttf
  ..............eeee
]])
start("cape")
stamp(3,3,[[
  ....fff......fff
  ...ftttteeeetttte
  ...ttttlyyggtttte
  ...eeetgyygoeeete
  ...uujjtoootjjjue
  ...uujjjttjjjjjue
  ...ujjjuujjjjjjue
  ..tujjjuujjjjdjuue
  ..tujjjuujjjjdjuue
  ..tujjuuujjjjdjuue
  .ftujjuujjjjddjuue
  .ftujuuujjjjddjuue
  .ftujuuujjjjddjuue
  ftujuuujjjjjdduute
  ffujuuujjjjdduute
  .ffftttuuuuutte
  ....fffffftte
]])
start("ingot")
stamp(2,6,[[
  .........lyyyyyyy
  .......lyyyyrrryyg
  .....lyyyyrrryyyyg
  ...lyyrrrrryyyygrgb
  ..lyyrrryyyyygrrrgb
  .lyyyyyyyyygrrrrbgbo
  .yrrrrrrrgbrrrbbbbo
  .yrrrrrrrgbrrbbbo
  yrrrrrrrggbbbbb
  gbbbbbbbggbbb
  ooooooooogo
]])
start("shield")
stamp(4,3,[[
  ......lyyy
  ...lyyygggyyg
  lyyygggoooggyyyg
  yggodddeedddoogg
  ygodddeffedddoog
  ygoddefttfeddoog
  ygodeftuutfedoog
  ygodeftuutfedoog
  ygoddettjteddoog
  .ygdddetjedddoo
  .ygodddeedddogo
  ..ygoddddddogg
  ..lygoddddogo
  ...lygoddoog
  ....lyggoogo
  .....lygggo
  ......lygo
  .......go
]])

-- Profession marks share the compact material footprint.
mark("gather",[[
  .........LLGG
  ......LLLGGGD
  .....LLGGGGLD
  ....LLGGGGLGD
  ...LLGGGGLGDD
  ...LGGGGLGDD
  ...LGGGLGDD
  ...GGGLGDD
  ...GGLGDD
  ...GLDDD
  ..ly
  .ly
  ly
]])
mark("alchemy",[[
  ....lyyyg
  ....ggggo
  .....ftd
  .....ftd
  ....ftnde
  ....ftnde
  ...ftnnnde
  ..ftahhhhpe
  ..fthhppppe
  .ftphpppppve
  .ftppppppvve
  ftppppppvvvve
  .tttttteeeee
]])
mark("gem",[[
  ...ffffffft
  ..fHtfHHtfHt
  .ftutfHHtuuHt
  ftuutffftuuuHt
  fffftttttttttt
  .tuujuuuujjjt
  ..tujuuuujjt
  ...tjuuujjt
  ....tjuujt
  .....tujt
  ......tt
]])
start("artificer")
gear(5,6)
mark("scribe",[[
  ..........ff
  .........ftte
  ........ftted
  .......ftted
  ......ftted
  .....ftted
  ....lyygo
  ...lyygo
  ..brbbo
  .brbbo
  .rbb
  yo
  .....hhhhhhh
]])
mark("loom",[[
  ll
  .ll
  ..ll......ff
  ...ll....ftte
  ....ll..ft.te
  .....llfttte
  ......ftte
  .....fttll
  ....ftt..ll
  ...ftt....ll
  ..ftt......ll
  .ftt........ll
  ft
]])
mark("smith",[[
  ......ff
  .....ftte
  ....ftttee
  .....tedlye
  ......lyygoe
  .....ryyggee
  ....rrbobtte
  ...rrb...te
  ..rrb
  .rrb
  ygb
  go
]])
mark("trainer",[[
  .lll.....lll
  lwwwll.llwwwlg
  lwwwwwlwwwwwlg
  lggggwlwgggglg
  lwwwwwlwwwwwlg
  lggggwlwgggglg
  lwwwwwlwwwwwlg
  lwwwwwlwwwwwlg
  lllllwlwlllllg
  ggggglllgggggo
  ooooogggRRoooo
  ........RR
  ........CR
]])
c:outline("k")
assert(frame == 33)
return s
