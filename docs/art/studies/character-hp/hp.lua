-- Character 03. Study swatches from the approved hp() drawing.
local s = px.sprite{w=60, h=60, palette={
  {"ink","#190f24"}, {"shade","#492037"}, {"bronze","#874425"},
  {"gold","#d58a32"}, {"light","#ffcd69"}, {"glint","#fff1bd"},
  {"deep","#130f27"}, {"glass","#241b3d"}, {"base","#56436b"},
  {"edge","#490d2a"}, {"wine","#81042a"}, {"ruby","#b0052b"},
  {"red","#e4102d"}, {"fire","#ff4a35"}, {"jewel","#aa0726"},
  {"facet","#ff4048"}, {"shine","#ffeee6aa"}, {"flash","#fff3de"},
  {"reflection","#ffb0acaa"}, {"low","#ffcbb688"}, {"rim","#ff9282"},
  {"coral","#ff795f"}, {"rose","#ff3944"}, {"lip","#da1638"},
  {"foam","#ffae9377"}, {"spark","#fff1bdcc"}, {"air","#81042a55"}
}}
local function part(n,name)
  local c = s:cel(name,n)
  s:tag(name,n,n)
  return c
end
local back = part(1,"housing")
local liquid = part(2,"liquid")
local front = part(3,"trim")
local pointer = part(4,"pointer")
local surface = part(5,"surface")
local bubble = part(6,"bubble")
local key = {i="ink",s="shade",b="bronze",g="gold",l="light",w="glint",
             j="jewel",f="facet",a="air",o="foam",p="spark"}

back:grid(22,3,{
  "....iiiiiiii....",
  "...ilwwllggbi...",
  "..iglwwllggbbi..",
  ".ibglwwllggbbgi.",
  "iiiiiiiiiiiiiiii",
  "illlllllllggggbi",
  "igggggggggbbbbbi",
  "iiiiiiiiiiiiiiii",
},key)
back:fill(53,11,4,39,"ink")
back:fill(54,12,2,37,"bronze")
back:line(54,12,54,48,"gold")
for y=14,46,4 do back:line(55,y,57,y,"light") end

-- Sample pixel centres so the 36-pixel opening matches the fill mask exactly.
for y=8,51 do
  for x=8,51 do
    local u,v = x-29.5,y-29.5
    local r = u*u+v*v
    if r<18^2 then
      back:px(x,y,v < -10 and "deep" or v < 11 and "glass" or "base")
      local d = (u+4)^2+(v-10)^2
      local tone = r>17^2 and "edge" or d<5^2 and "fire" or
                   d<11^2 and "red" or d<18^2 and "ruby" or "wine"
      liquid:px(x,y,tone)
    elseif r<22^2 then
      local a = v*2+u
      local brass = a < -34 and "light" or a < -18 and "gold" or
                    a < -6 and "bronze" or a < 4 and "light" or
                    a < 21 and "gold" or a < 35 and "bronze" or "light"
      back:px(x,y,r>=21^2 and "ink" or r>=20^2 and brass or
              r>=19^2 and "shade" or "light")
    end
  end
end
front:path({{15,23},{17,20},{21,16},{25,14},{33,14}},"shine")
front:path({{19,21},{22,18},{24,17}},"flash")
front:line(20,21,24,17,"flash")
front:px(17,25,"glint")
front:path({{43,36},{41,40},{38,43},{36,44}},"reflection")
front:path({{15,37},{17,40},{21,43}},"low")

-- Chase matching leaves into both sides of the bezel.
for _,side in ipairs({-1,1}) do
  local function line(tone,...)
    local p = {...}
    local points = {}
    for i=1,#p,2 do
      points[#points+1] = {29.5+side*(p[i]+0.5),30+p[i+1]}
    end
    front:path(points,tone)
  end
  line("ink",3,-21,9,-25,14,-25,12,-21,7,-19)
  line("bronze",4,-21,10,-24,13,-24,11,-21,7,-20)
  line("gold",5,-21,10,-23,12,-23,10,-21,8,-21)
  line("light",6,-22,10,-24,12,-24)
  line("ink",4,20,14,15,23,6,23,14,20,17,23,16,18,22,10,24,5,23,4,20)
  line("gold",5,20,15,16,22,9,22,14,18,18,21,18,17,21,10,23,6,22)
  line("bronze",7,21,15,17,21,12,21,14,16,19,10,21)
  line("bronze",8,22,16,20,18,20)
  line("light",7,19,15,15,22,8)
  line("gold",8,20,16,16,21,11)
  line("light",10,22,17,20,21,17)
  local x = side==1 and 36 or 20
  front:grid(x,49,{"iiii","iwgi","igbi","iiii"},key)
end
front:grid(23,47,{
  "..iii....iii..",
  ".illi....iggi.",
  "ilgssgiigssgbi",
  "ilfwffsjjjjjgi",
  "igffffjjjjjjgi",
  ".igfffjjjjjgi.",
  "..igfffjjjgi..",
  "...ilffjjgi...",
  "....ilfjgi....",
  ".....ilgi.....",
  "......ii......",
},key)
pointer:grid(30,26,{
  ".......ii",
  ".....iili",
  "...iilwli",
  ".iillllgi",
  "illlggsgi",
  ".iigggggi",
  "...iigggi",
  ".....iigi",
  ".......ii",
},key)
for x=12,47 do
  local u = x-29.5
  local h = math.floor(2.08*math.sqrt(1-(u/18)^2))
  surface:line(x,30-h,x,30+h,math.abs(u)>13 and "lip" or
               (u < -1 and "coral" or "rose"))
  surface:px(x,30+h,"rim")
end
bubble:grid(29,29,{".po","oao",".o."},key)
return s
