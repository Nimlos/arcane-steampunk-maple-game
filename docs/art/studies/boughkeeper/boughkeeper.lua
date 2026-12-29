-- Boughkeeper, 96x80 right-facing N08 mist patrol. Branch top at y8.
-- Lamp brass and dark lacquer, violet glass ballast, basket of tied sprigs.
local colors=require("palette")
for _,pair in ipairs({
 {"plum","#392135"},{"copper","#a05232"},{"amber","#df873b"},{"gold","#ffc957"},{"sun","#fff6bb"},
 {"pine","#143d49"},{"jade","#1f7776"},{"mint","#53b789"},{"bud","#bbdf67"},
 {"mana","#38165f"},{"wave","#7531a6"},{"spark","#d799ff"}
}) do colors[#colors+1]=pair end
local s=px.sprite{w=96,h=80,palette=colors}
local c=s:layer("Boughkeeper")
local function p(col,...)
 local v,pts={...},{}
 for i=1,#v,2 do pts[#pts+1]={v[i],v[i+1]} end
 c:poly(pts,col)
end
local function r(col,x,y,w,h)c:fill(x,y,w,h,col)end
local function l(col,x,y,X,Y)c:line(x,y,X,Y,col)end
local function e(col,x,y,w,h)c:ellipse(x,y,w,h,col,true)end
local ink="outline"
local function pivot(x,y)
 e(ink,x,y,5,5)
 e("copper",x,y,4,4)
 e("gold",x-1,y-1,3,3)
 e("plum",x,y,2,2)
 r("amber",x-1,y-1,2,2)
 r("sun",x-2,y-3,2,1)
end
-- Opposed hooks, long elbow links and telescoping sleeves.
for _,side in ipairs({-1,1}) do
 local function x(a)return 44+side*a end
 local function shape(col,...)
  local v={...}
  for i=1,#v,2 do v[i]=x(v[i]) end
  p(col,table.unpack(v))
 end
 shape("plum",34,22,29,25,26,10,23,7,19,7,15,12,16,6,20,3,26,3,30,6)
 shape("copper",32,20,29,19,26,7,22,5,17,8,21,3,26,3,30,7)
 shape("gold",31,14,28,12,26,6,22,5,17,8,21,3,26,3,29,6)
 l("sun",x(21),3,x(25),3)
 l("sun",x(17),7,x(20),4)
 shape(ink,28,14,33,13,35,20,27,22)
 shape("jade",28,15,32,14,33,19,29,20)
 l("mint",x(28),15,x(29),19)
 shape("plum",32,27,12,42,9,35,28,20)
 shape("copper",31,25,12,40,9,35,29,21)
 shape("amber",28,24,13,37,11,34,27,21)
 l("gold",x(27),22,x(12),34)
 shape(ink,21,28,25,34,13,43,7,34,19,26)
 shape("pine",19,27,24,33,14,40,9,34)
 l("jade",x(19),28,x(11),34)
 l("gold",x(19),27,x(23),33)
 pivot(x(31),23)
end
-- Lacquer chassis and trailing glass counterweight.
p("plum",10,33,24,33,34,38,61,34,65,48,25,50,12,39)
r("amber",10,33,14,2)
r(ink,9,33,10,6)
r("gold",10,34,8,3)
e(ink,14,45,10,11)
e("jade",14,45,9,10)
e("rune_l",13,44,8,9)
e("pine",14,45,8,9)
e("mana",14,46,8,8)
p("jade",7,42,10,37,17,36,21,40,22,43,17,45,11,44)
p("wave",6,42,11,43,17,44,22,42,16,47,10,46)
l("spark",7,42,12,44)
l("rune_l",7,42,10,38)
r("sun",7,43,2,3)
l("spark",16,52,19,50)
r("plum",10,54,9,3)
r("amber",10,54,7,2)
r("gold",10,54,3,2)
e(ink,43,41,20,12)
e("pine",43,41,19,11)
e("jade",43,37,17,7)
p("mint",30,33,36,30,49,30,54,33,38,32)
r("gold",39,30,10,2)
for i=0,2 do l("pine",40+i*3,35,38+i*3,40)end
pivot(31,39)
pivot(56,39)
-- Rounded survey hood with a bright eye, shears held slightly open.
p("plum",55,35,62,31,74,31,81,39,80,48,74,53,64,53,57,48)
e(ink,70,42,10,10)
e("pine",69,44,9,7)
e(ink,72,43,6,6)
e("rune",73,43,4,4)
e("rune_l",74,42,3,3)
r("sun",74,40,2,2)
p("copper",58,40,59,34,65,29,73,29,78,32,82,39,71,38)
p("amber",58,38,60,33,65,29,72,29,77,32,79,36)
p("gold",59,36,64,30,71,29,75,31,66,32)
l("sun",63,31,67,29)
l("gold",58,39,82,37)
r("plum",61,40,3,7)
r("amber",61,40,2,5)
p(ink,77,47,87,46,93,42,91,47,83,51,78,51)
p("iron_l",78,47,87,46,92,43,89,47,82,49)
p("iron",77,49,85,54,91,54,86,56,77,54)
l("linen_l",80,51,86,54)
e("plum",78,50,3,3)
e("gold",77,49,2,2)
-- Hanging wicker hopper with a strapped bundle of cuttings.
p("plum",26,58,27,64,32,71,38,73,54,73,61,70,65,61,64,58)
p("copper",28,60,31,68,37,71,55,71,61,67,63,60)
p("amber",29,61,32,68,39,70,49,70,53,61)
for y=63,69,3 do l("leather",31,y,60,y) end
for i=0,4 do
 local x=32+6*i
 l("plum",x,62,x+1,70)
 l(i<3 and "gold" or "amber",x+1,62,x+2,69)
end
p(ink,24,48,38,45,50,48,61,57,56,60,30,59)
p("pine",24,47,40,44,57,51,61,58,32,59)
p("mint",40,55,27,54,20,49,33,49)
p("bud",39,53,29,50,25,43,34,45)
p("jade",42,51,32,47,33,42,40,44)
p("mint",43,53,41,46,51,44,48,50)
l("bud",43,49,50,45)
l("leather_l",35,50,57,55)
l("brass_l",38,54,55,58)
p("plum",36,57,42,47,46,49,41,58)
p("linen_l",37,56,42,48,44,49,40,57)
for i=0,1 do
 local x=31+i*25
 l(ink,x-2,42,x-2,59)
 l("brass_d",x-1,43,x-1,59)
 l("gold",x,44,x,59)
 l(ink,x+1,44,x+1,59)
end
r(ink,25,58,41,5)
r("amber",26,59,39,3)
r("gold",26,59,35,1)
r("sun",28,59,10,1)
for _,x in ipairs({31,56}) do
 r("plum",x-2,57,5,7)
 r("gold",x-1,58,3,4)
 r("sun",x-1,58,2,1)
end
c:outline(ink)
return s
