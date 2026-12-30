-- Old Waterline, 100 x 45. Side view of waxy ivy spilling over the gravel lip.
local palette={table.unpack((require("palette")))}
local ramp={"outline"}
for _,v in ipairs({
  {"damp","#1c2928"},{"root","#303d23"},{"shade","#47591c"},
  {"leaf","#66791d"},{"lime","#909723"},{"tip","#c2c728"},{"gloss","#f5e950"}
}) do
  palette[#palette+1]=v
  ramp[#ramp+1]=v[1]
end
local s=px.sprite{w=100,h=45,palette=palette}
local c=s:cel("terrain",1)
local function stem(points)
  local back={}
  for i,p in ipairs(points) do back[i]={p[1]-1,p[2]+1} end
  c:path(back,"outline")
  c:path(points,"leaf")
end
stem{{5,11},{12,8},{25,7},{37,9},{44,8},{54,6},{66,10},{73,10},{82,6},{91,7}}
stem{{29,7},{31,11},{30,17},{26,24},{25,30},{27,35},{26,39}}
stem{{36,8},{40,14},{41,20},{39,24}}
stem{{67,9},{71,14},{72,19},{70,24},{66,28},{65,33}}
stem{{79,8},{83,10},{85,16},{89,19}}
stem{{21,7},{15,11},{12,18},{13,23}}

-- Folded, open and newly unfurled blades. Each grid starts on the petiole.
local blades={
  {"..3454..",".235654.","1233455.","1224344.","112243..",".11132..","..112...","..11....","..1....."},
  {"...4555.","..345654",".2343443","1233332.","122221..","1111....","1......."},
  {".34.55.","2334544","1235433",".12332.",".1122..","..11...","...1..."},
  {".454","2343","132.","11..","1..."}
}
local function leaf(x,y,shape,light)
  local rows=blades[math.abs(shape)]
  local dir=shape>0 and 1 or -1
  for i,row in ipairs(rows) do
    for j=1,#row do
      local v=tonumber(row:sub(j,j))
      if v then
        local k=v+light
        if dir<0 and i>1 and v>=4 then k=k-1 end
        c:px(x+(j-1-(#row-2))*dir,y+i-1,ramp[math.max(1,math.min(8,k))])
      end
    end
  end
end
local function spray(list)
  for _,v in ipairs(list) do leaf(table.unpack(v)) end
end
-- Cool undersides and the long, tapering tips.
spray{
  {26,38,4,0},{27,34,-4,1},{26,30,4,1},{25,28,-2,0},
  {26,23,1,1},{28,21,-4,1},{29,17,-1,0},{31,13,2,0},
  {39,23,-4,0},{41,18,3,0},{40,14,-1,0},{37,12,2,-1},
  {13,20,4,0},{12,16,-4,0},{14,12,2,-1},
  {65,32,-4,0},{66,28,4,1},{70,24,-2,1},{72,20,1,0},
  {71,17,-1,1},{70,13,2,0},{89,18,-4,0},{85,14,4,1},
  {8,9,2,0},{16,7,3,0},{22,8,1,0},{26,9,-2,-1},{33,10,1,0},
  {46,8,1,-1},{52,7,3,0},{56,8,-2,0},{64,9,2,-1},{68,10,1,0},
  {78,9,3,0},{83,9,-2,0},{91,7,1,0}
}
-- Sun grazes the upper lobes and catches a few leaves lower down.
spray{
  {31,18,2,2},{30,13,-3,1},{37,12,-2,1},{15,11,-4,1},
  {70,22,4,2},{73,15,-3,2},{68,13,2,1},{81,10,1,1},
  {9,7,4,1},{14,5,2,1},{14,6,-3,1},{20,4,1,2},{24,6,3,1},
  {30,7,1,2},{30,5,-2,1},{35,3,3,2},{41,6,-1,1},{42,6,2,2},
  {47,6,-4,1},{53,5,2,0},{57,5,3,1},{64,6,2,1},{64,6,-3,1},
  {71,7,1,1},{74,8,-2,2},{78,4,2,2},{83,3,3,1},{88,6,-3,2},
  {94,7,-4,1}
}
return s
