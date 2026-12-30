-- Flood Line, 640 x 98. Sun-bleached sand on tilted beds of red sandstone.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"wine","#502337"},{"cut","#6e2831"},{"dusk","#80303a"},
  {"brick","#963837"},{"clay","#aa4235"},{"red","#bf5037"},
  {"bluff","#d7623d"},{"chip","#e97c47"},{"apricot","#ffad5c"},
  {"golden","#ffcc74"},{"sand","#ffe59c"},{"sun","#fff3ba"}
}) do p[#p+1]=v end
local s=px.sprite{w=640,h=98,palette=p}
local c=s:cel("terrain",1)
local seed=737
local function pick(n)
  seed=seed*16807%2147483647
  return seed%n
end
local function stroke(x,y,n,color)
  for i=0,n-1 do c:px((x+i)%640,y,color) end
end

-- Each slab has an independent fault angle, split height and slope.
local strata={"wine","cut","dusk","brick","clay","red","bluff","chip"}
c:fill(0,8,640,90,"wine")
local faults={
  {-32,23,56,18,4},{36,34,72,24,5},{115,18,51,13,4},
  {164,30,66,33,5},{268,21,54,19,4},{351,32,63,15,4},
  {399,14,55,17,5},{468,29,71,29,4},{562,21,48,8,5},
  {608,23}
}
for i=1,#faults-1 do
  local a,b=faults[i],faults[i+1]
  for y=18,94 do
    local depth=(y-18)/76
    local function edge(t)
      return t[1]-math.floor(depth*t[2]+math.sin(depth*11+t[1])*1.5)
    end
    local l,r=edge(a),edge(b)
    local notch=pick(5)==0 and 1 or 0
    for x=l+1+notch,r-1 do
      local u=(x-l)/(r-l)
      local d=y-a[3]+u*a[4]+math.sin(x*.15)+math.sin(x*.34)*.6
      local crest=22+math.sin(x*.088)*1.5+math.sin(x*.24)*.6
      local k=a[5]
      if u<.17+depth*.14+math.sin(i*4)*.11+math.sin(y*.34)*.014 then k=k+1 end
      local vein=math.sin(x*.061+y*.14)+math.sin(x*.23+y*.52)*.36
      if vein>.89 and d>6 then k=k+1 end
      if vein<-.87 and d< -3 then k=k-1 end
      if u>.74+math.sin(i)*.08 or y>80+math.sin(x*.12)*3 then k=k-1 end
      if d>0 then k=k-1 end
      if d>1 and d<4 and u<.68 then k=k+2 end
      if d<0 and d>-3 and u>.46 then k=k-1 end
      if x-l<3 then k=k+1 end
      if r-x<3+math.floor(depth*3) then k=k-2 end
      if d>=-1 and d<.8 and (i%3~=2 or u>.29) then k=1 end
      if y<crest then k=u<.65 and 7 or 5 end
      if y<crest-1 and u<.35 then k=8 end
      c:px(x%640,y,strata[math.max(1,math.min(8,k))])
    end
  end
end
-- Narrow seams of iron stain, following the dip.
for i=1,190 do
  local x,y=pick(640),27+pick(64)
  local color=pick(3)==0 and "clay" or "brick"
  for j=0,pick(12)+2 do
    local u,v=(x+j)%640,y-j//4
    if c:get(u,v)~="wine" then
      c:px(u,v,color)
      if j<4 then c:px(u,v+1,color) end
    end
  end
end

-- The running band stays level at the back. Spalled flakes break its front.
c:fill(0,8,640,10,"sand")
c:fill(0,8,640,1,"sun")
for i=1,92 do
  local x,y=pick(640),9+pick(8)
  stroke(x,y,3+pick(21),pick(3)==0 and "golden" or "sun")
end
for x=0,639 do
  local lip=17+math.floor(math.sin(x*.16)+math.sin(x*.051)+pick(3)*.4)
  c:line(x,16,x,lip,"sand")
  c:px(x,lip+1,"golden")
  c:px(x,lip+2,"apricot")
  c:px(x,lip+3,"red")
end
for i=1,35 do
  local x,y=pick(640),16+pick(4)
  stroke(x,y,3+pick(8),"apricot")
  stroke(x-3,y+1,3+pick(5),"bluff")
  stroke(x-4,y+2,4,"brick")
end

-- Scree bank. Flat stones nest in the ochre silt at the foot of the wall.
c:fill(0,92,640,6,"red")
for i=1,145 do
  stroke(pick(640),92+pick(6),pick(13)+2,pick(3)==0 and "brick" or "bluff")
end
local function stone(x,y,w,h)
  stroke(x-1,y+1,w+5,"cut")
  for j=0,h do
    local left=(h-j)*w//(3*h)
    local right=w-(h-j)*w//(5*h)
    for u=left,right do
      local k=u<w*.68-j*.25 and "red" or "brick"
      if j<h*.52-u*.09 then k="chip" end
      if j==0 then k="apricot" end
      if u==left then k="bluff" end
      c:px((x+u)%640,y-h+j,k)
    end
  end
end
for _,v in ipairs({{18,7,5},{64,26,13},{89,14,6},{152,9,4},
  {270,35,11},{320,9,4},{387,23,7},{485,33,15},{581,11,5}}) do
  stone(v[1],93,v[2],v[3])
end
for i=1,67 do
  local w=2+pick(9)
  stone(pick(640),93+pick(4),w,1+w//3)
end
return s
