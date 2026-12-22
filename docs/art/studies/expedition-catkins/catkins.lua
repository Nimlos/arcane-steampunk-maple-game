-- Reedbank Trail, left and right willow crowns in the same 2560x360 world
-- plane as the shore willow. Preserve the sun at (179,30), the open lake,
-- and both walking lanes. Sunlight on gold catkins, cool reflected mana.
local curves=require("arcane.curves")
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"heart","#24213C"},{"shadow","#36304A"},{"bark","#574056"},
  {"walnut","#85504D"},{"honey","#F7B741"},
  {"root","#102838"},{"pine","#1E3D43"},{"pool","#29524B"},
  {"fern","#547036"},{"olive","#87912A"},{"blade","#BBC124"},
  {"ray","#F3D727"},{"sun","#FFF66C"},{"silk","#FFFDC2"},
  {"berry","#491792"},{"iris","#722ADA"},{"violet","#AE49F4"},
  {"dew","#EC8BFF"},{"pearl","#FFD4FF"},{"white","#FFFEFA"},
  {"mist","#8737FF26"},{"aura","#AC52FF4F"},{"glow","#F9ACFF63"},
  {"rain","#FFE0FF8C"},
}) do palette[#palette+1]=p end
local s=px.sprite{w=2560,h=360,palette=palette}
local c=s:layer("shade")
local floor,sin,pi=math.floor,math.sin,math.pi
local function int(x) return floor(x+.5) end
local function hash(x,y)
  local n=(x*374761393+y*668265263+1447)&0xffffffff
  n=((n ~ (n >> 13))*1274126177)&0xffffffff
  return (n ~ (n >> 16))%65521
end
local function line(x,y,u,v,col)
  c:line(int(x),int(y),int(u),int(v),col)
end
local function disk(x,y,r,col)
  c:circle(int(x),int(y),r,col,true)
end
local function bend(a,b,d,e,col)
  c:path(curves.cubic(a,b,d,e,32),col)
end

-- Narrow lanceolate blades. The lighter face twists forward near the tip.
local leaf={"root","pine","pool","fern","olive","blade","ray","sun","silk"}
local function blade(x,y,dx,h,tone)
  local d=dx<0 and -1 or 1
  local a=x+dx
  local b=y+h
  local mid=int(x+dx*.66)
  local edge=mid+d*2
  c:poly({{x,y},{mid,y+1},{edge,y+h//3},{a,b},{mid-d,y+h//2}},leaf[tone])
  line(x,y,mid,y+h//3,leaf[tone+1])
  line(mid,y+h//3,a,b-1,leaf[tone+2])
  c:px(edge,y+h//3,leaf[tone+1])
end
local function strand(x,y,h,dx,tone,seed)
  local wave=(2+seed%3)*(dx<0 and -1 or 1)
  local function at(v) return int(x+dx*v+wave*sin(pi*v)+1.4*sin(3*pi*v)) end
  local u=x
  for i=2,h,2 do
    local q=at(i/h)
    line(u,y+i-2,q,y+i,leaf[tone])
    u=q
  end
  local i=0
  while i<h-3 do
    local n=hash(seed,i)
    local q=at(i/h)
    local t=math.max(1,math.min(7,tone+n%3-1+(i>h-10 and 1 or 0)))
    local d=n%2==0 and 1 or -1
    blade(q,y+i,d*(3+n%3),6+n%6,t)
    if n%4~=3 then blade(q,y+i+2,-d*(2+n%4),7+n%7,math.min(7,t+1)) end
    i=i+5+n%3
  end
  blade(at(1),y+h-2,int(dx/8)+1,7,math.min(7,tone+1))
end
-- Each cluster has a darker inner curtain and broken sunlit outer edge.
-- Coordinates are attachment, number of switches, longest fall and drift.
local fringe={
  {-12,-10,5,111,-6},{18,-12,4,91,-6},{44,-6,3,44,-4},
  {71,-9,3,32,-1},{97,-11,5,42,-7},{133,-7,4,36,-5},
  {162,-9,4,13,-2},{198,-15,6,42,-7},{242,-9,5,34,-8},
  {282,-11,3,45,-8},{308,-12,4,24,-6},
  {2206,-9,4,37,-10},{2233,-11,4,58,-9},{2264,-9,5,98,-11},
  {2298,-10,5,63,-7},{2331,-12,6,66,-8},{2371,-7,4,59,-5},
  {2400,-9,5,71,-9},{2436,-6,5,68,-7},{2470,-11,6,70,-8},
  {2513,-8,5,86,-7},{2548,-8,5,112,-6},
}
local function fringePass(front)
  for k,p in ipairs(fringe) do
    local x,y,n,h,dx=table.unpack(p)
    for i=0,n-1 do
      local m=hash(k,i)
      local t=front and 4+m%3 or 1+m%2
      local len=int(h*(.5+(m%21)/40))
      if not front or m%4~=0 then
        local u=x+i*7+(front and 4 or 0)
        strand(u,y,len,dx+m%3,t,m)
      end
    end
  end
end
fringePass(false)
-- Inner hanging shoots below the boughs, broken up for lanterns.
local switches={
  {7,59,80,-8},{18,58,87,-5},{29,56,52,-7},{79,28,92,-7},
  {91,34,71,-5},{102,24,46,-7},{150,9,65,-8},{140,16,24,-4},
  {2299,48,54,-7},{2315,49,94,-8},{2324,52,84,-10},
  {2359,64,96,-11},{2368,64,80,-10},{2386,74,60,-11},
  {2408,77,64,-8},{2423,83,56,-8},{2438,93,42,-6},
  {2485,100,63,-5},{2498,89,85,-6},{2511,84,67,-8},
  {2527,79,67,-6},{2556,69,87,-4},
  -- The wider amber shoots of the old tree sit behind these fresh tips.
  {2311,58,118,-11},{2323,61,111,-11},{2350,66,117,-9},
  {2383,79,83,-8},{2415,89,82,-6},{2427,89,79,-8},
  {2514,96,79,-6},{2532,93,76,-4},{2541,128,47,-4},
  {2546,120,75,3},{2484,29,60,-8},{2505,31,43,-5},{2544,28,44,-7},
}
for i,p in ipairs(switches) do
  local x,y,h,d=table.unpack(p)
  strand(x,y,h,d,2,i*43)
  strand(x+6,y,h*3//4,d-3,3,i*13)
end

-- Draw the cambium in long fibres around an uneven, tapered axis.
-- Nodes carry x, y and local radius. Catmull-Rom interpolation allows
-- a branch to wind back on itself without hard joins at the forks.
c=s:layer("wood")
local function branch(nodes,seed)
  local sample={}
  local function interpolate(a,b,d,e,t)
    return b+.5*t*(d-a+t*(2*a-5*b+4*d-e+t*(3*b-3*d+e-a)))
  end
  for i=1,#nodes-1 do
    local a,b,d,e=nodes[math.max(1,i-1)],nodes[i],nodes[i+1],nodes[math.min(#nodes,i+2)]
    local n=math.ceil(1.7*math.sqrt((d[1]-b[1])^2+(d[2]-b[2])^2))
    for j=0,n-1 do
      local p={}
      for k=1,3 do p[k]=interpolate(a[k],b[k],d[k],e[k],j/n) end
      sample[#sample+1]=p
    end
  end
  for _,p in ipairs(sample) do disk(p[1],p[2],int(p[3])+1,"heart") end
  for i,p in ipairs(sample) do
    local x,y,r=table.unpack(p)
    disk(x,y,int(r),"shadow")
    disk(x-.12*r,y-.25*r,int(.7*r),"bark")
  end
  for k=0,4 do
    local a,b
    for i,p in ipairs(sample) do
      local x,y,r=table.unpack(p)
      local n=hash(seed+k,i//12)
      local u=x-r*(.69-.28*k+.1*sin(i*.09+k))
      local v=y-r*(.72-.33*k+.13*sin(i*.11))
      if a and n%5~=0 then
        local col=({"leather_l","walnut","leather_d","shadow","heart"})[k+1]
        if k==0 and n%3==0 then col="honey" end
        line(a,b,u,v,col)
      end
      a,b=u,v
    end
  end
end
local boughs={
  {{2573,37,5},{2545,46,3},{2533,61,2},{2498,66,1}},
  {{2452,110,5},{2438,66,4},{2431,30,3},{2398,19,2},{2374,-9,1}},
  {{2292,38,5},{2268,34,4},{2237,18,3},{2222,-6,1}},
  {{2550,69,4},{2518,41,3},{2493,22,2},{2491,-4,1}},
  {{-18,62,7},{7,38,5},{29,28,4},{46,-8,2}},
  {{15,86,6},{48,46,5},{76,13,4},{84,-9,2}},
  {{76,44,4},{104,34,3},{119,35,2},{125,45,1}},
  {{-22,109,18},{22,73,11},{54,50,9},{89,37,8},{121,14,6},{156,8,4},{181,-8,2}},
  {{-7,97,5},{21,84,4},{37,82,2},{48,90,1}},
  {{2330,58,5},{2304,32,4},{2281,24,3},{2263,-7,1}},
  {{2396,71,7},{2377,35,5},{2340,13,4},{2336,-9,2}},
  {{2443,102,7},{2463,64,6},{2485,44,4},{2490,-8,2}},
  {{2470,130,9},{2491,98,8},{2524,84,6},{2549,66,5},{2573,62,3}},
  {{2567,89,14},{2526,68,11},{2495,69,7},{2464,97,6},{2455,124,3}},
  {{2466,211,2},{2474,192,6},{2468,173,8},{2459,131,12},{2439,100,13},{2403,79,11},{2363,68,9},
    {2324,56,7},{2302,51,5},{2270,25,4},{2254,-6,2}},
}
for i,b in ipairs(boughs) do branch(b,i) end
-- Mana is deepest in the old willow. Follow the earlier root vein up the
-- west-facing bark, branching at the crotch into finer purple glints.
local paths={
  {{2465,213},{2469,205},{2472,189},{2457,162},{2455,137},{2458,124},{2442,104},{2421,93},
   {2404,84},{2375,75},{2357,68},{2331,61}},
  {{2456,134},{2465,121},{2481,110},{2492,98},{2516,90}},
  {{2379,76},{2360,70},{2344,59},{2326,55}},
  {{2457,160},{2465,172},{2468,185}},
  {{-4,106},{23,80},{32,69},{42,63}},
}
local function vein()
  for k,path in ipairs(paths) do
    for i=2,#path do
      local a,b=path[i-1],path[i]
      for j=0,15 do
        local x=int(a[1]+(b[1]-a[1])*j/16)
        local y=int(a[2]+(b[2]-a[2])*j/16)
        disk(x,y,k==1 and 5 or 3,"mist")
      end
    end
  end
end
c=s:layer("vein light")
vein()
c=s:layer("veins")
for k,path in ipairs(paths) do
  for i=2,#path do
    local a,b=path[i-1],path[i]
    line(a[1]+1,a[2],b[1]+1,b[2],"violet")
    line(a[1],a[2],b[1],b[2],i%3==0 and "pearl" or "dew")
    if i%2==0 then c:px(b[1],b[2],"white") end
  end
end
-- Moss and the outermost willow switches catch the sun.
c=s:layer("treetops")
fringePass(true)
for i,p in ipairs(switches) do
  local x,y,h,d=table.unpack(p)
  strand(x+3,y,h+int(4*sin(i)),d,3+i%3,i*17)
end
for _,p in ipairs({{20,63},{86,30},{117,10},{2327,50},{2372,62},{2403,72},{2418,78},{2506,63}}) do
  for i=0,17 do
    local x,y=p[1]+i,p[2]+int(sin(i*.3)*2)
    local n=hash(x,y)
    line(x,y,x+n%3-1,y-2-n%3,leaf[4+n%4])
    if n%3==0 then c:px(x,y-4,"sun") end
  end
end

-- The flower's upturned lateral petals frame a warm hanging bell.
-- A few drops of nectar glow in the shade below each.
local bells={{48,99,10},{60,31,8},{125,53,9},
             {2340,84,9},{2415,42,8},{2542,103,10}}
local halo=s:layer("halos")
c=s:layer("blooms")
local function droplet(x,y,h,r)
  line(x,y,x,y+h,"rain")
  y=y+h
  halo:circle(x,y,r+3,"mist",true)
  halo:circle(x,y,r+1,"aura",true)
  disk(x,y,r,"pearl")
  disk(x,y,r-1,"berry")
  c:px(x,y,"violet")
  c:px(x,y-r,"white")
  c:px(x,y+r-1,"dew")
  c:px(x-1,y,"white")
end
local function bloom(x,y,r)
  local function at(u,v) return {x+int(r*u),y+int(r*v)} end
  halo:circle(x,y,r+9,"mist",true)
  halo:circle(x,y,r+4,"aura",true)
  halo:circle(x,y,r+1,"glow",true)
  bend(at(-.35,-1.92),at(-.68,-1.48),at(0,-1.62),at(0,-.8),"olive")
  for _,d in ipairs({-1,1}) do
    local a=at(.34*d,-1.1)
    local b=at(1.7*d,.54)
    local path=curves.contour({
      {a,at(1.16*d,-1.04),at(.83*d,.66),b},
      {b,at(1.3*d,1.22),at(.8*d,.93),at(.37*d,.44)},
    })
    c:poly(path,"iris")
    c:path(path,"pearl")
    bend(at(.43*d,-.82),at(.75*d,-.31),at(.81*d,.8),at(1.44*d,.66),"violet")
    bend(at(.4*d,.37),at(.8*d,.4),at(1.01*d,1.06),at(1.55*d,.65),"dew")
  end
  local bell=curves.contour({
    {at(0,-1.05),at(-.76,-.89),at(-.86,-.25),at(-.8,.31)},
    {at(-.8,.31),at(-.77,.76),at(-.2,.98),at(0,1.19)},
    {at(0,1.19),at(.3,.96),at(.77,.74),at(.8,.3)},
    {at(.8,.3),at(.72,-.3),at(.65,-.87),at(0,-1.05)},
  })
  c:poly(bell,"iris")
  c:path(bell,"pearl",true)
  c:ellipse(x,y,int(.59*r),int(.77*r),"violet",true)
  disk(x,y+3,r//2+1,"dew")
  disk(x,y+5,r//2,"pearl")
  disk(x,y+5,r//2-1,"white")
  for _,d in ipairs({-1,1}) do
    bend(at(.16*d,-.9),at(.54*d,-.61),at(.42*d,.14),at(.69*d,.48),"pearl")
    bend(at(.84*d,.44),at(.52*d,.76),at(.3*d,.63),at(0,1),"honey")
    c:px(x+d*2,y+2,"white")
    droplet(x+d*(r+1),y+r,5+(x+3*d)%9,1)
  end
  line(x,y+r-3,x,y+r+1,"silk")
  droplet(x,y+r,11+(x+y)%8,2)
end
bend({34,28},{46,18},{50,10},{60,24},"leather")
bend({2430,31},{2426,28},{2415,27},{2415,36},"leather")
for _,p in ipairs(bells) do bloom(table.unpack(p)) end
for _,p in ipairs({{31,75},{111,22},{2370,74},{2432,91},{2451,117},{2470,182}}) do
  local x,y=table.unpack(p)
  line(x-2,y,x+2,y,"dew")
  line(x,y-3,x,y+3,"pearl")
  c:px(x,y,"white")
end
return s
