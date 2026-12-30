-- The far side of the fern gorge. Points mark the lips of the terraces
-- in camera coordinates so the four spillways can stay on a separate cel.
local p={table.unpack((require("palette")))}
local function ramp(prefix,colors)
  for i,v in ipairs(colors) do p[#p+1]={prefix..i,"#"..v} end
end
-- Cool rock to warm vapour, followed by foliage from shadow to sun.
ramp("horizon",{"80a8db","8cb7e1","9ac5e9","aed4f1","c2e2f6","cfeaf9",
                "79aed8","82bfde","94d0de","ace0d8","d0ecd2"})
ramp("upper",{"5684bf","6699cf","7baee0","96c4ed","add5f3","c3e3f7",
             "589cca","66afd1","7ac7cf","99dbce","cbe9be"})
ramp("lower",{"426ead","5088bf","659fd4","7eb6e2","9acce9","b2dff4",
             "3f87b5","479fbf","5cbbbe","98d4ac","dbed93"})
ramp("foot",{"406d9f","5487b5","649ac7","7cb1d9","90c3e1","a2d3e9",
            "407da4","4d91b3","5eaac1","76c2bb","a0dbbe"})

local s=px.sprite{w=640,h=210,frames=1,palette=p}
local c=s:cel("terraces",1)
local seed=4527
local function roll(n)
  seed=seed*48271%2147483647
  return seed%n
end
local function dab(x,y,w,ink)
  if y<35 or y>244 or x>=640 or x+w<=0 then return end
  local a=math.max(0,x)
  c:fill(a,y-35,math.min(640,x+w)-a,1,ink)
end
local function contour(points)
  local lip={}
  for i=1,#points-2,2 do
    local x,y,u,v=table.unpack(points,i,i+3)
    for a=x,u-1 do
      lip[a]=y+math.floor((a-x)*(v-y)/(u-x)+.5)
    end
  end
  return lip
end

-- Broken dark masses under the crown, then little groups of sunlit leaves.
local function thicket(x,y,w,tone,lit)
  for i=-w,w,2 do
    local a,b=x+i,y+(i*i*3)//(w*w)+roll(3)-1
    local high=lit and roll(4)>0
    local r=1+roll(3)
    for j=3,-r,-1 do
      local span=2+r-math.abs(j)
      local index=j>0 and 7 or (j>-r and 8 or 9)
      dab(a-span//2,b+j,span+roll(2),tone..index)
    end
    if roll(5)==0 then
      for j=3,roll(9)+4 do
        dab(a,b+j,1,tone..7)
        if roll(3)==0 then dab(a-1,b+j,1,tone..8) end
      end
    end
    dab(a-1,b-r,2,tone..(high and 10 or 9))
    dab(a-2,b-r+1,1,tone..(high and 11 or 10))
    if high then dab(a-1,b-r-1,1+roll(2),tone..11) end
    if roll(3)==0 then dab(a+1,b,1,tone..9) end
  end
end

local function terrace(tone,points,height)
  local edge=contour(points)
  -- Broad ledges cast short shadows. Fade the fluted faces into spray below.
  local width,darkness,step=0,0,0
  for x=points[1],points[#points-1]-1 do
    if width==0 then
      width=3+roll(9)
      darkness=roll(3)
      step=roll(6)
    end
    local top=edge[x]
    local depth=height+step+roll(4)+math.floor(4*math.sin(x*.16)+5*math.sin(x*.077))
    local shine=width==1 and 1 or 0
    local start=top+roll(3)-3
    local crease=roll(5)
    for y=top,math.min(244,top+depth) do
      local dy=y-start
      local erosion=math.floor(3*math.sin(x*.43+dy*.2))+roll(4)
      local value=math.min(5,1+(5*math.max(0,dy+erosion))//depth+shine)
      if dy>2 and dy<depth-9 and darkness==0 then value=value+1 end
      if dy<crease then value=1 end
      if dy>depth-8+roll(5) then value=6 end
      dab(x,y,1,tone..value)
    end
    if top+depth<244 then c:fill(x,top+depth-34,1,244-top-depth,tone..6) end
    width=width-1
  end
  for layer=1,2 do
    local x=points[1]
    while x<points[#points-1] do
      local w=3+roll(7)
      local rise=math.floor(2*math.sin(x*.15)+2*math.sin(x*.074))
      if layer==1 then
        thicket(x,edge[x]-3-rise,w,tone,roll(3)>0)
        x=x+w+roll(11)
      else
        thicket(x,edge[x]+1,w,tone,rise<1 and roll(3)>0)
        x=x+w+roll(4)
      end
    end
  end
end

terrace("horizon",{0,53,84,66,140,79,202,99,241,88,299,77,339,79,
  386,96,418,104,438,86,457,74,483,61,516,55,553,43,640,45},46)
terrace("upper",{0,71,79,86,124,85,155,91,193,118,221,108,276,88,
  311,94,363,112,402,126,424,118,440,94,450,85,467,85,476,81,
  482,74,500,67,506,62,519,62,531,56,550,52,566,51,604,61,640,55},34)
terrace("lower",{0,96,59,105,98,118,139,112,179,128,201,125,236,132,
  264,121,283,117,322,123,340,131,383,124,405,132,425,135,433,133,
  441,125,455,118,467,115,480,110,487,107,500,107,510,100,
  522,98,533,102,538,112,548,112,563,107,581,94,640,82},44)
terrace("foot",{0,123,52,139,100,158,150,146,209,165,245,149,287,145,
  350,157,389,162,425,174,443,171,462,160,489,153,518,145,
  538,142,558,147,586,132,640,120},62)
return s
