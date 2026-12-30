-- Old Waterline. Blue woods on a narrow spine of pink granite.
local palette = {table.unpack((require("palette")))}
for _,p in ipairs({
  {"deep","#304e76"},{"wood","#345d80"},{"blue","#406e8c"},{"leaf","#548790"},
  {"sage","#89967e"},{"honey","#c19f64"},{"flame","#eaba71"},
  {"slate","#515e82"},{"rose","#947991"},{"lip","#d89788"},{"peach","#ffd199"},
  {"wake1","#2e527cd9"},{"wake2","#365984a9"},{"wake3","#31597b80"},
  {"wake4","#456e8f74"},{"wake5","#37628860"},{"wake6","#3e6e8f46"}
}) do palette[#palette+1]=p end
local s = px.sprite{w=94,h=36,palette=palette}
local c = s:cel("island",1)
c:poly({{7,24},{14,16},{25,14},{32,7},{50,6},{67,12},{81,22},{84,24}},"deep")
local crowns = {
  {"...bbh...",".bbbhhg..",".babblhh.","bbablblh.","aabbbblbl","aabbabbba",".aaabbaaa","..aaaaaa."},
  {"..bh...","..blg..",".bblhh.",".bablh.","baablbl","baabbbl","aaababa",".aaaaa."},
  {"....bhh...",".bbblhgh..","bbabblhh.h","baabbblblg","aabbbabblb",".aabaabab.","..aaaaaa.."}
}
local shade = {a="deep",b="wood",l="blue",h="blue",g="leaf"}
local mist = {a="wood",b="blue",l="blue",h="leaf",g="sage"}
local rim = {a="deep",b="wood",l="leaf",h="sage",g="honey"}
local sun = {a="wood",b="blue",l="sage",h="honey",g="flame"}
-- Build the skyline in small overlapping stands, then draw the shaded bank.
for _,p in ipairs({
  {10,13,2,shade},{14,10,1,mist},{20,12,3,shade},{25,7,2,mist},
  {28,3,3,mist},{35,4,1,rim},{40,6,2,shade},{42,3,1,mist},
  {46,1,1,rim},{52,3,2,mist},{54,2,1,sun},{60,7,1,mist},{64,6,2,rim},
  {68,9,1,sun},{74,15,3,rim},{78,17,2,sun},
  {9,17,2,shade},{15,15,3,shade},{24,13,1,mist},{30,9,1,shade},
  {35,11,2,shade},{39,8,3,mist},{46,9,1,shade},{52,8,2,rim},
  {57,10,3,rim},{63,13,2,shade},{67,13,2,sun},{71,17,1,shade},
  {21,17,2,shade},{30,15,2,mist},{35,14,1,shade},{43,14,2,mist},
  {49,14,1,shade},{59,16,2,rim},{65,17,1,shade}
}) do
  c:grid(p[1],p[2],crowns[p[3]],p[4])
end

local function band(y,color,spans)
  for i=1,#spans,2 do c:line(spans[i],y,spans[i+1],y,color) end
end
band(24,"deep",{2,86})
band(23,"wood",{5,9,19,25,73,83})
for _,p in ipairs({{10,22},{22,21},{30,22},{36,20},{41,21},{47,20},{57,22},{70,22},{79,22}}) do
  local x,y=table.unpack(p)
  c:poly({{x-4,24},{x,y},{x+4,y},{x+9,24}},"slate")
  c:line(x,y,x-2,23,"wood")
  c:poly({{x+2,y},{x+4,y},{x+9,24},{x+6,24}},x<36 and "blue" or "rose")
  if x>40 then
    c:line(x+4,y,x+8,23,"lip")
    band(y,"peach",{x+3,x+4})
  end
end
band(24,"lip",{54,58,66,72,81,90})
band(25,"slate",{1,88})
band(25,"peach",{46,50,62,69,74,85,87,92})
for i,spans in ipairs({
  {7,33,36,49,53,69,71,81},{11,20,24,46,48,57,64,76},
  {8,26,32,49,58,73,75,81},{14,21,24,39,43,60,67,73},
  {10,17,28,47,51,55,61,68},{19,30,34,41,57,64}
}) do band(25+i,"wake"..i,spans) end
return s
