-- Broken serac in the inlet. Warm powder above a blue fracture.
local p={table.unpack((require("palette")))}
for _,entry in ipairs({
  {"snow","#fffdf2"},{"sky","#e2f6ff"},{"rim","#bcf3ff"},{"ice","#8ce3fb"},{"blue","#55c5ed"},
  {"face","#399adc"},{"deep","#3174ba"},{"wash","#88efff66"},{"glaze","#c2fbff3a"},{"pool","#246fa98a"}
}) do p[#p+1]=entry end
local s=px.sprite{w=64,h=25,palette=p}
local c=s:layer("Floe")
local function plane(col,...)
  local pts={}
  for i=1,select("#",...),2 do
    local x,y=select(i,...)
    pts[#pts+1]={x,y}
  end
  c:poly(pts,col)
end
plane("blue",4,15,10,10,22,9,29,4,40,1,50,8,56,10,59,15)
plane("ice",7,15,10,11,19,10,13,12,12,15)
plane("rim",14,15,21,9,27,8,20,12,18,15)
plane("face",21,15,26,10,29,8,27,14)
plane("ice",26,15,30,6,40,2,34,11,33,15)
plane("rim",28,13,31,5,36,4,32,8)
plane("face",36,15,39,4,42,3,44,11,42,15)
plane("deep",39,15,42,8,43,12,42,15)
plane("ice",43,15,46,6,49,9)
plane("face",47,15,50,9,56,13,56,15)
plane("rim",49,15,50,10,53,11,50,12)
plane("snow",4,14,9,10,17,9,23,7,28,4,35,3,39,0,43,1,50,7,56,9,59,14,
      54,11,48,10,45,7,40,3,33,6,26,9,19,10,15,12,11,11)
plane("sky",41,2,49,7,55,9,49,9,45,6)
plane("sky",18,10,26,7,34,5,29,7,25,9)
c:line(30,8,27,14,"sky")
c:line(41,4,43,8,"rim")
-- Broken horizontal bands carry the colour below the waterline.
local function bands(col,rows)
  for _,r in ipairs(rows) do c:line(r[2],r[1],r[3],r[1],col) end
end
bands("pool",{{16,6,57},{17,15,46},{18,34,54},{19,37,43}})
bands("wash",{{17,3,21},{17,27,33},{17,47,59},{18,12,31},{19,24,36},{19,47,52},{20,16,24},{20,28,42},{22,32,40}})
bands("glaze",{{19,8,21},{20,44,50},{21,20,35},{21,41,46},{23,24,36},{24,38,43}})
bands("rim",{{15,0,15},{15,18,36},{15,45,63},{16,15,20},{16,40,48},{18,4,9}})
bands("snow",{{15,3,11},{15,22,27},{15,51,59},{16,37,40},{17,60,61}})
return s
