-- Storm Crowns. A break in the squall over the sea, 640 x 215.
local p={table.unpack((require("palette")))}
for k,v in ipairs({"303459","373d67","414972","4b557f","55608a","606c97",
 "6c79a2","7a88b0","8e9dc1","a2b2d2","756e8a","988797","bd9a8b",
 "e8ab65","ffc758","ffdf79","fff1a5","91a0ad","71859d"}) do
 p[#p+1]={"air"..k,"#"..v}
end
local s=px.sprite{w=640,h=215,palette=p}
local c=s:layer("squall")
local seed=144
local function r(n)
 seed=seed*48271%2147483647
 return seed%n
end
local function dab(a,b,y,k)
 a,b=math.max(0,a),math.min(639,b)
 if a<=b and y>=0 and y<215 then c:fill(a,y,b-a+1,1,"air"..k) end
end
for _,band in ipairs({{0,7},{155,11},{169,12},{175,13},{179,14},{182,15},
 {185,16},{188,17},{190,18},{194,19}}) do
 c:fill(0,band[1],640,215-band[1],"air"..band[2])
end
-- Light breaks between two banks. Slant the rain toward the headland.
for _,q in ipairs({{282,96,8},{314,34,9},{345,6,9},{451,40,6},{512,14,6},
 {550,66,8},{562,15,9},{582,5,9}}) do
 local x,w,k=table.unpack(q)
 for j=0,w-1 do
  local h=164+r(14)
  if j%5==0 then k=q[3]-r(2) end
  for y=102,h do
   local a=x+j-(y-102)*3//4
   dab(a,a,y,k)
  end
 end
end
-- Swept tufts, with the underside of each gust catching reflected light.
local function billow(x,y,w,h,k,tilt)
 local drift=r(7)
 for j=-h,h do
  local width=math.floor(w*math.sqrt(1-(j/h)^2))
  local a=x-math.floor(j*tilt)+math.floor(math.sin(j*.24+drift)*w*.09)
  dab(a-width,a+width,y+j,k)
 end
end
local function bank(x,y,w,h,k,t)
 billow(x,y,w,h,k,t)
 for i=1,16 do
  local dy=r(h)-h//2
  local dx=r(w*2)-w-math.floor(dy*t)
  billow(x+dx,y+dy,w//6+r(w//4),h//5+r(h//3),k,t)
 end
 for i=1,16 do
  local dy=r(h*2)-h
  local dx=r(w*2)-w-math.floor(dy*t)
  billow(x+dx,y+dy,2+r(w//6),1+r(3),k,t)
 end
end
for i=0,9 do
 local x=i*71
 bank(x,169+r(8),57,6,12,4)
 bank(x+30,164+r(7),53,10,11,3)
 bank(x,153+r(6),60,14,5,3)
end
for _,q in ipairs({
 {15,99,150,62,6},{120,116,82,32,8},{162,109,99,33,7},
 {310,112,112,42,6},{424,129,111,30,5},{605,122,107,34,4},
 {550,146,69,13,3},{392,148,74,14,4},{365,136,68,16,5},
 {494,121,50,13,6},{514,112,32,9,7},{630,88,103,23,5},
 {605,77,64,18,6},{510,84,66,22,5},{366,104,75,31,4},
 {52,52,124,69,4},{205,68,98,60,5},{258,113,83,16,6},
 {434,41,97,37,6},{599,20,115,41,7},{559,18,63,29,8},
 {535,18,33,19,9},{502,44,21,11,8},{650,19,38,19,6},
 {160,8,186,62,3},{363,12,81,39,4},{343,6,70,29,3},
 {258,3,111,46,2},{275,14,60,19,1},{25,7,92,42,2},
 {104,57,51,21,3},{188,84,49,16,4}
}) do bank(q[1],q[2],q[3],q[4],q[5],1.6) end
for i=1,86 do
 local x,y=r(640),177+r(12)
 dab(x,x+r(27),y,y>184 and 17 or (y>181 and 16 or 14))
end
-- Broken curtains in front of the low cloud deck.
for _,q in ipairs({{186,90,116,69,7},{235,22,121,62,8},{282,35,131,50,6},
 {431,47,135,47,5},{466,11,132,48,6},{565,64,146,34,4}}) do
 local x,w,y,h,k=table.unpack(q)
 for j=0,w-1 do
  local tip=r(h//3)+math.abs(j-w//2)*h//(2*w)
  local base=h-r(9)
  if j%5==1 then k=q[5]+r(2) end
  for i=tip,base do
   local a=x+j-i*4//5
   dab(a,a,y+i,i+tip//5>h-9 and 12 or (i>h-14 and 11 or k))
  end
 end
end
for _,q in ipairs({{188,118,55,14,7},{281,126,37,11,6},{457,124,39,12,6},
 {423,131,32,8,5},{600,142,38,10,4}}) do
 bank(q[1],q[2],q[3],q[4],q[5],1.7)
end
for i=1,67 do
 local x,y=r(650),r(147)
 local k=tonumber(c:get(math.min(x,639),y):match("%d+"))
 for j=0,r(4)+1 do
  dab(x-j*3,x-j*3+2,y+j,math.min(10,k+2))
 end
end
return s
