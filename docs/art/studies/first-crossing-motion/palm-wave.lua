-- Close-range pressure wave, anchored to the traveller canvas at (-24,-16).
local palette=require('palette')
for _,v in ipairs({
 {'violet','#6132ba'},{'lilac','#ac71ff'},{'bloom','#e9aeff'},
 {'gold','#ffb54d'},{'cream','#ffe5a2'},{'light','#fffaff'}
}) do palette[#palette+1]=v end
local s=px.sprite{w=128,h=96,palette=palette}
local timing={50,50,50,50,33,34,33,50,50,50,50,50,50,50}
local function round(x)return math.floor(x+0.5)end
for i,ms in ipairs(timing) do
 local c=s:cel('pressure',i)
 s:duration(i,ms)
 local function l(col,x,y,u,v)
  c:line(24+round(x),16+round(y),24+round(u),16+round(v),col)
 end
 local function spark(x,y,r)
  l('gold',x-r,y,x+r,y)
  l('cream',x,y-r-1,x,y+r+1)
  l('light',x,y,x,y)
 end
 if i<=7 then
  local x=({37,39,38,37,37,41,49})[i]
  local y=({27,23,23,24,25,25,25})[i]
  local r=({9,8,7,6,4,3,6})[i]
  for j=1,6 do
   local a=j*math.pi/3+i*.55
   local u,v=x+.72*r*math.cos(a),y+r*math.sin(a)
   l(j%2==0 and 'gold' or 'bloom',u,v,u+math.sin(a),v-math.cos(a))
  end
  if i>2 then
   for _,d in ipairs({-1,1}) do
    l('violet',x-2,y,x,y+d*4)
    l('lilac',x,y+d*4,x+2,y)
   end
  end
  spark(x,y,i<4 and 0 or 2)
 else
  local f=i-7
  -- Two curved fronts fan out from the planted palm. The trailing front
  -- catches up as the outer edge breaks into fragments.
  local function front(x,h,depth,width,fade)
   for j=-h,h do
    local t=j/h
    local q=x-depth*t*t
    if fade==0 or (j+2*h)%9>=fade then
     local w=round(width*(1-t*t))
     l('violet',q-w-1,26+j,q,26+j)
     l('lilac',q-w,26+j,q,26+j)
     l(fade>1 and 'bloom' or 'light',q-1,26+j,q,26+j)
     if (j+h)%6<4 then l('gold',q+3,26+j,q+3,26+j) end
    end
   end
  end
  local x=({65,87,94,96,97,98,98})[f]
  local h=({13,21,25,26,26,25,24})[f]
  if f<6 then front(x,h,({6,14,18,19,19})[f],f<4 and 5 or 2,math.max(0,(f-3)*3)) end
  if f>=2 and f<=5 then front(x-12,h-5,9,2,math.max(0,(f-3)*3)) end
  if f<=3 then
   for j=-2,2 do
    local y=26+j*2
    l('lilac',55,y,x-5,y+j*4)
    l('bloom',56,y,x-10,y+j*4)
   end
   l('light',54,26,x-2,26)
   spark(56,26,4-f)
  end
  for j=-3,3 do
   local u=x-3-(j*j+f*2)%12
   local v=26+j*h/3
   if f<6 or j%2==0 then
    l(j%2==0 and 'gold' or 'bloom',u,v,u-7+f,v-j*.5)
    if f<5 then spark(u,v,1) end
   end
  end
 end
end
s:tag('PalmWave',1,14)
return s
