-- Windward cape. A drying wing stretched from the yard to the cape wind.
local p = {table.unpack((require("palette")))}
for _,pair in ipairs({
  {"pitch","#382031"},{"umber","#543039"},{"knot","#694136"},{"grain","#8c5a40"},
  {"tan","#b98052"},{"ash","#dbab73"},{"flax","#ffd894"},{"sun","#fff6ca"},
  {"bronze","#a95621"},{"gold","#e88b22"},{"gleam","#ffc847"},
  {"binding","#823033"},{"brick","#aa3736"},{"red","#ce4233"},{"rose","#ee6042"},
  {"melon","#fa8355"},{"orange","#f37825"},{"mango","#ff982d"},
  {"apricot","#ffb441"},{"lemon","#ffcf61"},{"butter","#ffe896"}
}) do p[#p+1]=pair end
local s=px.sprite{w=432,h=254,palette=p}
local c=s:layer("drying frame")
local curves=require("arcane.curves")
local round=function(x) return math.floor(x+.5) end
local sin,abs=math.sin,math.abs
local function shade(r,t) return r[math.min(#r,math.max(1,round(t)))] end
local wood={"outline","pitch","umber","knot","grain","tan","ash","flax"}
local function beam(x,y,u,v,r,t)
  local vert=abs(v-y)>abs(u-x)
  local n=math.max(abs(v-y),abs(u-x))
  for i=0,n do
    local xx,yy=round(x+(u-x)*i/n),round(y+(v-y)*i/n)
    for k=-r,r do
      local g=k+.55*sin(.08*i+k*.54)+.45*sin(.21*i+k*.25)
      local a=t+.48*sin(g*2.7)+.6*sin(g*1.35)+.44*sin(.17*i+g)
      if k>r*.38 then a=a-1.6 end
      if k==1-r then a=t+2+.7*sin(.31*i) end
      if i==1 then a=t+1.6 end
      if abs(k)==r or i==0 or i==n then a=1 end
      c:px(xx+(vert and k or 0),yy+(vert and 0 or k),shade(wood,a))
    end
  end
end
local function stud(x,y,r,eye)
  c:circle(x,y,r,"pitch",true):circle(x,y,r-1,"bronze",true)
  c:circle(x,y-1,r-2,"gleam",true):line(x-1,y-r+1,x,y-r+1,"sun")
  if eye then c:circle(x,y,r-2,"umber",true):circle(x,y,r-3,nil,true) end
end
local function clasp(x,y,w,h)
  c:fill(x,y,w,h,"pitch"):fill(x+1,y+1,w-2,h-2,"bronze")
  c:fill(x+1,y+1,w-3,h-4,"gold"):line(x+1,y+1,x+w-3,y+1,"flax")
  c:line(x+2,y+2,x+2,y+h-3,"gleam"):px(x+2,y+1,"sun")
  for i=x+4,x+w-4,10 do stud(i,y+math.floor(h/2),2) end
end
-- Plaited cord follows a centreline. Light breaks over each twist.
local function cord(points,r)
  for k=r,0,-1 do
    for i,pt in ipairs(points) do
      local x,y=table.unpack(pt)
      local lit=(i+2*k)%7>1
      local col=k==r and "pitch" or k==r-1 and "grain" or lit and "ash" or "tan"
      c:circle(x,y,k,col,true)
      if k==0 then c:px(x,y-1,lit and "flax" or "tan") end
    end
  end
end
local function turns(x,y,w)
  for j=0,2 do
    local yy=y+j*5
    cord(curves.cubic({x-w,yy},{x-5,yy+4},{x+6,yy+4},{x+w,yy+2},2*w),3)
  end
end
beam(31,201,8,252,6,4)
beam(314,184,343,252,6,4)
beam(313,81,313,252,10,5)
clasp(301,237,24,12)
turns(313,134,11)
beam(31,60,31,252,11,5)
beam(35,12,35,111,8,5)
beam(24,56,151,56,7,5)
beam(119,61,65,112,5,4)

-- The lower edge pulls into a series of progressively smaller scallops.
local top={
  {{30,119},{95,106},{101,61},{174,56}},
  {{174,56},{212,54},{255,42},{285,33}},
  {{285,33},{344,11},{395,4},{424,15}}
}
local lugs={{31,217},{83,198},{151,182},{198,176},{233,162},{273,150},
            {308,126},{356,88},{397,35},{424,15}}
local edges={{44,200,67,191},{99,184,128,175},{161,169,184,167},
             {204,162,222,157},{240,147,262,142},{279,132,296,124},
             {311,102,335,83},{348,57,375,37},{401,21,412,15}}
local border=curves.contour(top)
for i=#edges,1,-1 do
  local a,b,d,e=table.unpack(edges[i])
  for _,pt in ipairs(curves.cubic(lugs[i+1],{d,e},{a,b},lugs[i],26)) do
    border[#border+1]=pt
  end
end
local cloth=s:layer("transmitted sun")
cloth:poly(border,"orange")
local amber={"binding","brick","red","orange","mango","apricot","lemon","butter","sun"}
local dye={"pitch","binding","brick","red","rose","melon","apricot"}
local linen={"binding","grain","tan","ash","flax","butter","sun"}
local function band(x)
  return 184-.35*x+12*sin((x-89)*.021)-.00063*(x-160)^2
end
for x=30,424 do
  for y=8,217 do
    if cloth:get(x,y) then
      local f=x+.52*y
      local d=y-band(x)
      local fold=(f+3*sin(.049*y))%53
      local a=6.9+.66*sin(.045*f)+.44*sin(.06*x-.051*y)+.3*sin(.087*f)-.004*(x-80)
      local ramp=amber
      if abs(d)<20 then
        ramp=dye
        a=a-1.95
        if f>211 and f<284 or f>408 then ramp=linen end
      end
      if fold<2 or abs(abs(d)-20)<1.2 then a=a-1.5
      elseif fold<4 then a=a+.65 end
      -- Cast shadows of the battens and trailing cord behind the thin cloth.
      if abs(y-57-.36*(x-173)+.001*(x-173)^2)<4 and x>123 and x<292
        or abs(x+.47*(y-54)-175)<2.4 or abs(x+.69*(y-72)-116)<2.5
        or abs(y-129+.003*(x-148)^2)<1.6 and x<236 then a=a-1.65 end
      local fleck=sin(math.floor(f/4)*4.3+math.floor(y/2)*7.2)
      if fleck>.95 then a=a+.55 elseif fleck<-.92 then a=a-.5 end
      cloth:px(x,y,shade(ramp,a))
    end
  end
end
cloth:path(border,"binding",true)
cloth:path(curves.contour(top),"sun")
cloth:outline("binding")
for x=58,343,6 do
  local side=(x<163 or x>265) and -20 or 20
  local y=round(band(x)+side)
  if cloth:get(x,y-3) and cloth:get(x,y+3) then
    cloth:line(x,y-2,x+2,y+2,"binding"):line(x-1,y-2,x+1,y+2,"sun")
  end
end
-- Overcast stitching runs down the cut sides of the linen repair.
for _,f in ipairs({211,284}) do
  for y=65,179,6 do
    local x=round(f-.52*y)
    if abs(y-band(x))<18 then
      cloth:line(x-2,y,x+2,y+2,"binding"):line(x-2,y-1,x+2,y+1,"sun")
    end
  end
end
c=s:layer("fittings")
for _,pt in ipairs(lugs) do stud(pt[1],pt[2],4,true) end
beam(32,7,32,252,9,5.5)
beam(118,11,118,252,8,5.5)
beam(112,114,180,51,5,5)
clasp(20,50,24,12)
clasp(105,17,26,10)
clasp(20,13,24,10)
clasp(107,233,22,14)
stud(128,99,5)
stud(175,56,6)
stud(285,33,5)
turns(118,151,10)
cord(curves.cubic({32,37},{69,41},{88,25},{118,21},92),2)
cord(curves.cubic({118,21},{148,46},{157,56},{175,56},64),2)
cord(curves.cubic({117,162},{109,194},{93,216},{84,239},82),3)
cord(curves.cubic({175,56},{212,59},{249,49},{285,33},115),2)
cord(curves.cubic({285,33},{333,25},{374,7},{424,15},144),2)
stud(118,22,5)
stud(175,56,4)
stud(285,33,4)
stud(424,15,4,true)
-- Brass-capped sight tube. The glass sits ahead of the mast in two clips.
cord(curves.cubic({32,92},{29,106},{39,100},{41,114},25),2)
turns(32,90,10)
c:fill(33,113,16,61,"pitch"):fill(34,114,14,57,"iron")
c:fill(36,117,10,49,"iron_l"):fill(39,118,4,50,"linen_l")
c:fill(35,145,12,23,"coat_d"):fill(37,145,8,21,"coat"):fill(38,145,3,18,"coat_l")
c:line(37,121,37,160,"flax"):line(38,122,38,141,"sun")
stud(41,114,7)
stud(41,170,7)
clasp(31,113,20,7)
clasp(31,164,20,7)
-- Stacked turns. The far side of the upper loop dips into the hollow.
c:ellipse(60,225,31,26,"pitch",true):ellipse(60,231,32,20,"umber",true)
cord(curves.cubic({31,210},{38,188},{79,190},{88,207},78),4)
cord(curves.cubic({33,208},{46,193},{74,198},{84,207},62),3)
for j=0,5 do
  local h=237-j*6
  local u=31+(j%3)*2
  local v=91-(j%2)*3
  cord(curves.cubic({u,h},{u+2,h+15},{v-2,h+12},{v,h-6},88),4)
end
cord(curves.cubic({36,205},{32,218},{32,244},{9,248},57),4)
cord(curves.cubic({87,205},{82,222},{68,244},{37,248},76),4)
-- Low cleat and bronze mounting plate.
clasp(79,243,29,9)
stud(93,238,7)
c:ellipse(93,229,14,5,"pitch",true):ellipse(93,228,13,4,"bronze",true)
c:ellipse(93,227,12,3,"gold",true):ellipse(91,226,9,2,"gleam",true)
c:line(83,226,92,225,"sun")
return s
