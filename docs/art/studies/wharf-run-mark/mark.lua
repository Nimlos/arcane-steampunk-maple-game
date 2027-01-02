-- Wharf Run. Warm side-on decking over open trestles, 640 x 104.
-- Repeat at floor level. Upper bevel stays continuous across the joints.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"pitch","#33202a"},{"umber","#492e32"},{"hull","#65403b"},
  {"walnut","#835047"},{"oak","#9e634b"},{"elm","#b97950"},
  {"grain","#d5925c"},{"cut","#efac67"},{"sap","#ffd185"},
  {"sun","#fff1bf"},{"patina","#815031"},{"bronze","#b47232"},
  {"gold","#eba53b"},{"glow","#ffda72"},{"plum","#32193f"},
  {"mana","#532166"},{"iris","#803592"},{"foam","#c579dd"},
  {"ray","#fbe7ff"},{"sky","#9da5c4"}
}) do palette[#palette+1] = colour end
local s = px.sprite{w=640,h=104,palette=palette}
local c = s:layer("boardwalk")
local sin, floor, abs = math.sin, math.floor, math.abs
local wood = {"pitch","umber","hull","walnut","oak","elm","grain","cut","sap","sun"}
local function hewn(t)
  return wood[math.max(1,math.min(#wood,floor(t+.5)))]
end

-- Grain curves round the knot in the cut face. u runs along the timber.
local function grain(u,v,k)
  local curl = (u-k)^2/18 + v*v
  local g = v + 3.4*v/(curl+1) + .43*sin(.12*u+v*.54)
  local tone = .45*sin(g*2.7)+.4*sin(g*1.6+.06*u)+.27*sin(g*.71+.31*u)
  if curl<.86 then return -1.7 end
  if curl<2.2 then return 1 end
  return tone
end

local function bolt(x,y)
  c:grid(x-2,y-2,{"..uu.",".usgu","uggbu",".ubu.","..u.."},
    {u="umber",s="sun",g="gold",b="bronze"})
end
local posts = {54,184,329,446,562}
for i,x in ipairs(posts) do
  for d=-1,1,2 do
    -- Knee braces disappear into the shadow cast by the top rail.
    for y=22,75 do
      for j=-8,8 do
        local u=x+d*(75-y)+j
        local light=(d==1 and 4.65 or 4.1)+grain(y,j,47+i*3)
        if j==-7 then light=6.6 elseif j>3 then light=light-1.6 end
        if y<38 then light=light-2 end
        if abs(u-x)<13 then light=light-1 end
        c:px(u,y,abs(j)==8 and "outline" or hewn(light))
      end
    end
  end
  for y=23,103 do
    for j=-10,10 do
      local light=5+grain(y,j+i-3,57+(i*19)%39)
      if j==-9 then light=7+sin(y*.43) elseif j>5 then light=light-2 end
      if y<39 then light=light-2 elseif y>92 then light=light-1 end
      c:px(x+j,y,abs(j)==10 and "outline" or hewn(light))
    end
  end
  bolt(x,73)
end

-- Brass supply line and one inspection glass in the second bay.
local function barrel(x,w,y,tones)
  for j,col in ipairs(tones) do c:fill(x,y+j-1,w,1,col) end
end
barrel(194,126,44,{"outline","patina","glow","sun","gold","bronze","patina","glow","outline"})
for x=221,294 do
  local surface=47+floor(1.2*sin(x*.145)+.5*sin(x*.29)+.5)
  for y=38,58 do
    local tone="plum"
    if y==38 or y==58 then tone="outline"
    elseif y==39 then tone="pants_l"
    elseif y==40 or y==56 then tone="sky"
    elseif y==41 then tone="iron"
    elseif y==43 then tone=(x<243 or x>273) and "ray" or "sky"
    elseif y<surface then tone="pants"
    elseif y==surface then tone="foam"
    elseif y<surface+3 then tone="iris"
    elseif y<54 then tone="mana"
    elseif y==55 then tone="coat_l" end
    if y>39 and y<56 and (x+y//3)%54==30 then tone=y<47 and "ray" or "foam" end
    c:px(x,y,tone)
  end
end
for _,x in ipairs({236,263,280}) do
  c:px(x,51,"foam")
  c:px(x+3,49,"ray")
end
local function collar(x,w,r)
  for j=-r,r do
    local a=abs(j)
    local color="bronze"
    if a==r then color="outline"
    elseif j==-r+1 or j==r-2 then color="gold"
    elseif j== -4 then color="sun"
    elseif j>=-6 and j<=-3 then color="glow"
    elseif j<0 then color="gold"
    elseif j>=3 then color="patina" end
    c:fill(x,48+j,w,1,color)
    if a<r then
      c:px(x,48+j,"outline")
      c:px(x+w-1,48+j,"umber")
      c:px(x+1,48+j,j<0 and "sun" or "gold")
    end
  end
end
for _,d in ipairs({-1,1}) do
  local x=d<0 and 218 or 297
  c:fill(x-2,23,5,16,"outline")
  c:fill(x-1,23,3,16,"patina")
  collar(x+10*d-5,11,9)
  collar(x-4,9,13)
  bolt(x,50)
  collar(x+19*d-2,5,6)
end

-- Mortised rail, joined behind the plates.
for i,x in ipairs(posts) do
  local len=(posts[i+1] or posts[1]+640)-x
  for u=0,len-1 do
    for y=11,29 do
      local light=4.75+grain(u,y-20+i%3,43+i*7)
      if y<17 then light=light-2 elseif y>26 then light=light-1.8 end
      if y==26 then light=light+.9 end
      c:px((x+u)%640,y,y==29 and "outline" or hewn(light))
    end
  end
  for y=13,34 do
    local w=(y==13 or y==34) and 10 or 12
    c:fill(x-w,y,2*w+1,1,"outline")
    if y>13 and y<34 then
      local t=y<17 and "patina" or y==33 and "patina" or "bronze"
      c:fill(x-w+1,y,2*w-1,1,t)
      if y>=18 and y<=31 then
        local stripe=(y-16)//2
        c:fill(x+2-stripe,y,3,1,"grain")
        c:px(x-stripe+1,y,"gold")
        c:px(x+9,y,"patina")
      end
      c:px(x-11,y,y<26 and "glow" or "gold")
      c:px(x+11,y,"patina")
      if y==17 or y==32 then c:fill(x-10,y,21,1,"gold") end
    end
  end
  for _,j in ipairs({-6,6}) do bolt(x+j,20) bolt(x+j,28) end
end

-- Sunlit planks. Short, irregular checks follow the end grain.
local joints={0,42,76,108,148,174,217,248,283,327,353,390,431,462,495,538,564,607,640}
for i=1,#joints-1 do
  local x,w=joints[i],joints[i+1]-joints[i]
  for u=0,w-1 do
    for y=0,12 do
      local light=6.7+.42*sin(i*7)+.5*sin((x+u)*.73+y*.25)+.38*sin(u*1.47+.4*y)
      if y==0 then light=4
      elseif y==1 or y==3 then light=9.6+.5*sin(u*.4)
      elseif y==2 then light=8.7+.45*sin(u*.3+i)
      elseif u==0 then light=1
      elseif u==1 then light=8
      elseif u==w-1 then light=4
      elseif y>9 then light=light-1.5
      elseif u==5+(i*29)%16+y//4 and y>i%5+5 then light=light-2 end
      c:px(x+u,y,y==12 and "outline" or hewn(light))
    end
  end
end
return s
