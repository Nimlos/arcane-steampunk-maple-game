-- Ordinary Dewclaw, 64x64 side view. Review drawings based on the Glasswater
-- ordinary study. Local coordinates span 0..19 x 0..15 about anchor (32,56).
local s = px.sprite{w=64,h=64,palette=require('palette')}
local frame=0
local function draw(right,kind,p)
  frame=frame+1
  local c=s:cel('creature',frame)
  local function X(x) return right and 41-x or 22+x end
  local function dot(x,y,col) c:px(X(x),40+y,col) end
  local function line(x,y,xx,yy,col) c:line(X(x),40+y,X(xx),40+yy,col) end
  local function poly(points,col)
    local q={}
    for _,v in ipairs(points) do q[#q+1]={X(v[1]),40+v[2]} end
    c:poly(q,col)
  end
  local D,B,H,S='outline','brass','brass_l','brass_d'
  local turn=kind=='turn'
  local idle=kind=='idle'
  local chase=kind=='chase'
  local step=chase
  local defeat=kind=='defeat'
  local hurt=kind=='hurt'
  local low=defeat or hurt and p==0
  local j=p%4
  -- Same toe contacts as A. The free ankle hooks up under the shell,
  -- leading the landing one cel before the other tripod releases.
  for i=0,2 do
    local x=5+i*5
    if step then
      local toe=x-1+j
      local swing=x+({3,2,0,-1})[j+1]
      local up=(j==1 or j==2) and 1 or 0
      local near=(p<4)==(i~=1)
      line(x+1,12,swing,14-up,'leather_d')
      dot(swing,14-up,near and 'leather' or B)
      line(x,12,toe,14,D)
      dot(toe,14,near and B or S)
      dot(toe,15,D)
    else
      line(x,12,x,15,D)
      if low then dot(x-1,15,D) else dot(x,14,S) end
    end
  end
  local dip=(step and (p==0 or p==1) or turn and p==0 or hurt and p==2) and 1 or 0
  if low then
    poly({{4,11},{8,10},{12,11},{17,10},{18,10},{18,12},{15,13},{8,13},{4,12}},D)
    line(5,11,17,11,B)
    line(8,12,15,12,S)
    if right then line(15,11,17,11,H) else line(5,11,8,11,H) end
  else
    -- Flex the front of the shell while keeping the rear socket still.
    poly({{4,9+dip},{8,8+dip},{12,10},{17,9},{18,8},{18,11},{15,13},{8,13},{4,11+dip}},D)
    poly({{5,9+dip},{9,9+dip},{12,11},{16,10},{17,9},{17,11},{14,12},{8,12},{5,11}},B)
    line(8,12,14,12,S)
    if right then line(13,11,16,10,H) else line(5,9+dip,9,10+dip,H) end
  end
  local tuck=turn and ({2,2,1,0})[p+1] or hurt and p==1 and 1 or 0
  local drop=low and 2 or turn and p<2 and 1 or chase and 1 or dip
  if defeat then
    -- Lower finger buckles against the floor, then the upper folds over it.
    local y=p==0 and 11 or 12
    line(0,y+1,1,y,D)
    line(1,y,4,y,D)
    line(1,y+1,4,y+1,B)
    dot(right and 3 or 1,y+1,H)
    line(0,14,4,14,S)
    line(0,15,5,15,D)
    dot(0,14,D)
  else
    local x,y=tuck,9+drop
    line(x+1,y,x+4,y,D)
    dot(x,y+1,D)
    line(x+4,y,x+5,y+3,D)
    line(x+1,y+4,x+4,y+4,D)
    dot(x,y+3,D)
    line(x+2,y+1,x+3,y+1,H)
    line(x+2,y+3,x+3,y+3,B)
    dot(x+4,y+2,S)
    for k=0,3 do dot(x+k,y+2,nil) end
  end
  for i=0,1 do
    local x=4+3*i
    if low or hurt and p==1 then
      line(x,low and 9 or 7,x+1,low and 9 or 7,D)
      if not low then dot(x+1,8,S) end
    else
      local rise=idle and ((i==0 and p>0 and p<3) or (i==1 and p>1)) and 1 or 0
      local y=6-rise+(chase and 1 or turn and p==0 and 1 or 0)
      if chase then x=x-1 end
      line(x+1,y+1,x+1,8+dip,S)
      line(x,y,x+1,y,D)
      line(x,y+1,x+1,y+1,D)
      dot(right and x+1 or x,y,'linen_l')
    end
  end
  if low then
    -- A struck drop spreads sideways. At defeat its meniscus subsides
    -- in two stages and the glint disappears entirely.
    local y=defeat and 5+p or 5
    poly({{12,y},{16,y},{18,y+2},{18,9},{16,10},{11,10},{9,9},{9,y+2}},D)
    for row=y+1,9 do
      line(11,row,16,row,(row==9 or defeat and p==2) and 'coat_d' or 'coat')
    end
    line(10,y+2,17,y+2,defeat and p==2 and 'coat_d' or 'coat')
    if not defeat or p==0 then
      line(12,y+1,15,y+1,'coat_l')
      dot(right and 16 or 11,y+1,'linen')
    elseif p==1 then dot(right and 16 or 11,y+1,'coat_l') end
  else
    local tip=step and ((p>=1 and p<=4) and 1 or 0) or hurt and p==1 and 0 or 1
    local bend=chase and 1 or turn and p==0 and -1 or step and p==1 and 1 or 0
    local d=(step and (p==1 or p==2) or hurt and p==2) and 1 or 0
    poly({{15+bend,tip},{16+bend,tip+1},{16,3+d},{18,5+d},{18,8},{16,10},
          {12,10},{10,8},{11,5+d},{13,4+d},{14,3+d},{14+bend,tip+1}},D)
    if bend~=0 then line(15,tip+1,15,4,D) end
    poly({{15,3+d},{16,4+d},{17,5+d},{17,8},{15,9},{12,9},{11,7},
          {12,5+d},{14,5+d}},'coat')
    if bend~=0 then dot(15+bend,tip+1,'coat'); dot(15,tip+2,'coat') end
    line(13,9,16,8,'coat_d')
    if right then line(16,5+d,17,7,'coat_l'); dot(16,4+d,'linen')
    else line(12,5+d,12,7,'coat_l'); dot(13,4+d,'linen') end
  end
end
for _,right in ipairs({false,true}) do
  for _,group in ipairs({
    {'idle',4},{'turn',4},{'chase',8},{'hurt',3},{'defeat',3}
  }) do
    local first=frame+1
    for p=0,group[2]-1 do draw(right,group[1],p) end
    s:tag(group[1]..(right and '_right' or '_left'),first,frame)
  end
end
return s
