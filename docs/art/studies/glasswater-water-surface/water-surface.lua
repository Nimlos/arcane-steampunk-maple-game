-- Glasswater water plane, 960x260, screen anchor (0,100), 50% parallax.
local motion = require('arcane.motion')
-- Study-local daylight ramp, from deep water to reflected sky.
local palette={table.unpack((require('palette')))}
local blues={'#112e50','#143b62','#184b77','#1e5c89','#206e98','#2882a9','#3198b7','#47abc6','#63bed5','#87d5df'}
for i,rgb in ipairs(blues) do palette[#palette+1]={'lake'..i,rgb} end
palette[#palette+1]={'sunwash','#d39172'}
palette[#palette+1]={'sunlit','#fff1c8'}
local s=px.sprite{w=960,h=260,palette=palette}
local function hash(a,b)
 local n=(a*374761393+b*668265263+1447)&0xffffffff
 n=((n ~ (n >> 13))*1274126177)&0xffffffff
 return (n ~ (n >> 16))%997
end
local function draw(frame,t)
 local c=s:cel('water',frame)
 -- Interrupted planes of sky colour. Longer facets toward the viewer.
 for y=0,259 do
  local base=math.max(1,math.floor(8.7-y/32+0.32*math.sin(y*0.23)))
  c:fill(0,y,960,1,'lake'..base)
  local x=-(hash(y,17)%31)-1
  while x<960 do
   local h=hash(x,y)
   local len=3+h%(14+y//4)
   local level=math.max(1,math.min(10,base+(h//71)%3-1))
   c:fill(x,y,len,1,'lake'..level)
   x=x+len+5+h%47
  end
 end
 -- Reflected cloud patches. Keep broad quiet intervals between groups.
 for i=0,132 do
  local h=hash(i,29)
  local x=hash(i,31)%960
  local y=2+h%248
  local dx=motion.bob(t+(h%29)/29,1)
  local size=6+y//12
  for j=0,4 do
   local k=hash(i,j)
   local left=x+dx+k%size-size//2
   local len=2+(k//17)%size
   local row=y+j*2+k%2
   local col=j==2 and 'rune' or ('lake'..math.max(4,10-y//40))
   c:fill(left,row,len,1,col)
   if j==2 then
    c:fill(left+len+3,row,2+k%5,1,col)
    if h%3==0 then c:fill(left,row,2+k%4,1,'rune_l') end
   end
  end
 end
 -- Skylight in the exposed channel to the right of the yard.
 for i=0,11 do
  local h=hash(i,44)
  local x=592+h%21-10+motion.bob(t+i/12,1)
  local y=111+i*8+h%5
  c:fill(x-10,y,12+h%9,1,'rune')
  c:fill(x-4,y,3+h%5,1,i%3==0 and 'rune_l' or 'lake10')
  c:fill(x-6,y+2,5+h%11,1,'lake7')
 end
 -- The sun breaks into scattered warm facets centred on source x178.
 for i=0,60 do
  local h=hash(i,51)
  local y=3+i*4+h%3
  local dx=motion.bob(t+(i%13)/13,1)
  local x=178+dx+h%15-7
  local w=2+(h//17)%9+y//42
  c:fill(x-w,y,w*2,1,y>70 and 'sunwash' or 'lake9')
  if h%4~=0 then
   c:fill(x-w//2,y,w,1,i%3==0 and 'brass_l' or 'sunlit')
   c:fill(x+w//2+3,y,2,1,'linen_l')
   if h%3==0 then c:fill(x-5,y+2,3+h%6,1,'brass_l') end
  end
 end
end
draw(1,0)
motion.loop(s,'WaterSurface',16,125,draw)
return s
