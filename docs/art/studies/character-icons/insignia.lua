-- Character 03 study. Local colours from the reviewed pixel drawings.
local s = px.sprite{w=20, h=20, palette={
  {"k", "#190f24"},
  {"s", "#422137"},
  {"o", "#875024"},
  {"g", "#d79337"},
  {"y", "#ffcc65"},
  {"l", "#ffedaa"},
  {"w", "#fffbdf"},
  {"i", "#31224e"},
  {"v", "#543289"},
  {"p", "#8b53d7"},
  {"h", "#c38cff"},
  {"a", "#f4d0ff"},
  {"n", "#373450"},
  {"d", "#505171"},
  {"e", "#808ab3"},
  {"t", "#a1cbec"},
  {"f", "#cef5ff"},
  {"R", "#ec3543"},
  {"C", "#920e35"},
  {"P", "#ff9192"},
  {"G", "#43bb72"},
  {"L", "#b3ed79"},
  {"D", "#177057"},
  {"B", "#114347"},
}}

local function icon(frame, name, rows)
  local c = s:cel("icon", frame)
  assert(#rows == 20)
  for y, row in ipairs(rows) do
    assert(#row == 20)
    for x = 1, #row do
      local key = row:sub(x, x)
      if key ~= "." then c:px(x-1, y-1, key) end
    end
  end
  s:tag(name, frame, frame)
end

icon(1, "strength", {
  ".........ett........",
  ".....ettnfftntft....",
  "....ffftnttenettd...",
  ".ettntteneeeneeed...",
  "ffteneeendddknnnn...",
  "ftedkdddkknnfffttd..",
  "teedkttdknfttteteed.",
  "dddnkteekffttedneedn",
  "etdnkeedkttteedntedn",
  "eednknnnkdeednnetedn",
  ".ndnndddnkkknettedn.",
  "..deetttttdeetteddn.",
  "...deettteeeeedddn..",
  "....nddeeddnnnggn...",
  "....nnggglyyygggon..",
  "....lyyllggnooywon..",
  "....gwognnnttdogon..",
  "....oggottteeeggn...",
  ".....nlyyygggoon....",
  "......nnnnnnnnn.....",
})

icon(2, "dexterity", {
  "....................",
  ".................ly.",
  "...............lwg..",
  ".............llyg...",
  ".........llwlyygo...",
  "......llwlyyggo....l",
  "....lwlyyggoos...lyo",
  "...wlygggoo...llyyg.",
  "..wlygoossllwlyygo..",
  "..lygollllyyggoo....",
  ".yygolyygggoos....y.",
  ".ygooygoos...llyyg..",
  ".lyyygo.llwlyyygo...",
  "lwooooglyygggoo.....",
  "lyowloggooos...y....",
  "ygooggo...lllyg.....",
  ".gyygosllyyggo......",
  "..oooggyggoo........",
  ".....oooo...........",
  "....................",
})

icon(3, "intelligence", {
  ".........wa.........",
  "........awah........",
  ".......awaahp.......",
  "......awahhppv......",
  ".....awahhpppvv.....",
  "....awahhppppvvv....",
  "...ahawaaaaaahvvh...",
  "..hppawhhhhhhpavvp..",
  "..aawwwwaahhppviip..",
  "..hvhawahhhpppviip..",
  "..hvpawhhhppppviip..",
  "..pvpahhhpppppviip..",
  "..pvvahhppppphviip..",
  "...vvhhpppppphvip...",
  "...lgphhhhhhhvyg....",
  "....ygvvppppviig....",
  ".....ovivppviig.....",
  "......ovivviig......",
  ".......ogygyo.......",
  ".........oo.........",
})

icon(4, "vitality", {
  ".....sss....sss.....",
  "....sPPPR..RPPPs....",
  "...sPwwPPRRPlPRRs...",
  "..sPwPPRRRPRRRRRCs..",
  "..sPPRRRRRRRRRRRCs..",
  "..sPRRRRRRRRRRCCCs..",
  "ly.sRRRRRRRRRCCRs.ly",
  "yo.sCPRRRRRRCCRCs.go",
  "go..sCPRRRRCCRCs..go",
  ".lyy.sCPRRCCRCs.lyy.",
  "lyoog.sCRRCCCs.ygoog",
  "yowyo..sCRCCs..gowyo",
  ".ggo....sPRs....ogo.",
  ".ygo.....ss.....ygo.",
  "..yyo..........ygo..",
  "...gyg..lyyy..ygo...",
  "....oyyylgggyygo....",
  "......ooowyooo......",
  "........oggo........",
  ".........oo.........",
})

icon(5, "luck", {
  ".........lyg........",
  "........ly.go.......",
  "........g..go.......",
  ".....ll.oygo.yyg....",
  "....yLLyg..oyLLGg...",
  "..lylGLGg..yGGLDlyg.",
  ".lLLGLGDg..GGLGGGGo.",
  ".yLGGGLDB..GLGGGGDo.",
  ".gGGDDGLB..GLDDDgg..",
  "..oggooDGlyGDBoo....",
  "........lwyg........",
  "...lyyLGGgoGLyyg....",
  "..yLLLGDByoDGGLLyg..",
  ".lLGGLGDgyoDGLGGGDo.",
  ".gGGLGGDgyoDGGLLGDo.",
  ".ogGLGDg.yo.GGGDDg..",
  "...ogDDg.yo.DGDgo...",
  ".....og..gy..go.....",
  "..........yg........",
  "...........gyg......",
})

return s
