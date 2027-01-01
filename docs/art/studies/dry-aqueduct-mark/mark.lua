-- Six dry spans and a sheared joint. All coordinates are local to the elevation.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"wine","#713f48"},{"maroon","#8f4e4a"},{"umber","#ac5c4c"},
  {"brick","#c37155"},{"red","#d9895e"},{"clay","#ea9e69"},
  {"sand","#f8b679"},{"sun","#ffd78e"},{"cream","#ffeab0"},
  {"deep","#3e5b61"},{"jade","#488681"},{"sea","#65b39d"},{"foam","#a1dfba"},
  {"brown","#62312b"},{"burnt","#914726"},{"bronze","#b66524"},
  {"honey","#e6932c"},{"gold","#ffc552"},{"spark","#fff4bb"},
  {"thorn","#6b5340"},{"sage","#8a8048"},{"bud","#c3ac55"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=556,h=228,palette=palette}
local c=s:layer("aqueduct")
local floor,abs,sin,sqrt=math.floor,math.abs,math.sin,math.sqrt
local stone={"wine","maroon","umber","brick","red","clay","sand","sun","cream"}
local function hue(t)
  return stone[math.max(1,math.min(9,floor(t+.5)))]
end
-- Chipped courses. Stagger the short vertical seams across the piers.
local function rock(x,y,t)
  local course=(y+3)//13
  local seam=(x+course*13)%24
  local h=(y+3)%13
  local wear=sin(course*17+(x+course*13)//24*7)
  t=t+.56*wear+.33*sin((x+y//4)//4*7+y//3*11)
  if h==12 and seam<17 or seam==0 and h>3 then t=t-1.1
  elseif h==0 and seam<14 or seam==1 and h>5 then t=t+.72 end
  if h+seam<4 and wear>.1 then t=t-1.3 end
  return hue(t)
end
local function band(l,r,y)
  for x=l,r do
    local joint=(x+y)%18==0
    for j,k in ipairs({3,8,6,5,3,2}) do
      c:px(x,y+j-1,hue(k-(x>r-5 and 2 or 0)-(joint and 2 or 0)))
    end
  end
end
local function niche(x,y,w,h)
  for i=-w,w do
    local a=floor(w-sqrt(w*w-i*i))
    for j=a,h do
      local t=(j==a or i==-w) and 2 or i==w and 7 or i<0 and 3 or 4
      c:px(x+i,y+j,hue(t))
    end
  end
end
local function star(x,y)
  for u=-7,7 do
    for v=-7,7 do
      local k=abs(u)+abs(v)
      local col=u+v<0 and "umber" or "sun"
      if k<6 then
        col=u<0 and (v<0 and "foam" or "sea") or (v<0 and "jade" or "deep")
      elseif k==6 then col="deep" end
      if k<=7 then c:px(x+u,y+v,col) end
    end
  end
  c:px(x,y,"foam")
end
local function bay(a,b)
  local m=(a+b)/2
  local r=(b-a)/2-8
  for x=a,b do
    for y=13,74 do
      local dx,dy=(x-m)/r,(75-y)/39
      local d=sqrt(dx*dx+dy*dy)
      local t=4.4+.03*(y-34)
      if d<1.31 then
        local v=(.5+math.atan(dx,dy)*15/math.pi)%1
        t=5.1+dx*.7+.4*sin(floor(math.atan(dx,dy)*15/math.pi+.5)*8)
        if d<1 then t=1.6+dx*.6
        elseif d<1.035 or d>1.27 then t=2.2
        elseif d>1.23 then t=7
        elseif v<.08 then t=3 elseif v<.17 then t=6 end
      end
      if d>=.86 then c:px(x,y,d>1.31 and rock(x,y,t) or hue(t)) end
    end
  end
  for x=a+14,b-10,8 do niche(x,17,3,9) end
  band(a,b,10)
  band(a,b,27)
end
local function pier(x)
  for y=9,225 do
    local w=y<82 and 8 or y<171 and 10 or y<199 and 11 or 13
    for u=-w,w do
      local k=5.65+sin(x*.5+y*.035)*.52
      if y<27 or y>78 and y<86+u//3 or y>170 and y<178 then k=k-1.55 end
      if y>140 and (u+y)%43<13 then k=k-.75 end
      if x<220 and y>89+x*.30+u*.71 and y<152+x*.27+u*.71 then k=k-1.42 end
      if u>w-6 then k=k-2.45
      elseif u==-w then k=k-1.7
      elseif u<=2-w then k=k+1.4 end
      c:px(x+u,y,rock(x+u,y,k))
    end
  end
  niche(x-2,85,4,19)
  band(x-10,x+10,7)
  band(x-10,x+10,27)
  band(x-12,x+12,74)
  band(x-12,x+12,170)
  band(x-14,x+14,196)
  star(x,20)
  star(x,41)
end
for _,group in ipairs({{17,84,151,218,285},{381,461,538}}) do
  for i=2,#group do bay(group[i-1],group[i]) end
  for _,x in ipairs(group) do pier(x) end
end

-- The spalled left bank exposes the ends of the old braces.
for y=5,73 do
  local edge
  if y<10 then edge=309-y//3
  elseif y<25 then edge=305-(y-10)//2
  elseif y<54 then edge=295+(y//5)%3
  else edge=296+(y-54)//2 end
  for x=280,edge do
    local k=x>edge-5 and 2 or x>edge-9 and 4 or 6
    if y<9 and x<297-y then k=3 end
    c:px(x,y,rock(x,y,k))
  end
end
c:poly({{282,13},{294,4},{306,4},{304,9},{298,10},{294,16},{288,16}},"red")
c:path({{282,13},{294,4},{306,4}},"sun",false)
c:poly({{281,73},{292,65},{302,65},{307,53},{312,50},{309,74}},"umber")
c:path({{282,73},{293,65},{302,65},{307,53},{312,50}},"sand",false)
c:poly({{284,72},{289,58},{292,57},{298,69},{299,73}},"clay")
band(273,310,74)
c:poly({{296,80},{309,80},{308,88},{303,90},{303,95},{295,98}},"maroon")
c:path({{297,22},{303,24},{301,35},{305,43},{298,52}},"wine",false)
c:path({{296,45},{307,35},{311,36}},"wine",false)
c:path({{277,15},{280,14},{279,24},{286,31},{283,34},{284,45},{280,49}},"umber",false)
c:path({{287,31},{284,34},{285,40}},"sun",false)
c:path({{298,10},{293,12},{291,22},{288,23},{288,30}},"maroon",false)
c:path({{151,109},{145,116},{146,120},{141,123}},"umber",false)
c:path({{458,81},{462,85},{460,90},{467,98},{466,103},{471,105}},"maroon",false)

-- Worn tiles on the receiving side.
for x=389,450 do
  for y=16,26 do
    local a=abs(y-21)+abs((x-392)%14-7)
    if a<7 then
      local worn=sin(x//3+y//3*11)
      if worn<.6 then c:px(x,y,a==6 and "umber" or worn<0 and "jade" or "sea") end
    else
      c:px(x,y,rock(x,y,3.8))
    end
  end
end
-- C-shaped flanged mouth. The inner channel stays open to the canyon.
local metal={"brown","burnt","bronze","honey","gold","sun","spark"}
for y=2,60 do
  local v=(y-31)/29
  local bow=sqrt(1-v*v)
  local left=math.floor(351+15*sqrt(math.max(0,1-((y-31)/21)^2)))
  if y<5 or y>57 then left=left+4 end
  local right=360+math.floor(24*bow)
  for x=left,right+4 do
    local a,b=x-left,right-x
    local t=4.25-v*2+.42*sin(y*.47)
    if b<0 then t=b==-1 and 2 or b==-3 and 4 or 1
    elseif b==0 or b==4 or a==0 then t=1
    elseif b<4 then t=3-v*2
    elseif a==1 or a==5 then t=6-v
    elseif a<5 then t=2.5+v
    elseif a==6 then t=5-v
    elseif a==7 then t=2-v end
    if y==9 or y==10 then t=t+2 end
    c:px(x,y,metal[math.min(7,math.max(1,floor(t+.5)))])
  end
end
for _,p in ipairs({{364,7},{373,16},{377,28},{376,40},{369,51},{361,56}}) do
  local x,y=table.unpack(p)
  c:circle(x,y+1,2,"brown",true)
  c:circle(x,y,2,"bronze",true)
  c:circle(x-1,y-1,1,"gold",true)
  c:px(x-1,y-1,"spark")
end
-- Scrub rooted in seams, with longer trailing stems in the lee of the break.
local function scrub(x,y,n)
  for i=-n,n,2 do
    local h=floor(2+(.53+.5*sin(i*8+x))*(n-abs(i))*2)
    c:line(x+i,y,x+i-2,y+h,"thorn")
    for j=0,h,3 do
      local u=x+i-j//6
      local v=y+j-2
      c:circle(u-1,v+2,2,"thorn",true)
      c:circle(u-2,v,1,j<5 and "sage" or "thorn",true)
      c:line(u,v+1,u+1,v,j<4 and "bud" or "sage")
      if j<3 then c:line(u-3,v-1,u-2,v-2,"bud") end
    end
  end
end
scrub(77,10,5)
scrub(215,9,7)
scrub(266,28,8)
scrub(284,73,4)
scrub(458,29,11)
scrub(542,10,4)
scrub(156,171,8)
scrub(93,197,5)
c:outline("wine")
return s
