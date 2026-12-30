-- Silver Saddles, 416 x 100. A grass cape in afternoon light from the right.
local p={table.unpack((require("palette")))}
local function ramp(name,colors)
  for i,v in ipairs(colors) do p[#p+1]={name..i,"#"..v} end
end
ramp("slate",{"345681","40638c","50759a","6889a9","909fb1","c2b9ae","ecd1aa"})
ramp("turf",{"326570","427966","558c57","7aa64b","a4c947","c7dd56","e3eb83"})
ramp("seed",{"909f80","c5c6a9","f2e8cc","fff9ea"})
ramp("surf",{"329ab3","5aced4","adeef0","f7ffff"})
local s=px.sprite{w=416,h=100,palette=p}
local c=s:cel("Cape",1)
local sin,round=math.sin,function(x) return math.floor(x+.5) end
local seed=442
local function r(n)
  seed=seed*48271%2147483647
  return seed%n
end
local function contour(t)
  local a={}
  for i=1,#t-2,2 do
    local x,y,u,v=table.unpack(t,i,i+3)
    for k=x,u do a[k]=y+(v-y)*(k-x)/(u-x) end
  end
  return a
end
local edge=contour{25,63,45,48,81,39,106,38,127,41,167,34,197,36,232,44,260,45,282,51,296,49,323,53,332,58,355,58,375,62,381,67}
-- The columns split along the dip of the slate.
for a=27,380 do
  local y=round(edge[a])
  c:fill(a,y,1,77-y,"slate2")
end
local x=25
while x<=381 do
  local w=math.min(382-x,6+r(15))
  local light=r(4)+2
  local dip=(x<67 and -1 or 1)*(.13+r(30)/100)
  local h=round(edge[x])
  for y=h-1,76 do
    local k=y-h
    local dx=round(k*dip+sin(y*.35+x)*1.1+math.max(0,y-70)*dip)
    for i=0,w+2 do
      local a=x+i+dx
      local d=(i+1.3*sin(y*.26+x)+.65*sin(y*.95-i))/w
      local value=2.3+sin(y*.31-i*.42)*.65+sin(i*1.6+y*.4)*.36
      if d>.51 then value=value+1 end
      if d>.69 and d<.98 then value=value+light*.61 end
      if d<.13 or k<3 then value=value-1.6 end
      if y>72 then value=value-.6 end
      if y>=(edge[a] or h)-1 then c:px(a,y,"slate"..math.max(1,math.min(7,round(value)))) end
    end
  end
  x=x+w
end
local function hill(points,peak,lit,plumes)
  local line=contour(points)
  for a=points[1],points[#points-1] do
    local y0=round(line[a]+.5*sin(a*.33))
    local y1=round(edge[a])+r(3)
    if r(8)==0 then y1=y1+r(5) end
    for y=y0,y1 do
      local u=y-y0
      local wind=y-a*.22
      local value=lit+math.min(0,(a-peak)*.052)-u*.21+
        sin(wind*1.4+sin(a*.12))*.47+sin(a*.6+y*.4)*.29+sin(wind*.54)*.6
      if y>edge[a] then value=value-1.6 end
      c:px(a,y,"turf"..math.max(1,math.min(7,round(value))))
    end
  end
  for _,q in ipairs(plumes) do
    for a=q[1],q[2],2 do
      local y=round(line[a])+q[3]+r(4)
      local w=5+r(7)
      local tone=r(2)
      for i=0,w do
        local t=y-round(2.7*sin(i/w*2.35))
        c:px(a+i,t+1,"seed"..(tone+1))
        c:px(a+i,t,"seed"..(tone+2+(i>w*.28 and 1 or 0)))
      end
    end
  end
end
hill({25,62,41,43,65,26,93,15,115,10,140,11,166,16,207,27,246,31,266,37,300,38,330,46,345,53,365,56,381,66},132,6,{{78,101,6},{116,165,1},{259,291,4}})
hill({96,40,130,32,158,24,176,22,203,25,240,34,266,37,285,42,317,46,332,57},184,6,{{158,190,5},{207,244,1},{290,308,3}})
hill({25,62,48,46,80,31,104,27,118,28,141,33,157,36},107,5.7,{{75,112,3}})
-- Broken wash along the foot of the cliff.
for i=1,160 do
  local a=6+r(390)
  local y=76+r(7)
  c:fill(a,y,3+r(14),1,"surf"..(1+r(3)))
end
for a=12,398,2 do
  local y=75+r(3)
  c:fill(a,y,3+r(6),1,"surf3")
  if r(3)>0 then
    c:fill(a,y-1,1+r(5),1,"surf4")
    if r(4)==0 then c:px(a+2,y-2-r(2),"surf4") end
  end
end
return s
