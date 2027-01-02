-- Sky Anchor, 216 x 204. Suspended iron and sunlit turf seen side on.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"seam","#392733"},{"oxide","#693b33"},{"rust","#9e5130"},{"copper","#cb733b"},
  {"edge","#f4a858"},{"glint","#ffdc92"},{"sun","#fff7c0"},
  {"soot","#342c3c"},{"slate","#514858"},{"blue","#746679"},{"steel","#aca0a0"},
  {"clay","#786060"},{"rock","#99786b"},{"stone","#bd9c84"},{"chalk","#e1bd8e"},
  {"ivy","#46452b"},{"leaf","#6d762b"},{"grass","#96a635"},{"lime","#cfd343"},
  {"straw","#ffe864"},{"glass","#418caa"},{"ice","#74defc"},{"spark","#edfffb"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=216,h=204,palette=palette}
local c=s:layer("Sky Anchor")
local floor,sin,cos=math.floor,math.sin,math.cos
local function round(n) return floor(n+.5) end
local function line(k,x,y,u,v) c:line(x,y,u,v,k) end
local function box(k,x,y,w,h) c:fill(x,y,w,h,k) end
local function poly(k,...)
  local p,a={},{...}
  for i=1,#a,2 do p[#p+1]={a[i],a[i+1]} end
  c:poly(p,k)
end
local function stud(x,y)
  c:circle(x,y,1,"seam",true)
  c:px(x,y,"copper"):px(x,y-1,"glint")
end
local function wheel(x,y,r)
  c:circle(x,y,r,"rust",true)
  c:circle(x-1,y-1,r-1,"edge",true)
  c:circle(x,y,r-2,"copper",true)
  c:circle(x,y,r-3,"soot",true)
  c:circle(x,y,r,"seam"):circle(x,y,r-3,"oxide")
  for i=0,7 do
    local a=i*math.pi/4
    local dx,dy=cos(a),sin(a)
    local u,v=x+round((r-4)*dx),y+round((r-4)*dy)
    line("oxide",x,y+1,u,v+1)
    line(i<4 and "copper" or "edge",x,y,u,v)
    local bx,by=x+round((r-2)*dx),y+round((r-2)*dy)
    c:px(bx,by,"oxide"):px(bx,by-1,"glint")
  end
  c:circle(x,y,4,"seam",true):circle(x,y,3,"rust",true)
  c:circle(x-1,y-1,2,"edge",true):circle(x,y,1,"soot",true)
  c:px(x-1,y-1,"sun")
end

