-- Silver Saddles. Sun behind the leech, deep red inside the pleats.
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"wine","#51162d"},{"claret","#72152b"},{"blood","#94172b"},
  {"madder","#b51d30"},{"red","#d52a31"},{"fire","#f24032"},
  {"rose","#ff6040"},{"sun","#ff9960"},{"spark","#fff4b1"},
  {"cut","#d59558"},{"oak","#56383c"},{"shade","#372735"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=416,h=252,palette=palette}
local sin,cos,min,max=math.sin,math.cos,math.min,math.max
local function round(x) return math.floor(x+.5) end
local silk={"wine","claret","blood","madder","red","fire","rose","sun"}
local function dye(v) return silk[max(1,min(8,round(v)))] end

-- Cross sections from upper hem through the folded cloth to the lower hem.
local folds={
  {24,22,23,24,25,26,47,51,74,108,136,140,142,144},
  {41,31,34,41,49,53,64,78,101,116,124,130,134,137},
  {68,44,47,54,67,70,81,91,100,107,117,122,126,129},
  {106,62,64,68,77,82,91,96,98,102,108,114,118,124},
  {145,77,79,84,93,99,104,108,110,113,116,117,121,129},
  {181,87,90,94,99,103,105,107,113,118,121,125,128,132},
  {214,91,92,95,96,97,98,102,109,114,117,122,125,127},
  {249,84,85,86,87,89,91,94,99,100,103,108,109,111},
  {281,77,78,79,80,81,82,83,85,86,87,91,93,96},
}
local values={
  {8,4,2,5,3,1,4,6,3,1,4,3,1},
  {8,4,2,6,4,2,4,6,4,1,4,3,1},
  {8,4,3,6,5,2,3,5,3,2,4,4,2},
  {8,6,5,6,4,2,2,2,2,3,5,3,2},
  {7,5,4,6,7,5,3,2,2,3,5,4,2},
  {7,5,4,6,7,5,4,3,2,4,6,5,2},
  {7,4,3,4,5,6,5,3,3,4,6,5,3},
  {8,6,5,6,6,5,4,3,3,4,5,4,2},
  {8,6,6,5,5,5,4,3,2,3,4,3,2},
}
local function section(j,u,k)
  local a,b=folds[max(1,j-1)][k],folds[j][k]
  local c,d=folds[j+1][k],folds[min(#folds,j+2)][k]
  return b+.5*u*((c-a)+u*((2*a-5*b+4*c-d)+u*(3*b-3*c+d-a)))
end
local function banner(c,t)
  local j=1
  for x=24,281 do
    if x>folds[j+1][1] then j=j+1 end
    local u=(x-folds[j][1])/(folds[j+1][1]-folds[j][1])
    local wind=sin((x-281)*.042-t)
    local push=(x-24)/257*6*wind
    local y0=round(section(j,u,2)+push)
    for k=1,12 do
      local y1=round(section(j,u,k+2)+push+
        sin(k*.55+x*.062-t)*sin(math.pi*k/12)*min(3,(x-24)*.09,(281-x)*.08))
      local v=values[j][k]*(1-u)+values[j+1][k]*u
      for y=y0,y1-1 do
        local grain=.32*sin(x*.53-y*.65)+.19*cos(x*1.14+y*.64)+.24*sin(x*.27+y*.72)
        local light=.62*sin(x*.057-t-k*.5)+.37*sin(x*.18-y*.31)
        if k==1 then light=.28*sin(x*.14) end
        c:px(x,y,dye(v+grain+light-.55*(y-y0)/max(1,y1-y0)))
      end
      y0=max(y0,y1)
    end
  end
  -- Two streaming tips. The lower ribbon lags by a sixth of a cycle.
  for i=0,1 do
    local length=128-10*i
    for d=1,length do
      local u=d/length
      local gust=6*sin(d*.042-t-i*u*math.pi/3)
      local y=round(77+9*i+gust+u*(24+2*i)
        -6*sin(6*u)+u*4*sin(17*u-t-i*1.06))
      local h=round(1+(9-i)*(1-u)^1.25)
      for r=0,h-1 do
        local v=6.5-3*r/h+.65*sin(d*.068-t)-i+.32*cos(d*.41+r*.76)
        c:px(281+d,y+r,dye(r==0 and v+.8 or v))
      end
    end
  end
end

local function mast(c)
  local wood={"outline","shade","oak","leather","leather_l","cut","shade"}
  for y=11,250 do
    for i,col in ipairs(wood) do
      if i==4 and sin(y*.31)+cos(y*.16)>1 then col="oak" end
      if i==6 and y%23<7 then col="leather_l" end
      c:px(12+i,y,col)
    end
  end
  c:ellipse(16,8,4,4,"shade",true)
  c:ellipse(17,7,3,3,"brass_d",true)
  c:ellipse(18,6,2,2,"brass",true)
  c:line(17,4,19,6,"brass_l")
  c:px(18,5,"spark")
  c:px(19,6,"spark")
  for _,y in ipairs({14,22,47,74,108,143,177,197,201,245}) do
    if y>=22 and y<=143 then
      c:ellipse(24,y,2,3,"shade",true)
      c:ellipse(24,y,1,2,"brass",true)
      c:line(19,y+1,24,y+1,"leather_d")
      c:line(19,y,24,y,"brass_l")
      c:px(24,y-1,"spark")
    end
    c:grid(11,y-2,{
      ".ddgggggd..",
      "dagglllwlgd",
      "dabbggglgbd",
      "ddabbggbbad",
      ".ddddddddd.",
    },{d="shade",a="leather_d",b="brass_d",g="brass",l="brass_l",w="spark"})
  end
end
for f=1,12 do
  if f>1 then s:dup_frame(1) end
  s:duration(f,200)
  local c=s:cel("sail",f):clear()
  banner(c,(f-1)*math.pi/6)
  mast(c)
end
s:tag("Loop",1,12)
return s
