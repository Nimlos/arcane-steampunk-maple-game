-- Old Waterline, 56 x 161. Lake gauge at 78% scroll.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"jade_d","#22414c"},{"jade","#1b5960"},{"jade_m","#24696b"},
  {"jade_l","#49837a"},{"wax","#ffe3ae"},{"spark","#fff4ba"},
  {"lagoon","#357777"},{"wash","#76a69a"},{"honey","#f1b458"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=56,h=161,palette=palette}
local c=s:cel("staff",1)

-- A bevel on either side keeps the cut scale on the broad face.
local bone={"pants","linen_d","linen","skin_l","wax","wax","wax","spark","skin_l","leather_l"}
local green={"pants_d","jade_d","rune_d","jade","jade_m","jade_m","jade_m","jade_l","jade","jade_d"}
for y=16,141 do
  local x=43-math.floor((y-7)*25/134+.5)
  for u=-5,4 do
    local v=y-18-math.floor((u+3)*.19)
    local ivory=v%38<19
    local paint=(ivory and bone or green)[u+6]
    local tick=v%19
    local length=({[4]=2,[9]=5,[14]=3})[tick]
    if length and u>=-2 and u<length-2 then
      paint=ivory and "pants_d" or "outline"
    elseif tick==10 and u>=-2 and u<=2 then
      paint=ivory and "spark" or "jade_l"
    elseif u==2 and v%19>12 then
      paint=ivory and "wax" or "jade_m"
    elseif v<=0 then
      paint=u<0 and "leather_d" or "linen_d"
    end
    c:px(x+u,y,paint)
  end
end

-- Turned brass collar and ball with a blue-green bounce on the left.
local key={s="pants_d",d="leather_d",b="brass_d",g="brass",h="honey",
           l="brass_l",w="spark",a="jade_l",j="jade_d"}
local cap={
  "......ghll....",
  "....bghllww...",
  "...bggghlwwl..",
  "...bagghhlll..",
  "..sjaagghhlhg.",
  "..sjaagggghgb.",
  "...jjabbbgggb.",
  "...sjjbbbbgb..",
  "....ssdddbb...",
  "......sddd....",
  ".....dbgld....",
  ".....dbgld....",
  "....dbgglgb...",
  "..bbbgghllg...",
  ".sgggbbggglww.",
  "sbbbbbgggghhl.",
  ".ssdddddbbbg..",
  "......ssssdd..",
}
for row,str in ipairs(cap) do
  for i=1,#str do
    local col=key[str:sub(i,i)]
    if col then c:px(35+i,1+row,col) end
  end
end

-- Short reflections broken apart by ripples. The ring overlaps y141.
local function glint(y,left,right,colour)
  c:line(left,y,right,y,colour)
end
glint(142,12,22,"wash")
glint(143,15,20,"linen")
glint(144,13,22,"jade")
glint(145,13,19,"jade_m")
glint(145,20,24,"honey")
glint(146,15,21,"lagoon")
glint(148,15,24,"jade")
glint(149,17,21,"jade_m")
glint(149,22,25,"linen")
glint(150,16,22,"lagoon")
glint(153,17,24,"lagoon")
glint(154,21,24,"brass_l")
glint(157,19,21,"wash")
return s
