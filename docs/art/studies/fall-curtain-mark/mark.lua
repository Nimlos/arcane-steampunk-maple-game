-- Behind the Falls. The cargo and glass lift assembly travel as one.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"seam","#402733"},{"bronze","#85482b"},{"ochre","#c67c31"},
  {"gilt","#eead48"},{"gold","#ffd77d"},{"sun","#fff3bf"},
  {"oak","#be8250"},{"pine","#e6af68"},{"wax","#ffd997"},
  {"glass","#84b2cc"},{"sky","#bddff2"},{"foam","#f2ffff"},
  {"ink","#361d67"},{"grape","#582895"},{"iris","#8043c2"},
  {"lilac","#bb6dfa"},{"bloom","#e1a2ff"},{"spark","#f8e4ff"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=228,h=100,palette=palette}
local c=s:layer("Freight")
local function box(x,y,w,h,t) c:fill(x,y,w,h,t) end
local function line(x,y,u,v,t) c:line(x,y,u,v,t) end
local function round(x) return math.floor(x+.5) end
local function stud(x,y,r)
  c:circle(x,y,r,"seam",true)
  c:circle(x,y,r-1,"ochre",true)
  c:circle(x-1,y-1,r-2,"gold",true)
  c:px(x-1,y-1,"sun")
end
local function rib(x,y,w,h)
  box(x,y,w,h,"seam")
  box(x+1,y+1,w-2,h-2,"bronze")
  box(x+1,y+1,w-3,h-3,"ochre")
  box(x+2,y+1,math.ceil(w*.46),h-3,"gilt")
  box(x+2,y+1,math.ceil(w*.19),h-3,"gold")
  line(x+1,y+1,x+w-3,y+1,"gold")
  line(x+2,y+1,x+math.ceil(w*.32),y+1,"sun")
end

-- Cargo. The braces and horizontal planks are separate cuts of wood.
local function crate(x,y,w,h)
  local u,v=x+w-1,y+h-1
  box(x,y,w,h,"seam")
  box(x+1,y+1,w-2,h-2,"oak")
  box(x+2,y+2,w-4,h-4,"leather")
  box(x+4,y+4,w-8,h-8,"leather_l")
  for j=y+6,v-3,4 do
    line(x+3,j,u-3,j,"leather")
    line(x+5,j+1,u-6,j+1,"oak")
  end
  for _,dir in ipairs({1,-1}) do
    local a,b=x+2,u-2
    if dir<0 then a,b=b,a end
    for i,t in ipairs({"leather_d","pine","oak","leather_d"}) do
      line(a,y+i,b,v-4+i,t)
    end
  end
  line(x+1,y+1,u-2,y+1,"wax")
  line(x+1,y+2,x+1,v-1,"pine")
  line(x+2,v-2,u-1,v-2,"pine")
  for _,a in ipairs({x+2,u-2}) do
    c:px(a,y+2,"leather")
    c:px(a,v-2,"leather")
  end
end
crate(35,30,22,20)
crate(57,26,26,24)
crate(83,33,45,17)
crate(84,15,22,19)
crate(106,15,22,19)
crate(129,31,18,19)
for _,x in ipairs({55,105}) do
  local y=x==55 and 25 or 14
  rib(x-2,y,6,25)
  for _,d in ipairs({-1,1}) do
    for i,t in ipairs({"seam","pine","leather"}) do
      line(x+i-2,y+1,x+i-2+d*17,49,t)
    end
  end
  stud(x,y+3,3)
end

-- Brass wheelhouse, cupola and bell.
local function dome(x,y,w,h)
  rib(x-2,y-h-5,5,7)
  stud(x,y-h-4,3)
  for j=0,h do
    local r=round(w*math.sqrt(1-(j/h)^2))
    for i=-r,r do
      local k=i/(r+1)
      local t="gilt"
      if math.abs(i)==r then t="seam"
      elseif k>.77 then t="bronze"
      elseif k>.25 then t="ochre"
      elseif k<-.65 then t="gold"
      elseif k<-.34 or j==h-1 then t="sun" end
      if j<h-1 and (i==round(r*.42) or i==-round(r*.68)) then t="bronze" end
      c:px(x+i,y-j,t)
    end
  end
  box(x-w-2,y,w*2+5,4,"seam")
  line(x-w-1,y+1,x+w+1,y+1,"gold")
  line(x-w,y+2,x+w,y+2,"ochre")
end
rib(156,30,14,20)
dome(163,30,7,5)
box(178,21,38,29,"bronze")
for x=179,207,9 do
  box(x,22,9,27,"ochre")
  box(x+1,25,7,11,"seam")
  box(x+2,24,5,11,"seam")
  box(x+2,26,5,9,"glass")
  box(x+3,25,3,7,"sky")
  line(x+2,31,x+5,26,"foam")
  box(x+1,37,7,1,"gold")
  c:rect(x+1,39,7,9,"bronze")
  line(x+2,40,x+6,40,"gilt")
  line(x+2,41,x+2,44,"gilt")
