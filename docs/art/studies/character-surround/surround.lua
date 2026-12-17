-- Caelbridge window and fluted equipment rails, in screen coordinates.
local s = px.sprite{w=326,h=270,palette={
  {"ink","#110e24"},{"well","#19142f"},{"lip","#2d2142"},
  {"violet","#453156"},{"silk","#644268"},{"umber","#492e40"},
  {"bronze","#935744"},{"brass","#d89845"},{"light","#ffda87"},
}}
local c = s:cel("surround",1)
local function pair(x,y,k)
  c:px(x-10,y-38,k)
  c:px(335-x,y-38,k)
end
local function run(x,last,y,k)
  for i=x,last do pair(i,y,k) end
end

-- Recessed silk spandrels above and below the window.
for y=38,307 do
  if y<54 or y>285 then
    local h=y<54 and y-38 or 307-y
    run(10,172,y,h<2 and "lip" or h<6 and "violet" or "lip")
    for x=53,115 do
      local a=(x+2*h)%32
      local b=(x-2*h)%32
      if a==0 or b==0 then pair(x,y,"violet") end
      if a==b and a==0 then pair(x,y,"silk") end
    end
  end
end
for i,k in ipairs({"ink","bronze","brass","umber","ink"}) do
  run(61,172,48+i,k)
  run(61,172,291-i,k)
end
run(84,101,51,"light")
run(90,99,288,"light")

-- Turn the trim around the clipped ends of the columns.
local rim={"ink","bronze","umber","ink","lip"}
for y=40,300 do
  local h=math.min(y-40,300-y)
  local cut=math.max(0,7-h)
  local l,r=12+cut,65-cut
  for x=l,r do
    local d=math.min(x-l,r-x,h)
    local k=rim[d+1] or "well"
    if d==1 and (h<8 or x==13) then k="brass" end
    if d==4 and h<8 then k="violet" end
    pair(x,y,k)
  end
  if h>=9 then
    pair(62,y,"violet")
    pair(15,y,"lip")
  end
end
for _,y in ipairs({52,95,138,181,224,267}) do
  for i=-2,2 do
    pair(64,y+i, i==-2 and "light" or "brass")
    if math.abs(i)<2 then pair(63,y+i,"bronze") end
  end
end

-- A small folding fan at each corner. Each vane has a lit leading edge.
local fan={
  "..........ggggg..........",
  "......gggbbggebbggg......",
  "...gggbbbe.gbe.ebbbggg...",
  ".ggbbbe.bbe.b.ebb.ebbbgg.",
  "...ebbbee.bebe.beeebbe...",
  "......ebbe.bbb.ebbe......",
  ".........ebbgbbe.........",
  "...........ege...........",
  "............b............",
}
local metal={g="light",b="brass",e="bronze"}
for i,row in ipairs(fan) do
  for j=1,#row do
    local k=metal[row:sub(j,j)]
    if k then
      pair(67+j,291+i,k)
      pair(67+j,50-i,k=="light" and "brass" or "bronze")
    end
  end
end
for x=23,77 do
  local y=302+math.floor((x-23)/18)
  pair(x,y,"umber")
  pair(x,y+1,"bronze")
end
return s
