-- Sixteen field stages for the river, basin, canyon and inland shore.
-- Straight side elevations, actors on the lit edge at y=266. Three guides
-- share terrain where a hunting route crosses the boundary of a volume.
local palette=require('palette')
local stations={
 -- sky, cloud, sun, far, near, water, foam, deep, ledge, shadow, path, leaf, reed, flower
 {'meadow', '62b3cd fde6b7 fff7cd a2c6bd 6598a1 b7d9bb ffffb9 254962 975550 4a2d49 f2b454 438047 a7ce47 fd834a'},
 {'orchard','5fc5ca f6d889 fffacd 9ecb97 53967b 7ccbad ddfdbb 224357 81523e 3d3246 f3af55 21624b 80b339 ff5f36'},
 {'rafts',  '84bfdd ffe2ad fffac8 b1c68a 67885d 8cc1ae fff4ad 324659 935c3f 4d3448 e8a163 227356 a1c947 ff7241'},
 {'roots',  '82c0ba ffb99b fff3ae adbe85 5b9b7e 78bdad d6fdbb 264960 996143 472645 e5b663 34576b 82b74b f78354'},
 {'bend',   'e2808e ffaa82 fff7ae c78386 78516e d8a59a ffe49b 342d59 8b4843 402849 f69642 444761 949741 ff7230'},
 {'basin',  '396ebc f1c4d6 fffdee 9db6e0 6b76b7 94c1df ddfdff 34395f 7375a4 21345d e1f4ff 216479 95dfba fe7c68'},
 {'turf',   '6cbaca ffd4b4 fffff2 9abecf 627ba3 a3d7d9 fffff9 354675 796c81 3c3458 f8d78e 497075 9fc752 f86853'},
 {'ice',    '665999 ebb0c1 fff3d8 af94c3 7f71a8 b8bada e6eaff 382960 856995 39214b c2e5ff 375889 6e909f ee8859'},
 {'wash',   'ed9666 ffd08a fff6b5 e39464 b35949 f3c580 ffdf8d 783845 b55432 51213a f5b146 677431 b8ae38 ff7942'},
 {'highwater','55b1cc ffe7be fffff2 df9460 a45645 97c6a9 e5f6b2 603844 9d5339 502e40 f8be67 3b7856 9eba40 f96a45'},
 {'quarry', 'b17685 fc906b ffe4a5 d47554 984450 edab71 ffd17d 572c53 aa4e39 3e2036 e08643 5c6033 918837 e74033'},
 {'viaduct','6ebfd1 fab795 fff6b6 d89a71 b97154 f3bb7a ffd796 6f3a47 955538 4a292a f7bc6c 476245 90a447 f6532f'},
 {'strand', '78bfe2 fee7be fffff4 91bdb4 507f87 91cdda e3fff7 2d4064 a06a50 472f46 f7c077 428267 98c958 ffa078'},
 {'harbour','e18171 ffcb90 fff7b5 ce9280 925567 e9ad93 ffd4a8 453058 905054 392344 f6b369 535461 a5ab48 f5aa44'},
 {'pool',   '64bacb ffe5aa ffffd7 99c495 528d7e 82c1a8 ddfabf 2b5963 906044 513847 eed681 337955 94b749 f0a13b'},
 {'causeway','658ac7 ffbaa6 fffbd1 a3a1c1 656791 91b7da fff2de 2e385e 8b6874 4b3649 f6b273 436c71 b6c755 f4ad6d'}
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
 local sky,cloud,sun,far,near,mist,dew,deep,ledge,shade,path,leaf,reed,flower=table.unpack(colors(row))
 local c=s:cel('shelves',i)
 local seed=i*5021
 local function r(a,b) seed=seed*16807%2147483647;return a+seed%(b-a+1) end
 local function box(x,y,w,h,t) c:fill(x,y,w,h,t) end
 local function dot(x,y,w,h,t) c:ellipse(x,y,w,h,t,true) end
 local function line(x,y,u,v,t) c:line(x,y,u,v,t) end
 local function poly(t,...) c:poly({...},t) end
 local function grove(x,y,w,t)
  for n=1,16 do dot(x+r(-w,w),y+r(-5,5),r(5,17),r(3,14),t) end
 end
 local function island(x,y,w,face,lip)
  local h=w*2//3
  poly(face,{x-w,y},{x+w,y-2},{x+w//2,y+h//2},{x-w//5,y+h},{x-w*2//3,y+h//2})
  poly(near,{x-w,y},{x-w//3,y+1},{x-w//5,y+h},{x-w*2//3,y+h//2})
  for j=1,w//4 do
   local u=x+r(-w,w)
   box(u,y-r(1,4),5,r(6,11),lip)
  end
  box(x-w,y-2,2*w,4,lip)
  for j=1,7 do
   local a,b=x+r(-w,w),y+r(h,h+24)
   poly(face,{a,b},{a+r(5,9),b-3},{a+3,b+r(3,8)})
  end
 end
 box(0,0,640,360,sky)
 local sx=({164,312,218,360,450,211,362,97,352,170,480,118,227,430,185,385})[i]
 dot(sx,70,42,42,cloud);dot(sx,70,35,35,sun)
 for j=1,2 do
  local t=j==1 and cloud or sun
  local y=70+j*38
  for x=0,649,52 do grove(x,y-r(0,25),44,t) end
  box(0,y-9,640,148,t)
 end
 for k=1,24 do
  local x,y=r(-16,608),r(16,129)
  box(x,y,r(26,98),r(1,3),sun);box(x-12,y+4,36,1,sun)
 end
 local wood=i>=2 and i<=5
 local ice=i>=6 and i<=8
 local gorge=i>=9 and i<=12
 local lake=i>=13
 local function ridge(x,y,w,b,t)
  poly(t,{x-w,b},{x-w*3//4,y+12},{x-w//2,y+12},{x-w//2,y},{x+w//3,y-5},
         {x+w*2//3,y+22},{x+w*2//3,y+40},{x+w,y+40},{x+w+12,b})
 end
 for layer=1,2 do
  local t=layer==1 and far or near
  for x=-14,722,94 do
   local y=r(68,119)+layer*31
   if ice then
    y=y-37
    poly(t,{x-114,245},{x,y},{x+92,245})
    poly(layer==1 and dew or far,{x-75,y+85},{x,y},{x+29,y+45},{x+6,y+22},{x+1,y+38},{x-22,y+29})
    poly(mist,{x-44,y+55},{x-19,y+34},{x-35,y+56},{x-68,y+90})
   elseif wood then
    box(x-8,y-42,18,238,t)
    poly(t,{x-9,y+54},{x-42,y+23},{x-32,y+21},{x+3,y+32},{x+41,y-18},{x+36,y+10},{x+6,y+55})
    for j=0,3 do grove(x,y-j*26-14,50,t) end
    for j=1,7 do box(x+r(-40,38),y-6,1,r(14,48),t) end
   elseif lake then
    dot(x,y+88,124,62,t)
    for k=1,9 do
     local u=x+r(-42,42)
     poly(t,{u-8,y+34},{u,y+r(-3,30)},{u+9,y+34})
    end
   else
    ridge(x,y,61,253,t)
    for j=1,4 do
     local a=x+r(-25,29)
     local cap=y-r(5,27)
     box(a,cap,17,y+44-cap,t)
     box(a-3,cap,22,3,t)
     box(a,cap+3,17,2,layer==1 and cloud or far)
    end
   end
  end
 end
 box(0,195,640,71,mist)
 for j=1,178 do
  local x,y=r(-16,638),r(195,265)
  box(x,y,r(2,34),1,j%3==0 and dew or far)
 end
 if i==1 then
  for j=0,4 do island(53+128*j,r(21,101),r(13,36),near,far) end
  for _,x in ipairs({109,544}) do
   local y=r(85,123)
   island(x,y,72,deep,leaf);grove(x-23,y-8,20,reed)
  end
 elseif wood then
  for _,x in ipairs({4,121,509,625}) do
   local y=r(32,112)
   poly(deep,{x-26,0},{x+24,0},{x+16,162},{x+53,214},{x+25,202},{x,180},{x-61,227},{x-21,163})
   poly(near,{x-16,0},{x-3,0},{x-7,155},{x-40,188},{x-15,146})
   for j=1,3 do
    local h=y+27*j
    poly(deep,{x,h+7},{x-88,h-34},{x-50,h-33},{x,h-12},{x+90,h-54},{x+56,h-14})
    for _,d in ipairs({-1,1}) do
     local u=x+d*65
     grove(u,h-35,40,leaf);grove(u-9,h-48,36,reed)
     for k=1,4 do
      local a=u+r(-30,30)
      line(a,h-30,a,h-18,leaf)
      dot(a,h-19,4,5,flower);dot(a-2,h-21,1,1,sun)
     end
    end
   end
   for j=1,14 do box(x+r(-26,22),r(206,254),r(3,28),1,near) end
   for j=1,3 do
    local a,b=x+r(-56,56),r(204,244)
    dot(a,b,13,3,leaf);box(a-12,b-2,21,2,reed)
    dot(a,b-5,4,5,flower);dot(a-1,b-7,1,2,sun)
   end
  end
  for x=4,640,22 do
   local y=r(5,43)
   grove(x,y,26,deep);grove(x,y+19,23,leaf)
   for k=1,r(2,9) do
    line(x,y+k*7,x+1,y+k*7+7,leaf)
    dot(x+(k%2==1 and 2 or -2),y+k*7,3,2,reed)
   end
  end
 elseif ice then
  for _,x in ipairs({-10,81,161,480,538,637}) do
   local y=r(94,187)
   ridge(x,y,51,238,deep)
   box(x-31,y-6,56,15,dew)
   for k=1,9 do
    local u=x+r(-30,18)
    poly(dew,{u,y},{u+8,y},{u+4,y+r(13,42)})
   end
   for k=1,3 do box(x+r(-26,19),y+46,3,53,near) end
   dot(x,231,65,13,dew)
  end
  for j=1,4 do
   local x,y=r(36,577),r(206,255)
   poly(near,{x-83,y},{x,y-3},{x-6,y+1},{x+33,y+1},{x-21,y+5},{x-8,y-1})
  end
 elseif gorge then
  for _,x in ipairs({42,559}) do
   local y=r(68,111)
   ridge(x,y,76,259,deep)
   for j=1,12 do
    local a,b=x+r(-26,13),y+r(25,106)
    box(a,b,r(8,27),r(2,6),ledge)
   end
   for j=1,12 do
    local u=x+r(-76,79)
    dot(u,212,r(9,24),r(3,12),leaf);dot(u,205,10,5,reed)
   end
  end
  if i==12 then
   for x=0,640,104 do
    for a=0,103 do
     local h=math.floor(math.sqrt(math.max(0,44^2-(a-52)^2)))
     box(x+a,101,1,h==0 and 101 or 54-h,near)
     if h>0 then box(x+a,155-h,1,2,far) end
    end
    box(x,96,104,5,far);box(x-8,145,30,4,far)
   end
  end
 else
  for _,x in ipairs({60,159,471,582}) do
   local y=r(94,142)
   box(x,174,3,25,deep);box(x,y,3,91,deep)
   poly(near,{x-41,184},{x+31,184},{x+26,195},{x-27,195})
   poly(dew,{x-2,y+4},{x-3,180},{x-30,180})
   poly(cloud,{x+4,y+16},{x+25,177},{x+5,180})
   box(x,y,21,5,flower)
   for k=0,5 do box(x-19+r(-12,10),198+k*4,r(4,26),1,near) end
  end
  for _,x in ipairs({14,127,502,601}) do
   local y=r(119,176)
   box(x,y,12,128,deep);box(x+1,y,4,128,ledge)
   for j=1,4 do box(x-3,y+j*6,17,4,path) end
   if i==14 or i==16 then
    box(x-60,y+55,123,7,deep)
    box(x-60,y+52,123,3,path)
   end
  end
 end
 local function grass(x,y,h)
  for j=-4,4 do
   local a=x+j*3+(i>=4 and -8 or 0)
   local b=y-r(h//3,h)
   poly(leaf,{x-4,y},{a,b},{x+3,y});line(a,b,x,y,reed)
   if j%3==0 then dot(a,b,2,4,flower);box(a-1,b-4,2,2,sun) end
  end
 end
 box(0,266,640,94,shade)
 for y=266,359,20 do
  for x=-61,656,64 do
   local a=x+r(-5,7)
   poly(ledge,{a,y+4},{a+58,y},{a+62,y+11},{a+37,y+19},{a+6,y+16})
   box(a+8,y+5,r(4,28),2,near)
   for j=1,4 do box(a+r(7,42),y+r(8,15),r(4,10),1,shade) end
  end
 end
 box(0,266,640,9,path);box(0,266,640,2,sun)
 for j=1,180 do box(r(0,641),r(269,274),r(2,7),1,j%2==1 and dew or ledge) end
 for x=-8,654,14 do
  if ice and i~=7 then
   poly(path,{x,275},{x+7,277+r(4,20)},{x+13,275})
  else
   dot(x,278,12,6,leaf);dot(x-3,275,9,4,reed)
  end
  if math.abs(x-320)>197 then grass(x,266,r(26,79)) end
 end
 if lake then
  for k=1,38 do
   local x,y=r(-4,639),r(281,341)
   dot(x,y,6,5,deep);dot(x,y-1,5,4,cloud)
   line(x-4,y-3,x,y+2,ledge);line(x,y-5,x,y+2,ledge)
  end
 elseif wood then
  for x=0,640,32 do
   box(x,268,1,16,shade)
   box(x+3,271,20,1,ledge)
   box(x+19,273,7,1,sun)
   box(x+5,275,2,2,deep)
  end
 end
 for x=-10,648,14 do grass(x,360,r(14,32)+math.max(0,math.abs(x-320)-210)//4) end
 s:duration(i,1200);s:tag(row[1],i,i)
end
return s
