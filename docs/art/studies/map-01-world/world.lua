-- Grand Aetherbridge, 468 x 268. Oblique relief chart in indigo and gold.
local palette = {}
local function ramp(prefix, colors)
  for i,hex in ipairs(colors) do palette[#palette+1]={prefix..i, "#"..hex} end
end
ramp("sea",{"101638","10264e","103560","114974","126489","16869a","36b4b1","90e4d6"})
ramp("pine",{"172b42","224750","2d6460","568363","93a85e","d6c775"})
ramp("rock",{"231e40","3e3559","655472","97829a","acc2db","f9efd6"})
ramp("sand",{"713f50","af6953","de9e62","f7ce80","fff1b7"})
ramp("iris",{"422560","79478e","b476bc","ffc4e3"})
local s=px.sprite{w=468,h=268,palette=palette}
local c=s:layer("relief")
local floor,abs,min,max=math.floor,math.abs,math.min,math.max
local seed=317
local function roll(n)
  seed=seed*48271%2147483647
  return seed%n
end

-- Interpolated noise breaks the shoreline at three different scales.
local grid={}
for i=0,65535 do grid[i]=roll(1024)/512-1 end
local function noise(x,y)
  local a,b=x%1,y%1
  local i=(floor(x)+256*floor(y))%65024
  return (grid[i]*(1-a)+grid[i+1]*a)*(1-b)+(grid[i+256]*(1-a)+grid[i+257]*a)*b
end
-- Overlapping landforms. Leave a channel between the two uplands.
local ranges={
 {85,76,62,54},{65,119,49,41},{110,109,26,29},{129,60,55,24},
 {40,98,28,66},{149,75,24,17},{182,77,30,9},{143,41,20,20},
 {78,161,27,42},{111,195,49,24},{128,215,19,23},{153,207,25,11},
 {52,176,21,15},{53,231,13,7},{185,174,16,11},{205,166,7,5},
 {242,39,11,8},{262,27,7,5},{235,250,10,5},
 {364,70,71,49},{402,100,44,55},{320,92,42,19},{398,56,35,27},
 {371,133,44,27},{421,152,23,37},{370,178,42,29},{323,199,50,21},
 {301,217,23,11},{347,220,16,17},{389,189,29,25},{282,125,17,7},
 {261,136,6,6},{317,151,11,6},{292,171,6,5},{405,225,12,5}
}
local heights={}
for y=0,267 do
  local row={}
  heights[y]=row
  for x=0,467 do
    local h=-100
    for _,r in ipairs(ranges) do
      local dx,dy=(x-r[1])/r[3],(y-r[2])/r[4]
      h=max(h,(1-math.sqrt(dx*dx+dy*dy))*min(r[3],r[4]))
    end
    row[x]=h+12*noise(x/18,y/14)+5*noise(x/6,y/5)+2*noise(x/2,y/2)+roll(8)/6
  end
end
local trees={}
for y=0,267 do
  for x=0,467 do
    local h=heights[y][x]
    local wave=noise(x/20,y/13)+noise(x/7,y/3)*.5+roll(15)/45
    local col
    if h<0 then
      local depth=6+h*.22+wave
      if h< -15 then depth=2.7+wave+.44*math.sin(y*.1+wave+x*.04) end
      col="sea"..min(8,max(1,floor(depth+(roll(27)==0 and 1 or 0))))
      if y>=4 and heights[y-4][x]>0 then
        col=({"rock2","rock3","sand1","sand2"})[1+x%4]
      elseif h> -1 then col="sea8" end
    elseif h<2 then
      col=h<1 and "sand4" or "sand3"
    else
      local shade=max(2,min(6,floor(4.7+wave*2)))
      local heath=(x<178 and y>161) or (x>360 and y>166)
      col=heath and "iris"..min(3,shade-2+roll(2)+1) or "pine"..shade
      if h>4 and roll(39)==0 and wave<.38 then trees[#trees+1]={x,y,heath} end
    end
    c:px(x,y,col)
  end
end
-- Braided rivers descend from the snow line.
local function river(path)
  for i=1,#path-1 do
    local a,b=path[i],path[i+1]
    for j=0,3 do
      c:line(a[1]+j,a[2],b[1]+j,b[2],({"pine1","sea6","sea8","sand4"})[j+1])
    end
  end
end
river{{90,48},{107,64},{99,72},{104,81},{93,87},{92,94},{107,98},{112,110},{127,112}}
river{{366,48},{380,66},{372,78},{386,89},{371,96},{372,102},{350,111},{349,121},{331,127}}
for _,t in ipairs(trees) do
  local x,y=t[1],t[2]
  local h=2+roll(5)
  local hue=t[3] and "iris" or "pine"
  c:line(x,y,x+3,y,"rock2")
  for i=0,h do
    local w=floor(i*.34)
    c:line(x-w,y-h+i,x+w,y-h+i,hue.."1")
    if i<h then c:line(x-w,y-h+i,x,y-h+i,hue..(i<h/3 and 4 or 3)) end
  end
end
-- Serrated, snow-tipped spines with a warm western face.
local function peak(x,y,h)
  local ridge=x
  for i=0,h do
    ridge=max(x-i//3,min(x+i//3,ridge+roll(3)-1))
    local left=x-floor(i*.84)-roll(2)
    local right=x+floor(i*.8)+roll(3)
    for u=left,right do
      local vein=noise((u+(u<ridge and i or -i)*.59)/3,i/12)
      local snow=i<h*(.31+vein*.22)
      local col
      if u<ridge then
        col=snow and "rock6" or (vein>.1 and "sand3" or "rock4")
        if vein<-.32 then col="rock3" end
      else
        col=snow and "rock5" or (vein>.23 and "rock3" or "rock2")
      end
      if u==right then col="rock1" elseif u==left then col="sand4" end
      if i<h-abs(u-x)*.2-roll(5) then c:px(u,y+i-h,col) end
    end
  end
end
for _,p in ipairs({
 {116,44,22},{94,49,34},{80,52,22},{62,58,32},{103,58,21},{89,62,26},
 {45,70,26},{64,71,23},{32,81,20},{43,85,18},{31,145,28},{46,149,18},
 {344,46,19},{369,51,36},{400,51,25},{355,55,24},{388,57,32},
 {412,60,21},{335,61,23},{373,63,18},{421,69,18},
 {384,198,33},{399,199,22},{369,206,25},{390,211,20}
}) do peak(table.unpack(p)) end

-- Bridge deck follows the marker overlay's quadratic route.
for x=106,297 do
  local t=(x-106)/191
  local y=floor(126-34*t-96*t*(1-t)+.5)
  local span=(x-106)%16
  local d=abs(span-8)
  local h=5+floor(d*d/8)
  c:line(x,y+2,x,y+h,"rock2")
  c:px(x,y+3,"sand3")
  c:px(x,y+h,"rock1")
  c:px(x,y+h-1,"sand2")
  if d>=6 then
    c:line(x,y+4,x,y+15,d==8 and "sand3" or d==7 and "sand1" or "rock1")
    c:line(x-1,y+16,x+2,y+16,"sea7")
  end
end
local function city(x,y,size)
  for i=-size,size do
    local a=x+i*5
    local h=5+roll(7)+(size-abs(i))*2
    if i==0 then h=h+7 end
    c:fill(a-2,y-h,5,h,"rock1")
    c:fill(a-2,y-h,3,h-1,"sand3")
    c:line(a-2,y-h,a-2,y-2,"sand5")
    for j=2,h-2,4 do c:line(a,y-j,a,y-j-1,"rock2") end
    c:poly({{a-3,y-h},{a,y-h-7},{a+3,y-h}},"iris1")
    c:line(a-3,y-h,a,y-h-7,"iris3")
    c:line(a-3,y-h,a+3,y-h,"sand4")
    c:line(a,y-h-10,a,y-h-7,"sand5")
  end
  c:line(x-size*5-3,y,x+size*5+3,y,"sand4")
end
city(89,122,3)
city(310,91,4)
city(151,70,1)
city(111,201,2)
city(322,203,2)
city(412,135,2)
city(242,39,1)
-- A brass compass rose in the southern strait.
local cx,cy=216,215
for _,r in ipairs({14,18,20}) do c:circle(cx,cy,r,r==18 and "sand3" or "sand1",false) end
for i=0,31 do
  local a=i*math.pi/16
  local function at(r)
    return {cx+floor(math.sin(a)*r+.5),cy+floor(math.cos(a)*r+.5)}
  end
  c:path({at(17),at(i%2==0 and 21 or 19)},"sand3")
  if i%4==0 then
    local len=i%8==0 and 27 or 15
    local x,y=table.unpack(at(4))
    local dx,dy=x-cx,y-cy
    local points={{cx-dy,cy+dx},at(len),{cx+dy,cy-dx},{cx,cy}}
    c:poly(points,"sand2")
    c:poly({points[1],points[2],points[4]},"sand5")
    c:path(points,"sand3",true)
  end
end
c:circle(cx,cy,5,"rock1",true)
c:circle(cx,cy,4,"sand4",false)
c:circle(cx,cy,2,"sea7",true)
c:px(cx-1,cy-1,"rock6")
return s
