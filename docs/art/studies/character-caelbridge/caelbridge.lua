-- Caelbridge, west-facing flower walk above the canal. Local study colours.
local palette=require('palette')
for k,v in ([[
sky 9187dd blue a7a5f4 pale bcc8ff mist d7d4ff blush ffc8db
pearl ffe2d7 sun fff5cb white fffcf3 cloud e7bff0 lilac c6abe8
haze b599d5 shadow 8279bd roof 6963a8 shade 504781 violet 584384
plaster f6cfb2 marble d6adc9 amber e9a171 sea 858fd2 wave 91afed
aqua b3ddff light d1efff ink 312846 dark 543550 brass a86649
metal d9904b gold ffc46a leaf 325448 fern 638146 lime b4bb50
moss 796a31 plum 652f75 berry ad4297 rose ec75c6 pink ffacdf
stone 936476 tile c48979 bright ffdda0 rune 973bda magic db76ff
]]):gmatch('(%a+) (%x+)') do palette[#palette+1]={'cb_'..k,'#'..v} end
local s=px.sprite{w=232,h=232,palette=palette}
local c
local function layer(n) c=s:layer(n) end
local function r(k,x,y,w,h) c:fill(x,y,w or 1,h or 1,'cb_'..k) end
local function l(k,...)
 local q,a={...},{}
 for i=1,#q,2 do a[#a+1]={q[i],q[i+1]} end
 c:path(a,'cb_'..k,false)
end
local function e(k,x,y,w,h) c:ellipse(x,y,w,h,'cb_'..k,true) end
local seed=737
local function dice(n) seed=seed*16807%2147483647; return seed%n end
local function spark(x,y,k)
 r(k,x-2,y,5); r(k,x,y-3,1,7); r('white',x,y)
end

layer('Evening sky')
r('mist',0,0,232,232)
for i,k in ipairs({'sky','blue','pale','mist','cloud','blush','pearl'}) do
 r(k,0,(i-1)*16,232,16)
 if i>1 then
  for x=0,223,8 do r(k,x,(i-1)*16-dice(3),8,3) end
 end
end
local function clouds(x,y,n)
 for i=1,n do
  local a=x+i*5
  local h=3+dice(5)+math.floor(math.sin(i/n*3.14)*7)
  e('cloud',a,y-h,8,h)
  e('blush',a,y-h-2,7,h-1)
  e('pearl',a-1,y-h*2,5,3)
  r('sun',a-4,y-h*2-2,6)
 end
 for i=1,18 do r('mist',x+dice(n*5),y-dice(7),6+dice(12)) end
end
clouds(5,55,14); clouds(64,68,9); clouds(151,53,13)
for i=1,42 do r('pearl',dice(205),25+dice(56),4+dice(18)) end
for i=1,3 do
 local x,y=69+i*6,39+dice(8)
 l('roof',x-2,y,x,y+1,x+2,y-1)
end

layer('Canal districts')
for i=1,2 do
 local color=i==1 and 'lilac' or 'haze'
 for x=0,224,7 do
  local y=70+dice(22)+i*9
  r(color,x,y,8,138-y)
  if dice(2)==0 then
   l(color,x,y,x+3,y-9,x+6,y)
   r(color,x+2,y-6,3,7)
   r(color,x+3,y-14,1,12)
  end
  r('marble',x,y,1,138-y)
  for j=y+2,130,6 do r('blush',x+2,j,1,3) end
 end
end
local function spire(x,y,w)
 r('shadow',x-w,y,w*2+1,133-y)
 r('marble',x-w,y,w,133-y)
 for j=0,w do
  r('roof',x-j,y-5*(w-j),2*j+1,5*(w-j)+1)
  r('amber',x-j,y-5*(w-j),1,6)
 end
 r('amber',x,y-w*5-8,1,9)
 r('sun',x,y-w*5-6)
 for j=y,130,13 do
  r('plaster',x-w-1,j,w*2+3)
  r('roof',x-1,j+2,2,7)
  r('pearl',x,j+3,1,5)
  r('mist',x+w-1,j+2,1,7)
 end
end
spire(61,80,4); spire(48,85,5); spire(173,76,4)
spire(189,57,4); spire(201,48,5); spire(214,63,5)
local function rotunda(x,y,w)
 r('roof',x-w,y,w*2,136-y)
 r('haze',x-w+2,y,w,136-y)
 e('roof',x,y,w,w)
 e('sea',x-2,y-1,w-2,w-2)
 for j=-w+2,w-2,4 do
  l('plaster',x,y-w,x+math.floor(j*.8),y-math.floor(w*.65),x+j,y)
  r('pearl',x+j,y-4,1,3)
 end
 r('amber',x,y-w-9,1,10)
 e('gold',x,y-w-2,2,2)
 r('sun',x-1,y-w-3,2)
 for j=y,129,17 do
  r('shade',x-w-2,j,w*2+5,4)
  r('plaster',x-w-2,j,w*2+5,2)
  r('gold',x-w,j+2,w)
  for a=x-w+1,x+w-1,4 do
   r('marble',a,j+3,2,13)
   r('pearl',a,j+4,1,11)
   r('pale',a+2,j+6,1,5)
   r('sun',a-1,j+4,3)
  end
 end
 l('plaster',x-w,y-4,x+w,y-4)
end
rotunda(37,63,12); rotunda(210,81,12)
for i=0,5 do
 local x=i*39
 r('shadow',x,117,37,5)
 l('roof',x,136,x+3,127,x+10,122,x+27,122,x+33,127,x+36,136)
 l('marble',x,133,x+3,125,x+10,120,x+27,120,x+33,125,x+36,133)
 r('roof',x,119,4,18)
 r('plaster',x,116,37)
 for a=x,x+36,6 do r('plaster',a,111,1,5) end
 r('marble',x,111,37)
end
layer('Water and sails')
r('sea',0,136,232,46)
r('wave',0,144,232,35)
for i=1,290 do
 local x,y=dice(215),136+dice(39)
 local k=({'pale','aqua','blue','sea','mist'})[1+dice(5)]
 if math.abs(x-117)<21 then k='pearl' end
 r(k,x,y,2+dice(15))
end
for _,x in ipairs({48,179}) do
 l('pearl',x,137,x,147,x-5,147,x,138)
 r('sun',x-2,143,2,4)
 r('roof',x-6,149,11); r('plaster',x-4,150,7)
 for j=152,160,2 do r('pearl',x-3+dice(4),j,dice(4)+1) end
end
layer('Quay')
r('stone',0,192,232,40)
for y=192,231,7 do
 r('tile',0,y,232,5)
 for x=0,202,26 do
  local a=x+dice(14)
  r('plaster',a,y,12)
  r('stone',a,y,1,6)
 end
end
layer('Brass railing')
for x=19,199,13 do
 l('dark',x,172,x+6,179,x+6,193)
 l('metal',x+1,172,x+7,179,x+7,193)
 l('brass',x+7,179,x+13,172)
 r('gold',x+6,180,3)
 r('sun',x+7,180)
 e('brass',x+7,190,2,2)
 r('gold',x+6,188,2)
end
for _,y in ipairs({170,192}) do
 r('dark',0,y,232,4); r('metal',0,y,232,2)
 r('gold',0,y,232)
end
for _,x in ipairs({32,123,195}) do
 r('dark',x-5,167,11,30); r('brass',x-4,164,9,33)
 r('metal',x-4,167,6,30); r('gold',x-3,167,2,30)
 r('sun',x-2,170,1,20)
 r('stone',x-1,172,3,18)
 r('marble',x,173,2,16)
 for _,y in ipairs({165,169,192,195}) do
  r('dark',x-6,y,13,3);r('gold',x-6,y,13)
  r('sun',x-4,y,4)
 end
 e('brass',x,162,4,3); e('gold',x-1,161,3,2)
 r('sun',x-2,160,2); r('gold',x,156,1,5); spark(x,157,'bright')
end

layer('Flower walk')
local function flowers(x,y,w,h,n)
 for i=1,n do
  local a,b=x+dice(w),y+dice(h)
  e('leaf',a,b,4,5)
  l('fern',a-4,b-4,a-2,b,a,b+1,a+3,b-4)
  r('lime',a+2,b-4,2)
  r('moss',a-3,b+1,2)
 end
 for i=1,n do
  local a,b=x+dice(w),y+dice(h)-4
  e('plum',a,b,3,3); e('berry',a,b-1,3,2)
  r('rose',a-2,b-2,5,2);r('pink',a-2,b-2,2,3)
  r('pearl',a-1,b-3,2);r('sun',a,b-1)
 end
end
-- Masonry and ivy return along the sides of the arch.
for _,x in ipairs({7,224}) do
 r('stone',x-7,0,15,175)
 r('tile',x-5,0,11,166)
 r('plaster',x-4,0,3,155)
 r('marble',x+2,0,2,155)
 for y=28,150,26 do
  r('brass',x-7,y,15,3)
  r('gold',x-7,y,15)
 end
 for i=1,20 do
  local a,b=x+dice(8)-4,dice(128)+18
  e('leaf',a,b,3,5);r('fern',a-2,b-2,3);r('lime',a,b-2)
 end
end
for j=0,5 do
 local k=({'dark','brass','metal','gold','brass','stone'})[j+1]
 l(k,11+j,47,15+j,29,25+j,14,44+j,0)
 l(k,220-j,47,216-j,29,206-j,14,187-j,0)
end
for _,x in ipairs({12,220}) do
 r('dark',x-10,174,21,31)
 r('brass',x-7,174,14,30)
 r('metal',x-5,175,4,28)
 r('gold',x-4,176,2,26)
 for y=177,201,12 do r('gold',x-10,y,21) end
 flowers(x-7,146,14,30,40)
 flowers(x-7,61,14,39,23)
end
flowers(11,158,17,10,12);flowers(202,155,15,12,16)
flowers(5,6,45,11,40);flowers(191,5,36,9,24)
for _,x in ipairs({6,11,16,19,25,27,34,41,207,213,220,224}) do
 local len=dice(29)+17
 for y=11,len,2 do
  r('plum',x,y,1,3)
  r('berry',x-1,y,3)
  r('pink',x+dice(3)-1,y,1,2)
 end
end

layer('Arrival dial')
e('ink',122,225,94,20)
for x=34,210,8 do r('brass',x,219,2,13) end
e('brass',122,217,94,16)
e('gold',122,216,93,16)
e('stone',122,216,91,15)
e('metal',122,216,85,14)
e('sun',122,216,80,13)
e('dark',122,216,78,12)
e('violet',122,216,73,11)
e('rune',122,216,65,10)
e('magic',122,216,59,9)
e('plum',122,216,55,8)
e('rune',122,216,48,7)
for i=0,47 do
 local a=i*math.pi/24
 local function at(w,h)
  return 122+math.floor(w*math.cos(a)+.5),216+math.floor(h*math.sin(a)+.5)
 end
 local x,y=at(82,13)
 l(i%3==0 and 'sun' or 'metal',x,y,at(91,15))
 if i%4==0 then
  x,y=at(51,8)
  l('pink',x,y,at(25,4))
  r('white',x-1,y,3)
 end
end
e('magic',122,216,34,5)
e('pink',122,216,24,3)
l('white',81,216,115,215,122,208,129,215,163,216,129,217,122,224,115,217,81,216)
r('white',111,216,23); spark(122,216,'white')
for _,x in ipairs({42,68,122,171,200}) do spark(x,213+dice(10),'sun') end
return s
