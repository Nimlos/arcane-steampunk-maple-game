-- Braided Stream. A 100 × 12 side view of loose golden gravel over wet cobbles.
local p = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"sun", "#fff9ce"}, {"sand", "#ffe49a"}, {"honey", "#ffc360"},
  {"peach", "#f79a52"}, {"ochre", "#cb7036"}, {"rust", "#874438"},
  {"chalk", "#fce1b2"}, {"flint", "#c5a17c"}, {"sienna", "#9d6550"},
  {"slate", "#646072"}, {"silt", "#503640"}, {"wet", "#303245"},
  {"pool", "#446274"}, {"shine", "#85b8b2"}
}) do p[#p+1] = colour end
local s = px.sprite{w=100, h=12, palette=p}
local c = s:layer("terrain")

-- The outer stones narrow towards the water. Keep both landing ends at y=0.
for y, inset in ipairs({0,0,1,1,2,2,4,5,7,10,14,23}) do
  local base = ({"sand","honey","peach","ochre","rust","silt","silt",
                 "silt","wet","wet","wet","wet"})[y]
  c:fill(inset,y-1,100-2*inset,1,base)
end

local function streak(colour, spans)
  for _, a in ipairs(spans) do c:fill(a[1],a[2],a[3],1,colour) end
end
streak("sun", {{0,0,6},{9,0,12},{24,0,3},{30,0,21},{57,0,9},
               {72,0,16},{93,0,7},{18,1,4},{47,1,7},{77,1,4}})
streak("sand", {{1,1,9},{12,1,6},{23,1,9},{37,1,10},{54,1,5},
                {62,1,13},{81,1,2},{88,1,10},{25,2,4},{42,2,11},{70,2,5}})
streak("honey", {{4,2,9},{16,2,5},{32,2,8},{54,2,8},{65,2,4},{82,2,13},
                 {23,3,7},{46,3,6},{70,3,7}})
streak("ochre", {{8,2,3},{34,2,2},{61,2,3},{83,2,2}})

-- The same pebble shapes shift from iron-stained quartz to grey river flint.
-- Light grazes the upper left. A short lower facet catches reflected water.
local quartz = {a="sun", b="sand", c="honey", d="peach", e="ochre", f="rust"}
local gold = {a="sand", b="honey", c="peach", d="ochre", e="rust", f="silt"}
local pale = {a="sun", b="chalk", c="flint", d="sienna", e="silt", f="slate"}
local grey = {a="chalk", b="flint", c="slate", d="wet", e="wet", f="pool"}
local shapes = {
  grit = {"ab.", "cde"},
  chip = {".abb.", "bccde", ".dee."},
  oval = {"..aabb.", ".abbccd", "bccddde", ".dffee."},
  flat = {"..aaabbb..", ".bbcccccd.", "cccccdddde", ".ddfffeee."},
  round = {"...aabb..", ".aabbbcc.", "bbbcccccd", "bccccddde", ".ccdddde.", "..fffee.."},
  split = {"....aaabbb..", "..aabbbcccc.", ".bbbcccccccd", "bbccccddccdd",
           "cccdddddddde", ".ddfffeeeee."}
}
local function rock(x,y,shape,tone)
  c:grid(x,y,shapes[shape],tone)
end

rock(0,1,"chip",pale)
rock(5,2,"flat",gold)
rock(15,1,"oval",quartz)
rock(21,3,"grit",gold)
rock(24,3,"chip",quartz)
rock(29,2,"oval",pale)
rock(36,3,"grit",quartz)
rock(39,3,"flat",gold)
rock(48,3,"chip",quartz)
rock(53,2,"oval",quartz)
rock(59,3,"chip",gold)
rock(63,2,"oval",pale)
rock(71,3,"grit",quartz)
rock(75,3,"chip",gold)
rock(79,2,"flat",quartz)
rock(89,2,"chip",gold)
rock(93,1,"oval",pale)

rock(2,4,"oval",gold)
rock(9,4,"round",pale)
rock(18,5,"chip",gold)
rock(22,5,"flat",grey)
rock(33,6,"chip",pale)
rock(38,5,"round",gold)
rock(47,6,"grit",grey)
rock(50,5,"split",pale)
rock(61,5,"oval",gold)
rock(68,4,"round",pale)
rock(77,5,"chip",grey)
rock(81,5,"flat",gold)
rock(91,5,"oval",grey)

rock(7,7,"chip",grey)
rock(16,7,"flat",grey)
rock(25,8,"chip",gold)
rock(30,8,"oval",grey)
rock(37,9,"chip",grey)
rock(43,7,"oval",pale)
rock(51,10,"grit",grey)
rock(60,8,"flat",grey)
rock(69,8,"chip",grey)
rock(75,7,"oval",grey)
rock(83,8,"chip",pale)
rock(88,8,"grit",grey)

streak("pool", {{11,9,5},{20,10,4},{29,11,3},{43,11,5},{57,10,3},
                {70,11,3},{82,9,3},{91,8,2}})
streak("shine", {{9,9,3},{25,10,2},{42,11,3},{65,11,2},{77,10,4}})
-- A few gaps beneath the low stones break up the reflection.
c:fill(23,11,6,1,nil)
c:fill(36,11,3,1,nil)
c:fill(49,11,2,1,nil)
c:fill(54,11,7,1,nil)
c:fill(69,11,1,1,nil)
c:fill(73,11,4,1,nil)
return s
