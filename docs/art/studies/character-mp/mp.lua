-- Character 03, mana glass. Local swatches from the approved #120 mp drawing.
local s = px.sprite{w=60, h=60, palette={
  {"ink","#190f24"}, {"shade","#492037"}, {"bronze","#874425"},
  {"gold","#d58a32"}, {"light","#ffcd69"}, {"glint","#fff1bd"},
  {"depth","#130d26"}, {"glass","#241b3d"},
  {"base","#280740"}, {"violet","#460879"}, {"mana","#7929bb"},
  {"glow","#a84bea"}, {"surface","#b266ef"}, {"lip","#d998ff"},
  {"spark","#fff2ff"}, {"gem","#b975ea"}, {"flash","#fffbff"},
  {"side","#d4b8ff65"}, {"lower","#f2acff70"}, {"upper","#fff3ff65"},
  {"bead","#5b1386aa"}, {"rim","#deb8ff8a"}, {"fleck","#fff0ffba"}
}}
local function part(n,name)
  s:tag(name,n,n)
  return s:cel(name,n)
end
local back = part(1,"housing")
local liquid = part(2,"liquid")
local front = part(3,"glass")
local pointer = part(4,"pointer")
local surface = part(5,"surface")
local bubble = part(6,"bubble")

-- Pipe bends under the bezel. The two collars sit proud of the pipe.
back:path({{16,14},{9,14},{5,18},{5,41},{9,45},{16,45}},"ink")
for i,col in ipairs({"ink","light","gold","bronze","ink"}) do
  local a=i-3
  back:path({{16,15+a},{9,15+a},{5+a,19},{5+a,41},{9,45-a},{16,45-a}},col)
end
for _,y in ipairs({21,34}) do
  back:fill(1,y,9,5,"ink")
  back:fill(2,y+1,7,3,"bronze")
  back:fill(2,y+1,7,2,"gold")
  back:fill(3,y+1,2,2,"glint")
end
back:fill(54,11,4,39,"ink")
back:fill(55,12,2,37,"bronze")
back:fill(55,12,1,37,"gold")
for y=12,48,6 do back:fill(53,y,3,1,"light") end

-- Paired brass fins.
for _,side in ipairs({-1,1}) do
  local function fin(col,points)
    for _,p in ipairs(points) do p[1]=30+side*p[1] end
    back:poly(points,col)
  end
  fin("ink",{{2,12},{13,6},{13,9},{18,8},{14,17}})
  fin("gold",{{3,12},{12,7},{10,11},{16,9},{12,15}})
  fin("light",{{4,12},{11,8},{10,9}})
  fin("ink",{{4,49},{17,44},{24,39},{22,47},{19,47},{19,50},{8,54}})
  fin("bronze",{{5,50},{23,41},{21,46},{16,47},{18,49},{8,53}})
  fin("gold",{{7,50},{23,41},{20,45}})
  fin("light",{{14,46},{23,41},{21,43}})
  fin("gold",{{7,51},{18,48},{16,50},{10,52}})
end
for _,y in ipairs({6,49}) do
  back:fill(22,y,17,6,"ink")
  back:fill(23,y+1,15,4,"gold")
  back:fill(25,y+1,2,4,"glint")
  back:fill(34,y+1,2,4,"light")
  back:fill(23,y+3,15,1,"bronze")
end

-- Sample pixel centres to keep the circular mask exactly 36 rows tall.
local metal={"glint","light","gold","bronze","light","gold","bronze","light"}
for y=8,51 do
  for x=8,51 do
    local u,v=x-29.5,y-29.5
    local r=u*u+v*v
    if r<18^2 then
      back:px(x,y,r>16^2 and "depth" or "glass")
      local d=(u+2)^2+(v-9)^2
      liquid:px(x,y,r>16^2 and "base" or d<5^2 and "glow" or d<14^2 and "mana" or "violet")
    elseif r<22^2 then
      local col="ink"
      if r>=20^2 and r<21^2 then col=metal[1+(x+y-28)//8]
      elseif r>=19^2 and r<20^2 then col=v>8 and "light" or v>0 and "bronze" or "shade" end
      back:px(x,y,col)
    end
  end
end
front:path({{15,24},{14,27},{14,33},{16,38},{18,40}},"side")
front:path({{45,34},{44,37},{41,41},{37,44},{33,45}},"lower")
for y=0,2 do
  front:path({{17,21+y},{21,17+y},{25,15+y},{28,15+y}},"upper")
end
front:path({{18,20},{21,17},{24,16}},"spark")
front:line(20,19,22,17,"spark")
front:px(17,23,"flash")
front:px(36,16,"side")
for _,y in ipairs({7,52}) do
  front:grid(24,y-6,{
    "......i......",
    ".....igi.....",
    "....ifggi....",
    "...ifgsggi...",
    "..ifgsvsggi..",
    ".ifgsfvvvsgi.",
    "iggsvvvvvsggi",
    ".iggssvssggi.",
    "..iggsssggi..",
    "...iggsggi...",
    "....igggi....",
    ".....igi.....",
    "......i......"
  },{i="ink",g="gold",f="glint",s="shade",v="gem"})
end
pointer:grid(30,26,{
  ".......ii",
  ".....iili",
  "...iilfli",
  ".iillllgi",
  "illlggsgi",
  ".iigggggi",
  "...iigggi",
  ".....iigi",
  ".......ii"
},{i="ink",f="glint",l="light",g="gold",s="shade"})
for x=12,47 do
  local u=x-29.5
  local h=math.floor(2.08*math.sqrt(1-(u/18)^2))
  surface:line(x,30-h,x,30+h,"surface")
  surface:px(x,30-h,"lip")
  surface:px(x,30+h,x>=20 and x<28 and "spark" or "lip")
end
bubble:grid(29,29,{"fr.","rbr",".r."},{f="fleck",r="rim",b="bead"})
return s
