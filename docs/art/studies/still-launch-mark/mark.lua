-- Still Launch, N10. Old tide line in the crotch of a salt-bleached tree.
local palette={table.unpack((require("palette")))}
local function ramp(name,colours)
  for i,hex in ipairs(colours) do palette[#palette+1]={name..i,"#"..hex} end
end
ramp("ash",{"543948","755061","906670","ae7f79","cb9986","e3af90","f6cba3","ffe6bf","fff4d7"})
ramp("oak",{"39202a","663533","995038","bf703e","e9954d","ffc36a","ffeb9c"})
ramp("blue",{"283041","374459","446171","57808a","75a6a4","a7ccbc"})
ramp("sail",{"641f32","8b2332","b62f34","cf3f36","e9563d","ff7750","ffac71"})
local s=px.sprite{w=400,h=256,palette=palette}
local c=s:layer("Stranded")
local sin,cos,floor=math.sin,math.cos,math.floor
local function R(x) return floor(x+.5) end
local function line(k,...) c:path({...},k) end
local function dot(x,y,r,k) c:circle(x,y,r,k,true) end

-- Sweep a taper along a series of knots. The surface nearest the centreline
-- wins at elbows so the ridges of the grain follow the turn of the limb.
local function limb(light,...)
  local knots={...}
  local field={}
  local length=0
  for i=2,#knots do
    local x,y,r=table.unpack(knots[i-1])
    local X,Y,F=table.unpack(knots[i])
    local dx,dy=X-x,Y-y
    local size=math.sqrt(dx*dx+dy*dy)
    local limit=math.max(r,F)
    for v=math.max(0,math.min(y,Y)-limit),math.min(255,math.max(y,Y)+limit) do
      for u=math.max(0,math.min(x,X)-limit),math.min(399,math.max(x,X)+limit) do
        local t=math.max(0,math.min(1,((u-x)*dx+(v-y)*dy)/(size*size)))
        local w=r+t*(F-r)
        local a,b=u-x-t*dx,v-y-t*dy
        local dist=math.sqrt(a*a+b*b)
        local key=v*400+u
        if dist<=w+.45 and (not field[key] or field[key][1]<w-dist) then
          local d=(a*dy-b*dx)/size
          local z=length+t*size
          local grain=d+.65*sin(z*.16+d*.31)+.45*sin(z*.43)
          local lac=sin(grain*1.52+sin(z*.08))+.7*sin(grain*.68-z*.04)
          local shade=light-2*(a+b)/w+.6*lac+.43*sin(z*.14)
          if lac< -1.32 then shade=shade-1.6 end
          if dist>w-.65 then shade=1.1+light*.23
          elseif dist>w-1.55 and a+b<0 then shade=shade+1.6 end
          field[key]={w-dist,"ash"..math.min(9,math.max(1,R(shade)))}
        end
      end
    end
    length=length+size
  end
  for key,f in pairs(field) do c:px(key%400,key//400,f[2]) end
end

-- Crown. Crooked switches come to hair-thin forks against the sky.
local function twig(...) line("ash1",...) end
twig({48,48},{34,40},{23,42},{17,39},{6,38})
twig({37,42},{31,35},{30,28},{23,21},{21,15})
twig({30,29},{24,27},{22,24},{14,21})
twig({60,28},{53,16},{42,12},{36,4})
twig({45,13},{34,13},{29,9},{12,6})
twig({89,46},{92,35},{97,23},{115,16},{118,10},{129,3})
twig({108,19},{108,11},{104,5})
twig({137,43},{143,27},{153,20},{157,10},{164,6})
twig({144,26},{143,21},{137,17},{134,11})
twig({48,117},{37,124},{30,123},{22,131},{13,134},{8,142})
twig({64,121},{58,136},{51,140},{45,148},{39,149})
twig({42,104},{30,98},{24,87},{13,77},{11,71})
twig({24,88},{24,81},{29,75},{30,67})
twig({16,109},{11,114},{3,114})
limb(3,{84,91,9},{74,62,7},{56,45,5},{50,33,3},{41,22,1},{40,17,0})
limb(4,{87,72,6},{90,46,3},{82,29,2},{82,21,1},{75,12,0})
limb(4,{57,46,4},{35,46,3},{19,52,1},{8,50,0})
limb(4,{108,104,10},{123,64,7},{143,43,4},{166,31,2},{178,19,0})
limb(4,{124,61,5},{116,48,3},{118,38,1},{112,31,0})
limb(3,{86,152,12},{75,128,9},{54,113,6},{31,108,4},{21,110,2},{4,105,0})
limb(5,{61,118,4},{54,99,3},{40,86,1},{37,73,0})
twig({52,98},{53,85},{57,81},{57,71})
twig({341,75},{333,61},{332,53},{323,48},{320,41})
twig({343,73},{328,62},{324,51},{316,46},{315,37})
twig({344,58},{347,46},{348,37},{356,32},{358,24},{367,16})
twig({353,35},{345,24},{338,21},{334,14})
twig({367,56},{381,55},{386,61},{394,62})
twig({372,91},{382,88},{388,91},{396,87})
twig({367,90},{379,98},{382,105},{389,110})
twig({298,107},{303,112},{317,119},{332,118},{340,113},{350,111})
limb(4,{258,119,10},{310,104,8},{335,84,5},{343,58,4},{359,45,2},{379,40,1},{394,27,0})
limb(5,{333,86,3},{350,83,2},{363,91,1},{374,90,0})
limb(4,{343,59,3},{360,61,2},{377,50,1},{391,48,0})

-- Far roots and the old hollow visible between the buttresses.
limb(2,{165,260,21},{147,226,14},{123,208,15},{99,168,21},{97,112,25},{90,73,16},{68,36,7},{66,17,4},{55,5,0})
limb(3,{61,262,26},{81,226,17},{89,189,14},{119,157,15},{160,132,15},{206,129,9},{248,111,8})
limb(5,{11,259,8},{33,244,11},{55,220,15},{66,190,13},{88,169,17},{96,143,19},{96,108,16},{104,75,12},{119,50,6},{136,37,2},{140,31,0})
limb(4,{102,143,10},{121,149,10},{144,132,10},{163,117,6})
limb(4,{177,216,12},{175,192,15},{182,170,11},{210,134,12},{241,119,10})
limb(5,{199,261,14},{185,239,14},{164,208,14},{141,201,12},{122,207,14},{104,227,14},{88,261,22})
limb(6,{92,261,15},{100,234,12},{123,204,13},{140,188,14},{145,161,13},{159,137,10},{183,124,11},{210,128,8},{247,119,8})

-- Rigging and rail on the far side.
local function spar(x,y,u,v)
  for i=-2,2 do line(({"oak1","oak6","oak4","oak3","oak1"})[i+3],{x+i,y},{u+i,v}) end
end
line("oak1",{129,89},{191,27},{155,90})
line("oak2",{187,7},{286,83},{187,92})
line("oak2",{183,36},{174,59},{160,78},{153,91})
spar(170,99,188,5)
for i=0,3 do spar(130+i*12,77+i,130+i*12,89+i) end
for i=0,3 do line(({"oak1","oak6","oak4","oak1"})[i+1],{120,75+i},{174,78+i}) end
for _,p in ipairs({{188,7},{183,30},{178,58},{173,84}}) do
  c:rect(p[1]-3,p[2],7,4,"oak1")
  c:rect(p[1]-2,p[2]+1,5,2,"oak5")
  c:px(p[1]-2,p[2]+1,"oak7")
end

-- Holes open right through the worn canvas. Shade the cloth across its folds.
local canvas={
  {191,12},{202,27},{225,43},{243,52},{270,71},{248,67},{235,69},{240,66},
  {230,66},{231,64},{221,66},{213,75},{215,69},{211,70},{205,68},{194,73},
  {191,81},{190,76},{182,84},{185,77},{179,79},{185,62},{190,36}
}
local function cut(x,y)
  return (x-219)^2+3*(y-59)^2<30 or (x-223)^2+(y-58)^2<6
    or (x-246)^2+(y-61)^2<4 or (x-193)^2+(y-66)^2<3
end
for y=12,84 do
  local xs={}
  for i,a in ipairs(canvas) do
    local b=canvas[i%#canvas+1]
    if (a[2]<=y)~=(b[2]<=y) then
      xs[#xs+1]=R(a[1]+(y-a[2])*(b[1]-a[1])/(b[2]-a[2]))
    end
  end
  table.sort(xs)
  for i=1,#xs,2 do
    for x=xs[i],xs[i+1] do
      if not cut(x,y) then
        local u=(x-190)/(y+1)
        local fold=sin(u*18+y*.04)+sin(u*8)
        local v=3.65+.74*fold+.36*sin(x*.32-y*.37)+.19*sin(floor(x/2)+y*.81)
        if x==xs[i]+1 or cut(x,y-1) then v=6 end
        if cut(x,y+1) or cut(x+1,y) then v=1 end
        c:px(x,y,"sail"..R(v))
      end
    end
  end
end
c:path(canvas,"sail1",true)
line("sail6",{193,20},{203,30},{224,45},{242,54},{260,66})
line("sail2",{195,30},{203,49},{214,65})
line("sail5",{193,33},{198,53},{198,68})
line("sail2",{208,36},{224,52},{239,65})
line("sail1",{201,69},{197,73},{196,79})
line("sail2",{249,66},{256,68},{259,71})

-- Toothed wheel, winding drum and crank.
for i=0,15 do
  local a=i*math.pi/8
  local x,y=256+R(12*cos(a)),86+R(12*sin(a))
  c:rect(x-2,y-2,4,4,"oak1")
  c:rect(x-1,y-1,2,2,"oak5")
  if i%2==0 then
    spar(256,86,x,y)
    line("oak5",{256,86},{x,y})
  end
end
for i=0,4 do c:circle(256,86,12-i,({"oak1","oak6","oak5","oak3","oak1"})[i+1]) end
dot(256,86,5,"oak1")
dot(255,85,3,"oak5")
dot(254,84,1,"oak7")
local function brass(x,y,w,h)
  c:rect(x,y,w,h,"oak1")
  for i=1,w-2 do
    local t=i/w
    local v=t<.18 and 4 or t<.32 and 6 or t<.42 and 7 or t<.65 and 5 or t<.81 and 3 or 4
    c:rect(x+i,y+1,1,h-2,"oak"..v)
  end
  c:rect(x+2,y+1,w-4,1,"oak6")
end
brass(273,63,14,18)
brass(269,59,22,6)
brass(270,72,20,6)
for i=-1,2 do line(i==0 and "oak6" or "oak1",{289,73+i},{297,72+i},{301,61+i},{311,61+i}) end
brass(309,58,7,6)

-- The sheer rises at both ends. Sea-green paint has chipped through on
-- the plank seams, exposing the earlier coat of varnish.
local function rail(x) return R(92-.00115*(x-186)^2) end
for x=117,323 do
  local y=rail(x)
  local h=R(29-.64*math.max(0,math.abs(x-212)-64)^2/23-.00045*(x-214)^2)
  h=math.min(h,4+(x-117)*1.62,4+(323-x)*1.04)
  for j=0,floor(h) do
    local k
    local chip=sin(floor((x+j)/3)*3.12+j*4.77)+sin(x*.25+j*.52)
    if j<7 then
      k=({"oak1","oak7","oak5","oak4","oak3","oak2","oak1"})[j+1]
      if j==3 and x%13==3 then k="oak1" end
    elseif j>=h-4 then k=j>h-2 and "oak1" or "oak3"
    else
      local a=j%6
      local n=a==0 and 1 or a==1 and 5 or 4
      if j>16 or x<143 then n=n-1 end
      if j>21 then n=n-1 end
      k="blue"..math.max(1,n)
      if chip>1.46 then k=j>18 and "oak3" or "oak5" end
      if j==9+R(2*sin(x*.18)) and x>179 then k="oak6" end
    end
    c:px(x,y+j,k)
  end
end
for _,x in ipairs({135,184,190,302}) do
  for i=-2,2 do
    local k=({"oak1","oak6","oak4","oak3","oak1"})[i+3]
    local d=x>290 and -1 or 1
    line(k,{x+i,rail(x)},{x+i+2*d,rail(x)+11},{x+i+10*d,rail(x)+(x>290 and 22 or 25)})
  end
end
-- Near side of the fork grips the keel.
limb(5,{91,164,9},{106,150,8},{115,145,7},{136,126,6},{140,111,3},{139,98,1})
limb(5,{135,166,7},{142,149,7},{172,121,5},{180,103,2},{179,99,0})
limb(6,{160,195,7},{184,161,9},{202,139,10},{232,121,9},{264,114,7},{288,106,5},{305,97,0})
line("oak1",{186,92},{193,118},{201,137},{205,143})
line("oak6",{187,92},{194,118},{202,137},{206,143})
line("oak1",{188,92},{195,118},{203,137},{207,143})

-- A corroded eye and links that lie slack at both salt shelves.
local function link(x,y,across)
  local a,b=across and 3 or 2,across and 2 or 3
  c:ellipse(x,y,a,b,"oak1")
  c:ellipse(x,y,a-1,b-1,"oak4")
  line("oak6",{x-a+1,y-1},{x-1,y-b+1},{x,y-b+1})
  c:px(x,y,"oak1")
end
c:poly({{298,83},{319,74},{315,85},{297,101},{289,104}}, "blue3")
line("oak1",{299,77},{318,71})
line("oak7",{299,78},{318,72})
line("oak5",{299,79},{318,73})
line("oak4",{299,80},{318,74})
line("oak2",{299,81},{318,75})
line("oak1",{299,82},{318,76})
line("oak6",{301,87},{314,82})
line("blue1",{298,95},{308,91})
for i=-3,3 do
  local k=({"oak1","oak7","oak6","oak5","oak4","oak3","oak1"})[i+4]
  line(k,{322+i,72},{319+i,80},{313+i,85},{305+i,96},{296+i,103})
end
brass(315,70,12,6)
dot(313,84,5,"oak1")
dot(313,84,4,"oak5")
dot(313,84,3,"oak2")
dot(313,84,2,"oak1")
local links={
  {313,89},{312,95},{312,101},{311,107},{310,113},{309,119},{308,125},{306,131},
  {303,136},{298,140},{292,142},{286,143},{282,147},{280,153},{279,159},
  {277,165},{275,171},{271,176},{266,181},{261,185},{255,188},{249,189},
  {243,187},{237,185},{231,186},{225,189},{219,190}
}
c:path(links,"oak2")
for i,p in ipairs(links) do link(p[1],p[2],i>=10 and i<=12 or i>=19) end

-- Old colonies on the bark where the water stood.
for _,p in ipairs({
  {41,228,4},{46,222,5},{51,228,3},{56,220,4},{54,214,3},{61,217,2},
  {93,244,4},{98,248,3},{103,242,3},{98,239,2},{167,210,3},{173,215,5},{180,212,3}
}) do
  local x,y,r=table.unpack(p)
  dot(x,y+1,r+1,"ash2")
  dot(x,y,r,"ash6")
  dot(x-1,y-1,r-1,"ash9")
  dot(x,y,r-2,"ash3")
end
return s
