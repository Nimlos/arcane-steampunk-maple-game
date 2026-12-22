-- Founders' Plaza. The orrery is suspended over the upper bowl.
-- Moving highlights follow each jet from the nozzle to the pool.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"ink","#302445"},{"plum","#563652"},{"ochre","#8c4034"},{"clay","#cd713d"},
  {"leafgold","#ffa639"},{"foil","#ffdc7f"},{"spark","#fff4b1"},{"lit","#fffdfa"},
  {"grape","#6c3b9f"},{"amethyst","#a147fa"},{"magenta","#ed74ff"},{"star","#ffc5fa"},
  {"azure","#517dda"},{"blue","#769efe"},{"foam","#a2e3ff"},{"spray","#dbf7ff"},
  {"shadow","#574372"},{"lavender","#90619d"},{"tile","#ce92af"},{"petal","#ff90c6"},
  {"leaf","#688732"},{"shoot","#e6ef68"},{"root","#214036"}
}) do p[#p+1]=v end
local s=px.sprite{w=112,h=112,palette=p}
local function round(x) return math.floor(x+.5) end
for f=0,11 do
  local c=s:cel("orrery",f+1)
  local function line(x,y,u,v,k) c:line(x,y,u,v,k) end
  local function h(x,y,w,k) c:fill(x,y,w,1,k) end
  local function oval(x,y,w,r,k) c:ellipse(x,y,w,r,k,true) end
  local function band(x,y,r)
    h(x-r-1,y,2*r+3,"ink"); h(x-r,y-1,2*r+1,"clay"); h(x-r,y-2,2*r+1,"foil")
    h(x-r+1,y-2,r,"spark"); c:px(x-r+2,y-2,"lit")
  end
  local function jewel(x,y)
    oval(x,y,3,3,"ink"); oval(x,y-1,2,2,"clay")
    oval(x-1,y-1,1,1,"foil"); c:px(x-1,y-2,"lit")
  end
  local function orbit(first,last)
    for i=first,last do
      local a=i*math.pi/64
      local u,v=round(56+21*math.cos(a)),round(49+4*math.sin(a)-5*math.cos(a))
      c:px(u,v+1,"ochre"); c:px(u,v,i%18<4 and "lit" or "foil")
    end
  end
  -- Arch spanning the two inlet pipes.
  for d=-1,1,2 do
    local x=56+d*18
    for i,k in ipairs({"ink","clay","spark","plum","ink"}) do line(x+i-3,41,x+i-3,75,k) end
    for i=0,48 do
      local a=math.pi*i/96
      for j,k in ipairs({"ink","clay","foil","spark","ochre","ink"}) do
        c:px(56+d*round((21-j)*math.cos(a)),41-round((21-j)*math.sin(a)),k)
      end
    end
    for _,y in ipairs({43,46,68,72}) do band(x,y,3) end
    jewel(x,40)
  end
  line(56,9,56,35,"ochre"); line(55,12,55,33,"foil")
  for _,y in ipairs({15,22,29,65}) do jewel(56,y) end
  band(56,20,3); band(56,26,4)
  orbit(64,127)
  -- A backlit violet cut with a travelling edge highlight.
  local dy=round(math.sin(f*math.pi/6))
  for j=-13,13 do
    local y=48+j+dy
    local w=round((13-math.abs(j))*.54)
    h(55-w,y,3+2*w,"lit")
    h(56-w,y,1+2*w,"magenta")
    if w>=2 then
      h(57-w,y,w-1,j<0 and "amethyst" or "grape")
      h(56,y,w,j<0 and "grape" or "amethyst")
      c:px(56-w//2,y,"star")
      c:px(56+w//2,y,(j-2*f)%24<4 and "lit" or "magenta")
    end
  end
  h(49,48+dy,15,"star"); c:px(53,47+dy,"lit")
  orbit(0,63)
  -- Fixed plinth, lower basin and fan inlay.
  c:fill(47,77,19,17,"ink")
  for x=49,64,3 do line(x,77,x,92,"clay") end
  for _,y in ipairs({84,88,92}) do band(56,y,10) end
  for j,k in ipairs({"ink","shadow","tile","plum","lavender","shadow","shadow","plum","clay","foil","ink"}) do
    h(11,97+j,91,k)
  end
  for x=14,98,14 do
    for d=-1,1,2 do
      line(x,105,x+d*4,100,"clay"); line(x,104,x+d*3,100,"foil")
      h(x+d*5-1,100,3,"spark")
    end
    line(x,102,x,105,"foil")
  end
  band(56,110,45); band(56,99,47)
  h(10,95,93,"azure"); h(12,94,89,"foam"); h(14,93,85,"spray")
  for i=1,16 do
    h(14+(i*19+f*7)%84,93+i%3,2,i%4==0 and "magenta" or "lit")
  end
  oval(56,72,18,8,"ink"); oval(56,72,16,7,"clay")
  for x=42,70,4 do line(x,73,56+(x-56)//2,78,"ochre") end
  band(56,81,8); band(56,73,21); h(36,70,41,"foam")
  h(40,69,32,"spray"); band(56,69,4)
  for x=54,58 do
    for y=70,93 do c:px(x,y,x==54 and "spray" or (y+x*3-2*f)%8<2 and "lit" or "blue") end
  end
  for d=-1,1,2 do
    for jet=0,2 do
      local x,y=56+d*(12-jet*3),69
      for j=0,48 do
        local t=j/48
        local u=56+d*round(12-jet*3+t*(27-jet*2))
        local b=round(69+24*t-(74+jet*7)*t*(1-t))
        line(x+d,y,u+d,b,"blue")
        line(x,y,u,b,(j-4*f+jet*7)%16<6 and "lit" or "foam")
        if (j-4*f+jet*3)%24==0 then c:px(u-d,b-2,"lit") end
        x,y=u,b
      end
    end
    for i=0,12 do
      local t=((f+i*5)%12)/12
      local x=56+d*(i%2==0 and 0 or 34)+round((i-6)*t*2)
      c:px(x,93-round(4*t*(1-t)*(i%5+1)),"lit")
    end
    local x=56+d*43
    -- Flower urns at the feet of the basin.
    oval(x,102,5,8,"ink"); oval(x,102,4,7,"clay")
    line(x-2,101,x-1,107,"foil"); band(x,111,4); band(x,101,6)
    for i=-8,8,2 do
      local y=96+(i*i)//18
      oval(x+i,y,2,2,"root"); c:px(x+i-1,y-1,"shoot")
      oval(x+i,y-2,1,2,i%4==0 and "petal" or "amethyst"); c:px(x+i,y-3,"lit")
    end
  end
  s:duration(f+1,125)
end
s:tag("Fountain",1,12)
return s
