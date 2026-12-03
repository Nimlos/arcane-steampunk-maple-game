-- Frontier warrior, 32x28 canvas. A 24-pixel standing pose for a 2x scale trial.
local s = px.sprite{w=32, h=28, palette=require("palette")}
local colors = {
  x="outline", d="hair_d", r="hair", h="hair_l", a="leather_l",
  b="brass_d", g="brass", l="brass_l", i="iron_d", m="iron",
  t="rune_d", c="rune", w="rune_l",
}

-- A swept hood and split mantle leave the face open in right profile.
s:layer("figure"):grid(2, 2, {
  ".........xxxx",
  ".......xxaahhxx",
  "......xhahhhrrrx",
  "......xrhrrdxxxx",
  ".....xrrrdxiccxx",
  ".....xrrdxiiix",
  "....xrrdrrxxix",
  "...xrrdrrhhhrrxx",
  "..xrrddxrrrddggbx",
  "..xrdxxbiibglggbx",
  ".xrdx.xbiibxgggbx",
  ".xdx..xiiixxbbgx",
  "..x...xbiixxbbbxx",
  "......xgixhrrrddx",
  ".....xrixrrddbbbx",
  "....xrrdrdxiibgx",
  "...xrrdddxxiibbix",
  "...xrdxxiiixxibgx",
  "....xx.xmix..xggbx",
  "......xgbx...xgbbx",
  "......xibx....xgbx",
  ".....xiibx....xibx",
  ".....xiiimx...xiimmx",
  ".....xxxxxx...xxxxxx",
}, colors)

-- A brass shoulder cup and bent gauntlet hold the one blade clear of the legs.
s:layer("sword"):grid(17, 15, {
  "..x",
  ".xgx",
  "xbgxx",
  ".xxxwcx",
  "...xwccx",
  "....xwccx",
  ".....xwccx",
  "......xwccx",
  ".......xwccx",
  "........xtccx",
  "..........xtcx",
}, colors)
s:layer("sword_arm"):grid(8, 10, {
  "..xxxx",
  ".xlggbx",
  "xgwctgx",
  "xgcctbx",
  ".xggbxx",
  "..xibx",
  "..xigbxx",
  "...xibggxxx",
  "....xxibglbx",
  "......xxxbbx",
  ".........xx",
}, colors)
return s
