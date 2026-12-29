-- N08 mist crossing, provisional 640x360 backdrop and flexible branch, side view.
-- Hold at the bow and walk behind the basket once the limb rises.
local p=require("palette")
for _,e in ipairs({
 {"sky","#d4f1de"},{"mist","#f6f7ce"},{"far","#a8daca"},{"ash","#89c7bd"},
 {"spray","#dff7e7"},{"blue","#6daeb0"},{"fir","#508d90"},{"spruce","#376673"},
 {"deep","#27455a"},{"bark","#483641"},{"twig","#715055"},{"lit","#a37154"},
 {"moss","#387263"},{"fern","#669949"},{"tip","#bcd968"},{"lime","#e4ee9a"}
}) do p[#p+1]=e end
local s=px.sprite{w=640,h=360,palette=p}
local function rnd(x,y) return ((x*57367 ~ y*5729 ~ (x*x*9277))%104729)%317 end
local function paint(c)
 local function box(...) c:fill(...) end
 local function oval(x,y,w,h,t) c:ellipse(x,y,w,h,t,true) end
 box(0,0,640,360,"sky")
 for i=-1,13 do
  local x=i*59+rnd(i,28)%24
  local k=i%2==0 and "far" or "ash"
  local y=rnd(i,3)%110
  c:poly({{x-10,-1},{x+20,-1},{x+9,95},{x+16,250},{x-17,250},{x-2,80}},k)
  c:poly({{x,110+y},{x+12,82+y},{x+68,52+y},{x+23,88+y}},k)
  for j=0,5 do oval(x-16+j*11,y-15+rnd(j,x)%18,23,12,k) end
 end
 for i=0,2 do
  local y=163+i*32
  local col=({"far","sky","spray"})[i+1]
  box(0,y,640,110,col)
  for x=0,660,17 do oval(x,y-rnd(x,i)%13,37,11,col) end
 end
 for _,a in ipairs({{111,38,120},{450,60,79},{550,21,106}}) do
  local x,w,y=table.unpack(a)
  box(x-18,y, w+34,8,"blue")
  box(x-6,y+8,w+11,225-y,"far")
  box(x,y,w,226-y,"spray")
  for i=1,w,3 do box(x+i,y,2,rnd(x,i)%64+19,i%2==1 and "sky" or "far") end
  for i=-6,w+9,4 do oval(x+i,222-rnd(i,x)%8,11,7,"spray") end
  for i=-4,w+6,3 do oval(x+i,y-4-rnd(i,x)%10,11,8,"fir") end
 end
 for x=0,650,13 do oval(x,236+rnd(x,1)%12,22,10,"spray") end
 for i=1,38 do
  local x=rnd(i,7)*2
  box(x,217+rnd(i,1)%45,3+rnd(x,0)%29,1,"sky")
 end
 for _,side in ipairs({0,640}) do
  local d=side==0 and 1 or -1
  local function trunk(t,w)
   local points={}
   for _,a in ipairs({{-10,0},{w+50,0},{w+20,50},{w+27,96},{w,177},{w+13,223},{w+80,267},{-10,269}}) do
    points[#points+1]={side+d*a[1],a[2]}
   end
   c:poly(points,t)
  end
  trunk("deep",64) trunk("spruce",51) trunk("deep",32)
  for i=0,5 do
   local x=side+d*(12+i*8)
   c:path({{x+30*d,0},{x+21*d,90},{x,171},{x+9*d,223},{x+53*d,261}},"spruce")
  end
 end
 for x=0,650,8 do
  local h=math.floor(75-56*math.sin(math.pi*x/640))
  oval(x,h+rnd(x,4)%15,27,17,"spruce")
  oval(x,h-12+rnd(x,5)%16,30,20,"deep")
  box(x-1,0,9,h,"deep")
  if rnd(x,1)%6==0 then
   local l=h+32+rnd(x,8)%60
   c:line(x,h,x,l,"spruce")
   for y=h+19,l,7 do
    local d=y%2==0 and 1 or -1
    c:poly({{x,y},{x+7*d,y-4},{x+6*d,y+1},{x,y+3}},"moss")
   end
  end
 end
 for x=4,639,3 do
  local h=math.floor(75-56*math.sin(math.pi*x/640))
  if rnd(x,2)%3==0 then
   local y=h+5+rnd(x,4)%19
   local d=x%2==0 and 1 or -1
   c:poly({{x,y},{x+d*9,y+7},{x+d*7,y+1}}, "moss")
  end
 end
 box(0,266,640,94,"deep")
 for x=0,639,24 do
  local y=281+rnd(x,8)%19
  c:poly({{x,268},{x+23,268},{x+18,y},{x+4,y+12},{x-3,y-3}},"spruce")
  box(x,y+21,13,2,"spruce")
 end
 for x=0,639 do
  local a=rnd(x//4,2)
  box(x,266,1,a%12+12,"moss")
  box(x,266,1,a%5+5,"fern")
  box(x,266,1,a%2+2,"tip")
  if a%6==1 then box(x,266,1,1,"lime") end
 end
 for _,x in ipairs({5,42,73,125,489,553,621}) do
  for j=-3,3 do
   local t=230+rnd(j,x)%26
   c:poly({{x,265},{x+j*7,t-3},{x+j*6+5,t+6}},j%2==1 and "moss" or "fern")
   c:line(x,265,x+j*7,t,"tip")
  end
 end
 for x=0,650,7 do
  local y=math.floor(333+23*math.sin(x/56))+rnd(x,1)%17
  oval(x,y,18,8,"moss") oval(x,y+5,22,11,"deep")
  oval(x,y+14,21,15,"pants_d") box(x,y+14,8,50,"pants_d")
 end
end
local function branch(c)
 local function box(...) c:fill(...) end
 local function limb(x)
  local r=math.max(0,math.abs(x-320)-30)/237
  return math.floor(126-math.max(0,r-0.8)*79)
 end
 for x=45,602 do
  local y=limb(x)
  local h=10+math.floor(math.max(0,math.abs(x-320)-102)/16)
  box(x,y,1,h,"bark") box(x,y+1,1,h//2,"twig")
  box(x,y,1,2,"lit")
  if rnd(x//7,6)%3==0 then box(x,y+3,1,1,"lit") end
  if math.abs(x-320)>64 then
   local r=rnd(x//4,18)
   box(x,y-3,1,4+r%6,"moss") box(x,y-4,1,4,"fern") box(x,y-4,1,1,"tip")
  end
 end
 for _,x in ipairs({65,127,216,420,519,558}) do
  local y=limb(x)-3
  for i=-3,3 do
   local t=y-7-rnd(x,i)%13
   c:poly({{x,y},{x+i*6,t},{x+i*4+3,t+7}},i%2==1 and "moss" or "fern")
  end
 end
end

-- The preview bends the branch under the two hooks. Leave the forest still.
paint(s:cel("surrounds",1))
branch(s:cel("surrounds",2))
for i,name in ipairs({"Forest","Branch"}) do
 s:duration(i,1000)
 s:tag(name,i,i)
end
return s
