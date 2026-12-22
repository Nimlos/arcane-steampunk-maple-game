-- Gangway semaphore above the koi ferry doors. Two 40x24 elevations, idle / latched.
local palette = {table.unpack((require("palette")))}
-- Match the hull enamel and lit metal in the expedition-ferry study.
for _,p in ipairs({
  {"ink","#211838"}, {"indigo","#353069"}, {"cobalt","#403a8b"},
  {"rust","#9e492d"}, {"gold","#ffbd45"}, {"foil","#ffdc75"},
  {"spark","#fff4b1"}, {"ivory","#fff6d8"},
}) do palette[#palette+1] = p end
local s = px.sprite{w=80,h=24,palette=palette}
local c = s:layer("gangway")

-- One half of the casting, including swept fins and two bolted feet.
local casting = {
  "................####",
  ".............###HHHH",
  "...........##HHHGGGG",
  ".####.....#HGGBBkkkk",
  ".#HHH#####HGkkkinnnn",
  ".#GbbHHH#HGkinnnnnna",
  "..#GbbGG#GkinnooooaA",
  "...#GBBB#GknoooooaAA",
  "....####HGknooooaAAA",
  "...#HHH#HGknoooaAAAA",
  "...#Gbb#HGknooaAAAAA",
  "....#GB#HGknoaAAAAAA",
  ".....##HG#knoAAoooAA",
  ".....#HGG#knooooooAA",
  "......#GB#knooooooAA",
  ".......##GknooooooAA",
  "........#Gkinooooooo",
  "........#HGkkkkkkkkk",
  ".......##HHGGGGGGGGG",
  ".......#GBBB########",
  ".......#BHbB#.......",
  ".......#####........",
}
for state = 0,1 do
  local lit = state == 1
  for side = 0,1 do
    local left = side == 0
    local colors = {
      ["#"]="outline", k="ink", n="indigo", o="ink", i="cobalt",
      H=lit and "ivory" or (left and "foil" or "gold"),
      G=lit and "foil" or (left and "gold" or "brass"),
      B=lit and "brass" or "rust", b=lit and "gold" or "cobalt",
      a=lit and "ivory" or "rune_l", A=lit and "ivory" or "rune",
    }
    for y,row in ipairs(casting) do
      assert(#row == 20)
      for j=1,20 do
        local x = left and j-1 or 40-j
        c:px(state*40+x,y,colors[row:sub(j,j)])
      end
    end
  end
end
-- A locking dog seats across the bottom rail when the door is in reach.
c:grid(56,17,{"..####..",".#HhhH#.","#hGGGGb#",".#bbbb#.","..####.."},
  {["#"]="outline",H="ivory",h="foil",G="gold",b="brass"})
return s
