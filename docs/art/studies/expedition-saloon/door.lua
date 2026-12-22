-- Brass sliding doors inside the fanlight. The voyage clock holds frame 2
-- for as long as the traveller stays aboard at the destination.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"night","#211b3f"},{"cord","#702f35"},{"foil","#ffb447"},{"edge","#ffea9c"},
  {"pearl","#fffbde"},{"glass","#51449d"},{"shine","#9473e6"},{"wash","#f39396"},
  {"wake","#62c7e4"},{"glow","#ffde91"},{"sun","#fff7c0"},{"mist","#c4e7ed"}
}) do p[#p+1]=v end
local s=px.sprite{w=33,h=65,palette=p}
local function rim(c,x,y,w,h)
  c:fill(x,y,w,h,"cord")
  c:fill(x+1,y+1,w-2,h-2,"foil")
  c:fill(x+1,y+1,1,h-2,"edge")
  c:fill(x+2,y+2,w-4,h-4,"night")
end
local c=s:cel("doors",1)
c:fill(0,0,33,65,"night")
for _,x in ipairs({0,17}) do
  rim(c,x,0,16,65)
  rim(c,x+2,43,12,19)
  c:fill(x+5,46,6,13,"coat")
  c:poly({{x+8,47},{x+10,52},{x+8,57},{x+6,52}},"foil")
  for i=0,3 do
    local y=4+i*9
    local col=({"glass","shine","coat_l","wash"})[i+1]
    c:fill(x+3,y,10,9,col)
    c:line(x+4,y+6,x+9,y+1,"shine")
  end
  for _,y in ipairs({5,14,32}) do
    c:path({{x+2,y},{x+8,y+7},{x+13,y}},"foil")
    c:px(x+8,y+6,"edge")
  end
  c:fill(x+3,39,10,2,"foil")
end
for _,x in ipairs({13,19}) do
  c:ellipse(x,37,2,4,"cord",true)
  c:fill(x-1,34,2,7,"foil")
  c:fill(x-1,34,1,5,"edge")
end
c=s:cel("doors",2)
c:fill(0,0,33,65,"sun")
c:fill(4,0,25,40,"pearl")
c:fill(4,32,25,7,"mist")
c:fill(4,39,25,10,"wake")
for _,x in ipairs({3,26}) do
  c:fill(x,0,4,50,"foil")
  c:fill(x+1,0,1,50,"pearl")
  c:fill(x-1,39,6,2,"edge")
  c:fill(x-1,45,6,4,"cord")
end
c:poly({{9,44},{23,44},{32,64},{0,64}},"glow")
for i=0,4 do c:fill(0,45+i*i,33,1,"pearl") end
for _,x in ipairs({0,28}) do rim(c,x,0,5,65) end
s:tag("VoyageDoor",1,2)
s:duration(13000)
return s
