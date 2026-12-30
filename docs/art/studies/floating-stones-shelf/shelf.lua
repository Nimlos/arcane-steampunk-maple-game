-- Floating Stones, a side-on one-way grass shelf at 128 x 38.
local p={table.unpack((require("palette")))}
for i,h in ipairs({"#213e4b","#225552","#2c7150","#518c39","#84b638",
  "#aacf37","#cfe84d","#edf777","#fff6aa"}) do p[#p+1]={"t"..i,h} end
local s=px.sprite{w=128,h=38,palette=p}
local c=s:cel("Shelf",1)
local function points(...)
  local xy,a={...},{}
  for i=1,#xy,2 do a[#a+1]={xy[i],xy[i+1]} end
  return a
end
local function face(col,...) c:poly(points(...),col) end
local function vein(col,...) c:path(points(...),col) end

-- Tilted plates meet at a split keel.
face("pants_d",2,3,125,3,121,10,109,14,103,19,97,17,85,23,80,23,
  76,29,71,26,64,35,57,28,49,26,42,21,32,19,26,21,21,16,12,15)
face("iron_d",5,6,47,5,56,22,44,19,26,18,14,14)
face("pants_l",10,6,19,7,24,14,15,12)
face("iron",12,7,17,7,20,11)
face("pants",24,9,37,6,43,17,32,16,28,19)
face("pants_l",28,9,34,8,37,14,31,15)
face("pants",39,6,68,6,55,18,56,24,47,21)
face("pants_l",42,7,53,8,54,13,51,12,53,20,48,17)
face("iron",43,7,49,7,49,13)
face("iron_d",57,23,66,8,112,6,98,15,80,20,65,33)
face("pants",59,20,68,8,90,7,85,13,74,16,66,22)
face("pants_l",63,18,70,9,86,8,78,13)
face("iron",69,15,74,9,83,9)
face("linen_d",73,13,76,9,81,9)
vein("linen",75,11,79,9)
vein("pants_d",57,25,66,23,76,17,86,15,93,9)
face("pants_l",61,27,73,21,65,32)
vein("iron",64,30,67,25,70,24)
face("pants",73,24,87,16,93,16,81,21,76,27)
face("pants_l",87,16,95,7,106,7,99,13)
face("iron",91,14,98,8,102,8)
face("pants",101,16,110,6,121,6,117,10,108,13,104,17)
vein("iron",107,13,112,9,117,8)
c:outline("outline")

-- Root forks grow through the joints.
vein("pants_d",41,16,34,23,33,28,28,33,28,36)
vein("pants_d",39,16,33,22,32,27,28,31)
vein("leather_l",39,17,35,20,33,24)
vein("iron_d",33,26,37,29,37,33,39,35)
vein("pants_d",34,22,28,24,24,28,21,28)
vein("pants_d",97,15,99,20,106,24,107,28,110,30)
vein("leather_l",98,17,100,20,105,23)
vein("iron_d",100,21,99,26,101,28)

-- Keep all of row zero sunlit. Blades trail down over the lip.
for x=0,127 do
  local h=math.floor(7+1.6*math.sin(x*.31)+math.sin(x*.73))
  if x<4 or x>122 then h=5 end
  c:line(x,0,x,h,"t1")
  c:line(x,0,x,h-1,"t2")
  c:line(x,0,x,h-3,"t4")
  c:line(x,0,x,2,"t6")
  c:px(x,0,"t8")
end
for _,x in ipairs({7,26,44,62,92,118}) do
  face("t2",x-3,5,x+4,4,x+2,9,x-3,13,x-2,9,x-5,10)
  vein("t3",x+2,6,x-1,8,x-3,12)
  vein("t4",x+1,5,x-3,7,x-4,9)
end
for x=4,127,3 do
  local k=(x*x+23*x)%17
  local y=1+k%3
  c:line(x,y,x-3,y+3+k%2,"t3")
  c:line(x,y-1,x-3,y+1,"t5")
  c:line(x-1,y,x-3,y+2,"t"..(5+k%3))
  c:line(x,0,x-3,1,"t"..(7+k%3))
end
return s
