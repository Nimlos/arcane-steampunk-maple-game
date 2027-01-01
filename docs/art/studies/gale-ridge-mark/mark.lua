-- Gale Ridge, 300 x 248. Side elevation of the brass swallow above the pass.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"seam","#472932"}, {"umber","#774133"}, {"ochre","#ae6833"},
  {"crown","#df9844"}, {"gold","#ffce68"}, {"cream","#ffebaa"}, {"sun","#ffffe3"},
  {"patina","#45515a"}, {"jade","#688886"}, {"salt","#a5c5b0"},
  {"cleft","#29365b"}, {"slab","#455481"}, {"stone","#6276a2"},
  {"flint","#909fbe"}, {"ice","#b3cbf8"}, {"snow","#edf4ff"},
  {"wine","#851b43"}, {"red","#d52b42"}, {"silk","#f94848"}, {"rose","#ff9980"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=300,h=248,palette=palette}
local c=s:layer("swallow vane")
local function line(k,...)
  local v={...}
  for i=1,#v-3,2 do c:line(v[i],v[i+1],v[i+2],v[i+3],k) end
end
local function plate(k,...)
  local v,p={...},{}
  for i=1,#v,2 do p[#p+1]={v[i],v[i+1]} end
  c:poly(p,k)
  c:path(p,k,true)
end
local function bolt(x,y,r)
  c:circle(x,y,r,"seam",true)
  c:circle(x,y,r-1,"ochre",true)
  c:circle(x-1,y-1,r-2,"gold",true)
  c:circle(x-1,y-1,math.floor(r/3),"sun",true)
end

-- Armillary bearing. The rear arc passes behind the standard.
local function arch(rx,ry,half,depth)
  for x=-rx,rx do
    local h=math.floor(ry*math.sqrt(1-(x/rx)^2)+.5)
    local y=144+half*h
    local k=x<-14 and "gold" or x<1 and "crown" or x<18 and "ochre" or "patina"
    c:fill(114+x,y,1,depth,"seam")
    c:fill(114+x,y+1,1,depth-2,k)
    c:px(114+x,y+1,x<-7 and "cream" or "gold")
    c:px(114+x,y+depth-2,x<7 and "ochre" or "umber")
  end
end
for _,d in ipairs({-1,1}) do
  arch(25,21,d,5)
  arch(24,21,d,5)
end
arch(34,7,1,6)
local function collar(y,r,h)
  c:fill(114-r,y,2*r+1,h,"seam")
  for x=-r+1,r-1 do
    local t=x/r
    local k=t<-.86 and "ochre" or t<-.56 and "gold" or t<-.34 and "cream"
      or t<-.18 and "crown" or t<.24 and "ochre" or t<.4 and "umber"
      or t<.6 and "patina" or t<.8 and "jade" or "umber"
    c:fill(114+x,y+1,1,h-2,k)
    c:px(114+x,y+1,t<-.25 and "sun" or t<.3 and "gold" or "crown")
    if h>5 then c:px(114+x,y+h-2,t<0 and "ochre" or "umber") end
  end
end
collar(87,4,43)
-- Two split pennant ends behind the spindle, pulled taut in the gust.
for x=0,163 do
  local t=x/163
  local wave=math.sin(x*.085)
  local y=math.floor(123+6*t+wave*3+math.sin(x*.16)*1.5)
  local w=math.floor(5*(1-t*t))
  if x<147 then
    local low=y+math.floor(7+t*4+math.sin(t*23)*t*5)
    c:fill(122+x,low,1,1+w,"wine")
    if w>=2 then c:fill(122+x,low+1,1,w-1,"red") end
  end
  c:fill(122+x,y,1,2*w+1,"wine")
  if w>0 then c:fill(122+x,y+1,1,2*w-1,"red") end
  if w>1 then
    c:fill(122+x,y+1,1,w,wave<0.6 and "silk" or "red")
    c:px(122+x,y+1,wave<-.2 and "rose" or "silk")
  end
end
plate("wine",119,122,123,119,128,121,125,132,120,130)
line("silk",121,122,124,121,126,122,123,129)
line("rose",122,122,124,122)
collar(125,8,47)
collar(119,10,7)
collar(128,9,5)
collar(164,10,7)
collar(173,17,14)
collar(169,19,6)
collar(183,28,10)
for _,dx in ipairs({-22,-11,0,11,22}) do bolt(114+dx,188,2) end
arch(35,9,-1,8)
for _,v in ipairs({{84,143},{96,140},{113,139},{130,140},{145,144},{114,178}}) do
  bolt(v[1],v[2],2)
end

-- Broken ledges, with wind-scoured snow collected on the left faces.
plate("cleft",8,246,24,226,52,216,69,199,80,188,100,186,136,190,154,187,172,198,181,211,208,216,227,233,248,246)
local function crag(x,y,w,h)
  local function facet(k,...)
    local v={...}
    for i=1,#v,2 do
      v[i]=x+math.floor(w*v[i]/20)
      v[i+1]=y+math.floor(h*v[i+1]/20)
    end
    plate(k,table.unpack(v))
  end
  facet("slab",0,20,7,5,13,0,17,1,20,7,18,14,20,20)
  facet("stone",0,20,7,5,14,0,16,3,11,12,10,10,8,16)
  facet("flint",2,17,8,4,13,1,11,6,9,7)
  facet("linen_l",3,14,8,4,11,3,7,9)
  facet("cleft",9,20,16,7,15,12,17,11,14,15,13,20)
  facet("ice",5,8,9,3,13,0,18,1,19,4,15,3,12,6,11,5)
  facet("snow",4,9,9,2,13,0,17,1,12,3,10,5,9,4)
  facet("sun",6,6,10,1,14,0,11,2)
