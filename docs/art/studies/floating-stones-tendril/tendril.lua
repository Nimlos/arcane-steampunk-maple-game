-- Wind-exposed root fan beneath Floating Stones, side view 126 x 86.
local p={table.unpack((require("palette")))}
for _,ink in ipairs({
  {"deep","#303e4d"},{"shade","#45505a"},{"umber","#685450"},
  {"grain","#91694d"},{"edge","#cc955b"},{"peat","#324d45"},
  {"fern","#547036"},{"moss","#8caa3c"},{"lime","#c8db56"}
}) do p[#p+1]=ink end
local s=px.sprite{w=126,h=86,palette=p}
local c=s:cel("roots",1)
local function round(x) return math.floor(x+.5) end
-- Radius at each crook. Colour passes follow the grain across the joints.
local function stem(a)
  for k,col in ipairs({"deep","shade","umber","grain"}) do
    for i=4,#a,3 do
      local x,y,r=a[i-3],a[i-2],a[i-1]
      local dx,dy,dr=a[i]-x,a[i+1]-y,a[i+2]-r
      local n=math.max(math.abs(dx),math.abs(dy))
      for j=0,n do
        local t=j/n
        local w=round(r+t*dr)
        if w>=k-1 then
          local d=round(w*({0,0,.29,.45})[k])
          c:circle(round(x+t*dx)-d,round(y+t*dy)-d,w-k+1,col,true)
        end
      end
    end
  end
end
-- Rear fan and the small hook behind the central twist.
stem{54,6,5,39,12,4,30,20,3,17,23,1,13,31,1,6,35,0,3,40,0}
stem{27,20,2,20,31,1,21,36,0,17,44,0}
stem{48,11,4,48,21,2,41,26,1,39,35,0,35,39,0}
stem{75,7,5,85,19,3,85,29,2,78,38,1,65,41,0}
stem{84,27,1,90,35,0,89,41,0}
stem{80,6,6,91,15,4,96,26,3,106,30,2,111,38,1,120,42,0,123,48,0}
stem{97,26,2,99,36,1,104,42,0,105,47,0}
stem{106,30,1,116,31,0,120,35,0}
stem{110,37,1,109,42,0,114,49,0}
-- Long, bare forks in the wind.
stem{65,40,3,51,48,2,37,50,2,31,58,1,26,61,0,22,68,0}
stem{40,49,1,35,59,1,35,67,0,31,72,0,32,78,0}
stem{35,61,0,39,68,0,39,71,0}
stem{57,48,2,47,58,1,42,61,0,41,65,0}
stem{71,34,2,68,48,1,61,55,0,60,61,0}
stem{68,47,1,70,53,0,68,57,0}
stem{56,4,9,65,12,8,74,22,6,72,33,5,65,41,4,56,47,3,51,58,2,53,65,1,51,73,1,55,79,0,55,84,0}
stem{52,59,1,59,66,0,62,74,0}
stem{53,65,1,46,71,0,44,77,0}
stem{67,6,6,47,10,5,36,17,4,34,27,3,27,34,2,19,38,1,12,48,0}
stem{29,33,2,26,42,1,27,47,0,24,51,0}
stem{35,22,2,37,33,1,44,40,0,45,45,0}
for _,a in ipairs({
  {{16,25},{19,22},{27,20}},{{34,24},{35,18},{41,13}},
  {{27,34},{32,29}},{{54,10},{61,12},{69,21}},
  {{68,12},{74,17}},{{73,26},{70,34},{64,40}},
  {{49,47},{38,49},{35,52}},{{62,43},{55,47},{51,55}},
  {{93,18},{96,24},{101,28}},{{106,29},{110,34}}
}) do c:path(a,"edge") end
-- Moss follows the broken lip of the stone.
for _,a in ipairs({{34,10,3},{40,8,4},{44,10,3},{47,13,2},{51,6,4},
  {58,5,4},{64,4,3},{71,6,4},{75,9,3},{80,6,5},{85,7,3},{89,10,2}}) do
  local x,y,r=table.unpack(a)
  c:circle(x,y+1,r,"peat",true)
  c:circle(x-1,y,r-1,"fern",true)
  c:circle(x-2,y-1,r-2,"moss",true)
  c:line(x-r,y-1,x-2,y-r+1,"lime")
end
return s
