-- Inventory 02. Local UI study, using the Character ramps and coloured glass.
local s = px.sprite{w=28, h=28, palette={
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
local c, frame
frame = 0
local function start(name)
  frame = frame + 1
  c = s:cel("goods",frame)
  s:tag(name,frame,frame)
end
local function rows(x,y,art)
  for dy,line in ipairs(art) do
    for dx=1,#line do
      local key = line:sub(dx,dx)
      if key ~= "." then c:px(x+dx-1,y+dy-1,key) end
    end
  end
end
local function shine(x,y)
  c:line(x-2,y,x+2,y,"w"):line(x,y-2,x,y+2,"w")
end

-- Cork, brass collar and a rolled glass lip shared across the apothecary.
local function flask(name,liquid,mark)
  start(name)
  rows(4,1,{
    "......gylyyygo",
    "......orgrrbbo",
    ".......bmobmo",
    ".....tfffffffte",
    ".....edffteedde",
    ".......ftetnd",
    "......lyyygggo",
    "......ogrrbbmo",
    ".......ftendd",
    ".....ffteddnde",
    "...ffttennnnndete",
    "..ftetennnntnnndet",
    ".ttfdnnnnnnnnnnndee",
    ".ef................e",
    "ftf...............de",
    "te................de",
    "te................de",
    "te................de",
    "ee................de",
    ".t................e",
    ".ed..............ee",
    "..ed............et",
    "...te..........et",
    "....etteeeeeeett",
    "......deetttdd",
  })
  for dy,line in ipairs({
    "3333222222233333",
    "33333333333332221",
    "32222222222222211",
    "32222222222222111",
    "22222222222222111",
    "22222222222221111",
    "12222222222211113",
    "1112222222111113",
    ".11111111111113",
    "..331111111333",
    "...2233333322",
  }) do
    local tinted = line:gsub("%d",function(k) return liquid:sub(tonumber(k),tonumber(k)) end)
    rows(6,dy+13,{tinted})
  end
  rows(7,13,{"fw","wf","f","f",".f"})
  rows(11,16,mark)
  c:outline("k")
end
flask("red","CRP",{".ww.ww","wwwwwww","wwwwwww",".wwwww","..www","...w"})
flask("blue","IAH",{"...w","..www",".wwwww","wwwwwww","..www","...w"})
flask("green","DGL",{"....www","..wwwww",".wwww.w","www..w","ww.www",".ww","w"})

-- Each cut has its own silhouette.
start("violet")
c:poly({{4,13},{16,2},{22,7},{19,21},{8,25}},"v")
c:poly({{4,13},{16,2},{12,14},{8,24}},"h")
c:poly({{16,2},{22,7},{12,14}},"a")
c:poly({{12,14},{22,7},{16,18},{8,25}},"p")
c:poly({{19,20},{22,8},{16,18}},"h")
c:line(4,13,16,2,"a"):line(8,25,19,21,"p"):line(4,13,8,24,"p")
c:line(7,13,12,14,"a")
shine(9,9)
c:outline("k")

start("amber")
c:poly({{2,13},{8,6},{17,3},{25,11},{21,20},{11,24},{5,21}},"b")
c:poly({{2,13},{8,6},{17,3},{10,11}},"l")
c:poly({{17,3},{25,11},{18,10}},"y")
c:poly({{2,13},{10,11},{8,18},{5,21}},"g")
c:poly({{10,11},{17,3},{18,10},{15,16},{8,18}},"y")
c:poly({{18,10},{25,11},{15,16}},"r")
c:poly({{11,24},{15,16},{21,20}},"g")
c:line(11,24,21,20,"y"):line(8,18,15,16,"l"):line(15,16,18,10,"l")
shine(10,9)
c:outline("k")

start("cyan")
c:ellipse(13,15,11,8,"j",true):ellipse(13,13,10,8,"u",true)
c:ellipse(12,13,8,6,"j",true):ellipse(11,11,7,5,"H",true)
c:ellipse(12,13,6,4,"u",true)
rows(5,6,{"....tffffft","..tffff...tt",".tfff","tff","tf","f","f"})
rows(11,13,{"........ft",".......ft","......ft","....tft","..tfft","ttfft"})
c:line(14,22,18,21,"H"):px(19,20,"f")
shine(9,9)
c:outline("k")

start("rose")
-- Paired wing-shaped facets meet at a dark central spine.
for _,side in ipairs({-1,1}) do
  local function wing(key,...)
    local pts = {}
    local p = {...}
    for i=1,#p,2 do pts[#pts+1]={13+side*p[i],p[i+1]} end
    c:poly(pts,key)
  end
  wing("M",0,12,10,3,11,11,7,16,9,20,5,24,0,20)
  wing("F",1,14,10,3,11,10)
  wing("S",1,14,5,6,10,3)
  wing("S",1,16,11,10,7,15)
  wing("F",1,17,7,16,5,23)
  wing("S",5,23,7,16,9,20)
end
c:line(13,11,13,20,"v"):line(13,10,13,15,"a")
shine(6,6)
c:outline("k")

start("letter")
c:poly({{2,7},{25,7},{25,22},{2,22}},"g")
c:rect(2,7,24,15,"l"):rect(3,8,22,13,"y")
c:poly({{3,20},{13,11},{24,20}},"l")
c:path({{3,20},{13,11},{24,20}},"b")
c:poly({{2,7},{25,7},{14,16},{12,16}},"w")
c:path({{2,8},{12,16},{14,16},{25,8}},"o")
rows(9,11,{
  "...CCCC",
  ".CRRPRRC",
  ".RPPRCRRC",
  "CRPRRRCRC",
  "CRRRyRRCC",
  "CRRCRCRRC",
  ".CRRRRCC",
  ".CCCCCCC",
  "...ss.s",
})
c:outline("k")

start("ticket")
c:poly({{1,7},{26,7},{26,12},{24,13},{24,15},{26,16},{26,21},
        {1,21},{1,16},{3,15},{3,13},{1,12}},"y")
c:rect(4,8,19,13,"o"):rect(5,9,17,11,"l")
c:poly({{6,10},{20,10},{20,18},{6,18}},"j")
for y=8,20,3 do c:line(18,y,18,y+1,"o") end
rows(6,10,{
  ".....uuuu..",
  "....rrr....",
  "ww.wwRRww..",
  ".wffRRwwwfw",
  ".fffRwwwkwf",
  "ww.wwwwwwf.",
  ".....rr....",
  "uuuu......u",
})
c:line(1,7,26,7,"w"):line(2,21,25,21,"b")
c:outline("k")

start("cog")
-- Seven cut teeth and a bare edge where the eighth sheared off.
for i=0,7 do
  if i~=1 then
    local angle = math.pi*i/4+0.20
    local function tooth(key,base,tip,left,right)
      local function corner(r,t)
        local a,b = math.cos(angle),math.sin(angle)
        return {math.floor(13.5+r*a-t*b),math.floor(13.5+r*b+t*a)}
      end
      c:poly({corner(base,left),corner(tip,left),corner(tip,right),corner(base,right)},key)
    end
    tooth("m",7,12,-2,2)
    tooth("g",8,12,-2,1)
    tooth("y",11,12,-2,1)
  end
end
c:circle(13,14,9,"m",true):circle(13,13,9,"y",true)
c:circle(13,13,8,"g",true):circle(13,13,7,"o",true)
c:circle(13,13,6,"m",true):circle(13,14,5,"g",true)
c:circle(13,13,4,"l",true):circle(13,13,3,"k",true)
c:circle(13,13,2,nil,true)
rows(6,4,{".....lll","...ll","..l",".l","l"})
rows(17,18,{"...r","..b","rm"})
c:outline("k")

start("shell")
rows(2,4,{
  "........aatt.aaa",
  "....aaaffttee..aattt",
  "...awwfaftteee.aaattt",
  "..awffhafftee.aaaaffte",
  ".awffhhaafte.aaaatfffte",
  "awffahhaafteeeeaattfffte",
  "afffahhhaafeeeeeaattfffe",
  "afffaahhaafeee.aattfftte",
  "tafffaahhaaee.aattffttte",
  ".tafffaahhae.aattffttte",
  "..tafffaaha.aattffttte",
  "...taffaaha.attffttte",
  "....taffaah.attfttte",
  ".....taffaa.atfttte",
  "......ttfaa.atftte",
  ".......ethh.httte",
  ".......ehtthhtte",
  "......httaaaatte",
  "......eettttteee",
})
c:outline("k")

start("bell")
c:circle(14,6,4,"g"):circle(14,6,3,"y")
rows(3,5,{
  ".........gyygo",
  ".......yylllyygo",
  "......ylwwlyygggo",
  ".....ylwwlyyyggggo",
  ".....ywwlyyyggggo",
  "....glwlyyyggggo",
  "....ylllyyygggbo",
  "....yllyyyyggmmbo",
  "....yllyyygggggbbo",
  "...gylyyyyggggggbo",
  "...ylllyyyggggggoo",
  "..gyyyyyyyggggggooo",
  ".oggggggggoooooooobo",
  ".yllwwlllyyyyyygggggo",
  "gyyyyyyyyygggggggggoo",
  "oommmmmmmmmmmmmmmmmoo",
  ".mmsssssssyyygssssmm",
  ".........gyllgo",
  ".........ogygoo",
  "..........boo",
})
c:outline("k")

local function symbol(name,art)
  start(name)
  rows(8,8,art)
  c:outline("k")
end
symbol("favourite",{
  ".....ll",".....ly","....wlyy","....llyy","wlllyyyyyyyy",".llyyyyyyyg",
  "..lyyyyyyg","...yyyyyg","..yyyyyygg","..yyyggggg",".yygg..gggg",".yg......gg",
})
symbol("gear",{
  "..........ff",".........fft","........ffte",".......ffte","..y...ffte",
  "..ly.ffte","...lyfte","....lyg","...yglyg","..yg..gyg",".yg......","ly",
})
symbol("consumables",{
  "....lyyg","....ggoo","...ftttte","....ftde","...ftndee","..ftnnnnde",
  ".tfPPPPPRRe",".ffRRRRRRCe",".tRRRRRRCCe","..eRRRRCCe","..teCCCCet","....tttt",
})
symbol("materials",{
  ".......a","......aah",".....aaahh","....aaahhpp","...aaahhppv","..aaahhpppv",
  ".hhhhhpppvv",".phhhpppvv","..phpppvv","..phppvv","...ppvv","...pv",
})
symbol("quest",{
  "............","............","wlllllllllly","ywlllllllllg","yywlllllllyg",
  "yyywlllllyyg","yyyRRRCRyyyg","yyyRPRRCyyyg","lyyCRRCCyyyg","gyyyCCyyyygg",
})
symbol("junk",{
  ".....yy","..y..yg..y",".lyyyyyyyyg","..ygooooyg","..yooggoog","yyyog..goggg",
  "gggog..goggg","..googgoog","..ygoooogg",".gyyggggg","..g..gg",".....gg",
})
return s
