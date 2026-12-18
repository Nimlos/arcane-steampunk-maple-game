-- Map 01, proposed UI pigments. The preview supplies the medallions.
local s = px.sprite{w=140, h=20, palette={
  {"w","#fffbdf"}, {"l","#ffedaa"}, {"y","#ffcc65"}, {"g","#d79337"},
  {"f","#cef5ff"}, {"u","#62e5ea"}, {"j","#2795ae"},
  {"r","#f87846"}, {"a","#b3ed79"}, {"b","#43bb72"},
}}
local c = s:cel("markers", 1)
local function mark(slot, rows)
  assert(#rows == 12)
  for y,row in ipairs(rows) do
    assert(#row == 12, row)
    for x=1,12 do
      local color = row:sub(x,x)
      if color ~= "." then c:px(20*slot+x+3, y+3, color) end
    end
  end
end

mark(0, { -- Every portal uses this arch.
  "....wffu....",
  "...ffuuuu...",
  "..fu....uj..",
  ".fu......uj.",
  ".fu..f...uj.",
  ".uu..wu..uj.",
  ".uu..wu..uj.",
  ".uj..u...uj.",
  ".uj......uj.",
  ".uj......uj.",
  ".ffuuuuuuuj.",
  "jjjjjjjjjjjj",
})
mark(1, { -- Landmark
  ".....ww.....",
  ".....wl.....",
  "....lwwl....",
  "....wyyw....",
  "..lwyg.gwl..",
  "wwwy..g.ylll",
  "llyy.g..yyyy",
  "..lyg.gylg..",
  "....lyyg....",
  "....gyyg....",
  ".....ly.....",
  ".....yg.....",
})
mark(2, { -- Caelbridge
  ".....y......",
  ".....ll.....",
  "....wlyy....",
  ".y.lllyyg.y.",
  ".l..wyyg..l.",
  "lly.w.yl.lly",
  "wyggw.ylgwyg",
  "w.ylllyygl.y",
  "w.ylwyyggl.y",
  "wyylg..wgyyg",
  "lyyyg..wyyyg",
  ".gggg..gggg.",
})
mark(3, { -- Koi ferry
  "............",
  "......yyg...",
  ".....lyg....",
  "y...wwrrww..",
  "ly.wwwrrrww.",
  ".lylrwwrw.wl",
  ".yglrrwwwwww",
  "yg..lllyyyg.",
  "g....gyllg..",
  ".......yg...",
  "............",
  "............",
})
mark(4, { -- Jetty and mooring posts
  "............",
  "........wl..",
  "..wl....yg..",
  "..yg....yg..",
  "wwlwlwlwlwll",
  "lylylylylyyy",
  "gggggggggggg",
  "..yg....yg..",
  "..yg....yg..",
  "fu...ufu...u",
  "..uuu...uuj.",
  "............",
})
mark(5, { -- Reedbank
  "......ly....",
  "......ly....",
  "..ly..yg....",
  "..ly..yg....",
  "..yg..a...a.",
  "...a..a..aa.",
  "a..a..a.ab..",
  ".aa.b.b.ab.a",
  "..ab.ba.baa.",
  "...bbbaab...",
  "....bbbb....",
  "..uuuffuuu..",
})
mark(6, { -- Western rail
  "...lyyyyg...",
  "..wwllllyg..",
  ".lyyyyyyyyg.",
  ".yfuu.yuujg.",
  ".yfuu.yuujg.",
  ".yjjj.yjjjg.",
  ".lyyyyyyyyg.",
  ".ywlyyyylwg.",
  "..gggggggg..",
  "...yl..ly...",
  "..lyyyyyyy..",
  ".ly......yg.",
})
return s
