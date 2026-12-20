-- Heavy Strike. Overlay centred on the same origin as the 64 px traveller.
-- Gold motes spiral around the fist. On contact a violet seal breaks open.
local palette=require('palette')
for _,v in ipairs({
 {'violet','#743ae2'},{'orchid','#b369ff'},{'rose','#edacff'},
 {'gold','#ffae45'},{'ivory','#fff7cc'},{'shine','#fffaff'}
}) do palette[#palette+1]=v end
local s=px.sprite{w=96,h=96,palette=palette}
local timing={50,50,66,67,34,33,50,50,34,33,33,50,50,66}
local hand={{35,30},{33,30},{29,33},{27,36},{30,38},{42,36}}
local function round(x)return math.floor(x+0.5)end
for i,ms in ipairs(timing) do
 local c=s:cel('aether',i)
 s:duration(i,ms)
 local x,y=hand[i] and hand[i][1] or 53,hand[i] and hand[i][2] or 23
 local function line(col,a,b,u,v)
  c:line(16+x+round(a),16+y+round(b),16+x+round(u),16+y+round(v),col)
 end
 local function star(a,b,r)
  line('gold',a-r,b,a+r,b)
  line('ivory',a,b-r-1,a,b+r+1)
  line('shine',a-1,b,a+1,b)
 end
 if i<=6 then
  -- Six streams bend inward. Ivory tips sit at the *inner* end.
  local r=({12,10,8,7,5,4})[i]
  for j=0,5 do
   local a=.31*i+math.pi*j/3
   local long=j%2==0
   local len=(long and 6 or 3)*r/11
   local u,v=math.cos(a),math.sin(a)
   local x0,y0=r*u,r*v
   line(long and 'gold' or 'orchid',x0,y0,x0+len*(u+.62*v),y0+len*(v-.62*u))
   line('ivory',x0,y0,x0,y0)
  end
  if i>=3 then
   local h=({8,7,6,5})[i-2]
   for _,d in ipairs({-1,1}) do
    line('violet',1-h,0,0,d*h)
    line('orchid',0,d*h,h-1,0)
    line('rose',1,d*(h-1),h-1,0)
    line('shine',0,d*h,1,d*(h-1))
   end
  end
  if i==6 then
   -- Trail the cuff, leave the skin and forward edge of the fist clear.
   line('orchid',-18,2,-4,0)
   line('ivory',-11,1,-4,0)
   line('gold',-11,5,-2,3)
   line('shine',4,-1,4,1)
  end
 else
  -- The cap splits before the lower half. Keep the full original rim radii.
  local f=i-7
  if f<=3 then
   local r=({6,12,16,18})[f+1]
   local keep=({'############','########..##','##.###.....#','#.###.......'})[f+1]
   for j=0,11 do
    local a=j*math.pi/6+.13*f
    local b=a+math.pi/6
    if keep:sub(j+1,j+1)=='#' then
     for dx=0,1 do
      local color=dx==0 and (f==0 and 'ivory' or 'violet') or (f==3 and 'orchid' or 'rose')
      line(color,dx+.64*r*math.cos(a),r*math.sin(a),dx+.64*r*math.cos(b),r*math.sin(b))
     end
    end
   end
  end
  if f==0 then
   for _,side in ipairs({-1,1}) do
    line('orchid',-13,side*2,16,side)
    line('rose',0,side*15,side*2,0)
    line('ivory',0,side*11,0,0)
   end
   line('shine',-11,0,19,0)
   star(0,0,4)
  elseif f==1 then
   line('rose',-13,1,-8,0)
   line('shine',8,0,19,0)
   line('rose',0,15,0,11)
  end
  for j=0,11 do
   local a=j*math.pi/6+.24
   local r=6+f*(2+j%3*.55)
   local u,v=math.cos(a)*r*.77,math.sin(a)*r
   if f>0 and (j==8 or j==9) and f<=6 then
    local side=j==8 and -1 or 1
    local top=(j==8 and {-15,-15,-17,-18,-20,-22} or {-12,-14,-18,-19,-21,-24})[f]
    local x=side*({4,6,8,10,12,14})[f]
    if f<5 then
     line('gold',x,top,x-2*side,top+5-f)
     line('ivory',x-side,top+1,x-side,top+3-math.floor(f/2))
    end
    line(f<=3 and 'shine' or 'gold',x,top,x,top)
   elseif f<5+j%3 then
    local len=math.max(0,5-f)
    line(j%2==0 and 'gold' or 'orchid',u,v,u+len*math.cos(a),v+len*math.sin(a))
    if j%3==0 and f<5 then star(u,v,1) else line('ivory',u,v,u,v) end
   end
  end
  if f==7 then line('gold',18,-12,18,-12);line('rose',5,24,5,24) end
 end
end
s:tag('Charge',1,6)
s:tag('Burst',7,14)
return s