end
crag(44,186,67,60)
crag(93,187,55,59)
crag(119,186,60,60)
crag(15,210,61,36)
crag(53,201,87,45)
crag(4,222,42,24)
crag(80,224,69,22)
crag(133,209,59,37)
crag(163,215,59,31)
crag(196,228,64,18)

-- Wind arrow and twin vanes.
for i=0,3 do
  local x=180+i*7
  for _,d in ipairs({-1,1}) do
    plate("seam",x,106,x+11,106+d*11,x+19,106+d*11,x+9,106)
    plate(d<0 and "crown" or "ochre",x+2,106,x+12,106+d*10,x+16,106+d*10,x+8,106)
    line("gold",x+2,106,x+12,106+d*10,x+15,106+d*10)
  end
end
c:fill(29,104,181,5,"seam")
c:fill(29,105,180,3,"ochre")
line("gold",29,105,207,105)
line("sun",45,105,83,105)
plate("seam",11,106,49,94,41,106,49,118)
plate("crown",13,106,46,96,39,106)
plate("gold",13,106,46,96,32,104)
plate("umber",13,106,39,107,46,116)
line("sun",13,106,30,100,40,98)
line("cream",15,106,36,106,45,97)
line("crown",38,107,45,115)
for _,x in ipairs({56,176}) do
  c:fill(x,102,5,9,"seam")
  c:fill(x+1,103,3,7,"crown")
  line("cream",x+1,103,x+1,107)
end
bolt(114,106,8)
c:circle(116,107,4,"umber",true)
bolt(113,105,6)

-- The long feathers overlap at the shoulder. The raised wing catches the sun.
local function feather(x,y,u,v,bend,width,k)
  local function arc(offset)
    local p={}
    for i=0,24 do
      local t=i/24
      p[#p+1]={math.floor(x+(u-x)*t+.5),
        math.floor(y+(v-y)*t+4*t*(1-t)*(bend+offset)+.5)}
    end
    return p
  end
  local a,b=arc(-width),arc(width)
  local p={table.unpack(a)}
  for i=#b,1,-1 do p[#p+1]=b[i] end
  c:poly(p,k)
  c:path(p,"seam",true)
  c:path(arc(-width*.55),k=="ochre" and "crown" or "cream")
end
plate("umber",80,68,76,53,81,39,94,28,119,17,144,12,120,31,116,60)
for i=0,5 do
  feather(79,60-i*3,120+math.floor((i-2)^2*.8),60-i*8,-3,6,"crown")
end
feather(79,51,157,8,-11,6,"ochre")
feather(79,49,196,6,-14,4,"crown")
line("sun",89,35,105,25,121,19,136,14,153,10)
for i=0,4 do feather(79,63-i*4,102-i,52-i*6,-2,4,"jade") end
line("gold",80,64,76,54,77,47,81,39,90,31)
line("cream",77,53,78,46,82,39,88,34)

-- Scissor tail, back, throat and eye.
feather(118,72,280,37,5,5,"crown")
feather(120,72,271,83,0,5,"ochre")
plate("seam",47,65,56,62,62,57,69,55,76,56,85,59,101,57,118,58,143,62,172,65,151,72,127,82,109,88,88,87,72,81,58,69)
plate("ochre",53,65,62,59,69,56,76,57,85,60,101,58,118,59,143,63,167,65,146,72,125,80,110,85,88,86,72,80,58,68)
plate("patina",92,74,114,68,159,67,125,80,106,85,94,84)
plate("jade",94,72,119,64,131,67,155,66,139,70,126,69,122,72,116,70,111,74)
plate("gold",56,64,64,58,70,56,76,57,84,60,96,59,83,64,77,62,70,63,65,67)
plate("cream",59,66,69,68,77,65,83,73,81,82,72,78)
plate("crown",85,61,103,58,136,62,154,65,129,64,120,66,109,64,103,66)
line("cream",91,60,107,59,123,61,136,62)
line("sun",59,62,64,58,69,56,74,57)
line("gold",47,65,57,63,60,65)
c:circle(66,62,3,"umber",true)
c:circle(66,62,2,"outline",true)
c:px(65,61,"sun")
line("gold",65,65,69,64,71,62)
-- Near primaries sweep below the belly.
plate("umber",76,71,92,65,112,71,133,91,157,99,124,96,98,88,80,80)
feather(78,74,174,102,8,4,"ochre")
feather(79,75,155,96,5,4,"crown")
for i=0,3 do
  feather(84,75-i*2,136-4*i,91-i*6,1,5,i<2 and "crown" or "jade")
end
for i=0,4 do feather(77,71,108-i*2,85-i*5,1,4,i<3 and "gold" or "crown") end
plate("gold",76,70,81,66,87,66,94,69,88,70,92,74,87,74,88,78,80,76)
line("sun",77,73,77,70,81,67,86,66,89,67)
line("cream",79,76,86,81,99,87,112,91)
c:outline("outline")
return s