end
for _,x in ipairs({176,194,213}) do rib(x,21,5,29) end
rib(219,8,4,42)
stud(220,7,3)
dome(197,19,21,9)
-- Railing passes in front of the ropes.
for x=5,173,14 do
  box(x,41,3,10,"seam")
  box(x+1,41,1,9,"gilt")
end
for _,y in ipairs({40,45}) do
  line(5,y+1,176,y+1,"seam")
  line(5,y,176,y,y==40 and "gold" or "brass")
end
stud(6,40,2)

-- Deep girder with short stays and riveted brass fascia.
for j=0,10 do
  local x=9+math.floor(.74*j)
  line(x,55+j,227-x,55+j,j==10 and "seam" or j<5 and "pants_d" or "iron_d")
end
line(18,64,209,64,"brass")
for x=15,210,21 do rib(x,56,6,9) end
box(2,49,224,9,"seam")
box(3,50,222,7,"bronze")
box(3,50,221,5,"ochre")
for x=4,222 do
  local gleam=math.sin(x*.17)+math.cos(x*.059)
  line(x,51,x,53,gleam>.9 and "gold" or gleam<-.7 and "ochre" or "gilt")
  c:px(x,50,gleam>.2 and "sun" or "gold")
  c:px(x,56,gleam>.6 and "gold" or "gilt")
end
for _,x in ipairs({9,29,75,96,118,140,161,207,219}) do stud(x,53,2) end

-- Each glass return bends down from the deck shoe into the common valve.
-- Sweep cross sections around the bend, preserving the air above the liquid.
local function returnPipe(sign)
  local function at(x) return 118+sign*(118-x) end
  local function point(x,y,t) c:px(at(round(x)),round(y),t) end
  for i=0,200 do
    local t=i/200
    local a=1-t
    local x=52*a^3+3*57*a*a*t+3*79*a*t*t+105*t^3
    local y=61*a^3+3*94*a*a*t+3*89*a*t*t+80*t^3
    local dx=5*a*a+44*a*t+26*t*t
    local dy=33*a*a-10*a*t-9*t*t
    local len=math.sqrt(dx*dx+dy*dy)
    for j=-20,20 do
      local k=j/2
      local u,v=x-k*dy/len,y+k*dx/len
      local surface=77+1.8*math.sin(.2*u+sign)-math.max(0,u-85)*.21
      local col="ink"
      if math.abs(k)>9 then col="iron_d"
      elseif math.abs(k)>8 then col="foam"
      elseif k>7 then col="glass"
      elseif v<surface-1 then col=k< -6 and "glass" or "sky"
      elseif v<surface then col="spark"
      elseif v<surface+1 then col="lilac"
      elseif k>5.5 then col="bloom"
      elseif k>4+.8*math.sin(u*.32) then col="lilac"
      elseif k>1+1.3*math.sin(.22*u+sign) then col="iris"
      elseif k>-2 then col="grape" end
      if k< -4 and k>=-5.5 and (u<63 or u>83 and u<91) then col="foam" end
      point(u,v,col)
    end
  end
  for _,p in ipairs({{58,81},{63,86},{73,84},{80,89},{88,82},{92,86}}) do
    local x,y=at(p[1]),p[2]+sign
    c:px(x,y,"spark")
    c:px(x+1,y,"lilac")
    c:px(x,y+1,"bloom")
  end
  local x=at(52)
  rib(x-9,47,19,17)
  rib(x-7,50,15,14)
  stud(x,55,4)
  for i=-11,11 do
    local y=62-round(i*.26)
    local u=at(53+i)
    line(u,y,u,y+5,"seam")
    if math.abs(i)<11 then
      line(u,y+1,u,y+4,math.abs(i)<5 and "gilt" or "bronze")
      c:px(u,y+1,i*sign>0 and "sun" or "gold")
      if i*sign==4 or i*sign==5 then line(u,y+1,u,y+4,"sun") end
    end
  end
end
returnPipe(-1)
returnPipe(1)
rib(99,74,39,12)
for _,x in ipairs({99,132}) do
  rib(x-2,70,8,21)
  rib(x-2,73,8,4)
  rib(x-2,84,8,4)
end
rib(112,58,13,22)
rib(109,60,19,5)
rib(111,68,15,5)
stud(118,79,9)
stud(118,79,6)
c:circle(118,79,3,"ink",true)
c:circle(117,78,2,"iris",true)
c:px(116,77,"spark")
c:outline("outline")
return s
