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
  -- A rolling facet opens from the middle and sheds a shorter glint.
  local phase=t-y/58+x/214
  local dx=motion.bob(phase,1)
  local size=6+y//12
  for j=0,4 do
   local k=hash(i,j)
   local left=x+dx+k%size-size//2
   local len=2+(k//17)%size
   local width=motion.pulse(phase-(j-2)/24)
   local cut=math.floor(len*.52*(1-width))
   left=left+cut//2
   len=len-cut
   local row=y+j*2+k%2
   local col=j==2 and 'rune' or ('lake'..math.max(4,10-y//40))
   c:fill(left,row,len,1,col)
   if j==2 then
    c:fill(left+len+3,row,2+k%5,1,col)
    if h%3==0 and width>.4 then
     c:fill(left,row,math.min(len,math.ceil((2+k%4)*(width-.4)/.6)),1,'rune_l')
    end
   end
  end
 end
 -- Skylight in the exposed channel to the right of the yard.
 for i=0,11 do
  local h=hash(i,44)
  -- At the bottom of the channel the last cyan facet opens at key 1,
  -- just as the current reaches the near eddy.
  local phase=t+(11-i)/16
  local x=592+h%21-10+motion.bob(phase,1)
  local open=motion.pulse(phase+.5)
  local y=111+i*8+h%5
  local cut=math.floor((1-open)*5)
  c:fill(x-10+cut,y,12+h%9-2*cut,1,'rune')
  c:fill(x-4+cut//2,y,1+math.floor(open*(2+h%5)),1,i%3==0 and open>.68 and 'rune_l' or 'lake10')
  c:fill(x-6,y+2,5+h%11,1,'lake7')
 end
 -- The sun breaks into scattered warm facets centred on source x178.
 for i=0,60 do
  local h=hash(i,51)
  local y=3+i*4+h%3
  local phase=t-i/16
  local dx=motion.bob(phase,1)
  local shine=motion.pulse(phase)
  local x=178+dx+h%15-7
  local w=2+(h//17)%9+y//42
  c:fill(x-w,y,w*2,1,y>70 and 'sunwash' or 'lake9')
  if h%4~=0 then
   local lit=math.max(1,math.floor(w*(.32+.68*shine)))
   c:fill(x-lit//2,y,lit,1,i%3==0 and 'brass_l' or 'sunlit')
   c:fill(x+lit//2+3,y,1+math.floor(shine+.5),1,'linen_l')
   if h%3==0 then c:fill(x-5,y+2,1+math.floor((2+h%6)*shine),1,'brass_l') end
  end
 end
end
draw(1,0)
motion.loop(s,'WaterSurface',16,125,draw)
return s
