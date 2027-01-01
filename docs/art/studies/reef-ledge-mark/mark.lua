-- Sunlit fossil shelf. A single side-on landing at native 128 x 34.
local palette = {table.unpack((require("palette")))}
for i, hex in ipairs({
  "#573f52", "#875759", "#b47c73", "#d49c90", "#e3bba4", "#f6d2b5",
  "#ffe8c7", "#fff6db", "#fffdeb",
  "#823850", "#c44457", "#f36768", "#ff9782", "#ffceab"
}) do palette[#palette+1] = {"reef"..i, hex} end
local s = px.sprite{w=128, h=34, palette=palette}
local c = s:layer("Fossil reef")
local sin, floor = math.sin, math.floor
local function round(x) return floor(x+.5) end
local function dot(x,y,t)
  c:px(x,y,"reef"..round(t))
end

-- A small antler coral grows down into the light below the wave cut.
local branches = {
  {{91,13},{94,21},{92,24},{92,31}},
  {{93,22},{89,22},{85,26},{82,26}},
  {{88,23},{88,27},{86,29}},
  {{85,26},{85,28}},
  {{94,20},{98,24},{98,29}},
  {{98,25},{102,25},{105,22},{108,22}},
  {{102,25},{102,28}},
  {{98,22},{100,20},{100,17}},
  {{92,28},{95,26}}
}
for pass=0,3 do
  for _,path in ipairs(branches) do
    local offset = ({1,0,0,-1})[pass+1]
    local width = pass<2 and 1 or 0
    for i=2,#path do
      local a,b=path[i-1],path[i]
      for dx=-width,width do
        for dy=-width,width do
          c:line(a[1]+offset+dx,a[2]+dy+math.max(0,offset),
                 b[1]+offset+dx,b[2]+dy+math.max(0,offset),"reef"..(10+pass))
        end
      end
    end
  end
end
for _,path in ipairs(branches) do
  local tip=path[#path]
  dot(tip[1]-1,tip[2],14)
  dot(tip[1],tip[2]-1,13)
end

-- Broken underside with a heavy lobe around the shell and a narrow spur.
local profile={
  {0,4},{2,7},{7,8},{10,11},{17,11},{22,16},{25,17},{31,16},
  {35,17},{40,24},{43,25},{47,25},{50,28},{54,28},{60,23},
  {65,22},{67,19},{71,18},{75,19},{78,22},{81,22},{84,18},
  {91,16},{95,17},{101,14},{106,14},{111,11},{119,11},{121,8},
  {125,7},{127,4}
}
local bottom={}
for i=2,#profile do
  local a,b=profile[i-1], profile[i]
  for x=a[1],b[1] do
    bottom[x]=round(a[2]+(x-a[1])*(b[2]-a[2])/(b[1]-a[1]))
  end
end
for x=0,127 do
  local lip=round(4+sin(.21*x)+.65*sin(.58*x)+.42*sin(1.37*x))
  for y=0,bottom[x] do
    local seam=sin(.38*x+.58*y)+.58*sin(.84*x-.63*y)+.33*sin(.53*x+1.5*y)
    local t=5.65+.71*seam+.59*sin(.16*x+.13*y)-.087*y
    if y==0 then t=9
    elseif y==1 then t=7.6+.62*sin(.37*x)
    elseif y<=lip then t=6.55+.58*seam-.36*(y-2)
    elseif y==lip+1 then t=3.3+.7*seam
    elseif y==lip+2 then t=4.2+.75*seam end
    if y==bottom[x] or (x==127 and y>0) then t=1
    elseif y>bottom[x]-2 then t=2
    elseif y>(bottom[x-1] or 0) then t=6 end
    dot(x,y,math.max(1,t))
  end
end

-- Erosion pockets. The upper overhang casts a shadow inside each bowl.
for _,p in ipairs({
  {7,5,2,1},{13,7,3,2},{19,6,1,1},{23,11,3,2},{29,9,2,2},
  {35,10,3,2},{32,13,1,1},{39,15,2,3},{42,9,1,1},{43,21,2,1},
  {51,24,2,1},{56,8,2,2},{59,16,3,4},{64,10,2,2},{65,16,1,1},
  {71,10,3,2},{76,14,2,2},{80,18,1,1},{82,9,2,2},{87,12,1,1},
  {92,10,3,2},{99,8,2,1},{104,10,3,2},{112,7,2,2},{118,7,2,1},
  {123,4,1,1}
}) do
  local cx,cy,w,h=table.unpack(p)
  for y=cy-h,cy+h+1 do
    for x=cx-w-1,cx+w+1 do
      local v=(y-cy)/h
      local u=(x-cx+.4*sin(y+cx)+.38*v)/w
      local d=u*u+v*v
      if y<bottom[x] and d<=1.12 then
        dot(x,y,math.max(1,1.8+1.5*v+.63*u))
      elseif y<bottom[x]-1 and d<=1.95 and v+.52*u>.4 then
        dot(x,y,6.1+.7*sin(x+y))
      end
    end
  end
end

-- The broken whorl of an ammonite in the broadest face.
local shell={
  "    455544   ",
  "  467775654  ",
  " 57433333552 ",
  "473345654352 ",
  "5635633354352",
  "6536435435342",
  "5425422525342",
  "4633555534322",
  " 553333353342",
  "  4655553342 ",
  "   34432342  ",
  "      2322   "
}
for i,row in ipairs(shell) do
  for j=1,#row do
    local t=tonumber(row:sub(j,j))
    if t then dot(41+j,9+i,t+1) end
  end
end
return s
