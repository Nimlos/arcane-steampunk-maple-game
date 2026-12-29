-- Fern Pools bank boulder, 59 x 44. Sunlit moss over violet slate.
local p={table.unpack((require("palette")))}
for _,pair in ipairs({
  {"crevice","#191a34"},{"wet","#282743"},{"pool","#363456"},
  {"slate","#494464"},{"rim","#625c78"},{"face","#86748a"},
  {"chip","#c39c90"},{"gleam","#f4d296"},{"blue","#485681"},
  {"root","#263127"},{"tuft","#454f21"},{"leaf","#707e1a"},
  {"bud","#a4b71a"},{"lime","#d5de22"},{"sun","#f9f050"},
  {"glint","#fffba0"}
}) do p[#p+1]=pair end
local s=px.sprite{w=59,h=44,frames=1,palette=p}
local c=s:cel("Slate",1)

-- The grotto boulder's folded shoulder, split along a slanting seam.
c:poly({{1,37},{3,25},{8,16},{18,7},{28,4},{40,6},{51,14},
        {56,25},{57,37},{52,42},{11,42},{4,41}},"wet")
c:poly({{2,36},{4,24},{14,11},{27,5},{39,7},{48,14},{43,30},
        {32,40},{16,41},{7,39}},"slate")
c:poly({{3,30},{5,21},{17,9},{30,5},{39,9},{30,15},{18,20},
        {11,28}},"face")
c:poly({{4,34},{10,25},{15,23},{25,13},{34,12},{26,20},
        {23,28},{17,33},{9,35}},"rim")
c:poly({{10,37},{16,28},{22,26},{19,30},{18,35}},"slate")
c:poly({{18,39},{23,32},{23,28},{33,24},{38,17},{44,17},
        {36,31},{33,32},{30,38}},"pool")
c:poly({{36,28},{43,16},{48,14},{53,19},{56,29},{51,35},
        {43,37},{48,29}},"pool")
c:poly({{3,38},{15,35},{12,39},{23,40},{32,36},{28,41},
        {11,42},{6,41}},"pool")
c:path({{5,23},{11,16},{18,12}},"chip")
c:path({{4,28},{7,22},{10,19}},"gleam")
c:path({{11,28},{17,22},{23,20},{26,17}},"face")
c:path({{14,40},{18,35},{22,33},{25,26},{31,21},{33,15}},"wet")
c:path({{23,30},{23,26},{28,22}},"rim")
c:path({{30,35},{36,29},{41,27},{47,20}},"wet")
c:path({{41,27},{45,27},{49,30},{50,33}},"wet")
c:path({{37,26},{40,23},{43,22}},"slate")
for _,chip in ipairs({
  {7,26,2,"chip"},{10,22,3,"chip"},{12,21,2,"gleam"},
  {15,27,3,"face"},{16,26,3,"chip"},{19,24,1,"chip"},
  {7,34,2,"rim"},{19,36,3,"rim"},{25,33,1,"slate"},
  {28,28,2,"slate"},{30,27,3,"rim"},{32,26,2,"rim"},
  {44,31,2,"slate"},{46,30,1,"rim"},{50,37,3,"pool"},
  {8,40,4,"blue"},{15,41,2,"blue"},{34,39,3,"blue"},
  {37,38,2,"pool"},{45,41,5,"pool"}
}) do c:fill(chip[1],chip[2],chip[3],1,chip[4]) end

-- Broken curtains trail away from the crown. Each tip catches light
-- on the west side while its root casts a short shadow on the slate.
local greens={"root","tuft","leaf","bud","lime","sun","glint"}
for _,v in ipairs({{11,13,6,5},{15,12,10,5},{19,10,6,5},{26,8,7,5},
                   {34,10,9,4},{37,12,12,4},{40,12,5,4},{48,16,6,3},
                   {51,17,10,3},{53,19,4,3}}) do
  local x,y,h,k=table.unpack(v)
  c:fill(x+1,y+1,2,h,"wet")
  c:fill(x-1,y,3,h-2,"root")
  c:fill(x,y,1,h,greens[k-2])
  for a=1,h-2,3 do
    c:line(x-1,y+a,x,y+a+1,greens[k])
    c:px(x+1,y+a-1,greens[k-1])
  end
end
local function moss(x,y,r,k)
  local function tone(i) return greens[math.min(7,math.max(1,k+i))] end
  c:ellipse(x,y+1,r,r-1,"root",true)
  c:ellipse(x,y,r,r-1,tone(-2),true)
  c:ellipse(x-1,y-1,r-1,r-2,tone(-1),true)
  c:line(x-r,y-1,x-1,y-r+1,tone(1))
  c:fill(x-1,y-r+1,r-1,1,tone(0))
  c:px(x-1,y-r,tone(2))
  c:px(x-1,y,tone(0))
  c:px(x+1,y+1,tone(-1))
  if r>=3 then
    c:line(x+1,y+2,x+1,y+r+1,"root")
    c:fill(x,y+1,1,r,tone(-2))
    c:px(x,y+2,tone(-1))
  end
end
for _,v in ipairs({
  {53,19,2,3},{50,16,3,3},{47,12,4,4},{42,9,4,4},
  {39,6,3,5},{35,5,4,5},{30,5,4,6},{26,4,3,6},
  {22,6,4,6},{18,7,3,6},{14,10,4,5},{10,14,3,5},
  {8,16,2,5},{13,15,2,4},{16,13,3,4},{20,10,3,5},
  {24,9,2,5},{28,8,3,5},{32,10,3,4},{36,11,3,4},
  {39,14,2,3},{43,11,2,3},{49,17,2,3},{51,19,2,3},
  {5,32,2,4},{9,31,3,4},{12,33,2,3},{43,28,2,3}
}) do moss(table.unpack(v)) end
c:outline("outline")
return s
