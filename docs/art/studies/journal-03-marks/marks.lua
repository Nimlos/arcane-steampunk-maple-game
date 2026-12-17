-- Journal 03. Proposed UI colours from Character equipment and insignia.
local s = px.sprite{w=20, h=20, palette={
  {"k","#190f24"}, {"s","#422137"}, {"o","#875024"}, {"g","#d79337"},
  {"y","#ffcc65"}, {"l","#ffedaa"}, {"w","#fffbdf"}, {"i","#31224e"},
  {"v","#543289"}, {"n","#373450"}, {"d","#505171"}, {"e","#808ab3"},
  {"t","#a1cbec"}, {"f","#cef5ff"}, {"u","#4dc9d6"}, {"j","#16769c"},
  {"R","#ec3543"}, {"C","#920e35"}, {"P","#ff9192"}, {"G","#43bb72"},
  {"L","#b3ed79"}, {"D","#177057"}, {"B","#114347"},
}}
local frame = 0
local function mark(name, rows, x, y)
  frame = frame + 1
  s:tag(name, frame, frame)
  local c = s:cel("mark", frame)
  for dy, row in ipairs(rows) do
    assert(#row + x <= 20 and dy + y <= 20, name)
    for dx=1,#row do
      local color = row:sub(dx,dx)
      if color ~= "." then c:px(x+dx-1, y+dy-1, color) end
    end
  end
  return c
end

local rim = {
  ".......kkkkkk.......",
  ".....kgyylllygk.....",
  "...kgllgywwyggygk...",
  "..klyooiiyyiiooygk..",
  "..gyoiiiiiiiiiioyk..",
  ".kloiviiiiiiiiiiogk.",
  ".gyiviiiiiiiiiiiiog.",
  "kyoiiiiiiiiiiiiiioyk",
  "kgoiiiiiiiiiiiiiioyk",
  "kygiiiiiiiiiiiiiigyk",
  "klgiiiiiiiiiiiiiigyk",
  "kyoiiiiiiiiiiiiiiogk",
  "kgoiiiiiiiiiiiiiiogk",
  ".yoiiiiiiiiiiiiiiko.",
  ".kgoiiiiiiiiiiiiogk.",
  "..kyoiiiiiiiiiikgk..",
  "..kgyokkiiiikkogok..",
  "...koggoyggyoogok...",
  ".....koogyygook.....",
  ".......kkkkkk.......",
}
local function seal(name, rows, x, y, color, muted)
  local base = rim
  if muted then
    base = {}
    local steel = {l="t",w="e",y="d",g="d",o="n",i="k",v="n"}
    for i,row in ipairs(rim) do base[i] = row:gsub(".", steel) end
  end
  local c = mark(name,base,0,0)
  for dy,row in ipairs(rows) do
    for dx in row:gmatch("()#") do
      c:px(x+dx-1,y+dy,"k")
      c:px(x+dx-1,y+dy-1,color)
    end
  end
end
seal("tracked-1", {
  "..##..", ".###..", "####..", "..##..", "..##..",
  "..##..", "..##..", "..##..", "######", "######",
},7,5,"w")
seal("tracked-2", {
  ".####.", "######", "##..##", "....##", "...###",
  "..###.", ".###..", "##....", "######", "######",
},7,5,"w")
seal("tracked-3", {
  "#####.", "######", "....##", "....##", ".####.",
  ".####.", "....##", "....##", "######", "#####.",
},7,5,"w")
seal("empty", {
  "...##...", "...##...", "...##...", "########",
  "########", "...##...", "...##...", "...##...",
},6,6,"e",true)

mark("active", {
  "...kkkkkkkkkkkkk..",
  "..klwwwwwwwwwwlyk.",
  "..kylyyyyyyyyyogk.",
  "...koylllllllyokk.",
  "....gywoooowlyo...",
  "....gywllllllyo...",
  "....gywooooolyo...",
  "....gywllllllyo...",
  "...ogloooowlygo...",
  "...ogllllllyygo...",
  "...gylwoookygyk...",
  "...gylllyoCRRRCk..",
  ".kkgggggoRPPRRRC..",
  "klwwwwwloRPRyRRC..",
  "kyyyyyygoCRRRRCk..",
  ".oooooooooCkCCk...",
  ".........CRk.RC...",
  ".........C....C...",
},1,1)
seal("available", {
  "####","####","####","####",".##.",".##.",".##.","....",".##.",".##.",
},8,5,"y")
seal("completed", {
  "..........##",".........###","........###.",".......###..",
  ".##...###...","####.###....",".######.....","..####......","...##.......",
},4,6,"L")

mark("location", {
  ".....kkkkkk.....",
  "...kgyylllygk...",
  "..kylggggggygk..",
  "..gloojjuujogk..",
  ".kygkjuffuujogk.",
  ".kyojuffuuujogk.",
  ".kyojuuuuujjogk.",
  ".kyojjuuujjjogk.",
  ".kggokjjjjkogok.",
  "..kyoookkkogok..",
  "..kgyggggggook..",
  "...kgyyyygook...",
  "....kgyygook....",
  ".....kyygok.....",
  "......kyok......",
  "......kgok......",
  ".......oo.......",
  ".......kk.......",
},2,1)

mark("giver", {
  "......kkkkkk......",
  "....kduuffuudk....",
  "...kduujjjjjjdk...",
  "..kdujjjnnnnnndk..",
  "..kngggylllyggnk..",
  "..kyllggyyggggok..",
  ".kgggggoooooookk..",
  "....oyllllllyok...",
  "....oyllllllllk...",
  "....kgylllllygk...",
  ".....kgylllygk....",
  "...kggkgyyygkggk..",
  "..kujyokgggkoyjuk.",
  ".kuujjygkwkgyjjnk.",
  "kfuujnjyygyyjnnnnk",
  "kuujnnnjgygjnnnnnk",
  "kjjnnnnnoyonnnnnnk",
  ".kkkkkkkkkkkkkkkk.",
},1,1)
seal("untrack", {"##########","##########"},5,9,"t")
seal("abandon", {
  ".##....##.","####..####","..##..##..","..######..","...####...",
  "...####...","..######..","..##..##..","####..####",".##....##.",
},5,5,"P")
mark("region", {
  "......gg...........",
  "....gyyygg......gg.",
  "..gyllyygygg..ggyg.",
  "gyllyyyoggggyyyylg.",
  "glllyylogggyoylllg.",
  "gllyylloggjgoylylg.",
  "glyyyljoojjgoyjulg.",
  "glllyujjjgggojulwg.",
  "gllyujyoggggjulwlg.",
  "glljuyyoggggjylwlg.",
  "gyujyyloggjjoylllg.",
  "gyjlllyogjjgoylllg.",
  "gyylggygjgggoyyygo.",
  "gygg..gyggggoygo...",
  "go......gggggo.....",
  "..........go.......",
},0,2)
return s
