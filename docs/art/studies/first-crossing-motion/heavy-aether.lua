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
  local radius=({13,11,9,7,4,3})[i]
  for j=1,5 do
   local angle=i*.65+j*math.pi*.4
   local a,b=math.cos(angle)*radius,math.sin(angle)*radius
   line(j%2==0 and 'orchid' or 'gold',a,b,a-b*.25,b+a*.25)
   line('ivory',a,b,a,b)
  end
  if i>1 then star(0,0,math.min(3,i-1)) end
  if i>=3 then
   for _,sign in ipairs({-1,1}) do
    line('violet',-4,0,0,sign*6)
    line('rose',0,sign*6,4,0)
   end
  end
  if i==6 then
   line('orchid',-18,2,0,0)
   line('ivory',-11,1,0,0)
  end
 else
  local f=i-7
  if f<=3 then
   local r=({6,12,16,18})[f+1]
   for j=0,11 do
    local a=j*math.pi/6+.13*f
    local b=a+math.pi/6
    if f<2 or j%3~=f-2 then
     line(f==0 and 'ivory' or 'violet',.64*r*math.cos(a),r*math.sin(a),.64*r*math.cos(b),r*math.sin(b))
     line(f==3 and 'orchid' or 'rose',.64*r*math.cos(a)+1,r*math.sin(a),.64*r*math.cos(b)+1,r*math.sin(b))
    end
   end
  end
  if f<=1 then
   for _,side in ipairs({-1,1}) do
    line('orchid',-13,side*2,16,side)
    line('rose',0,side*15,side*2,0)
    line('ivory',0,side*11,0,0)
   end
   line('shine',-11,0,19,0)
   star(0,0,4)
  end
  for j=0,11 do
   local a=j*math.pi/6+.24
   local r=6+f*(2+j%3*.55)
   local u,v=math.cos(a)*r*.77,math.sin(a)*r
   if f<5+j%3 then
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