-- Broken stone teeth and hanging runners below the turf.
poly("clay",18,6,36,23,48,25,60,35,76,37,96,28,119,30,155,25,188,12,199,0,45,0)
for i,t in ipairs({{31,11,11,6},{49,11,20,-3},{61,10,23,5},{88,9,28,0},
                   {127,16,30,5},{173,18,19,-6},{146,13,35,-4},{70,18,44,4}}) do
  local x,w,h,d=table.unpack(t)
  local tip=x+d
  poly("slate",x-w,5,x+w,1,x+w-2,h*.45//1,tip+3,h-2,tip,h,tip-6,h-5)
  poly("rock",x-w,5,x-1,3,x+4,15,tip,h-2,tip-6,h-6)
  poly("stone",x-w+2,9,x-3,11,x-6,21,tip-5,h-6)
  poly("clay",x+5,9,x+w,3,x+w-3,h//2,x+2,h-7,x+5,h//2)
  line("chalk",x-w+2,9,tip-6,h-6)
  line("oxide",tip,h,tip+4,h-4)
end
-- Flakes on angled bedding planes break up the stone below the moss.
local function scuff(left,top,right,bottom,bright,dark)
  for y=top,bottom do
    for x=left,right do
      local a=floor((x+y*.6)/4)
      local b=floor((y-x*.37)/3)
      local light=sin(a*4.3+b*7.9)+.36*cos(a+b*4)
      local k=c:get(x,y)
      if light>1 and bright[k] then c:px(x,y,bright[k])
      elseif light<-.9 and dark[k] then c:px(x,y,dark[k]) end
    end
  end
end
scuff(14,7,199,44,{slate="clay",clay="rock",rock="stone",stone="chalk"},
  {rock="clay",stone="rock",clay="slate"})
for _,t in ipairs({{38,18,31},{43,21,16},{178,14,12}}) do
  local x,y,len=table.unpack(t)
  for j=0,len do
    local u=x+round(1.3*sin(j*.36))
    c:px(u,y+j,"ivy")
    if j%5==1 then
      local d=j%10==1 and 1 or -1
      line("leaf",u,y+j,u+3*d,y+j+3)
      line("grass",u+d,y+j,u+3*d,y+j+1)
    end
  end
end
box("seam",90,3,69,18)
for _,y in ipairs({8,16}) do
  box("rust",90,y,69,4)
  box("edge",90,y,69,1)
  box("oxide",90,y+3,69,1)
  for _,x in ipairs({91,121,136,154}) do
    box("oxide",x,y-1,4,6)
    box("copper",x+1,y-1,2,5)
    box("glint",x+1,y,2,1)
  end
end
for x=16,195,3 do
  local y=round(4+sin(x*.13)+sin(x*.47)+2*cos(x*.054))
  local d=round(3*sin(x*.72))
  box("leaf",x,0,5,y+2)
  poly("ivy",x,y,x+5,y-1,x+d+2,y+5)
  poly("grass",x-1,y-2,x+4,y-2,x+d+2,y+2)
  line(x%2==0 and "straw" or "lime",x-1,y-2,x+3,y-3)
  if x%4==0 then line("lime",x,0,x+3,y-2) end
end
for _,x in ipairs({148,159}) do
  local y=x==148 and 7 or 3
  box("seam",x-5,y,11,21)
  box("glass",x-4,y+3,9,14)
  box("ice",x-3,y+3,6,13)
  box("spark",x-2,y+5,2,8)
  box("spark",x+1,y+12,2,2)
  for _,v in ipairs({y,y+16}) do
    box("oxide",x-6,v,13,5)
    box("copper",x-5,v+1,11,3)
    box("glint",x-4,v+1,6,1)
    stud(x+3,v+2)
  end
end
wheel(108,15,11)

-- Alternating links seen broadside and edge on. The eye is open to the sky.
local function link(y,w,h,r)
  for v=-h,h do
    for u=-w,w do
      local b=math.max(0,math.abs(v)-h+w)
      local d=math.sqrt(u*u+b*b)
      if d<w+.45 and d>w-r-.5 then
        local light=u+v*.85<0
        local k=light and "rust" or "oxide"
        if d>w-.65 or d<w-r+.5 then k="seam"
        elseif d>w-1.6 then k=light and "glint" or "copper"
        elseif d<w-r+1.6 then k=light and "oxide" or "edge"
        elseif v<0 then k="steel" end
        c:px(108+u,y+v,k)
      end
    end
  end
end
link(38,5,8,3)
link(57,5,8,3)
link(84,11,11,5)
for _,y in ipairs({28,47,67}) do
  box("seam",106,y-6,5,14)
  box("rust",107,y-5,3,12)
  line("edge",107,y-4,107,y+4)
  line("glint",107,y-4,107,y-2)
  line("oxide",109,y-3,109,y+5)
end

-- Shank and bent arms share a bronze keel. Distances are from the shank.
for _,side in ipairs({-1,1}) do
  local function facet(k,...)
    local a={...}
    for i=1,#a,2 do a[i]=108+a[i]*side end
    poly(k,table.unpack(a))
  end
  local lit=side<0
  facet("oxide",0,88,4,88,8,151,12,164,22,170,28,186,12,191,5,196,0,201)
  facet(lit and "blue" or "slate",0,89,3,89,6,150,9,163,13,170,0,181)
  facet("soot",2,108,5,115,6,149,3,150)
  facet(lit and "edge" or "copper",4,112,7,150,6,145)
  facet("rust",0,151,2,154,2,171,0,178)
  facet("slate",0,187,17,185,10,189,2,196)
  facet("rust",0,198,12,190,20,188,10,192,0,201)
  facet("oxide",8,154,13,164,21,168,29,168,39,165,47,159,56,145,
        61,149,55,163,46,174,35,182,27,186,13,188,8,182)
  facet("slate",10,158,13,164,23,169,32,168,43,163,56,146,
        59,150,52,165,41,176,27,184,13,186)
  facet("soot",12,175,25,178,38,174,48,167,57,156,52,165,41,176,27,184,13,186)
  facet(lit and "steel" or "blue",11,161,16,166,24,169,34,168,45,161,55,149,
        48,161,37,170,22,175,15,171)
  facet("edge",13,164,22,168,30,168,43,162,36,167,27,170,20,169)
  facet("glint",26,168,32,167,27,169)
  facet("rust",10,186,19,179,34,176,25,179,22,185,22,180)
  facet("copper",10,180,22,178,31,174,25,178)
  facet("copper",25,184,27,174,33,168,29,175,27,185)
  facet("glint",27,175,30,170,28,175)
  facet("copper",7,174,14,163,16,162,10,174)
  -- The arrowhead hooks curl inwards above the open crotch.
  facet("rust",37,154,46,146,52,137,55,126,60,134,64,146,64,156,62,164,55,155)
  facet(lit and "edge" or "copper",39,153,49,143,55,126,56,137,52,149)
  facet("oxide",42,153,50,148,56,134,61,148,62,161,55,153)
  facet("slate",46,152,52,148,56,138,58,150,61,158,55,152)
  facet("soot",55,151,56,140,60,155)
  facet("glint",38,154,46,147,51,140,46,149)
  facet(lit and "glint" or "edge",55,127,61,139,63,148,59,137)
  facet("edge",38,154,51,152,47,154)
  stud(108+side*62,151)
  stud(108+side*46,167)
end
scuff(44,111,172,184,{slate="blue",blue="steel",soot="slate",rust="copper"},
  {slate="soot",blue="slate",rust="oxide"})
line("edge",107,111,107,149)
line("oxide",108,111,108,153)
line("edge",107,155,107,168)
line("glint",107,130,107,134)
box("seam",75,99,67,9)
for i,k in ipairs({"edge","steel","blue","slate","soot","oxide","rust"}) do
  box(k,75,99+i,67,1)
end
for _,x in ipairs({84,88,93,119,127,130}) do
  line("slate",x,102,x+2,104)
  line("glint",x,100,x+2,100)
end
local function band(x,y,w,h)
  box("seam",x,y,w,h)
  box("rust",x+1,y+1,w-2,h-2)
  box("copper",x+2,y+1,w//2,h-2)
  box("edge",x+2,y+1,2,h-2)
  box("edge",x+1,y+1,w-2,1)
  box("glint",x+2,y+1,w//2,1)
  box("oxide",x+w-3,y+2,2,h-3)
  box("copper",x+w-2,y+2,1,h-3)
end
for _,x in ipairs({75,141}) do
  c:circle(x,103,5,"oxide",true)
  band(x-3,97,7,13)
  stud(x,103)
end
band(100,97,17,13)
band(98,148,21,6)
for _,x in ipairs({102,114}) do stud(x,151) end
c:circle(108,103,3,"oxide",true):circle(108,103,2,"edge",true)
stud(108,103)
wheel(108,178,12)
c:outline("outline")
return s
