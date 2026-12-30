-- Hanging orchard citrus, 56 x 58. Light enters from the high right.
local p={table.unpack((require("palette")))}
local function ramp(name,colors)
  for i,h in ipairs(colors) do p[#p+1]={name..i,"#"..h} end
end
ramp("z",{"632b35","91312b","b9411b","d8520e","ef6606","ff8103",
          "ff9e06","ffb910","ffd53b","fff173","fffbc4"})
ramp("l",{"10272c","163d28","2e571f","54761b","81a11a","bfd224","f5ef66"})
local s=px.sprite{w=56,h=58,palette=p}
local c=s:cel("Orange",1)
local function ink(x,y,k,v,max)
  c:px(x,y,k..math.max(1,math.min(max,math.floor(v+.5))))
end
-- Narrow furrows converge under the stalk. Light catches the raised shoulders.
for y=16,55 do
  local t=(y-35.5)/20
  local w=23*math.sqrt(1-t*t)
  for x=5,50 do
    local u=(x-27.5)/w
    if math.abs(u)<=1 then
      local a=math.asin(u)*5+.19
      local rib=math.cos(a)
      local d=math.sqrt(1-u*u)
      local v=4.2+2.7*u+2.2*d-1.6*t+.7*rib+.65*math.sin(a)
      if rib<-.88 then v=v-1.15 end
      if t<-.54 and (x<26 or x>32) then v=v-2.6 end
      if t>.55 then v=v-3*(t-.55) end
      if (x-38)^2/12+(y-31)^2/29<1 then v=v+1.6 end
      if (x-30)^2/10+(y-31)^2/19<1 then v=v+1.2 end
      if (x*37+y*41+x*y*3)%47<5 then v=v-.9 end
      if w-math.abs(x-27.5)<1 or y==55 then v=1.6+u end
      ink(x,y,"z",v,11)
    end
  end
end
for _,q in ipairs({{29,29},{31,31},{30,32},{33,34},{40,28},{38,31},{37,32},
                    {40,34},{39,35},{46,32},{45,29},{24,37},{20,31}}) do
  c:px(q[1],q[2],q[1]>34 and "z11" or "z9")
end
c:path({{21,18},{26,17},{31,17},{35,19}},"leather_d")
for i=-2,1 do
  c:path({{28+i,1},{25+i,5},{25+i,8},{28+i,13},{28+i,18}},
         ({"outline","leather_d","leather","l1"})[i+3])
end
-- Curved, folded leaves with short lateral veins.
for side=-1,1,2 do
  for i=0,25 do
    local t=i/25
    local x=27+side*i
    local mid=math.floor(11+11*t*t-2*side*t-3*math.sin(t*math.pi))
    local r=math.floor(6.6*math.sin(t*math.pi)^.78)
    for j=-r,r do
      local v=3+side*.8+t+((j<0) and .65 or -.5)
      if (i-math.abs(j)*.55)%5<1 then v=v-.95 end
      if j==0 then v=1.6 end
      if j==-r+1 and t>.44 then v=v+1.5 end
      if math.abs(j)==r then v=1 end
      ink(x,mid+j,"l",v,7)
    end
  end
end
return s
