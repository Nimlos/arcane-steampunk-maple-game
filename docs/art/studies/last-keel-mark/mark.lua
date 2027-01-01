-- Last Keel. The cut at x=0 continues offstage, the trestles rest at y=230.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"ink","#302336"},{"tar","#413043"},{"cold","#544458"},{"oak","#76505a"},
  {"grain","#966458"},{"cut","#bf8970"},{"salt","#deac85"},
  {"burnt","#694045"},{"copper","#99604b"},{"bronze","#c58955"},
  {"gold","#eabc77"},{"shine","#ffeead"},{"flame","#fff7ca"},
  {"lamp","#ffdb76"},{"amber","#f7a94b"},{"lit","#d97436"},
  {"rust","#8b3c39"},{"red","#b54d3d"},{"vermilion","#d36347"},
  {"chip","#f08e66"},{"lilac","#866c7c"},{"putty","#ad8580"},
  {"pink","#d3a89a"},{"cream","#ebcaba"},{"ivory","#ffead0"},
  {"ice","#8b9bcf"},{"frost","#c4cef1"},{"snow","#eff1ff"},
  {"smoke","#696580"},{"haze","#918ca5"},{"pearl","#b7afbf"},
  {"cloud","#dbd3d5"},{"wine","#482952"},{"mana","#773c94"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=405,h=230,palette=palette}
