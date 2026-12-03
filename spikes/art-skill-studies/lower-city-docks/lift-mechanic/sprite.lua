-- Lower-docks lift mechanic. 24 px standing study, right profile.
local sprite = px.sprite{w=32,h=28,palette=require("palette")}
local colors = {
  x="outline", d="hair_d", s="skin_d", f="skin", l="skin_l",
  S="iron_d", i="iron", I="iron_l",
  c="coat_d", v="coat", V="coat_l",
  p="pants", P="pants_l", L="leather_d", a="leather",
  b="brass_d", g="brass", G="brass_l", t="linen_d",
}
local body = sprite:layer("figure")
body:grid(6,2,{
  ".....xxxxxx",
  "....xiiiiiSx",
  "...xiiiSSSgxx",
  "...xiSSSSSSGbx",
  "...xxdddxxxxxx",
  "....xdfflffx",
  "....xdflxdflx",
  "....xsdfffffx",
  ".....xsffffx",
  "....xxassxx",
  "...xVVvvvxx",
  "..xVvvvvccxx",
  "..xvvccvcvccx",
  "..xvcccvcvvccx",
  "..xvcvvvcvccxx",
  "..xvvccvcvbbx",
  "..xvVtcvccbbx",
  "...xcvvcvccx",
  "...xpppxppx",
  "...xpPpxppx",
  "...xppx.xpx",
  "...xppx.xppx",
  "...xLLaxxLLax",
  "...xxxxx.xxxxx",
},colors)

-- The open end of a brass valve key reads against the empty sky.
local key = sprite:layer("valve_key")
key:grid(17,9,{
  "......xx.xx",
  ".....xGxxGbx",
  ".....xGggbx",
  "......xggx",
  ".....xGgx",
  "....xGgx",
  "...xGgx",
  "..xGgx",
  ".xGgx",
  "xbgx",
  "xxx",
}, colors)

-- A glove wraps around the handle with the forearm clear of the coat.
local arm = sprite:layer("front_arm")
arm:grid(12,13,{
  "xvvx",
  "xVvvxx",
  ".xvvgLxx",
  "..xvcLaLx",
  "...xxLaLx",
  ".....xxx",
}, colors)
return sprite
