-- Pools in the ferns, 130 x 154 over the arch at (0,0).
-- Dark mana collects in hollows in the bark. A travelling glint, adapted
-- from caelbridge-vein/pulse, follows each smaller bead up to the next pool.
local p = {table.unpack((require("palette")))}
for i,hex in ipairs({"261534","3c1763","62299b","914de1","c28bff","ecc4ff","fff6ff"}) do
  p[#p+1] = {"sap"..i,"#"..hex}
end
p[#p+1] = {"haze","#ac4bf01d"}
p[#p+1] = {"bloom","#d971ff32"}
local s = px.sprite{w=130,h=154,frames=1,palette=p}

-- Five connected runs follow the grain and skirt the top of the knot.
local runs = {
  {{0,146},{3,140},{10,134},{14,125}},
  {{14,125},{15,116},{18,109},{25,102},{29,94},{34,86}},
  {{34,86},{37,80},{46,75},{52,67},{61,61},{66,54},{71,48}},
  {{71,48},{78,41},{81,34},{86,30},{93,26}},
  {{93,26},{94,20},{98,12},{100,6},{106,0}}
}
local function round(n) return math.floor(n+.5) end
local function at(run,t)
  local k = t*(#run-1)
  local i = math.min(#run-1,1+math.floor(k))
  local a,b = run[i],run[i+1]
  local function value(j) return round(a[j]+(b[j]-a[j])*(k-i+1)) end
  return value(1),value(2)
end

local function bead(h,c,x,y,r,t)
  local shine = t==0 and "sap7" or "sap6"
  h:circle(x,y,r+3,"haze",true)
  h:circle(x,y,r+1,"bloom",true)
  c:circle(x,y+1,r,"sap1",true)
  c:circle(x,y,r,"sap4",true)
  c:circle(x,y,r-1,"sap2",true)
  if r>=3 then
    c:circle(x-1,y-1,r-2,"sap3",true)
    c:line(x-r+2,y-1,x-1,y-r+2,"sap5")
    c:line(x-1,y+r-1,x+1,y+r-1,"sap5")
    c:line(x+1,y+r-2,x+r-1,y+1,"sap6")
    c:px(x+1,y+1,"sap4")
    c:px(x+r-1,y-1,"sap5")
    c:px(x-1,y-1,"sap7")
  end
  local a,b = x-r//2,y-r//2
  c:px(a,b,shine)
  c:px(x+1,y+r-1,"sap5")
  if t==0 or t==1 then
    c:line(a-1,b,a+1,b,"sap6")
    c:line(a,b-1,a,b+1,"sap6")
    c:px(a,b,"sap7")
  end
end

for i=1,12 do
  if i>1 then s:dup_frame(1) end
  s:duration(i,200)
  local h = s:cel("spill",i):clear()
  local c = s:cel("seam",i):clear()
  for k,run in ipairs(runs) do
    for j=2,#run do
      local x,y = table.unpack(run[j-1])
      local u,v = table.unpack(run[j])
      c:line(x+1,y+1,u+1,v+1,"sap1")
      c:line(x,y+1,u,v+1,"sap2")
      c:line(x,y,u,v,"sap4")
    end
    local t = (i-1+({4,6,9,2,7})[k])%12
    local x,y = at(run,t/12)
    local u,v = at(run,math.max(0,t-2)/12)
    c:line(u,v,x,y,"sap5")
    c:px(u,v,"sap6")
    if t>0 and t<12 then bead(h,c,x,y,({1,2,2,2,3})[k],(t+k)%9) end
  end
  for k,a in ipairs({{14,125,4},{34,86,5},{71,48,5},{93,26,3}}) do
    bead(h,c,a[1],a[2],a[3],(i+3*k+1)%12)
  end
end
return s
