-- Original Glasswater morning sky, 640x360; fixed screen (0,0), parallax 0%.
local function mix(a,b,t)
 local q={}
 for i=1,3 do q[i]=math.floor(a[i]+(b[i]-a[i])*t+.5) end
 return string.format('#%02x%02x%02x',q[1],q[2],q[3])
end
-- Study-local sky colors; the shared palette remains unchanged.
local palette=require('palette')
local seen={}
local function add(k) if not seen[k] then palette[#palette+1]={k,k}; seen[k]=true end end
for y=0,359 do add(mix({105,167,240},{190,220,247},math.min(1,math.floor(y/3)*3/115))) end
local function sunair(x,y)
 local d=math.sqrt((x-179)^2+(y-31)^2)
 local t=math.max(0,1-d/32)^1.8
 local h=math.min(1,math.floor(y/3)*3/115)
 return mix({105+85*h,167+53*h,240+7*h},{255,225,164},math.floor(t*24)/24)
end
for y=0,63 do for x=147,211 do add(sunair(x,y)) end end
for _,k in ipairs({'#ffe9b0','#fff5cf','#fff9df','#b4bde9','#d6c9eb','#efd2e7','#ffdfce','#fff0d6','#c7dcf6','#d7e1f6'}) do add(k) end
local s = px.sprite{w=640,h=360,palette=require('palette')}
local c=s:cel('morning-air',1)
for y=0,359 do
 local t=math.min(1,math.floor(y/3)*3/115)
 c:fill(0,y,640,1,mix({105,167,240},{190,220,247},t))
end
-- Warm morning aureole, deliberately subordinate to its small cream disk.
for y=0,63 do for x=147,211 do c:px(x,y,sunair(x,y)) end end
c:circle(179,31,11,'#ffe9b0',true)
c:circle(179,30,9,'#fff5cf',true)
c:ellipse(177,27,6,5,'#fff9df',true)
local cloud=s:cel('peach-clouds',1)
local shade,middle,rose,peach,cream='#b4bde9','#d6c9eb','#efd2e7','#ffdfce','#fff0d6'
-- Small cloudlets retain the bank envelopes with broken, wind-torn edges.
local function hash(x,y) return (x*73+y*137+x*y*19)%101 end
local function bank(lobes,base)
 local points={}
 for _,p in ipairs(lobes) do
  for dy=-p[4]+2,p[4]-1,5 do
   for dx=-p[3]+2,p[3]-1,6 do
    if (dx/p[3])^2+(dy/p[4])^2 < .83 then
     local x,y=p[1]+dx,p[2]+dy
     local n=hash(x,y)
     points[#points+1]={x+(n%3)-1,y+(math.floor(n/3)%3)-1,4+n%4,2+math.floor(n/7)%4,n}
    end
   end
  end
 end
 table.sort(points,function(a,b) if a[2]==b[2] then return a[1]<b[1] end return a[2]>b[2] end)
 for _,p in ipairs(points) do
  local x,y,rx,ry,n=table.unpack(p)
  cloud:ellipse(x,y,rx,ry,middle,true)
  if n%3==0 then cloud:line(x,y+ry,x+rx-1,y+ry-1,shade) end
  cloud:ellipse(x-1,y-1,rx-1,math.max(1,ry-1),rose,true)
  cloud:ellipse(x-2,y-2,math.max(1,rx-2),math.max(1,ry-2),peach,true)
  if n%4==0 then cloud:line(x-3,y-ry,x-1,y-ry,cream) end
 end
 -- Short staggered tails replace long horizontal bases.
 for i,p in ipairs(base) do
  for dx=0,p[3]-4,7 do
   local x=p[1]+dx
   local y=p[2]+hash(x,i)%3-1
   local width=3+hash(i,x)%4
   cloud:line(x,y,x+width,y-1,middle)
   if dx%3==0 then cloud:line(x+1,y-1,x+width-1,y-2,rose) end
  end
 end
end
bank({{292,39,12,5},{306,34,13,7},{320,29,12,9},{333,22,12,10},
 {345,22,14,9},{357,30,13,8},{370,35,13,5},{335,35,20,7},{312,40,19,4}},
 {{279,43,33},{301,45,38},{341,43,35},{322,39,14,peach},{352,37,12,rose}})
bank({{424,39,13,5},{438,31,13,8},{450,23,13,11},{463,14,14,11},
 {479,14,13,10},{490,23,16,12},{507,22,13,9},{521,28,12,8},
 {535,35,15,6},{478,33,23,9},{451,38,22,6},{510,37,20,5}},
 {{413,44,35},{435,46,53},{482,44,36},{518,43,35},{461,36,16,peach},{492,39,15,rose}})
bank({{567,40,13,5},{580,34,12,7},{594,30,10,8},{607,36,14,7},{627,41,17,5}},
 {{556,45,28},{587,46,32},{619,47,21}})
local function wisp(x,y,w)
 cloud:fill(x,y+3,w,1,shade)
 cloud:fill(x+3,y+1,w-6,2,middle)
 cloud:fill(x+7,y,w-12,1,peach)
 cloud:fill(x+math.floor(w*.4),y-2,math.max(2,math.floor(w*.2)),2,rose)
end
for _,p in ipairs({{12,51,28},{56,45,32},{103,53,35},{204,45,25},
 {238,49,32},{272,55,26},{310,55,36},{355,51,35},{395,52,28},
 {431,56,31},{481,53,34},{528,55,30},{572,55,36},{611,54,30},
 {374,24,31},{407,20,30},{543,19,22},{604,22,29}}) do wisp(p[1],p[2],p[3]) end
for _,p in ipairs({{0,65,57},{78,62,47},{219,64,39},{278,68,61},
 {368,62,51},{455,65,61},{550,63,38},{603,68,37}}) do
 cloud:fill(p[1],p[2],p[3],1,'#c7dcf6')
 cloud:fill(p[1]+8,p[2]-1,math.max(1,p[3]-20),1,'#d7e1f6')
end
s:tag('MorningSky',1,1)
s:duration(1,1000)
return s
