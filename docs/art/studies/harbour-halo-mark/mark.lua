-- Harbour Halo. A fixed Fresnel beacon suspended from a quay davit.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"soot","#382735"}, {"umber","#603834"}, {"bronze","#945235"},
  {"copper","#c87b40"}, {"gilt","#eba347"}, {"edge","#ffd88c"},
  {"pitch","#263140"}, {"patina","#335051"}, {"sea","#537373"}, {"foam","#83a193"},
  {"ash","#a04c23"}, {"burnt","#d87521"}, {"orange","#f59425"},
  {"glaze","#ffb33a"}, {"lemon","#ffcf58"}, {"torch","#ffe88e"},
  {"spark","#fff4bc"}, {"sun","#fffde7"},
}) do palette[#palette+1]=colour end
local s=px.sprite{w=282,h=255,palette=palette}
local c=s:layer("Harbour light")
local abs, sqrt, cos, sin, pi = math.abs, math.sqrt, math.cos, math.sin, math.pi
local function round(x) return math.floor(x+.5) end
local metal={"outline","soot","umber","bronze","copper","gilt","edge","spark"}
local glass={"ash","burnt","orange","glaze","lemon","torch","spark","sun"}
local function pick(ramp,val) return ramp[math.min(#ramp,math.max(1,round(val)))] end
local function bolt(x,y,r)
  c:circle(x,y,r,"outline",true)
  c:circle(x,y,r-1,"bronze",true)
  c:line(x-r+1,y,x,y-r+1,"gilt")
  c:px(x,y-r+1,"edge")
end
local function bar(x,y,w,h)
  c:fill(x,y,w,h,"outline")
  c:fill(x+1,y+1,w-2,h-2,"pitch")
  c:fill(x+1,y+1,w-2,1,"copper")
  c:fill(x+1,y+2,w-2,1,"umber")
  c:fill(x+2,y+h-2,w-4,1,"bronze")
  for i=4,w-16,19 do
    c:fill(x+i,y+3,14,h-6,"patina")
    c:line(x+i,y+3,x+i+4,y+3,"sea")
    c:line(x+i+7,y+1,x+i+11,y+1,"edge")
    bolt(x+i-1,y+math.floor(h/2),1)
  end
end
local function post(x,y,h)
  c:fill(x-5,y,11,h,"outline")
  for i,col in ipairs({"gilt","umber","sea","patina","patina","pitch","pitch","umber","bronze"}) do
    c:fill(x-5+i,y+1,1,h-2,col)
  end
  for _,v in ipairs({y,y+h-6}) do
    c:fill(x-7,v,15,6,"outline")
    c:fill(x-6,v+1,13,3,"bronze")
    c:fill(x-6,v+1,8,1,"gilt")
    bolt(x,v+2,2)
  end
end
-- Pierced cast-iron brackets. The upper one carries the chain beam.
local function brace(x,y,r)
  for j=0,r do
    for i=0,r do
      local d=sqrt((r-j)^2+(r-i)^2)-r
      if d>=0 and d<6 then
        c:px(x+i,y+j,pick(metal,({1,3,5,4,2,1})[math.floor(d)+1]))
      end
    end
  end
  for _,t in ipairs({{.16,.16,.15},{.40,.074,.068},{.074,.40,.068}}) do
    local a,b,z=x+round(t[1]*r),y+round(t[2]*r),round(t[3]*r)
    for k=0,math.min(z-1,4) do
      c:circle(a,b,z-k,({"outline","bronze","copper","umber","outline"})[k+1])
    end
  end
end
brace(28,13,72)
brace(28,226,27)
brace(77,226,26)
-- Shallow bowed struts beneath the cantilever.
for _,span in ipairs({{75,151,23},{151,211,12}}) do
  local x,u,h=table.unpack(span)
  for i=x,u do
    local t=(i-x)/(u-x)
    local y=round(226+h*(1-sqrt(1-(1-t)^2)))
    c:fill(i,226,1,y-222,"outline")
    c:fill(i,226,1,y-225,"patina")
    c:px(i,y+2,"copper")
  end
end
bolt(151,233,6)
bolt(151,233,3)
post(24,7,247)
post(72,218,36)
bar(13,3,191,12)
for _,x in ipairs({24,114,153,193}) do bolt(x,10,5) end
local function chain(x,y,u,v,count)
  local dx,dy=(u-x)/count,(v-y)/count
  for i=0,count-1 do
    local a,b=round(x+dx*i),round(y+dy*i)
    local f,g=round(x+dx*(i+1)),round(y+dy*(i+1))
    for j=-2,2 do
      c:line(a+j,b,f+j,g,({"outline","copper","umber","soot","outline"})[j+3])
    end
    c:line(round(a+dx*.27),b+2,round(f-dx*.27),g-2,nil)
    c:line(a-1,b,a+1,b,"outline")
    c:px(a-1,b+1,"edge")
  end
end
chain(114,14,79,80,10)
chain(153,14,153,36,3)
chain(193,14,228,80,10)
-- Concentric cut-glass prisms retain a completely clear sightline.
local cx,cy=153,125
local function lens(x,y,r)
  local angle=math.atan(y,x)
  local light=-(x*.53+y*.79)/r
  local sheen=sin(9*angle+1)+.47*sin(17*angle+.3)
  local panel=abs((angle+pi/12)%(pi/6)-pi/12)*r
  local clip=abs(angle%(pi/3)-pi/6)*r
  if clip<5.6 and r>50 and r<93 then
    if r<51.3 or r>=92 or clip>4.5 then return "outline" end
    if r>87 or r<54 then return pick(metal,5+light-.55*math.min(abs(r-89),abs(r-52))) end
    if clip>3.1 then return pick(metal,5.3+light+sheen*.7) end
    if clip>2 or r>84 then return "umber" end
    return light>.25 and "sea" or light>-.45 and "patina" or "pitch"
  end
  if r<52 or r>89 then return end
  if r<56 or r>=84 then
    local t=r<56 and r-52 or 89-r
    if t<1.2 then return "outline" end
    if t<2.4 then return pick(metal,4.7+1.6*light+sheen) end
    if t<3.6 then return "umber" end
    return pick(metal,6+light+.5*sheen)
  end
  if panel<.85 then return "bronze" end
  if panel<1.7 then return "edge" end
  local cut=(r-56)%4.65
  local beam=cos(angle*12+.28)
  local facet=sin(math.floor(angle*62)*2.1+math.floor(r/3)*1.3)
  local v=4.45+.53*light+.65*sheen-1.6*beam+.5*facet+(70-r)*.063
  if cut<1 then v=v-2.2 elseif cut<1.9 then v=v+1.7 end
  if panel<3 or clip<7.5 then v=v-1.2 end
  return pick(glass,v)
end
for y=-93,93 do
  for x=-93,93 do
    local r=sqrt(x*x+y*y)
    if r>=50 then
      local col=lens(x,y,r)
      if col then c:px(cx+x,cy+y,col) end
    end
  end
end
for i=0,11 do
  local a=i*pi/6
  local function at(r,z) bolt(round(cx+cos(a)*r),round(cy+sin(a)*r),z) end
  if i%2==1 then
    at(88,4)
    at(72,2)
    at(54,2)
  else
    at(87,2)
    at(54,1)
  end
end
-- Gallery tracery and the taller mooring finial at the pier end.
for i=0,15 do
  local x=29+i*12
  for j=-1,1 do
    local col=({"outline","bronze","outline"})[j+2]
    c:line(x+j,207,x+j,218,col)
    c:line(x+j,207,x+5+j,202,col)
    c:line(x+j,207,x-5+j,202,col)
  end
  c:px(x,207,"edge")
  c:line(x-1,215,x+1,215,"gilt")
end
c:fill(20,200,192,4,"outline")
c:fill(22,201,189,1,"gilt")
c:fill(22,202,189,1,"bronze")
c:fill(107,201,66,1,"spark")
for _,x in ipairs({24,53,113,197,209}) do
  local y=(x==53) and 191 or 200
  c:fill(x-3,y,7,219-y,"outline")
  c:fill(x-2,y+1,5,217-y,"umber")
  c:fill(x-2,y+1,1,216-y,"gilt")
  c:fill(x,y+1,1,216-y,"bronze")
  for _,v in ipairs({y,214}) do
    c:fill(x-4,v,9,4,"outline")
    c:fill(x-3,v+1,7,2,"bronze")
    c:fill(x-3,v+1,4,1,"edge")
  end
  c:line(x,y-6,x,y,"outline")
  bolt(x,y-3,x==53 and 4 or 3)
  c:px(x-1,y-4,"spark")
end
bar(14,218,226,10)
c:fill(89,219,126,1,"gilt")
c:fill(109,219,44,1,"edge")
for _,x in ipairs({24,72,151,202}) do
  bolt(x,223,4)
  bolt(x,223,1)
end
return s
