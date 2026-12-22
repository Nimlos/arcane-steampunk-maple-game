-- Two narrow steps of white water under the rope bridge. Top row y282,
-- first splash y292. Eight glint positions loop within one second.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
 {"night","#233152"},{"river","#3865ad"},{"bend","#258dcc"},{"crest","#64cdf7"},
 {"foam","#abf6fa"},{"spark","#fffbe7"},{"shade","#4b4165"},{"edge","#918299"}
}) do p[#p+1]=v end
local s=px.sprite{w=104,h=40,palette=p}
for f=0,7 do
 local c=s:cel("spill",f+1)
 local function rock(x,y,r)
  c:ellipse(x,y,r,r,"night",true)
  c:ellipse(x-1,y-2,r-2,r-2,"shade",true)
  c:line(x-r+2,y-4,x-2,y-r+1,"edge")
  c:line(x-4,y-r+1,x+1,y-r+1,"linen_l")
 end
 for j=0,1 do
  local y=j*11
  local x=52-j*7
  local w=18+j*7
  for d=-1,1,2 do
   rock(x+d*(w+6),y+9,10+j)
   rock(x+d*(w+17),y+12,7)
  end
  for i=-w,w do
   local n=(i*i+17*i+5*j)%107
   local u=x+i
   if math.abs(i)>w-4 then
    c:line(u,y,u+(i>0 and 4 or -4),y+9,"river")
    c:px(u,y+4+n%6,"foam")
   else
    c:line(u,y,u,y+10,n%6==0 and "river" or "bend")
    c:line(u,y,u,y+2+n%6,"crest")
    c:px(u,y+1,n%3==0 and "spark" or "foam")
    local b=(f*2+n)%16
    if b<=8 then c:line(u,y+b,u,y+b+1,n%2==0 and "foam" or "spark") end
    c:px(u,y+10,"foam")
    if (n+f)%4==0 then c:px(u,y+8,"spark") end
   end
  end
  for k=1,10 do
   local a=(f+k*3)%8
   local u=x-w+(k*13)% (2*w)
   c:px(u+a//3,y+10-math.floor(a*(8-a)/5),"spark")
  end
 end
 for i=0,18 do
  local y=22+i%5*3
  local x=8+(i*43+f*10)%80
  c:fill(x,y,i%6+3,1,i%4==1 and "spark" or "crest")
 end
 s:duration(f+1,125)
end
s:tag("Runoff",1,8)
return s
