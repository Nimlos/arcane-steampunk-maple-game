-- Gravity Grenade. 192x96, floor y86. At 12 the glass field tears into
-- the lifted bead. One hit on 15. Only a low wake and falling mana follow.
local palette = require('palette')
for _,swatch in ipairs({
  {'ink','#21182f'}, {'void','#240843'}, {'deep','#4b107e'},
  {'aether','#942bff'}, {'glint','#ffd2ff'}, {'lilac','#ac88ff'},
  {'gold','#ffaf16'}, {'sun','#ffdd8a'}, {'milk','#fff1ce'},
  {'mist','#7d33c97d'}, {'haze','#4b107e67'}, {'fade','#ac88ff95'},
}) do palette[#palette+1]=swatch end

local s=px.sprite{w=192,h=96,palette=palette}
s:layer('behind')
s:layer('front')
local frame,c
local function layer(name) c=s:cel(name,frame) end
local function line(t,x,y,u,v) c:line(125+x,y,125+u,v,t) end
local function oval(t,x,y,w,h,fill) c:ellipse(125+x,y,w,h,t,fill~=false) end
local function poly(t,...)
  local p,xy={}, {...}
  for i=1,#xy,2 do p[#p+1]={125+xy[i],xy[i+1]} end
  c:poly(p,t)
end
local function chip(x,y,d)
  poly('ink',x-2*d,y-1,x+d,y-2,x+2*d,y,x,y+2,x-2*d,y+1)
  line('iron_l',x-d,y-1,x+d,y-1)
  line('iron',x-d,y,x+d,y)
end
local function petals()
  layer('front')
  local width=({15,7,5})[frame-11]
  local rise=({8,11,15})[frame-11]
  for d=-1,1,2 do
    local x,y=width*d,81-rise
    poly('ink',0,84,x,y+5,x+d,y,x-5*d,y-1,0,76)
    poly('brass_d',0,82,x-d,y+4,x,y+1,x-5*d,y,0,77)
    poly('brass',0,81,x-2*d,y+3,x-d,y+1,x-5*d,y,0,78)
    line('sun',x-4*d,y+1,d,79)
  end
  line('ink',-4,84,4,84)
  line('brass_d',-3,83,3,83)
  line('gold',-2,82,2,82)
  c:outline('ink')
end

local function buckle()
  oval('mist',0,51,46,31)
  oval('aether',0,51,46,31,false)
  oval('sun',0,51,45,30,false)
  oval('glint',0,79,45,5,false)
  for d=-1,1,2 do
    poly('deep',d*33,30,d*25,31,d*17,35,d*6,51,d*4,57,d*16,44,d*30,37)
    poly('aether',d*32,31,d*21,34,d*15,39,d*6,54,d*16,42)
    line('glint',d*29,32,d*17,39)
    line('milk',d*17,39,d*8,50)
    poly('lilac',d*32,43,d*27,49,d*32,54,d*24,49)
    line('milk',d*31,44,d*26,49)
    line('milk',d*26,49,d*31,53)
    chip(43*d,77,d)
  end
  c:outline('deep')
  petals()
  oval('deep',0,62,8,8)
  oval('sun',0,62,7,7,false)
  oval('aether',0,62,6,6)
  oval('lilac',0,62,4,4)
  oval('void',0,62,3,3)
end

local function funnel()
  -- The sides peel off the rim in two hooked sheets. Both converge
  -- below the old centre, just above the creatures' eye line.
  oval('haze',0,54,30,17)
  for d=-1,1,2 do
    local function wing(t,...)
      local a={...}
      for i=1,#a,2 do a[i]=a[i]*d end
      poly(t,table.unpack(a))
    end
    wing('deep',13,26,30,31,37,38,38,44,33,49,10,55,2,60,11,48,27,42,27,38)
    wing('aether',16,28,29,32,36,38,36,44,30,48,6,56,14,48,31,42,29,36)
    wing('lilac',24,31,33,36,35,42,32,46,8,55,14,50,32,43,32,38)
    wing('glint',33,40,33,44,30,46,10,54,18,49,31,44)
    line('milk',28*d,46,13*d,52)
    wing('aether',10,33,18,38,18,41,4,54,11,42)
    line('glint',15*d,41,4*d,54)
    wing('aether',47,57,38,68,25,70,7,61,23,64,33,63)
    line('lilac',44*d,60,27*d,67)
    line('glint',25*d,67,10*d,62)
    chip(d*32,69,d)
    chip(d*41,79,d)
    wing('lilac',51,81,39,81,22,75,27,79,40,83)
  end
  c:outline('deep')
  petals()
  oval('void',0,55,5,5)
  oval('aether',0,55,4,4,false)
  oval('sun',0,55,3,3,false)
  line('glint',-8,54,-4,55)
  line('glint',4,55,8,56)
end

local function squeeze()
  oval('haze',0,56,18,10)
  for d=-1,1,2 do
    poly('deep',9*d,38,15*d,46,12*d,49,2*d,54,10*d,46)
    line('lilac',12*d,47,4*d,53)
    line('deep',30*d,54,6*d,55)
    line('lilac',21*d,53,6*d,55)
    chip(10*d,56,d)
    chip(26*d,63,d)
  end
  petals()
  oval('void',0,55,5,5)
  oval('aether',0,55,4,4,false)
  oval('gold',0,55,3,3,false)
  line('milk',-1,55,0,55)
end

local function rupture()
  -- Backlight the bodies without painting over their eyes and beaks.
  oval('mist',0,57,28,22)
  oval('deep',0,75,36,6,false)
  oval('sun',0,75,35,5,false)
  oval('milk',0,75,34,4,false)
  for d=-1,1,2 do
    local function lance(t,...)
      local xy={...}
      for i=1,#xy,2 do xy[i]=xy[i]*d end
      poly(t,table.unpack(xy))
    end
    lance('deep',0,66,8,45,25,26,15,45,14,51,37,43,19,57,35,61,7,64)
    lance('aether',3,63,10,44,23,29,12,54,34,45,14,58,27,61)
    lance('gold',1,59,9,47,20,34,10,56,27,49,12,59,4,64)
    lance('milk',2,59,9,50,16,41,9,56)
    lance('sun',11,60,31,58,49,60,25,62)
    line('milk',17*d,60,45*d,60)
    lance('aether',16,71,35,68,50,65,41,72)
    line('lilac',30*d,71,48*d,66)
  end
  c:outline('deep')
  layer('front')
  poly('deep',0,9,5,37,4,43,10,55,4,65,1,85,-2,83,-4,65,-10,55,-4,39)
  poly('gold',0,11,4,39,3,44,9,55,3,65,0,84,-3,64,-9,55,-3,39)
  poly('sun',0,17,3,41,2,44,7,54,2,64,0,82,-2,64,-7,54,-2,39)
  poly('milk',0,21,1,42,5,54,1,62,0,79,-1,62,-5,54,-1,41)
  line('milk',-15,55,15,55)
end

local function wake()
  local age=frame-16
  if age<=2 then
    local w=({46,52,55})[age+1]
    local y=76+age*2
    for d=-1,1,2 do
      poly(age==0 and 'deep' or 'haze',d*(w-22),y-6,d*(w-5),y-4,d*w,y,
        d*(w-4),y+4,d*(w-29),y+6,d*(w-8),y+1)
      line(age==0 and 'lilac' or 'fade',d*(w-18),y-5,d*(w-3),y-2)
      line(age==0 and 'glint' or 'fade',d*(w-5),y+2,d*(w-24),y+5)
    end
  end
  -- Torn afterimages of the three rays travel outward and lose heat.
  for d=-1,1,2 do
    if age==0 then
      poly('deep',d*9,45,d*27,22,d*19,38,d*15,39)
      poly('aether',d*11,43,d*25,25,d*18,37)
      line('gold',d*13,41,d*21,31)
      poly('deep',d*18,53,d*41,38,d*34,46,d*29,46)
      line('aether',d*21,51,d*38,41)
      line('gold',d*23,50,d*31,45)
      poly('deep',d*27,60,d*41,57,d*54,59,d*40,61)
      line('aether',d*30,60,d*51,59)
      line('gold',d*29,60,d*40,59)
    elseif age==1 then
      line('deep',d*21,33,d*28,23)
      line('lilac',d*21,32,d*25,26)
      line('deep',d*33,44,d*43,38)
      line('lilac',d*33,43,d*38,40)
      line('deep',d*40,60,d*55,59)
      line('lilac',d*40,59,d*45,59)
    end
  end
  if age==0 then
    poly('deep',0,17,4,38,2,49,5,55,0,65,-4,54,-2,49,-3,33)
    poly('aether',0,24,2,39,1,47,3,55,0,61,-2,52,-1,39)
    line('lilac',0,40,0,57)
  end
  -- Three heavy drops climb, hang, then fall behind the clustered pair.
  local function drop(x,y,r)
    local rad=math.max(1,r-math.floor(age/2))
    oval('deep',x,y,rad+1,rad+1)
    oval('aether',x,y,rad,rad)
    if age<2 then line('lilac',x-1,y-1,x,y-1) end
  end
  drop(-13-age*4,36-age*9+age*age*6,2)
  drop(16+age*4,39-age*10+age*age*7,2)
  drop(3+age,30-age*7+age*age*6,1)
end

for k=1,20 do
  frame=k
  layer('behind')
  s:duration(k,80)
  if k==12 then buckle()
  elseif k==13 then funnel()
  elseif k==14 then squeeze()
  elseif k==15 then rupture()
  elseif k>=16 and k<=19 then wake() end
end
s:tag('GravityGrenade',1,20)
return s
