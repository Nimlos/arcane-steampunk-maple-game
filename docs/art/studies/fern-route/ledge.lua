-- Fern Pools H3, 144 x 42. A mossy canopy shelf in side elevation.
-- The full length of row 4 meets the soles. Only grass tips rise above.
local p={table.unpack((require("palette")))}
local function ramp(name,colours)
  for i,rgb in ipairs(colours) do p[#p+1]={name..i,"#"..rgb} end
  return function(i) return name..math.max(1,math.min(#colours,math.floor(i))) end
end
local wood=ramp("wood",{"17152e","271d3c","392943","52384b","755052","996043",
                        "c68447","f6b95e","ffdf84"})
local moss=ramp("moss",{"102739","124232","386021","6b8d16","a4bd13","dce524",
                        "fff43b","ffff9d"})
local sap=ramp("sap",{"44216a","74469e","ac6fd3","edc1ff"})
local s=px.sprite{w=144,h=42,palette=p}
local c=s:layer("terrain")
local sin,floor=math.sin,math.floor
local function grain(x,y)
  return ((x*71+y*29+x*y*23+x*x*7)%101)/101
end

-- Bark ridges follow the taper and part around the eye of a snapped twig.
local edge={{0,8},{4,11},{17,14},{27,18},{44,20},{52,23},{59,23},
            {69,22},{78,25},{87,25},{94,22},{110,20},{122,16},{135,14},{143,9}}
for i=2,#edge do
  local a,b=edge[i-1],edge[i]
  for x=a[1],b[1] do
    local depth=a[2]+(x-a[1])*(b[2]-a[2])/(b[1]-a[1])
    local bottom=floor(depth+grain(x//3,3))
    for y=7,bottom do
      local t=(y-7)/(depth-6)
      local curl=math.exp(-((x-81)^2)/120)
      local ring=y-.63*(depth-13)*t+.65*sin(x*.14+t*7)-3*curl*(2*t-1)
      local split=sin(1.63*ring)+.43*sin(2.56*ring+.15*x)
      local chip=grain(x//3,y)+.52*grain(x,y)
      local lit=5.1-3.8*t+1.25*split+1.6*(chip-.76)
      if split>.62 and chip>.84 then lit=lit+1.5 end
      c:px(x,y,wood(y==bottom and 1 or lit+.5))
    end
  end
end
c:grid(70,11,{
  ".....aaabbbeeeeeb....",
  "....abdefggggffedba..",
  "..abefghhfeecccccbaa.",
  "abefghfdbbaaaabbbdcb.",
  "efghfeccabdeefedabcd.",
  "gffeddbaefedccedbadef",
  "ddcdcbabedbaabdcbaabc",
  "ababcbaaccbbbdcbaa...",
  "...abcdbbaaaabcba....",
  "....abcdddddccbaa....",
  "......aabbbbaa......."
},{a=wood(1),b=wood(2),c=wood(3),d=wood(4),e=wood(5),f=wood(6),g=wood(7),h=wood(8)})

-- The eye holds a violet bead like the ones in the shelter arch.
c:grid(78,15,{"..2221.",".342221","2411121","221121.","12221.."},
  {["1"]=sap(1),["2"]=sap(2),["3"]=sap(3),["4"]=sap(4)})

-- Warm facets catch the light under openings in the grass.
for _,line in ipairs({
  {{1,9},{9,11},{19,12},{26,14}},{{13,12},{25,15},{34,16}},
  {{37,14},{45,14},{53,16},{61,16},{69,14}},{{49,18},{56,20},{66,19}},
  {{90,16},{99,14},{111,14},{123,11}},{{104,17},{111,16},{119,13}},
  {{124,14},{135,12},{141,9}}
}) do
  for i=2,#line do
    local a,b=line[i-1],line[i]
    c:line(a[1],a[2],b[1],b[2],wood(5+i%2))
    c:line(a[1],a[2],(a[1]+b[1])//2,(a[2]+b[2])//2,wood(7+i%2))
  end
end

-- Staggered pendants of feather moss, with light on the left leaflets.
local function trail(x,tip,k)
  local function stem(y) return x+floor(.5+.76*sin(y*.35+x)) end
  for y=8,tip do
    local u=stem(y)
    c:line(u,y,stem(y+1),y+1,moss(k-3))
    if (y+x)%3~=0 then c:px(u-1,y,moss(k-1)) end
    if y+3<tip and (y+x)%3==0 then
      local side=(y+x)%6==0 and 1 or -1
      local v=u+2*side
      c:line(u,y,v,y+2,moss(k-2))
      c:line(v,y+2,v,y+3,moss(k-3))
      c:line(u+side,y+1,u+side,y+2,moss(k))
      c:px(u+side,y+1,moss(k+(side<0 and 2 or 0)))
    end
  end
  c:px(stem(tip),tip,moss(k))
end
for _,v in ipairs({
  {8,16,5},{21,20,4},{28,32,4},{33,24,3},{25,39,6},{37,21,5},
  {51,17,4},{65,23,4},{69,28,5},{96,20,4},{108,27,4},{114,25,3},
  {118,19,5},{111,33,5},{133,19,4}
}) do trail(table.unpack(v)) end

-- Irregular cushions spill over a continuous sunlit rim.
for x=0,143 do
  local tuft=sin(.29*x)+.65*sin(.88*x)+grain(x//3,7)
  local fall=floor(8.7+tuft+1.9*grain(x,4))
  for y=5,fall do
    local chip=grain(x,y)+grain(x//2,y//2)
    local k=6.9-1.08*(y-5)+2.4*(chip-1)+.6*tuft
    c:px(x,y,moss(y==fall and 1 or k))
  end
  c:px(x,4,moss(7+grain(x//4,9)+grain(x,10)))
end
for _,x in ipairs({5,12,16,27,32,39,43,59,63,74,89,93,105,109,115,128,137}) do
  local y=floor(3*grain(x,8))
  local left=1+x%3
  c:line(x+1,3,x+3,1+x%2,moss(5))
  c:line(x,3,x-left,y,moss(6))
  c:line(x,3,x+(x%2),x%3,moss(7))
  c:px(x-left,y,moss(8))
  c:px(x+3,1+x%2,moss(7))
end
return s
