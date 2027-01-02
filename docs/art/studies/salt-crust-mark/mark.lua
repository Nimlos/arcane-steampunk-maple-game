-- Still Launch, one 640 x 104 repeat. Side cut through a dry inland sea.
-- Rose and ivory salt plates, folded beds and three pockets of halite.
local palette = {table.unpack((require("palette")))}
local function ramp(name, hexes)
  local r = {}
  for hex in hexes:gmatch("%x+") do
    local tone = name..(#r+1)
    palette[#palette+1] = {tone,"#"..hex}
    r[#r+1] = tone
  end
  return r
end
local clay = ramp("clay", "582f3b 733e43 935046 ab5b4b c57257 d88a63 e7a178 fac195")
local marl = ramp("marl", "462937 5b3543 704150 824f5d 986271 ae7a83 c18d90 d8a59c e9b5a4")
local salt = ramp("salt", "784339 a46350 c3876a dca07e ebb499 f6c8a9 ffdfbf ffecd3 fffae9")
local spar = ramp("spar", "683c51 81516b 9e6d80 b58394 c99aa6 e3afaf f5c7bf ffded1 fff3e1")
local s = px.sprite{w=640,h=104,palette=palette}
local c = s:layer("terrain")
local floor,abs,sin = math.floor,math.abs,math.sin
local function round(x) return floor(x+.5) end
local function tone(r,k) return r[math.max(1,math.min(#r,round(k)))] end

-- Periodic broken planes, from long folds down to flecks in the sandstone.
local function grain(x,y)
  local n = (x*421+y*827+313)%2971
  return ((n*n*17+n*137)%2917)/2917-.5
end
local function fold(x,y,w,h)
  local a,b = floor(x/w),floor(y/h)
  local u,v = x/w-a,y/h-b
  local function row(i)
    return grain(a%(640/w),i)*(1-u)+grain((a+1)%(640/w),i)*u
  end
  return (1-v)*row(b)+v*row(b+1)
end
local beds = {{27,clay,3.8},{39,clay,6},{52,marl,4.7},{65,marl,7.8},
              {78,clay,4.7},{89,clay,6.6},{110,marl,5.6},{180,marl,4}}
local pockets = {{61,61,51,19,0},{318,86,66,23,-.27},{545,74,32,20,-.26}}
for x=0,639 do
  local a = x*math.pi/320
  local ridge = 9*sin(3*a+1.6)+7*sin(6*a+2)+5*sin(9*a-.3)
  for y=10,103 do
    local rough = fold(x,y,4,5)+.57*fold(x,y,2,2)
    local facet = fold(x+.3*y,y,16,12)
    local depth = y + ridge*math.min(1,(y-10)/50) + fold(x,y,40,36)*9 + facet*6 + rough*2
    local k = 1
    while depth>beds[k][1] do k=k+1 end
    local edge,r,level = table.unpack(beds[k])
    local light = rough*1.1 + 1.65*facet + .65*fold(x,y,8,7)
    if depth>edge-1.1 then light=light-2
    elseif depth>edge-2.8 then light=light-.7
    elseif k>1 and depth<beds[k-1][1]+1.8 then light=light+.8 end
    local ink = tone(r,level+light)
    for _,p in ipairs(pockets) do
      local u,v = x-p[1],y-p[2]-(x-p[1])*p[5]
      local d = (u/p[3])^2+(v/p[4])^2+facet*.35+rough*.13
      if d<1 then
        ink=tone(marl,2.4+v*.046+light-.4*sin(u*.48))
      elseif d<1.10 then ink=clay[2]
      elseif d<1.55 then ink=tone(v<0 and clay or marl,6+light+(v>0 and 1 or 0)) end
    end
    if y<24 then ink=tone(clay,1.35+(y-14)*.23+light) end
    c:px(x,y,ink)
  end
end

-- Pointed prisms leaning out of pockets. Each facet catches a thin glint
-- along the left edge, then a second reflection near the root.
local function crystal(x,y,h,w,lean)
  local tip = round(h*.28)
  for j=0,h do
    local u = x+round(lean*j/h)
    local r = math.min(w,round(w*j/tip))
    for i=-r,r do
      local t = 4.2 + j/h*2.7
      if j<tip+1-i*.4 then t=i<0 and 7 or 5
      elseif i>0 then t=t-1.7 end
      if i==-r or i==0 then t=t+2 end
      if i==r and j>=tip then t=2.3 end
      if j+i*.4>h*.64 and j+i*.4<h*.75 then t=t+1.2 end
      if j==0 then t=9 end
      c:px(u+i,y+j,tone(spar,t))
    end
  end
end
for _,pack in ipairs({
  {61,78,0,{{-31,9,3,4},{-23,19,4,6},{-10,23,4,1},{4,32,5,-6},{14,24,4,-5},{25,13,3,-4},{-16,9,3,2},{5,11,3,1}}},
  {318,105,-.27,{{-40,13,4,4},{-30,24,4,5},{-18,27,5,3},{-4,25,5,-1},{13,34,6,-8},{22,23,4,-5},{32,16,3,-5},{-8,12,4,1},{9,12,3,-3}}},
  {545,92,-.26,{{-12,9,3,3},{-6,19,4,2},{8,28,5,-6},{16,15,4,-3},{1,10,3,-1}}}
}) do
  local x,y,m=pack[1],pack[2],pack[3]
  for _,p in ipairs(pack[4]) do
    local dx,h,w,lean=table.unpack(p)
    crystal(x+dx,round(y+m*(dx+lean))-h,h,w,lean)
  end
  local span=x==545 and 20 or 40
  for i=-span,span do
    local j=round(y+m*i+fold(x+i,0,8,1)*4)
    for k=0,round((5+grain(x+i,11)*3)*(1-abs(i)/span)) do
      c:px(x+i,j+k,tone(spar,7.4-k*.53+fold(x+i,k,3.2,3)*2.3))
    end
  end
end

-- Mineral teeth suspended beneath the crust in sheltered patches.
for _,p in ipairs({{18,22,10},{70,14,7},{159,33,18},{252,18,8},{329,27,10},
                   {426,39,22},{488,18,8},{596,31,16}}) do
  for i=-p[2],p[2],4 do
    local x=p[1]+i
    local h=round(p[3]*(1-abs(i)/p[2])*(.8+grain(x,7)*.8))+3
    for j=0,h do
      local w=math.min(3,h-j+1)
      local slant=round(grain(x,22)*j*.38)
      for k=-w,w do
        local t=3.9+2.6*j/h+grain(x,11)*2.1
        if j>h-3+k*.8 then t=t+1 end
        if k==-w then t=t+1.6 elseif k>0 then t=t-1.6 end
        c:px(x+k+slant,12+j,tone(spar,t))
      end
    end
  end
end

-- Irregular plates meet in narrow, branching seams. Neighbouring cells
-- are sampled across both ends so the ice-thin surface wraps unbroken.
for x=0,639 do
  for y=0,20 do
    local best,nextBest,id=1e6,1e6,0
    local col=floor(x/32)
    for i=col-1,col+1 do
      for j=-1,2 do
        local key=(i%20)*4+j+1
        local u=x-32*(i+.5+grain(key,17)*.83)
        local v=(y-8*(j+.5+grain(key,23)*.68))*3.4
        local d=u*u+v*v
        if d<best then nextBest,best,id=best,d,key
        elseif d<nextBest then nextBest=d end
      end
    end
    local split=(nextBest-best)/52
    local chip=fold(x,y,4,3)+.45*grain(x,y)
    local lip=round(11+grain(id,5)*2+chip)
    local d=y-lip
    local t
    if y==0 then t=2.4+chip
    elseif y==1 then t=9
    elseif d<0 then
      t=8.1+grain(id,8)+chip*.63
      if split<.9 then t=4.5+chip elseif split<1.85 then t=9 end
    elseif d==0 then t=split<1 and 2 or 7
    elseif d<5+round(fold(x,1,8,2)*4+chip*3) then
      t=6.4-d*.59+chip*2
      if split<1.6 then t=t-2 end
    end
    if t then c:px(x,y,tone(salt,t)) end
  end
end
return s
