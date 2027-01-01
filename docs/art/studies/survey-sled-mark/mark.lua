-- Blue Nave, 86 x 52. Left-facing survey sled, at rest under the ice shelf.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"wine","#742332"}, {"madder","#b22b25"}, {"red","#e53c23"},
  {"hot","#ff6637"}, {"peel","#ffa462"}, {"sun","#fff0ab"},
  {"honey","#f4b032"}, {"bronze","#a35a23"}, {"hide","#cf8450"}
}) do palette[#palette+1]=colour end
local s = px.sprite{w=86, h=52, palette=palette}
local c = s:layer("survey sled")
local ink = "outline"
local metal = {o=ink, a="bronze", b="honey", h="sun", d="leather_d", i="iron", l="iron_l"}

-- Curved ash runners and brass clamps.
c:path({{23,40},{25,40},{27,44},{30,46},{33,47},{79,47},{81,46}}, "leather")
c:path({{23,41},{25,41},{27,45},{30,47},{33,48},{79,48},{81,47}}, "hair_d")
c:path({{20,41},{22,41},{24,45},{27,47},{29,48},{34,49},{80,49},{83,48}}, "hide")
c:path({{20,42},{22,42},{24,46},{27,48},{29,49},{34,50},{80,50},{83,49}}, "leather")
c:line(20,41,21,41,"brass_l")
c:line(34,48,79,48,"hair_d")
for _,x in ipairs({40,69}) do
  c:fill(x-2,44,6,6,"hair_d")
  c:fill(x-1,45,3,4,"bronze")
  c:line(x-1,47,x-1,49,"brass_l")
end

-- Two stays to the winch, then a tapered jib.
c:line(37,34,30,18,"honey")
c:line(44,34,31,18,"bronze")
c:line(43,34,30,18,"brass_l")
c:line(5,4,34,20,"bronze")
c:line(5,3,34,19,"honey")
c:line(7,4,20,11,"sun")
c:grid(26,14,{
  "..ooooo..",
  ".ohhhbao.",
  "ohbdddabo",
  "ohdllibao",
  "obdihidao",
  "obdiiddao",
  "oabdddaao",
  ".oabbbdo.",
  "..ooooo.."
},metal)
c:grid(3,2,{"hbbba","bldia","biiia","baaad",".ddd."},metal)

-- High-backed enamel seat, rolled front lip and hood over the mounting bolts.
c:poly({{29,44},{35,38},{37,34},{50,34},{55,29},{57,30},{61,36},
        {75,37},{77,45},{75,46},{29,46}}, "wine")
c:poly({{31,43},{37,35},{52,35},{55,30},{57,31},{60,36},{74,37},
        {76,44},{53,44},{46,43},{39,44},{31,44}}, "red")
c:poly({{33,42},{38,36},{43,36},{44,38},{39,38},{37,42}}, "hot")
c:poly({{41,43},{44,36},{46,42},{54,42},{56,39},{57,44},{41,44}}, "madder")
c:path({{45,36},{50,36},{54,34},{56,31}}, "wine")
c:path({{32,41},{37,35},{50,35},{54,33},{56,30}}, "peel")
c:line(38,34,45,34,"hair_d")
c:line(29,45,75,45,"hair_d")
c:line(30,44,38,44,"madder")
c:grid(35,32,{"ohboo","obdao","oaaao",".odo."},metal)
c:fill(40,43,3,4,"hair_d")
c:px(41,44,"brass_l")

-- Waxed field case under the bundled blanket.
c:fill(60,36,14,9,"hair_d")
c:fill(61,37,12,7,"leather")
c:fill(62,38,10,5,"leather_l")
c:line(61,40,72,40,"leather_d")
c:line(61,37,72,37,"hide")
c:fill(62,36,2,8,"leather_d")
c:fill(70,36,2,8,"leather_d")
c:fill(66,39,2,3,"brass")
c:line(66,39,67,39,"sun")
c:fill(62,29,11,7,"hair_d")
c:fill(61,30,14,5,"leather")
c:fill(62,30,11,2,"hide")
c:line(63,30,70,30,"skin_l")
c:line(62,34,73,34,"leather_d")
for _,x in ipairs({63,69}) do
  c:fill(x,29,2,7,"leather_d")
  c:line(x,30,x,32,"leather")
  c:px(x,31,"brass_l")
end
c:grid(71,29,{
  "..ooo..",
  ".ohbba.",
  "obaddda",
  "oadbaod",
  "odddbod",
  ".obbad.",
  "..ooo.."
},{o="hair_d",d="leather_d",a="leather",b="hide",h="skin_l"})
c:outline(ink)

-- A single dark thread down to a bright, faceted brass weight.
c:line(5,6,5,32,ink)
c:grid(1,32,{
  "...ooo...",
  "...oho...",
  "...oao...",
  "..ohbao..",
  ".ohhbbao.",
  "ohhhhbbbo",
  "oabbbaado",
  ".ohhbado.",
  ".ohbbado.",
  "..ohbao..",
  "..ohbao..",
  "...obo...",
  "...oao...",
  "....o....",
  "....o...."
},metal)
return s
