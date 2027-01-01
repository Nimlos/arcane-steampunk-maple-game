-- Last Keel. An intact koi, side-on against the rose dusk. 80 x 32.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"plum", "#6b5067"}, {"wine", "#905866"}, {"rust", "#b65f58"},
  {"red", "#dc7656"}, {"copper", "#ee9d69"}, {"silk", "#ffd6a2"},
  {"pearl", "#fff1cb"}, {"mauve", "#ad7f88"}, {"rose", "#dbaba0"},
  {"slate", "#777399"}, {"glass", "#a9afcd"}, {"gleam", "#dde5ee"},
  {"gold", "#ffba55"}, {"lamp", "#fff8ad"},
}) do palette[#palette + 1] = colour end
local s = px.sprite{w=80, h=32, palette=palette}
local c = s:layer("departing koi")
local key = {
  k="plum", w="wine", r="rust", R="red", c="copper", s="silk",
  p="pearl", m="mauve", a="rose", b="slate", g="glass", G="gleam",
  y="gold", l="lamp",
}

-- Two trailing vanes with a smaller, swept fin visible on the far side.
c:grid(1, 4, {
  "rrrrrr",
  ".rpsccRrrr",
  "..rppsscccRrr....r",
  "...rpssssccRRrr..rcr",
  "....rRcccRssccRr..rRr",
  ".....rppsccRsscRr..rRr",
  ".....rsppsscRsscRr..rRr",
  "......rRcsssscRscRr.rRr",
  ".......rsRccsssRccRrrRr",
  "........rsssRcccRccRrRrr",
  "..........rrsssRccRrRrRr",
  "............rrrRccRRrRrwr",
  ".......rrr.....wrrrrrrrwwww",
  "....rrrcccRrrrrrscccrwkkwwww",
  "..rrspppssssssccRRrrrwkkwwww",
  ".rsssssccRRrrrrrrRRcRrrwwww",
  "...rrrrrrr....rrRcRRrwww",
  "............rrcscRRrww",
  "..........rrssscRRrw",
  ".........rspsccRrrw",
  ".......rrpsscRrrw",
  "....rrrssccRrrw",
  "..rrcccRRrrww",
  ".rrrrrrwww",
}, key)

-- The glass ribs follow the curve of the rising keel.
c:grid(23, 12, {
  ".......................kkkkkkkkkkkkkkkkk",
  "...............kkkkkkkkccssssssssssccRRRrkk",
  "..........kkkkkccssssccwbbbbbwbbbbbwssRRRRrk",
  "......kkkkccscwbbbbbbwbgGGGGbwGggggwacRsccRrk",
  "...kkkccswbbbwbgGGGgbwggggggkwgggggkacsssccRrk",
  ".kkcswbbwbgggwggggggkwsssssckwssssckscRssssscck",
  "kwccwbgwggssswsssssskwyllllykwylllyksRRRsssssawk",
  "kwRawsswsylllwsylllykwyyyyyykwyyyyykarRRsssaawk",
  ".kRcmrywyyyyywyccccckwcccccckwcccRrammmssaaawk",
  "..kRrrawmccccwmmmmmmkwmmmmmmmmmaaRRRraaaamwk",
  "....kwRRRaaaamssaRRRrasaaRRRraaRRRrammmwwk",
  "......kwrrrrmaaaRRRrmmaaRrrrmmmmmmwwwkk",
  ".........kkwwwwmmmmmmmmmmwwwwwwkkk",
  "...............kkkkkkkkkk",
}, key)

-- A slim brass collar where all three vanes meet.
c:grid(22, 16, {
  ".ww",
  "wsyw",
  "wcrk",
  ".wrk",
  ".kw",
}, key)

-- Raised wheelhouse with a curled eave and a pair of small vents.
c:grid(50, 8, {
  "k......cw",
  ".kkkkkkwwkk..k",
  "..wbbbkkkkkkk",
  "...kylkyckbb",
  "...kyykyyk",
}, key)
-- Bezel and eye. Keep the sky reflection separate from the lit cabin.
c:grid(62, 13, {
  "..www",
  ".wssck",
  "wsGGgwk",
  "wcGgbwk",
  "wrgbbwk",
  ".wrrwk",
  "..kkk",
}, key)
-- Twin wire barbels.
c:grid(69, 16, {
  ".......ww",
  "......w..w",
  "kw...w..w",
  ".kwww",
  "w.....ww",
  ".w...w..w",
  "..www..w",
}, key)
return s
