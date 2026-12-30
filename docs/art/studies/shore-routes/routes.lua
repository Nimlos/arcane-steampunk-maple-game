-- Shore, slope and inlet studies. Stage supplies the contact surface at y=266.
local palette=require('palette')
local stations={
 -- sky, cloud, sun, far, near, sea, foam, deep, ledge, shadow, path, leaf, reed, flower
 {'mudspring','78c5c6 ffd999 fff6ca a6c58e 539d84 90d4ac fff2b5 23546a 89543b 443347 e5a354 488151 bbd856 ed8431'},
 {'sluicebell','78c3db f7e4c3 fffbd6 9fc7bf 6390a1 82c9ca d5f3cd 304e66 855043 422d41 cf9168 327555 97bc5b fd9b39'},
 {'tuftshot','fb9787 ffd592 fff5bf c09d84 9b7080 f3ab88 ffe4a9 58405c 9c5e40 432538 f1aa4c 406752 94ae47 ee6162'},
 {'bank-dewclaw','66cce9 d8edbc fffdc6 88c6a9 358690 7dd5cf ebfff4 164963 626b68 272540 f8c677 2b795e acc751 f37066'},
 {'tidecomb','53b5cf fee2a8 fff9cc 94bfb7 53889f 64ced5 ebfff2 284564 95615b 403449 f2c983 38746e a9bf61 fb6e61'},
 {'keelwing','eb9786 ffd095 fff4c3 c69198 897398 fab787 ffe9b4 373655 855046 3b2943 e69d64 655763 a4b853 f98340'},
 {'vanehoof','7cbad4 fff0cd fffbd6 a0b8b2 659b7c c7d7a2 fff2c7 34555b 81533d 453046 e4bc68 748644 cdd776 f5a544'},
 {'sodwheel','8298c2 f9bc84 ffe3a4 c0867b 976374 d89b72 ffd573 544050 864739 40273e d98c4c 86633e d1a653 f2674b'},
 {'glintfin','689bca f7d9de fff5e7 a6c9e6 5886b6 6fbdd8 dbfffd 294472 656c8e 252743 c7ebef 167789 88d3cf ff9954'},
 {'frost-keelwing','6375b0 f4aeb5 ffdebd c89eb5 777cb4 739acc d3edf6 364279 524e82 282046 bdcdeb 3d657b 93c5bc f7a76b'}
}
local function colors(row)
 local set={}
 for hex in row[2]:gmatch('%x+') do set[#set+1]=hex end
 return set
end
for _,row in ipairs(stations) do
 for _,hex in ipairs(colors(row)) do palette[#palette+1]={hex,'#'..hex} end
end
local s=px.sprite{w=640,h=360,palette=palette}
for i,row in ipairs(stations) do
 local sky,cloud,sun,far,near,sea,foam,deep,ledge,shade,path,leaf,reed,flower=table.unpack(colors(row))
 local c=s:cel('coast',i)
 local seed=i*5003
 local function r(a,b) seed=seed*16807%2147483647;return a+seed%(b-a+1) end
 local function box(x,y,w,h,t) c:fill(x,y,w,h,t) end
 local function dot(x,y,w,h,t) c:ellipse(x,y,w,h,t,true) end
 local function line(x,y,u,v,t) c:line(x,y,u,v,t) end
 local function rock(t,...) c:poly({...},t) end
 local function grove(x,y,w,t)
  for n=1,16 do dot(x+r(-w,w),y+r(-5,5),r(4,17),r(3,14),t) end
 end
 local cape=i==7 or i==8
 local ice=i>=9
 box(0,0,640,360,sky)
 for j=1,2 do
  local t=j==1 and cloud or sun
  local y=70+j*38
  for x=0,649,52 do grove(x,y-r(0,25),44,t) end
  box(0,y-9,640,136,t)
 end
 local sx=({162,415,348,178,432,235,466,402,160,511})[i]
 dot(sx,70,42,42,cloud);dot(sx,70,35,35,sun)
 for k=1,26 do
  local x,y=r(-16,608),r(18,134)
  box(x,y,r(26,98),r(1,3),sun);box(x-12,y+4,36,1,sun)
 end
 for j=1,2 do
  local t=j==1 and far or near
  for x=-20,718,88 do
   local y=r(90,144)+j*23
   if ice then
    y=y-42
    rock(t,{x-114,216},{x,y},{x+92,216})
    rock(j==1 and foam or far,{x-71,y+69},{x,y},{x+12,y+18},{x-6,y+19},{x-1,y+36},{x-22,y+29})
   elseif cape then
    dot(x,y+64,152,66,t)
   else
    box(x-53,y,113,142,t);grove(x,y,48,t)
    if i~=4 then grove(x-17,y-14,13,t) end
   end
  end
 end
 if i<=3 then
  -- Brick sluices.
  for x=-30,620,104 do
   local y=(i==2 and 112 or 157)
   for u=0,104 do
    local h=math.floor(math.sqrt(math.max(0,43^2-(u-52)^2)))
    box(x+u,y,1,h==0 and 105 or 55-h,near)
    if h>0 then box(x+u,y+54-h,1,2,far) end
   end
   box(x,y-5,104,5,far);box(x+1,y-14,8,12,near)
   box(x-4,y,6,104,far);box(x-14,y+32,28,5,far)
  end
  if i==2 then
   for _,x in ipairs({147,464}) do
    box(x-16,40,32,175,deep);box(x-15,44,10,160,near)
    rock(deep,{x-28,42},{x,11},{x+29,42});box(x-5,57,9,15,sun)
    box(x-22,79,44,6,path);box(x-22,76,44,3,sun)
   end
  end
 elseif i==4 then
  for _,x in ipairs({53,176,422,567}) do
   local y=r(64,123)
   box(x-27,y,62,162,deep);box(x-7,y,22,157,sea)
   for k=1,14 do box(x+r(-6,13),y+r(0,25),2,r(48,148),foam) end
   grove(x,y,32,leaf);grove(x-6,y-9,22,reed)
  end
 elseif cape then
  for _,x in ipairs({121,485,555}) do
   local y=r(83,126)
   rock(near,{x-16,210},{x-6,y},{x+7,y},{x+23,210})
   box(x,y,3,111,far)
   for _,d in ipairs({-1,1}) do
    rock(deep,{x,y},{x+24*d,y-37*d},{x+37*d,y-28*d})
    rock(deep,{x,y},{x+37*d,y+24*d},{x+28*d,y+37*d})
    line(x,y,x+28*d,y+37*d,cloud);line(x,y,x-37*d,y+28*d,cloud)
   end
   dot(x,y,5,5,path)
  end
 else
  for _,x in ipairs({102,414,535}) do
   local y=r(128,168)
   box(x,y,3,94,deep)
   rock(deep,{x-37,187},{x+43,187},{x+29,201},{x-26,201})
   rock(foam,{x-3,y+1},{x-4,181},{x-35,178})
   rock(cloud,{x+4,y+12},{x+25,178},{x+5,181})
   box(x,y,18,4,flower)
  end
 end
 box(0,198,640,68,sea)
 for j=1,220 do
  local x,y=r(-20,638),r(199,265)
  local t=math.abs(sx-x)<r(10,78) and sun or (j%3==0 and foam or far)
  box(x,y,r(2,27),1,t)
 end
 if i==4 then
  for _,x in ipairs({53,176,422,567}) do
   grove(x,201,23,foam)
   line(x-39,215,x+40,215,foam)
  end
 end
 for _,x in ipairs({0,55,120,514,569,624}) do
  local y=r(174,235)
  if ice then
   rock(deep,{x-50,272},{x-12,y},{x+32,y+13},{x+53,271})
   rock(foam,{x-35,y+40},{x-12,y},{x+34,y+10},{x+27,y+22},{x+12,y+14})
  elseif cape then
   dot(x,y+71,92,55,leaf);grove(x,y+32,38,reed)
  elseif i==5 or i==6 then
   box(x,y-70,9,176,ledge);box(x+1,y-70,3,176,path)
   box(x-3,y-65,15,4,deep);box(x-4,y-56,17,5,deep)
   if x~=120 and x~=624 then
    box(x,y-28,65,6,deep)
    for k=0,5 do
     local a=x+8+8*k
     box(a,y-29,5,r(11,54),leaf);box(a+1,y-30,2,15,reed)
    end
   end
  else grove(x,y+22,49,deep) end
 end
 local function tuft(x,y,h)
  for j=-4,4 do
   local a=x+j*3+(cape and -14 or 0)
   local b=y-r(h//3,h)
   rock(leaf,{x-4,y},{a,b},{x+3,y});line(a,b,x,y,reed)
   if j%3==0 then
    dot(a,b,2,6,flower);box(a-1,b-5,2,2,sun)
   end
  end
 end
 box(0,266,640,94,shade)
 for y=266,359,20 do
  for x=-61,656,64 do
   local a=x+r(-5,7)
   rock(ledge,{a,y+4},{a+58,y},{a+62,y+11},{a+37,y+19},{a+6,y+16})
   box(a+8,y+5,r(4,28),2,near)
   for j=1,4 do box(a+r(7,42),y+r(8,15),r(4,10),1,shade) end
  end
 end
 box(0,266,640,9,path);box(0,266,640,2,sun)
 for j=1,180 do box(r(0,641),r(269,274),r(2,7),1,j%2==1 and foam or ledge) end
 for x=-8,654,14 do
  if ice then
   rock(path,{x,275},{x+7,277+r(4,20)},{x+13,275})
  elseif cape or i==4 then
   dot(x,278,12,6,leaf);dot(x-3,275,9,4,reed)
  end
  if math.abs(x-320)>205 then tuft(x,267,r(26,94)) end
 end
 for x=-10,648,14 do
  if ice then grove(x,359,26,deep)
  else tuft(x,360,r(14,32)+math.max(0,math.abs(x-320)-210)//4) end
 end
 s:duration(i,1200);s:tag(row[1],i,i)
end
return s
