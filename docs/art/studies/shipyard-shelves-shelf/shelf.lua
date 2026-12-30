-- Shipyard Shelves, 128 x 36 side elevation. Sun on a frost-split slate ledge.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"rift","#17283e"},{"deep","#233e56"},{"slate","#30536c"},
  {"blue","#466b88"},{"sky","#7092ab"},{"ice","#9fbed5"},
  {"frost","#c6e1f4"},{"snow","#effaff"},{"sun","#fff7da"},
  {"lichen","#787d37"},{"bud","#c1bc54"}
}) do p[#p+1]=v end
local s=px.sprite{w=128,h=36,palette=p}
local c=s:cel("terrain",1)
local function face(col,...)
  local t,a={}, {...}
  for i=1,#a,2 do t[#t+1]={a[i],a[i+1]} end
  c:poly(t,col)
end

-- Cleavage planes dip left. Dark gaps between the slabs open into the underside.
face("rift",1,3,126,3,124,11,119,15,113,15,107,23,99,23,95,20,
     88,21,80,30,73,30,71,26,65,26,58,34,48,34,44,31,43,27,
     35,28,30,24,23,24,22,18,16,19,12,16,6,16,2,11)
face("blue",2,4,19,4,12,10,6,13,3,10)
face("sky",2,6,10,6,4,10)
face("slate",8,15,20,6,24,6,16,17)
face("deep",18,16,26,5,39,6,31,21,24,22,24,16)
face("blue",21,13,27,6,37,5,31,14,24,17)
face("sky",24,12,28,7,33,7,28,9)
face("slate",31,22,40,5,47,5,41,17,36,26)
face("blue",34,19,39,8,45,6,40,14)
face("deep",39,25,48,5,68,5,55,26,48,32,45,29,46,22)
face("slate",43,20,51,6,65,6,58,13,54,23,48,28,51,18)
face("blue",44,18,51,7,60,7,54,14)
face("sky",47,15,52,7,56,7,52,12)
face("slate",52,32,63,14,68,6,77,5,68,18,63,20,63,24,57,32)
face("blue",61,20,69,6,74,6,67,16)
face("deep",65,24,78,6,97,5,83,24,79,28,74,28,72,23)
face("blue",70,19,80,6,94,5,88,13,78,17)
face("sky",74,16,80,7,88,7,83,11)
face("slate",77,25,80,18,89,13,83,21)
face("slate",88,19,98,5,108,5,99,14,95,18)
face("blue",93,14,99,6,106,5,101,11)
face("deep",97,18,110,5,124,5,116,14,111,14,106,21,100,21)
face("blue",101,15,111,6,120,5,112,12)
face("slate",102,19,111,13,106,19)
c:line(30,18,33,13,"blue")
c:line(54,24,57,18,"blue")
c:line(64,14,68,8,"rift")
c:line(88,10,92,6,"ice")

-- Sunlit broken flags share a single uninterrupted contact line.
c:fill(0,0,128,5,"slate")
for _,a in ipairs({{0,16,5},{17,30,4},{31,53,6},{54,64,5},
                   {65,85,4},{86,99,6},{100,119,5},{120,127,4}}) do
  local x,r,y=table.unpack(a)
  face("sky",x,1,r,1,r-2,y,x+1,y)
  face("ice",x,1,r-1,1,r-3,3,x+1,y-1)
  c:line(x,1,r-2,1,"frost")
  c:line(x+1,2,x+4,2,"linen_l")
end
c:fill(0,0,128,1,"sun")
for _,a in ipairs({{11,4,8},{57,5,6},{96,5,9}}) do
  local x,y,w=table.unpack(a)
  face("lichen",x,y,x+w,y-2,x+w-2,y+2,x+3,y+4,x+4,y+1)
  c:line(x+2,y,x+5,y-1,"bud")
end
for _,a in ipairs({{0,11},{34,51},{74,83},{106,126}}) do
  local x,r=table.unpack(a)
  face("frost",x,1,r,1,r-3,4,x+4,5)
  face("snow",x,0,r,0,r-4,2,x+3,3)
end
c:outline("outline")
return s
