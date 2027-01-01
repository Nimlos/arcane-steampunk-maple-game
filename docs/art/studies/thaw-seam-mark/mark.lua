-- Thaw Seam. Wind-cut ice and paired survey vanes, behind the path.
local palette={table.unpack((require("palette")))}
local function ramp(name,colours)
  local r={}
  for hex in colours:gmatch("%x+") do
    r[#r+1]=name..(#r+1)
    palette[#palette+1]={r[#r],"#"..hex}
  end
  return r
end
local ice=ramp("glacier","385895 2f76ac 368ebc 47accb 6dcfdd 9be7e9 c9f9f4 ecffff fff9e7")
local blue=ramp("blue","39558b 4176af 5794c7 70aedc 93c8e9 b4e2f6 d4edff f6feff fff9e7")
local rock=ramp("shale","34324b 49445a 685f6a 8f8180 b9a294 e7ccaa ffe8c1")
local gold=ramp("gilt","40283c 713b2b a55922 cc7b2a f29e21 ffc534 ffe080 fff4c9")
local leaves=ramp("turf","333445 434542 63623d 8b8b46 bec655 f5da76")
local rose=ramp("pink","66334d ab3f60 e65676 ff858c ffbfae fff2dc")
local s=px.sprite{w=580,h=245,palette=palette}
local c=s:layer("Seam")
local floor=math.floor
local function poly(col,...)
  local xy,p={...},{}
  for i=1,#xy,2 do p[#p+1]={xy[i],xy[i+1]} end
  c:poly(p,col)
end

-- Both masses recede towards the lake. Small fractured planes cut
-- through the lower slopes, long ones catch the light above them.
poly(blue[4],2,243, 4,185, 23,137, 24,112, 53,74, 56,60, 127,28, 143,29, 180,5, 212,2, 175,76, 158,100, 163,138, 158,188, 168,200, 178,227, 204,243)
poly(blue[4],307,243, 351,210, 377,197, 382,173, 403,147, 420,112, 399,66, 438,44, 451,23, 484,4, 514,3, 505,44, 540,22, 532,82, 568,118, 577,243)
local function plane(r,t,...) poly(r[t],...) end
local function I(...) plane(ice,...) end
local function B(...) plane(blue,...) end
-- Upper lip of left overhang
B(6,24,112,53,74,56,60,127,28,143,29,180,5,212,2,169,26,105,78)
B(8,24,112,56,60,127,28,85,54,104,48,57,79)
B(9,53,74,56,60,127,28,85,53)
B(3,24,112,74,69,106,65,194,12,168,51,86,115,23,137)
I(5,74,69,140,31,200,7,171,35,142,40)
I(7,74,69,143,29,180,5,212,2,158,21)
B(9,92,58,143,29,180,5,212,2,165,14)
B(5,140,31,173,16,142,40,107,55)
I(2,106,65,212,2,177,70,113,160,63,193)
I(4,106,65,173,30,125,94,63,136,35,128)
I(5,46,124,106,65,173,30,130,62)
I(6,73,109,130,62,165,45,71,122)
B(3,4,185,23,137,74,69,62,119,30,200)
B(5,23,137,74,69,46,120,23,161)
B(6,14,161,23,137,45,107)
B(5,30,200,62,119,108,93,76,175)
B(6,41,169,62,119,108,93,61,143)
B(3,76,175,108,93,165,45,116,132)
I(3,89,158,131,84,165,45,123,128)
I(1,101,171,145,86,166,54,178,41,141,127)
I(2,117,151,154,83,166,54,137,134)
I(5,117,151,166,54,192,15,155,122)
I(7,117,151,151,76,180,34,152,95)
I(4,151,120,180,34,212,2,175,76,158,100)
I(6,158,100,193,23,212,2,175,76)
I(8,163,93,201,21,212,2,175,76)
-- Crushed foot of the icefall
B(5,4,185,30,170,23,206)
B(3,14,243,42,183,83,153,163,118,117,243)
B(6,14,243,42,183,83,153,163,118,108,159)
B(8,42,183,83,153,163,118,102,152,69,162)
B(4,14,243,108,159,83,243)
B(5,48,229,108,159,91,188)
I(3,83,243,108,159,163,118,135,212)
I(5,83,243,108,159,143,132)
I(6,111,163,143,132,107,194)
I(2,106,243,163,118,158,188,168,200,178,227,204,243)
B(4,106,243,163,118,122,243)
B(6,106,243,155,133,126,180)
B(5,137,243,158,156,158,188)
B(3,168,200,178,227,204,243,160,243)
B(7,158,188,168,200,178,227,204,243,174,229)

-- Right cliff. A dark cleft under the cornice and two sunlit shear faces.
I(3,399,66,438,44,451,23,484,4,420,112)
I(5,399,66,433,59,420,112)
I(7,399,66,438,44,433,59)
B(8,399,66,438,44,451,23,435,53)
B(4,420,112,438,44,451,23,484,4,514,3,466,83,403,147)
B(6,420,112,451,23,484,4,453,54)
B(7,420,112,469,36,484,4,514,3,450,86)
B(9,421,111,467,44,484,4,514,3,486,24,472,47)
B(8,403,147,420,112,450,86,431,119)
I(2,469,68,514,3,505,44,494,99,405,231)
I(3,487,74,514,3,505,44,451,153)
I(1,494,84,505,44,540,22,460,164)
I(4,451,153,506,46,540,22,532,82,482,161)
I(6,485,86,506,46,540,22,517,56)
B(5,452,243,480,134,532,82,568,118,577,243)
B(6,512,174,532,82,555,114)
B(3,532,82,568,118,566,163)
B(7,480,134,532,82,509,121)
I(3,350,243,382,173,403,147,469,68,441,168,406,243)
I(5,382,173,403,147,469,68,438,132)
I(6,403,147,469,68,452,111)
I(8,403,147,469,68,453,96)
I(4,382,173,438,132,406,243)
I(6,382,173,438,132,396,187)
B(6,307,243,351,210,377,197,382,173,403,147,391,197,348,243)
B(8,307,243,351,210,377,197,382,173,403,147,385,176,381,199,341,222)
B(4,351,243,392,191,438,149,416,243)
B(6,357,239,392,191,438,149,402,199)
B(8,369,226,392,191,438,149,412,180)
B(5,401,243,438,149,429,206)
I(2,450,172,476,126,503,92,470,172)
B(4,424,233,449,166,506,110,482,179)
B(6,438,198,449,166,506,110,462,169)

-- Striae run with the cleavage, broken up by pockets of trapped air.
local seed=524
local function rand(n)
  seed=seed*16807%2147483647
  return seed%n
end
local index={}
for _,r in ipairs({ice,blue}) do
  for i,key in ipairs(r) do index[key]={r,i} end
end
for j=1,3700 do
  local x,y=rand(580),rand(245)
  local key=c:get(x,y)
  local a=index[key]
  if a and a[2]<8 then
    local slope=({.31,.45,.79,1.35})[rand(4)+1]
    local h=rand(10)+1
    local delta=rand(3)==0 and -1 or 1
    if j%12==1 then h=h+16 end
    for v=0,h do
      local u=floor(v*slope)
      for k=0,floor((h-v)/5) do
        if c:get(x+u+k,y-v)==key then
          c:px(x+u+k,y-v,a[1][math.max(1,a[2]+delta)])
        end
      end
    end
  end
end
local function icicle(x,y,h)
  I(6,x-4,y,x+3,y,x,y+h)
  I(8,x-3,y,x-1,y+1,x,y+h)
  c:line(x,y+h-5,x,y+h,ice[8])
end
icicle(203,9,26)
icicle(196,24,16)
icicle(177,64,28)
icicle(170,78,13)
icicle(161,136,35)
icicle(403,66,33)
icicle(410,65,21)
icicle(415,62,12)
icicle(381,177,25)

-- Shale shoulders carrying the brass feet.
local function stone(x,y,w,h)
  local l,r=x-w,x+w
  local a,b=x-floor(w*.5),x+floor(w*.48)
  local m=y+floor(h*.36)
  poly(rock[2],l,y+h,l+2,m,a,y,b,y+2,r,m+4,r,y+h)
  poly(rock[4],l,y+h,l+2,m,a,y,b,y+2,x,m+4)
  poly(rock[3],x,m+4,b,y+2,r,m+4,b-4,y+h,l+3,y+h)
  poly(rock[5],l+2,m,a,y,b,y+2,x,m+4)
  poly(rock[6],l+2,m,a,y,b,y+2,a+1,y+3)
  poly(rock[4],x,m+4,b,y+2,b-6,m+8,l+3,y+h)
  c:line(a,y,a+4,y,rock[7])
end
poly(rock[2],4,244,4,239,183,243,361,240,432,205,558,147,576,153,576,244)
stone(29,190,27,53)
stone(82,212,37,31)
stone(60,210,29,33)
stone(551,115,26,128)
stone(511,143,45,100)
stone(495,144,26,21)
stone(479,172,36,71)
stone(437,199,32,44)
stone(402,223,29,20)
stone(543,173,32,70)
stone(513,202,37,41)
stone(561,222,16,21)
stone(43,229,17,14)
stone(96,235,16,8)
stone(550,191,24,17)
stone(463,216,24,27)
stone(411,236,16,7)
stone(490,230,20,13)
for i=1,840 do
  local x,y=rand(580),115+rand(129)
  local col=c:get(x,y)
  for t=2,5 do
    if col==rock[t] then
      local shade=rock[t+(rand(2)==0 and -1 or 1)]
      local length=rand(8)+1
      for u=0,length do
        local v=floor(u*.75)
        if c:get(x+v,y-u)==col then c:px(x+v,y-u,shade) end
      end
    end
  end
end

-- Twin-tailed vanes. The ring sights keep a clear centre.
local function marker(x,y,h)
  local t=y-h
  local function band(offset,w,n)
    c:fill(x-w,offset,w*2+1,n,gold[1])
    c:fill(x-w+1,offset,w*2-1,n-1,gold[3])
    c:line(x-w+1,offset,x+w-1,offset,gold[6])
    c:line(x-1,offset,x-1,offset+n-2,gold[8])
  end
  c:fill(x-2,t,5,h,gold[1])
  c:fill(x-1,t,3,h,gold[3])
  c:fill(x-1,t,1,h,gold[7])
  c:line(x,t+9,x,y-18,gold[5])
  for i=-1,1,2 do
    c:line(x+i*3,y-14,x+i*9,y-1,gold[1])
    c:line(x+i*3-1,y-14,x+i*9-1,y-1,gold[5])
  end
  band(y-10,5,9)
  band(y-15,4,5)
  band(y-23,3,4)
  band(y-3,10,5)
  band(t+15,3,4)
  band(t-1,3,4)
  c:circle(x,t-10,7,gold[1])
  c:circle(x,t-10,6,gold[5])
  c:circle(x,t-10,5,gold[2])
  c:line(x-9,t-10,x+9,t-10,gold[1])
  c:line(x-7,t-11,x+7,t-11,gold[7])
  c:line(x,t-23,x,t-3,gold[2])
  c:line(x-1,t-20,x-1,t-5,gold[6])
  c:circle(x,t-10,2,gold[2],true)
  c:circle(x,t-11,1,gold[8],true)
  -- Taper the two streamers separately past their shared fold.
  for u=3,75 do
    local yy=t+5+floor(.136*u+2.6*math.sin(u*.114+2.9))
    local w=floor(6-u*.064)
    local gap=math.max(0,floor((u-27)*.11))
    for v=-w,w do
      local value=v==-w and 7 or v==w and 3 or v<0 and 6 or 5
      if u<10 and v>=0 then value=value-2 end
      if v<0 or u<66 then
        c:px(x+u,yy+v+(v<0 and -gap or gap),gold[value])
      end
    end
  end
end
marker(59,209,94)
marker(493,144,82)

-- Cushions form a low, continuous strip through the open lake window.
local function cushion(x,y,r,petals)
  c:ellipse(x,y,r,6,leaves[1],true)
  for k=1,2*r do
    local u=rand(2*r)-r
    local v=floor(5*u*u/(r*r))-4+rand(5)
    c:circle(x+u,y+v,2,leaves[2+rand(3)],true)
    c:line(x+u,y+v,x+u+1,y+v-2,leaves[5])
  end
  for k=1,r do
    local u=rand(2*r)-r
    local xx,yy=x+u,y+floor(5*u*u/(r*r))-6+rand(4)
    c:circle(xx,yy,2,petals[2],true)
    c:fill(xx-2,yy-1,4,2,petals[3])
    c:fill(xx-1,yy-2,2,2,petals[4])
    c:line(xx-1,yy-2,xx,yy-2,petals[5])
    c:px(xx,yy,petals[6])
  end
end
local yellow={gold[2],gold[3],gold[5],gold[6],gold[7],gold[8]}
for x=19,566,17 do
  local y=math.min(244,224+floor(math.abs(x-59)*.21),251-floor((x-340)*.46))
  cushion(x,y-rand(6),11+rand(5),rand(3)==0 and yellow or rose)
end
for _,pt in ipairs({{19,224},{30,208},{83,224},{384,238},{427,212},{445,210},{466,201},{480,162},{501,158},{490,184},{504,169},{523,152},{546,143},{564,129}}) do
  cushion(pt[1],pt[2],12,rose)
end
return s
