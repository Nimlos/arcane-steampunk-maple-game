-- Shared field study. Ten local backdrops, a clear walking surface at y=266.
-- Keep strong silhouettes off the middle of the action lane.
local p=require("palette")
local sites={
 -- sky, horizon, glow, ridge, valley, distance, reflection, bank, shadow, deep grass, mid, light, flowers, trail
 {"podskip","8ecbba f9ebaf fff6cb 9ccfae 66ab93 438a80 bbe1b9 654846 31263b 225355 479059 b0c94a ff9952 d79154"},
 {"siltstilt","6fc7de fdf0bf fff9da 98d4d4 5fa5b7 3b8196 9dded6 69504c 243147 20605e 4b9571 bdce5b f89b55 e6ab69"},
 {"sunspot","9384ce ffbac4 ffeac2 d3a4cf a577b2 715899 e9b5d3 504066 212040 363665 745591 ca80c8 ffd76c e6a497"},
 {"poolcurl","78cce1 c8efd7 fff7bd 8bd1cd 53a5af 297789 8be1dc 3d6270 16314a 0c5457 268d67 96cf5e f47163 cba76a"},
 {"pennantback","80cbd2 fef0b9 fff8d8 c7daa9 93b88a 539382 e3e6ab 70514b 3f3345 305655 649457 dbd462 f28646 d3a155"},
 {"wrackpaw","62c6db ffebb6 fff9da 97d4cf 53b4bd 228a9a 86dcd2 77605e 183550 22616a 469e79 c3dc6e ff7674 f0bb76"},
 {"slingray","66bbe5 ffe3b5 fff6d9 b4daec 7aa7ca 547a9c dbedf2 695369 31324c 275065 4f8d83 b5ce62 ff9340 d59c64"},
 {"archmender","6fcbd4 ffda8a fff3bd f5bc71 d87d53 9a4f4a ffe299 85494a 372c44 2c5757 60985c ded05b ef603e eda05a"},
 {"moorjaw","799abb ffca98 fff1be d6b2ac 967f9a 4b6986 a9b9c5 575464 232d4a 1f435b 427578 b1bb73 f58258 d59c5d"},
 {"kilnback","6172a0 f79670 ffd183 c58183 825679 4e466c ffad7b 4a405c 1f1e39 323758 65736a b49750 f45b39 c67859"},
}
for _,row in ipairs(sites) do
 for hex in row[2]:gmatch("%x+") do p[#p+1]={hex,"#"..hex} end
end
local s=px.sprite{w=640,h=360,palette=p}
for n,row in ipairs(sites) do
 local colors={}
 for hex in row[2]:gmatch("%x+") do colors[#colors+1]=hex end
 local sky,haze,sun,far,mid,near,water,stone,ink,dark,leaf,lime,bloom,soil=table.unpack(colors)
 local c=s:cel("landscape",n)
 local seed=7919*n
 local function r(lo,hi) seed=seed*48271%2147483647;return lo+seed%(hi-lo+1) end
 local function rect(x,y,w,h,t)c:fill(x,y,w,h,t)end
 local function oval(x,y,w,h,t)c:ellipse(x,y,w,h,t,true)end
 local function line(x,y,a,b,t)c:line(x,y,a,b,t)end
 local function poly(t,...)c:poly({...},t)end
 local function tuft(x,y,w,h,t)
  oval(x,y,w,h,t)
  for i=-w,w,math.max(w//5,1) do
   oval(x+i,y-r(0,h//2),r(2,w//2+2),r(2,h+1),t)
  end
 end
 local function cliff(x,y,w,t,l)
  poly(t,{x-w,274},{x-w+8,y+42},{x-w//2,y+7},{x-w//3,y},{x+w//2,y},{x+w,y+63},{x+w,274})
  poly(l,{x-w+3,253},{x-w+8,y+42},{x-w//2,y+6},{x-w//3,y},{x,y},{x-w//2,y+43})
  for j=1,17 do
   local a=x+r(-w//2,w//2)
   rect(a,y+r(8,56),r(3,14),r(3,33),r(1,3)==1 and l or t)
  end
 end
 rect(0,0,640,360,sky)
 for j=1,3 do
  local t=({far,haze,sun})[j]
  local y=29+j*40
  for x=0,650,32 do tuft(x,y+r(-16,10),r(16,54),r(6,23),t) end
  rect(0,y,640,210,t)
 end
 local sx=({126,121,493,235,174,466,207,168,440,378})[n]
 oval(sx,70,43,43,haze);oval(sx,70,35,35,sun)
 for i=1,24 do
  local x,y=r(-45,600),r(16,116)
  local w=r(16,74);rect(x,y,w,r(1,3),sun);rect(x+w-4,y+1,19,1,sun)
 end
 for i=1,2 do
  local t=i==1 and far or mid
  local l=i==1 and haze or far
  for x=-18,710,79 do
   local y=r(80,129)+i*33
   if n==4 or n==8 or n==10 then y=y-34 end
   if n==7 then y=y+34 end
   if n==5 then
    oval(x,y+47,117,56,t);tuft(x,y+1,30,9,t)
   else cliff(x,y,r(45,99),t,l) end
  end
 end
 local function falls(x,y,w)
  rect(x,y,w,212-y,water)
  for i=1,14 do
   local a=x+r(0,w-1)
   rect(a,y+r(0,18),r(1,3),r(24,92),r(0,1)==1 and sun or far)
  end
  tuft(x+w//2,205,w,6,haze)
 end
 if n==1 or n==4 or n==5 then
  for _,x in ipairs({40,168,486,579}) do
   local y=r(73,116)+(n==5 and 55 or 0)
   cliff(x,y,47,near,mid)
   tuft(x,y,38,10,mid);tuft(x-15,y-4,17,5,far)
   if n~=5 or x==486 then falls(x-20,y+4,r(7,22)) end
  end
 end
 if n==7 then
  for _,a in ipairs({{54,97,46},{140,49,22},{394,112,33},{560,63,70},{600,160,40}}) do
   local x,y,w=table.unpack(a)
   poly(near,{x-w,y},{x+w,y},{x+w//2,y+25},{x-5,y+w},{x-w//2,y+30})
   poly(mid,{x-w,y},{x-6,y},{x-5,y+w},{x-w//2,y+30})
   tuft(x,y,w,8,leaf);tuft(x-6,y-5,w-7,4,lime)
   rect(x-w//2,y-22,2,18,near);rect(x-w//2,y-22,12,5,bloom)
   if w>40 then rect(x+19,y,3,155,water);rect(x+19,y,1,145,sun) end
  end
  for x=0,639 do rect(x,80+((x-328)^2)//3150,1,2,near) end
 end
 -- Span the canyon with a stepped stone arcade. Smaller arcs recede into spray.
 local function bridge(y,w,t,l)
  for x=-20,690,w do
   local radius=w//2-6
   for u=0,w-1 do
    local dx=u-w//2
    local h=y+42
    if math.abs(dx)<=radius then h=10+radius-math.floor(math.sqrt(radius^2-dx^2)) end
    rect(x+u,y,1,h,t)
    if h<y then rect(x+u,y+h,1,2,l) end
   end
   rect(x-7,y,14,210,t);rect(x-6,y,3,200,l)
   rect(x-10,y+17,20,5,t);rect(x-10,y+16,20,2,l)
   rect(x-6,y-8,12,8,t);rect(x-5,y-7,4,7,l)
  end
  rect(0,y-3,640,3,l)
 end
 if n==8 then bridge(86,88,near,mid) end
 if n==2 or n==9 then
  bridge(n==9 and 156 or 173,56,near,mid)
  for _,x in ipairs({58,548,577}) do
   local y=r(94,144)
   rect(x,y,18,95,near);rect(x,y,6,95,mid)
   poly(near,{x-7,y},{x+10,y-23},{x+25,y})
   rect(x+2,y+7,10,5,sun);rect(x+7,y-42,2,23,near)
   rect(x+7,y-43,19,6,bloom)
  end
 end
 local wet=n==2 or n==4 or n==6 or n==9 or n==10
 rect(0,207,640,60,wet and water or far)
 for j=1,180 do
  local x,y=r(-16,638),r(208,262)
  local col=wet and (r(1,5)==1 and sun or mid) or water
  rect(x,y,r(2,30),1,col)
 end
 if wet then
  for x=0,664,40 do
   if x<126 or x>510 then
    local y=r(202,239)
    tuft(x,y,24,7,near);rect(x-27,y+4,56,2,haze)
   end
  end
 end
 if n==3 then
  for i=1,38 do
   local x,y=r(7,633),r(58,238)
   local w=r(1,4)
   oval(x,y,w,w+1,"coat_d");rect(x-1,y-2,2,2,"rune_l")
   line(x+1,y+w,x+1,y+w+4,"coat_l")
  end
 end
 local function clump(x,y,h,t,l)
  for i=-4,4 do
   local dx=i*h//5
   local dy=r(h//2,h)
   poly(t,{x-2,y},{x+dx//2-4,y-dy//2},{x+dx,y-dy},{x+dx//2+2,y-dy//2},{x+3,y})
   line(x,y,x+dx//2-2,y-dy//2,l)
   if i%3==0 then
    line(x+dx//2-2,y-dy//2,x+dx,y-dy,l)
    oval(x+dx,y-dy,2,4,bloom);rect(x+dx-1,y-dy-2,2,2,sun)
   end
  end
 end
 if n==1 or n==3 or n==4 then
  for _,side in ipairs({0,1}) do
   local a=side*639
   local d=1-side*2
   local w=n==1 and 104 or 66
   poly(dark,{a,0},{a+d*w,0},{a+d*36,166},{a+d*52,222},{a+d*159,266},{a,270})
   for j=1,12 do
    local x=a+d*r(4,70)
    line(x,50,x-d*22,169,leaf)
    line(x-d*22,169,x+d*16,229,leaf)
    line(x+d*16,229,x+d*r(40,96),251,leaf)
   end
   for j=1,25 do
    local x=a+d*r(2,176)
    local y=r(-9,69)-math.abs(x-a)//5
    tuft(x,y,34,19,dark);tuft(x,y-14,26,12,leaf)
    if j%3==0 then
     for i=0,r(4,18) do
      line(x,y+i*4,x,y+i*4+4,dark);oval(x+(i%2*4-2),y+i*4,2,3,i%4==0 and lime or leaf)
     end
    end
   end
  end
 end
 if n==8 or n==10 then
  for _,x in ipairs({7,46,591,639}) do cliff(x,r(103,173),r(29,63),stone,near) end
 end
 if n==7 or n==9 then
  for _,x in ipairs({27,96,544,609}) do
   local y=r(163,226)
   rect(x,y,15,266-y,stone);rect(x,y,3,266-y,soil)
   rect(x-1,y+7,17,5,dark);rect(x-3,y,21,3,soil)
   for j=0,3 do rect(x-1,y+13+4*j,17,2,soil) end
  end
 end
 -- Outside edges frame the silhouettes. Leave both retreat zones clear.
 for x=0,660,12 do
  local h=math.abs(x-320)
  if h>221 then
   clump(x,266,r(18,math.max(19,h-195)),dark,leaf)
  elseif not wet and n~=7 and n~=8 then
   tuft(x,265,r(9,24),r(2,7),mid)
  end
 end
 rect(0,266,640,94,ink)
 local deck=n==7 or n==9
 for y=266,360,21 do
  local x=r(-42,-15)
  while x<640 do
   local w=r(31,83)
   local h=r(10,21)
   poly(stone,{x,y},{x+w-7,y},{x+w,y+5},{x+w-8,y+h},{x+6,y+h-3})
   rect(x,y,w-12,r(1,3),near)
   for j=1,4 do rect(x+r(0,w-18),y+r(4,h),r(3,14),1,ink) end
   x=x+w
  end
 end
 if deck then
  rect(0,297,640,63,near)
  for x=16,670,96 do
   rect(x,284,15,76,ink);rect(x+2,285,4,75,stone)
   for j=0,10 do line(x+13,344+j,x+74,287+j,ink) end
  end
  rect(0,279,640,11,ink);rect(0,284,640,3,soil)
 end
 rect(0,266,640,11,soil);rect(0,266,640,2,sun)
 for i=1,140 do rect(r(0,639),r(269,276),r(2,8),1,r(1,2)==2 and sun or stone) end
 if deck then
  for x=0,656,32 do rect(x,266,2,12,ink);rect(x+4,270,2,2,stone) end
 elseif n==8 or n==10 then
  for x=0,639,18 do rect(x,269,r(4,9),2,stone) end
 elseif n==6 then
  for i=1,56 do oval(r(2,638),r(272,286),r(1,5),r(1,3),r(0,1)==1 and bloom or sun) end
 else
  for x=0,654,8 do
   local y=r(275,280)
   tuft(x,y,8,4,leaf);oval(x,y-5,6,2,lime)
   if x%32==0 then
    for i=0,r(2,11) do oval(x+i%2*4,y+i*4,3,4,i%3==0 and leaf or dark) end
   end
  end
 end
 for x=-6,676,19 do
  local h=r(14,32)+math.max(0,math.abs(x-320)-210)//4
  tuft(x,359,23,12,dark);clump(x,356,h,dark,leaf)
 end
 for _,x in ipairs({9,39,89,547,610,632}) do clump(x,273,r(17,45),leaf,lime) end
 s:duration(n,1200)
 s:tag(row[1],n,n)
end
return s
