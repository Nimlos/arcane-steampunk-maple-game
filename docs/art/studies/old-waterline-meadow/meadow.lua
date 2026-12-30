-- Old Waterline, 640 x 44. Grass between the moorings and the trail.
local p={table.unpack((require("palette")))}
for i,hex in ipairs({"#213832","#344526","#505e23","#71791e","#949223",
                     "#b6ae2b","#d8c83a","#f9dc59","#ffe990"}) do
  p[#p+1]={"blade"..i,hex}
end
local s=px.sprite{w=640,h=44,palette=p}
local c=s:cel("Verge",1)
local function round(x) return math.floor(x+.5) end
local function dot(x,y,k)
  c:px(x%640,y,"blade"..math.min(9,math.max(1,round(k))))
end

-- Crown and exposure. Deep shade on the left of each timber.
local bank={
  {0,20,0},{21,15,-1},{40,11,-1},{61,12,-.4},{83,10,.5},
  {103,18,.2},{121,21,.5},{152,24,.4},{167,21,0},{184,24,.2},
  {209,18,-1},{223,13,-1},{241,10,-1},{262,12,-.3},{282,11,.7},
  {311,19,.4},{339,22,.8},{360,25,.5},{391,20,.4},{420,23,.7},
  {466,26,.1},{483,22,.6},{502,19,.3},{520,25,.2},{565,26,.7},
  {589,23,.4},{610,25,.2},{629,18,.5},{640,20,0}
}
local function crown(x)
  x=x%640
  for i=2,#bank do
    local a,b=bank[i-1],bank[i]
    if x<b[1] then
      local t=(x-a[1])/(b[1]-a[1])
      return round(a[2]*(1-t)+b[2]*t),a[3]*(1-t)+b[3]*t
    end
  end
end
for x=0,639 do
  local h,light=crown(x)
  for y=h,43 do dot(x,y,2.1+light+.5*math.sin(x*.31-y*.21)) end
end

-- A folded blade with a dark underside and a narrow sunward edge.
local function leaf(x,y,h,lean,width,light)
  local last=x
  for i=0,h do
    local t=i/h
    local u=x+round(lean*t*(.24+.76*t))
    local w=round(width*(1-t*t))
    local k=light+3.4*t
    for j=math.min(last,u)-w,math.max(last,u) do
      dot(j,y-i,k-(j<u and 1.65 or 0))
    end
    last=u
  end
end
local seed=9371
local function pick(n)
  seed=seed*48271%2147483647
  return seed%n
end
local function fan(x,y,h,light)
  local tilt=pick(5)-1
  for _,v in ipairs({{-4,.64,-.75,-1},{3,.86,.54,0},{-1,1,-.28,0},
                      {1,.91,.16,1},{2,.55,.72,1},{0,.6,-.49,.5}}) do
    local length=math.min(y,round(h*v[2])+pick(3)-1)
    leaf(x+v[1],y,length,round(length*v[3])+tilt,
         length>9 and 2 or 1,light+v[4]+pick(3)*.5)
  end
end
-- Overlapping fans. The taller back rank breaks the water's edge.
local x=0
while x<640 do
  local h,light=crown(x)
  local y=h+8+pick(4)
  fan(x,y,y-h+3+pick(7),1+light)
  x=x+6+pick(5)
end
for _,v in ipairs({{31,21,19},{94,23,22},{143,30,17},{201,27,19},
                   {234,19,18},{296,23,20},{345,31,20},{412,31,23},
                   {493,29,18},{565,33,16},{626,27,22}}) do
  fan(v[1],v[2],v[3],2)
end
for row=1,3 do
  x=pick(5)
  while x<640 do
    local h,light=crown(x)
    local y=round(h+(43-h)*row/3)
    local length=round((43-h)/3)+pick(6)
    if row==3 then length=4+pick(7) end
    fan(x,y,length,1.2+row*.27+light+.7*math.sin(x*.16+row))
    x=x+5+pick(5)
  end
end
return s
