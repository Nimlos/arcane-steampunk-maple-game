-- Floating Stones, side view. Wind across the lime pasture under the island.
local palette={table.unpack((require("palette")))}
for i,hex in ipairs({
  "#20545c","#216467","#227373","#328375","#50945f",
  "#76a846","#9dc23e","#b9d938","#d3e946","#eaf35c","#fff895",
  "#ffda37","#fff8ca"
}) do palette[#palette+1]={"field"..i,hex} end
local s=px.sprite{w=640,h=90,palette=palette}
local c=s:cel("pasture",1)
local seed=83
local function roll(n)
  seed=seed*16807%2147483647
  return seed%n
end
local function put(x,y,i)
  if y>=0 and y<90 then c:px(x%640,y,"field"..i) end
end
local function round(x) return math.floor(x+.5) end
-- Upper crest, two folds in the grass and the bank below the shadow.
local slopes={
  {0,39,50,62,75},{45,42,55,64,78},{96,41,52,61,72},
  {138,37,48,58,77},{196,36,49,60,78},{223,35,47,63,80},
  {264,31,43,61,82},{312,29,44,58,85},{375,22,37,54,76},
  {428,17,29,48,73},{482,14,30,44,69},{527,17,32,49,64},
  {558,19,30,47,65},{582,24,35,52,68},{620,35,46,57,73},
  {640,39,50,62,75}
}
-- Detached steps on the lee side break up the island's cast shadow.
local shade={
  {151,45,46},{177,39,47},{188,39,52},{221,37,50},
  {239,35,55},{249,34,65},{278,33,68},{320,31,72},
  {368,28,74},{397,24,70},{440,21,63},{474,23,60},
  {512,21,58},{539,23,51},{570,28,47},{590,34,45},{610,39,40}
}
local function sample(nodes,x,k)
  for j=2,#nodes do
    local a,b=nodes[j-1],nodes[j]
    if x<=b[1] then return a[k]+(b[k]-a[k])*(x-a[1])/(b[1]-a[1]) end
  end
end
local crest,paint={},{}
for x=0,639 do
  local a,b,d,e=sample(slopes,x,2),sample(slopes,x,3),sample(slopes,x,4),sample(slopes,x,5)
  crest[x]=round(a)
  paint[x]={}
  for y=crest[x],89 do
    local u=x*math.pi/320
    local w=y+.9*math.sin(13*u+.34*y)+.55*math.sin(33*u+.7*y)
    local k=w<b and 9 or w<d and 8 or w<e and 9 or 7
    if w<a+2 or (w>b-5 and w<b-2) or (w>d+2 and w<e-3) then k=k+1 end
    if x>=151 and x<=610 then
      local top,base=sample(shade,x,2),sample(shade,x,3)
      if w>=top and w<=base then
        k=(w<top+2 or w>base-2) and 4 or w<(base+top)/2 and 3 or 2
      end
    end
    paint[x][y]=k
    put(x,y,k)
  end
end
-- Narrow strokes carried uphill. The stroke picks up the colour at its root.
for j=1,3700 do
  local x,y=roll(640),roll(90)
  local k=paint[x][y]
  if k then
    local len=2+roll(10)
    if roll(3)==0 then k=math.min(10,math.max(1,k+roll(3)-1)) end
    for i=0,len do
      put(x+i,y-math.floor(i/6),k)
      if i>2 and i<len-2 then put(x+i,y+1-math.floor(i/6),k) end
    end
  end
end
-- Backlit tips break both the skyline and the penumbra.
for y=12,89 do
  for x=0,639 do
    local k=paint[x][y]
    if k and (roll(21)==0 or (y==crest[x] and roll(4)==0)) then
      local h=1+roll(y>66 and 4 or 2)
      local tone=math.min(10,k+roll(2))
      for i=0,h do
        put(x+i,y-i,tone)
        if i<h then put(x+i+1,y-i,k) end
      end
    end
  end
end
-- Low clumps of bent sedge, with a bright shoulder on the left.
for _,bank in ipairs({{54,86,24},{136,84,38},{162,86,20},{251,89,50},
  {398,89,32},{477,83,27},{542,86,43},{599,82,27}}) do
  local x,y,r=table.unpack(bank)
  for j=1,5*r do
    local offset=roll(r)-roll(r)
    local u=x+offset
    local v=y+round(5*(offset/r)^2)+roll(6)-3
    local h=1+roll(4)
    for i=0,h do
      put(u+i,v-i,math.min(10,5+i+roll(2)))
      put(u+i+1,v-i,6+i)
    end
  end
end
for _,patch in ipairs({{14,80,30},{98,65,21},{148,82,42},{204,70,19},
  {278,78,32},{361,84,55},{432,74,25},{516,73,53},{576,58,24},{607,79,41}}) do
  local x,y,r=table.unpack(patch)
  for j=1,r do
    local u=x+roll(r)-roll(r)
    local v=y+roll(7)-3
    put(u,v,12)
    put(u+1,v,roll(3)==0 and 13 or 11)
    if roll(4)==0 then put(u+1,v-1,13) end
  end
end
return s
