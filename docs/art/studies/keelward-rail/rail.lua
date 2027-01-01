-- Keelward promenade, 112 × 23. Snow-dusted winter flowers and open
-- wrought iron seen in elevation behind the people on the quay.
-- Visual target: keelward-v1
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"ink","#33243e"}, {"ironwork","#493855"}, {"steel","#6e5c76"},
  {"wine","#623344"}, {"oxide","#914338"}, {"copper","#c77546"},
  {"amber","#e99842"}, {"gold","#ffba54"}, {"straw","#ffde8a"},
  {"sun","#fffcdf"}, {"ice","#a0afe1"}, {"frost","#e7f2ff"},
  {"pine","#193848"}, {"leaf","#296464"}, {"sage","#8bb879"},
  {"bud","#782d58"}, {"rose","#cb3c73"}, {"pink","#ff80b4"},
  {"petal","#ffbdd4"}, {"snow","#fffefa"},
}) do palette[#palette+1] = colour end

local s = px.sprite{w=112, h=23, palette=palette}
local c = s:layer("structures")
local key = {
  k="ink", i="ironwork", t="steel", w="wine", o="oxide", c="copper",
  a="amber", g="gold", y="straw", s="sun", b="ice", f="frost", h="snow",
  d="pine", l="leaf", v="sage", u="bud", r="rose", p="pink", m="petal",
}

-- The iron splits below the rail into two diverging curls, like the
-- fan on the lifting cradle. The fjord shows through the open centres.
local function spindle(x)
  c:grid(x-8,13,{
    "........i........",
    "........i........",
    "..ttt...i...ttt..",
    ".i...i..i..i...i.",
    ".i.t..i.i.i..t.i.",
    "..i....iwi....i..",
    ".......tgi.......",
    "........w........",
    ".......tci.......",
    ".......iik.......",
  },key)
end
for _,x in ipairs({38,55,90}) do spindle(x) end

-- Short, shallow swags. The lit edge of the metal breaks at each bend.
local function swag(x)
  for _,side in ipairs({-1,1}) do
    for i=0,17 do
      local y = i<5 and 10 or i<11 and 11 or 12
      c:px(x+side*i,y,i<5 and "amber" or i<10 and "copper" or "steel")
      c:px(x+side*i,y+1,"ink")
    end
  end
  c:grid(x-2,10,{"yyg..","..c..",".tgt.","..w.."},key)
end
for _,x in ipairs({20,55,90}) do swag(x) end

-- Meltwater collects below a break in the snow.
c:grid(29,10,{
  ".hh....hh...",
  "hffhhfffhff.",
  ".fbffbbbbbbf",
  ".fb.........",
  ".f..........",
  ".b..........",
},key)
c:grid(76,9,{
  "..hh....",
  ".hfffh..",
  "ffbbfffh",
  "....b...",
  "....f...",
  "....f...",
  "....b...",
},key)
c:grid(99,10,{"..hh.","fhfff"},key)

-- Turned brass with a shadow on the right and a thin band of reflected
-- snow at the foot. The two outer posts can be superimposed exactly.
local function post(x)
  c:grid(x-3,4,{
    "...f...",
    "..hfb..",
    "..ygw..",
    ".wsyco.",
    ".oygok.",
    "..wwk..",
    "wsyyycw",
    "oyggook",
    "kwowwwk",
    "kwyackk",
    ".wgack.",
    ".wgack.",
    ".wgcok.",
    ".wgcok.",
    ".wgcok.",
    ".kwowk.",
    "wgyyggw",
    "oygcook",
    "kkwwwkk",
  }, key)
end
for _,x in ipairs({3,73,108}) do post(x) end

-- Cast flower trough with a turned lip and a pair of small feet.
c:grid(10,12,{
  "kkkkkkkkkkkkkkkkk",
  "wyyssyyygggaaccow",
  "woagggaccowwwowwk",
  ".kwwwwwwwwwwwwwk.",
  ".wcaygacoccocowk.",
  "..wgygacccowcwk..",
  "..wggaccocowcwk..",
  "..wacccoowwwwik..",
  "..wsyygggaaccwk..",
  "..kwwwwwwwwwwwk..",
  "..wikk.....wikk..",
},key)

-- Evergreen sprays shaded under the scalloped flowers.
c:grid(7,4,{
  "....vl..ll....vd..ll...",
  ".....vlvldll.ll..ld....",
  "..ll.ldlldddlvdvld...l.",
  "v..dlldddldddlddd..vl..",
  ".vlvdllldlvdldvllvlld..",
  "..llddddllddlllddldl.v.",
  ".dddllvddldlddldlldlvd.",
  ".lvdlvddvllddlvlldddl..",
  "vlldlddllddllldldddldd.",
  "d.ld..ld...dl.d...d..l.",
  "..d...d....d.........d.",
},key)
c:grid(11,2,{
  "......hhf.......",
  "....hffbm..hh...",
  "...ffbmprufbfm..",
  ".hfbbrpru.ppru..",
  "mfpruur...uru...",
  "upu.............",
},key)
local function flower(x,y)
  c:grid(x,y,{
    ".m.hm.",
    "mhpmpu",
    "mpyspr",
    ".pprru",
    ".uru..",
  },key)
end
flower(10,6)
flower(17,4)
flower(23,6)
c:grid(14,8,{"..m.",".hmp","mpru",".uu."},key)
c:grid(25,11,{"..hf",".fff","..fb","..fb","..f.","..b."},key)
return s
