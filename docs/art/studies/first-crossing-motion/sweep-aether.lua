-- Aether Sweep. The palm draws an orbit in perspective. A broad edge
-- crosses the two targets and curls back into motes within melee range.
local palette=require('palette')
for _,v in ipairs({
 {'violet','#6132ba'},{'lilac','#ac71ff'},{'bloom','#e9aeff'},
 {'gold','#ffb54d'},{'cream','#ffe5a2'},{'light','#fffaff'}
}) do palette[#palette+1]=v end
local s=px.sprite{w=128,h=96,palette=palette}
local timing={50,50,50,50,33,34,33,50,50,50,50,50,50,50}
local hand={{35,30},{31,21},{23,17},{15,17},{13,28},{22,41},{43,41},{54,35},{57,26},{54,16},{49,12}}
local function round(x)return math.floor(x+0.5)end
for i,ms in ipairs(timing) do
 local c=s:cel('aether',i)
 s:duration(i,ms)
 local function l(col,x,y,u,v)
  c:line(24+round(x),16+round(y),24+round(u),16+round(v),col)
 end
 local function spark(x,y,r)
  l('gold',x-r,y,x+r,y)
  l('cream',x,y-r-1,x,y+r+1)
  l('light',x,y,x,y)
 end
 if hand[i] then
  local x,y=table.unpack(hand[i])
  spark(x,y,i<3 and 1 or 2)
  if i<6 then
   for j=1,4 do
    local a=i*.83+j*math.pi*.5
    local u,v=x+7*math.cos(a),y+5*math.sin(a)
    l('lilac',u,v,u+1,v-1)
   end
  end
 end
 -- Separate leading and trailing angles control how much of the arc survives.
 local span=({
  {0,0},{0,0},{0,0},{0,0},{-.62,-.52},{-.64,-.34},
  {-.61,.31},{-.42,.92},{-.1,1.52},{.23,1.92},
  {.65,2.14},{1.17,2.19},{1.52,2.24},{1.7,2.26},
 })[i]
 if i>=5 then
  local function at(a,inset)
   local lift=math.max(0,8-i)*math.max(0,-a)*7
   return 41+(53-inset)*math.sin(a),25+(18-inset*.7)*math.cos(a)-7*math.sin(a)-lift
  end
  local a,b=span[1],span[2]
  for j=0,71 do
   local t=j/72
   local u=a+(b-a)*t
   local width=math.sin(t*math.pi)*math.min(8,(i-4)*2,15-i)
   if i<13 then
    for d=0,round(width) do
     local x,y=at(u,d)
     local X,Y=at(u+(b-a)/72,d)
     l(d==0 and 'light' or d==1 and 'bloom' or d<width*.68 and 'lilac' or 'violet',x,y,X,Y)
    end
    if j%12<9 then
     local x,y=at(u,-3)
     local X,Y=at(u+(b-a)/72,-3)
     l('gold',x,y,X,Y)
    end
   end
  end
  for j=0,6 do
   local x,y=at(a+(b-a)*j/6,j%2==0 and -3 or 3)
   if i<12 or j%2==0 then spark(x,y,i<12 and j%3==0 and 1 or 0) end
  end
  if i>=9 then
   for j=1,8 do
    local x,y=at(.1+j*.21,3+(j%3)*3)
    local f=i-9
    x=x+f*(j%3-1);y=y-f*1.6
    if f<3+j%4 then l(j%2==0 and 'gold' or 'bloom',x,y,x+1,y) end
   end
  end
 end
end
s:tag('SweepArc',1,14)
return s
