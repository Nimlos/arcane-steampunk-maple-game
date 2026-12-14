-- Meridian Gateway: original static 336x80 side-on platform. Place at (0,109).
local curves=require('arcane.curves')
local materials=require('arcane.materials')
local palette={}
for _,v in ipairs(require('palette')) do palette[#palette+1]={v[1],v[2]} end
local extra={
 {'steel0','#252435'},{'steel1','#393447'},{'steel2','#575064'},
 {'gold0','#503024'},{'gold1','#80502b'},{'gold2','#b87b36'},
 {'gold3','#e5a84c'},{'gold4','#ffd279'},{'gold5','#ffe9b0'},
 {'stone0','#484052'},{'stone1','#635163'},{'stone2','#806575'},
 {'stone3','#a67b83'},{'stone4','#c59695'},{'stone5','#e7b5a0'},
 {'arch0','#202237'},{'arch1','#2c2e49'},{'arch2','#3b3e5b'},
 {'arch3','#4c4d68'},{'arch4','#686078'},
}
for _,v in ipairs(extra) do palette[#palette+1]=v end
local s=px.sprite{w=336,h=80,palette=palette}
s:tag('Platform',1,1); s:duration(1,1000)
local c=s:cel('platform',1)
local brass={'gold0','gold1','gold2','gold3','gold4','gold5'}
local function box(x,y,w,h,k) c:fill(x,y,w,h,k) end
local function line(x,y,xx,yy,k) c:line(x,y,xx,yy,k) end
local function bez(a,b,d,e,k) c:path(curves.cubic(a,b,d,e,80),k,false) end
-- Rear ironwork. Finials avoid the suspended trunk at x223..256.
box(126,10,210,2,'steel0'); line(126,10,335,10,'steel2')
line(126,12,335,12,'steel1'); line(126,31,335,31,'steel0')
for _,x in ipairs({128,144,178,210,270,302,334}) do
 box(x-1,9,3,25,'steel0'); line(x-1,14,x-1,30,'steel2')
 box(x-2,11,5,2,'steel1'); line(x-2,10,x+1,10,'gold2')
 box(x-2,31,5,3,'steel1'); line(x-2,31,x+1,31,'gold1')
 if x~=144 and x~=302 then
  box(x-1,6,3,3,'gold1'); c:px(x,5,'gold3'); c:px(x-1,6,'gold4')
  line(x-2,9,x+2,9,'gold2')
 end
end
for _,x in ipairs({151,166,185,200,218,233,248,263,278,293,310,325}) do
 bez({x-5,13},{x+3,16},{x+3,27},{x-5,31},'steel1')
 bez({x+5,13},{x-3,16},{x-3,27},{x+5,31},'steel1')
 line(x,17,x,27,'steel0')
end
for _,x in ipairs({158,192,282,318}) do
 line(x,20,x,14,'gold1'); line(x-3,14,x,18,'gold2')
 line(x+3,14,x,18,'gold1'); c:px(x-3,13,'gold3'); c:px(x,13,'gold2')
end
box(126,34,210,5,'stone0'); line(126,34,335,34,'stone3')
for _,x in ipairs({145,176,213,250,284,316}) do
 line(x,35,x,38,'steel0'); c:px(x+1,35,'stone2')
end
-- Continuous opaque floor; no image-derived data or random texture.
box(0,39,336,41,'arch0')
box(0,39,336,6,'stone2'); line(0,39,335,39,'stone4')
local courses={
 {40,{0,24,65,101,132,180,216,253,301,336}},
 {43,{0,12,46,87,122,157,199,238,274,318,336}}
}
for row,v in ipairs(courses) do
 local y=v[1]
 for i=1,#v[2]-1 do
  local x=v[2][i]; local w=v[2][i+1]-x
  box(x+1,y,w-2,2,((i+row)%3==0) and 'stone3' or 'stone2')
  line(x,y,x,y+1,'stone1')
  if i%2==0 then
   line(x+3,y,x+6,y,'stone4'); line(x+10,y,x+12,y,'stone3')
  end
 end
end
-- Worn fascia with irregular joints, warm lip and cooler lower face.
box(0,45,336,7,'stone1'); line(0,45,335,45,'stone3')
local joints={0,29,51,86,111,143,169,207,234,264,299,320,336}
for i=1,#joints-1 do
 local x=joints[i]; local w=joints[i+1]-x
 box(x+1,46,w-2,4,i%3==0 and 'stone0' or 'stone1')
 line(x,46,x,51,'steel0'); line(x+1,46,x+1,48,'stone2')
 line(x+3,45,x+5,45,'stone5'); line(x+8,45,x+11,45,'stone4')
 c:px(x+6,45,'stone2')
 if i%2==0 then
  line(x+6,47,x+10,47,'stone2'); line(x+w-7,50,x+w-3,50,'stone0')
 end
end
box(0,52,336,3,'gold1'); line(0,52,335,52,'gold3')
line(0,55,335,55,'steel0')
for _,x in ipairs({8,35,67,92,118,153,181,212,246,278,310,330}) do
 line(x,52,math.min(x+5,335),52,'gold4')
 line(x+1,53,math.min(x+3,335),53,'gold2')
end
-- Broad dark recesses below projecting curved stone archivolts.
box(0,56,336,24,'arch1')
for _,cx in ipairs({43,121,199,277,355}) do
 local outer=curves.cubic({cx-39,80},{cx-35,48},{cx+32,48},{cx+39,80},100)
 local recess=curves.cubic({cx-33,80},{cx-28,54},{cx+26,54},{cx+33,80},100)
 local p={{cx-39,80}}
 for _,q in ipairs(outer) do p[#p+1]=q end
 p[#p+1]={cx+39,80}; c:poly(p,'arch3')
 p={{cx-33,80}}; for _,q in ipairs(recess) do p[#p+1]=q end
 p[#p+1]={cx+33,80}; c:poly(p,'arch0')
 for _,b in ipairs({{-17,67,15,6},{1,66,16,7},{-24,75,22,5},{1,75,18,5},{22,77,5,3}}) do
  box(cx+b[1],b[2],b[3],b[4],'arch2')
 end
 c:path(recess,'arch0',false); c:path(outer,'steel1',false)
 for i=2,#outer do
  local q=outer[i]
  if q[1]<cx-4 and q[2]<77 then
   c:px(q[1],q[2],'gold1')
   if q[1]>cx-28 and i%9>1 then c:px(q[1],q[2],'gold2') end
  end
 end
 for _,b in ipairs({{-29,65},{-19,60},{-8,57},{13,59},{26,65}}) do
  line(cx+b[1],b[2],cx+b[1]+1,b[2]+2,'arch1')
 end
 box(cx-2,56,5,6,'gold0'); box(cx-2,56,4,4,'gold2')
 line(cx-2,56,cx+1,56,'gold4')
 materials.rivet(c,cx-1,58,brass,false)
end
-- Ginkgo fans grow out of the cropped pier caps, gilded mainly on the left.
local function fan(x,y,side)
 local tip=x+side*7
 bez({x,y},{x,y-6},{tip,y-8},{tip,y-12},'gold2')
 c:poly({{tip,y-8},{tip-5,y-12},{tip-4,y-14},{tip-2,y-14},{tip-1,y-15},{tip+1,y-15},{tip+2,y-14},{tip+4,y-14},{tip+5,y-12}},'gold2')
 line(tip,y-8,tip-2,y-13,'gold3'); line(tip,y-8,tip,y-14,'gold4')
 line(tip+1,y-10,tip+2,y-13,'gold1')
end
for _,x in ipairs({4,82,160,238,316}) do
 box(x-3,76,7,4,'steel0'); box(x-2,77,4,3,'gold1')
 line(x-2,77,x+2,77,'gold3'); c:px(x-1,79,'gold4')
 fan(x,77,-1); fan(x,77,1)
 line(x,75,x,62,'gold2')
 c:poly({{x,68},{x-3,63},{x-2,60},{x,59},{x+3,61},{x+3,63}},'gold2')
 line(x,66,x-1,60,'gold4'); line(x+1,65,x+2,61,'gold1')
 bez({x,75},{x-8,68},{x-12,69},{x-15,66},'gold2')
 bez({x,75},{x+8,68},{x+12,69},{x+15,66},'gold1')
end
return s