local c=s:layer("Sleeping hull")
local cubic=require("arcane.curves").cubic
local sin,cos,floor,sqrt,abs=math.sin,math.cos,math.floor,math.sqrt,math.abs
local wood={"ink","tar","cold","oak","grain","cut","salt"}
local metal={"ink","burnt","copper","bronze","gold","shine"}
local white={"tar","cold","lilac","putty","pink","cream","ivory"}
local paint={"tar","burnt","rust","red","vermilion","chip","salt"}
local function pick(r,t) return r[math.min(#r,math.max(1,floor(t+.5)))] end
local function arc(x,y,a,b,d,e,u,v) return cubic({x,y},{a,b},{d,e},{u,v},360) end
local function band(path,colors,across)
  for i,t in ipairs(colors) do
    local offset=i-math.ceil(#colors/2)
    local pts={}
    for j,p in ipairs(path) do
      pts[j]={p[1]+(across and offset or 0),p[2]+(across and 0 or offset)}
    end
    c:path(pts,t)
  end
end
local function bolt(x,y)
  c:circle(x,y,1,"ink",true):px(x,y,"bronze"):px(x,y-1,"shine")
end
local function cap(x,y,w)
  c:ellipse(x+w*.5,y,w*.5,2,"ice",true):line(x+2,y-1,x+w-2,y-1,"frost")
  c:line(x+3,y-2,x+w*.7,y-2,"snow")
end
local function beam(x,y,u,v,r,light)
  for j=y,v do
    for k=-r,r do
      local a=k+sin(j*.17+k*.3)*.65
      local n=light+.65*sin(a*2)+.4*sin(j*.32+a)-.75*k/r
      if k==1-r then n=n+1 elseif k>r*.6 then n=n-1 end
      c:px(x+k+(u-x)*(j-y)/(v-y),j,abs(k)==r and "ink" or pick(wood,n))
    end
  end
end

-- Shadowed feet under the keel, far stringers and the far halves of the hoops.
for _,x in ipairs({22,116,194,286}) do
  beam(x,154,x-24,229,6,2.4)
  beam(x,156,x+30,229,5,2.7)
end
local slat={"ink","oak","cold","tar","ink"}
for _,y in ipairs({26,46,89,108,124}) do
  band(arc(0,y,62,y+2,123,y+11,217,y+8),slat)
end
for i=0,5 do
  local x=i*33-10
  band(arc(x,25+i*3,x-29,30,x-41,81,x-22,140),{"ink","cold","tar","tar","ink"},true)
end

-- Short length of glass lift line, now stopped.
c:fill(51,0,14,54,"ink"):fill(53,0,10,52,"smoke"):fill(55,0,3,51,"haze")
c:fill(53,15,10,36,"wine"):fill(55,16,5,30,"mana"):line(54,10,54,30,"frost")
for _,y in ipairs({6,29}) do
  c:fill(49,y,18,6,"ink"):fill(50,y+1,16,3,"copper"):fill(52,y+1,6,3,"gold")
  c:line(53,y+1,55,y+1,"shine")
end

-- Wheelhouse. The lamp still burns behind the missing glass of the main deck.
beam(154,65,154,144,6,2.8)
beam(215,65,215,131,5,2.8)
c:fill(141,32,104,57,"ink")
for i=0,11 do beam(146+8*i,32,146+8*i,81,4,3.8-.02*abs(i*8-32)) end
for _,w in ipairs({{150,43,12,22},{202,52,30,17}}) do
  local x,y,width,h=table.unpack(w)
  c:fill(x-2,y-2,width+4,h+5,"ink"):fill(x,y,width,h,"lit")
  c:fill(x,y+3,width,h-5,"amber"):fill(x+1,y+h-7,width-2,5,"lamp")
  for i=x+5,x+width-1,6 do
    c:line(i,y,i,y+h,"burnt"):line(i-2,y,i,y+3,"burnt"):line(i,y+3,i+2,y,"burnt")
  end
  c:line(x,y+8,x+width,y+8,"burnt"):line(x-2,y+h+2,x+width+1,y+h+2,"cut")
end
band({{137,82},{247,82}},{"ink","cut","grain","oak","burnt","ink","tar","ink"})
local roof=arc(130,30,152,15,178,17,197,31)
for _,p in ipairs(arc(197,31,220,48,244,48,258,42)) do roof[#roof+1]=p end
for _,p in ipairs(roof) do c:line(p[1],p[2],p[1],p[2]+9,"tar") end
band(roof,{"frost","ice","ink","cut","grain","oak","burnt","ink","ink"})
for i=2,#roof,26 do
  local p=roof[i]
  cap(p[1]-3,p[2]-5,8+i%6)
end
for _,x in ipairs({132,181,255}) do
  local y=x==255 and 43 or x==181 and 23 or 29
  c:fill(x-2,y-3,6,7,"ink"):fill(x-1,y-2,4,5,"bronze")
  bolt(x,y)
end
c:line(176,23,176,42,"bronze")
c:circle(176,51,11,"copper",true):circle(176,51,9,"lit",true)
c:fill(169,42,15,19,"ink"):fill(170,44,13,15,"bronze"):fill(171,45,11,13,"amber")
c:ellipse(176,52,4,6,"lamp",true):ellipse(176,52,3,5,"flame",true)
c:line(170,51,182,51,"bronze"):line(173,44,173,58,"copper"):line(180,44,180,58,"copper")
c:line(168,43,184,43,"gold"):line(170,59,182,59,"gold")
c:circle(176,62,2,"ink",true):px(176,62,"gold")

-- Open deck. The uprights flare outward, then return to the same fastenings.
band(arc(0,131,62,146,153,129,211,113),{"ice","ink","grain","oak","tar","ink","tar","tar","ink"})
band(arc(0,16,43,18,82,22,125,42),slat)
for i=0,4 do
  local x=i*32-8
  local y=14+math.floor(i^1.4*4)
  local foot=148-i*i
  for k=-5,5 do
    local path=arc(x,y+k,x+46+k,y+7+k,x+51+k,foot-40,x+37+k,foot)
    for j=2,#path do
      local a,b=path[j-1],path[j]
      local n=5-.004*j-.17*k+.48*sin(k*2+j*.061)+.36*sin(k+j*.11)
      if k==-4 then n=n+1.1 elseif k>=3 then n=n-1 end
      c:line(a[1],a[2],b[1],b[2],abs(k)==5 and "ink" or pick(wood,n))
    end
  end
  band(arc(x,y-6,x+6,y-6,x+14,y-3,x+18,y),{"snow","frost","ice"})
  band({{x+42,foot-17},{x+36,foot+2}},{"ink","gold","bronze","copper","burnt","ink"},true)
  bolt(x+42,foot-14)
end

-- Enamel plates around the prow. Cut the red back to ivory in broad patches.
local top,base={},{}
local function profile(dst,path)
  for _,p in ipairs(path) do dst[p[1]]=p[2] end
end
profile(top,arc(0,142,54,151,117,164,179,117))
profile(top,arc(179,117,215,89,222,64,273,64))
profile(top,arc(273,64,324,64,327,88,356,99))
profile(top,arc(356,99,360,101,361,105,361,109))
profile(base,arc(0,188,85,191,185,188,256,180))
profile(base,arc(256,180,302,176,333,142,361,109))
for x=0,361 do
  local a,b=top[x],base[x]
  for y=a,b do
    local h=y-a
    local depth=b-y
    local v=h/math.max(1,b-a)
    local wave=sin(x*.14+y*.16)+sin(x*.29-y*.12)*.76+sin(x*.8+y*.63)*.38
    local rust=wave+sin(x*.074-y*.037)*1.6+sin(x*.05+y*.037)*2.1
    local crimson=rust+2-v*6>0 or abs(h-10)<6+wave or
      (abs(depth-20)<5+wave and sin(x*.057)>.1)
    local ramp=crimson and paint or white
    local t=5.8-v*2.7+.3*wave+.28*sin(x*.37+y*.09)
    local line=(x+y*.22+sin(y*.1)*2)%13
    if line<.85 then t=t-1.1 elseif line<1.6 then t=t+.6 end
    if x>188 and x<293 and h>3 and depth>30 and y<141 then
      local u=x+y*.32
      local d=(y+x*.34)%20-10
      local curl=(u+sqrt(138-d*d)+20*math.floor((y+x*.34)/20)*.5)%22
      if curl<1.5 then t=2.2 elseif curl<3 then ramp=metal t=5 end
    end
    if depth<9 then
      ramp=wood
      t=depth==8 and 5 or depth>5 and 3.2+.45*wave or 1.8+wave*.4
    elseif depth==9 or h==1 then t=1
    elseif h==2 then t=6 end
    c:px(x,y,(y==a or y==b) and "ink" or pick(ramp,t))
  end
end
band(arc(0,142,54,151,117,164,179,117),{"ice","ink","cut","copper","burnt","ink"})
for x=1,177,6 do cap(x-2,top[x]-3,5+x%5) end
for x=210,328,4 do
  local h=top[x]
  cap(x-3,h-1,7+x%6)
  if x%5<2 then c:ellipse(x+3,h,3,3,"frost",true) end
end
for _,x in ipairs({225,236,237,251,263,266,281,284,298,305,314}) do
  c:ellipse(x,top[x]+1,5,3,"frost",true)
  cap(x-5,top[x]-2,10)
end
local gilt={"ink","shine","gold","bronze","copper","burnt","ink"}
local trim={"ink","gold","bronze","burnt","ink"}
band(arc(264,65,283,64,280,56,265,50),gilt)
band(arc(265,50,279,50,285,58,286,65),trim)
band(arc(216,162,243,156,244,131,288,126),gilt)
band(arc(234,151,248,134,259,152,252,131),trim)
band(arc(252,131,246,111,281,111,270,124),trim)
band(arc(270,124,266,128,260,119,266,120),trim)
band(arc(290,126,259,107,240,97,228,83),trim)
band(arc(308,145,328,138,339,110,354,116),trim)

-- The eye is a fogged porthole. The rim catches the last warm light.
local glass={"tar","cold","smoke","haze","pearl","cloud","snow"}
for y=-29,31 do
  for x=-29,29 do
    local r=sqrt(x*x+y*y)
    local t=4-.055*(x+y)+.32*sin(x*.52+y*.32)
    local colour
    if r<21.5 then
      local cloud=.5*sin(x*.4+y*.24)+.32*sin(x*.75-y*.4)+.35*cos(y*.71)
      local l=4.65+.028*y+.3*sin(x*.19)+cloud*.53
      if r>17 and x+y<1 then l=l-(r-17)*.41 end
      if r>19 and y>7 then l=l+1 end
      if x<0 and y<0 and r>13 and r<16 and abs(x-y)<9 then l=6.6 end
      colour=pick(glass,l)
    elseif r<23 then colour="ink"
    elseif r<24 then colour=pick(metal,7-t)
    elseif r<27 then colour=pick(metal,t)
    elseif r<28 then colour=pick(metal,t+1)
    elseif r<29 or x*x+(y-2)^2<29^2 then colour="ink" end
    if colour then c:px(307+x,104+y,colour) end
  end
end
for i=0,7 do bolt(307+25*cos(i*.7854),104+25*sin(i*.7854)) end

-- Curled whiskers and the slack safety line.
local wire={"ink","shine","bronze","ink"}
band(arc(358,98,347,85,342,112,364,104),wire)
band(arc(364,104,380,100,382,77,398,86),wire)
band(arc(398,86,410,96,393,101,397,93),wire)
band(arc(350,115,345,129,363,133,375,122),wire)
band(arc(375,122,391,106,403,125,390,125),wire)
local function rope(x,y,a,b,d,e,u,v)
  local p=arc(x,y,a,b,d,e,u,v)
  band(p,{"ink","cut","ink"})
  for i=1,361,18 do c:px(p[i][1],p[i][2],"gold") end
  bolt(x,y)
end
rope(98,65,122,96,171,103,188,75)
rope(188,75,190,103,219,75,228,83)
rope(211,82,209,111,197,111,185,117)

-- Timber cradle and bolted saddles.
for _,p in ipairs({{57,149},{131,145},{294,160}}) do
  local x,y=table.unpack(p)
  beam(x,y+3,x-37,229,5,3.8)
  beam(x,y+6,x+34,229,5,3.4)
  beam(x,y,x+2,229,10,3.9)
  for _,j in ipairs({y,208}) do
    c:fill(x-10,j,23,14,"ink"):fill(x-9,j+1,21,10,"copper")
    c:fill(x-7,j+1,9,10,"bronze"):line(x-8,j+1,x+8,j+1,"gold")
    c:line(x-8,j+11,x+10,j+11,"burnt")
    for _,k in ipairs({-6,8}) do bolt(x+k,j+4) bolt(x+k,j+9) end
  end
  cap(x-10,y,22)
end
rope(130,152,142,192,132,215,120,225)
rope(300,171,320,209,326,222,343,229)
return s
