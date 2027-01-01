-- Seedfall. A dew-laden chestnut under a silk sail. Side view, 185 x 156.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"auburn","#54202a"}, {"bark","#7a271a"}, {"lac","#a73917"},
  {"cider","#cc511d"}, {"fire","#ee7630"}, {"glaze","#ffac63"},
  {"scar","#c98543"}, {"straw","#f0b75f"}, {"honey","#ffd88c"},
  {"pearl","#fffcef"}, {"silk","#fff0ca"}, {"flax","#f4dbae"},
  {"shade","#b49e8c"}, {"dusk","#8b8181"}, {"dew","#cce7f1"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=185,h=156,palette=palette}
local c=s:layer("drifting seed")
local cubic=require("arcane.curves").cubic
local sin,round=math.sin,function(n) return math.floor(n+.5) end
local function shade(r,t)
  return r[math.min(#r,math.max(1,round(t)))]
end

-- A few low streamers cross the back of the fan. Long locks curl left in the breeze.
-- Each row gives the two handles and the tip of a different tuft.
local tufts={
  {86,77,80,97,62,93}, {72,80,54,83,39,95}, {66,77,35,94,17,75},
  {68,86,33,56,10,81}, {70,91,36,45,5,62}, {73,77,30,42,12,53},
  {79,83,44,26,15,37}, {77,62,44,24,24,42}, {87,59,56,16,35,19},
  {96,51,60,10,52,15}, {93,55,79,16,60,9}, {102,62,92,16,76,6},
  {110,52,106,16,86,4}, {114,56,133,4,103,6}, {111,63,149,32,129,12},
  {117,57,154,52,143,17}, {127,58,162,34,157,21}, {123,59,153,67,170,35},
  {124,68,164,68,177,44}, {124,71,150,80,167,61}, {114,77,126,76,137,81}
}
for _,q in ipairs({
  {91,52,65,57,38,33}, {96,51,80,31,45,28}, {114,56,89,17,67,13},
  {108,56,112,20,99,13}, {116,58,136,23,117,10}, {115,67,152,52,156,40}
}) do tufts[#tufts+1]=q end
local fibre={"dusk","shade","linen","flax","silk","pearl"}
for pass=1,2 do
  for i,q in ipairs(tufts) do
    for j=1,5 do
      local k=i*23+j*7+pass
      local function wave(f) return sin(k*f) end
      local blade=cubic({100,83},
        {q[1]+wave(8)*8,q[2]+wave(5)*6},
        {q[3]+wave(3)*10,q[4]+wave(6)*9},
        {q[5]+wave(1)*4,q[6]+wave(4)*3},100)
      local finish= j==1 and 101 or round(72+23*wave(4))
      for n=2,finish do
        local a,b=blade[n-1],blade[n]
        local t=pass*1.8+.65+wave(2)+.55*sin(n*.16+k)
        if n<24 then t=t+1.6 end
        if n>finish-4 then t=t+.9 end
        c:line(a[1],a[2],b[1],b[2],shade(fibre,t))
      end
    end
  end
end
-- Narrow gold throat and bowed stalk.
for j=-1,1 do
  c:path(cubic({100+j,83},{100+j,94},{105+j,105},{110+j,111}),({"honey","flax","leather"})[2+j])
end
for j=-4,4 do
  local tip={100+j*6,math.min(82,65+j*j)}
  c:path(cubic({100,84},{100+j,78},{100+j*3,tip[2]},tip),j%2==0 and "honey" or "silk")
end

-- The shell swells to the left of the stem. Each horizontal slice shifts the
-- flutes with the outline. A rough tan attachment scar catches ground light.
local shell={"auburn","bark","lac","cider","fire","glaze","flax","silk"}
local base={"leather","leather_l","scar","straw","honey","flax"}
local slices={
  {109,109,111},{113,108,115},{117,103,121},{120,97,125},
  {124,92,127},{129,89,128},{134,88,128},{138,89,126},
  {142,91,123},{146,95,118},{149,101,110}
}
for i=2,#slices do
  local a,b=slices[i-1],slices[i]
  for y=a[1],b[1] do
    local f=(y-a[1])/(b[1]-a[1])
    local l=round(a[2]*(1-f)+b[2]*f)
    local r=round(a[3]*(1-f)+b[3]*f)
    for x=l,r do
      local u=(x-l)/(r-l)
      local groove=sin(31*u+.07*y)
      local gleam=((x-106)/10)^2+((y-124+.24*(x-106))/4)^2
      local t=4-(y-123)*.115-u*1.7+.7*groove+.3*sin(71*u)
      if gleam<1 then t=t+2.7*(1-gleam)+1 end
      if groove<-.92 then t=t-1 end
      local colour=shade(shell,t)
      local seam=138-.35*(x-109)+.015*(x-110)^2+sin(x*4.5)
      if y>=seam then
        colour=shade(base,3+(y-seam)*.32+.7*sin(x*2+y*.8))
      end
      if x==r or x==l or y==149 then colour="outline"
      elseif x==l+1 or x==r-1 then colour=x==l+1 and "glaze" or "scar" end
      c:px(x,y,colour)
    end
  end
end
c:path({{96,125},{99,122},{103,121}},"silk")
c:path({{109,112},{107,116},{103,119}},"honey")
c:fill(104,123,3,2,"pearl")
c:line(110,121,112,121,"silk")
c:line(92,130,94,127,"pearl")
c:line(116,119,119,121,"glaze")
c:line(121,123,122,126,"fire")
local function drop(x,y)
  c:grid(x-1,y,{"W.s","b.d",".WW"},{W="pearl",s="iron_l",b="iron",d="dew"})
end
drop(104,150)
drop(92,133)
drop(46,94)
drop(143,77)
drop(154,72)
return s
