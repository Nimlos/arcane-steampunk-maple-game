-- Wind Score. All flag ties stay still on the high side of the cut.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"pine","#193335"}, {"blueleaf","#245046"}, {"rush","#346341"},
  {"fern","#507936"}, {"leaf","#719435"}, {"shoot","#94b539"},
  {"bud","#b9cf54"}, {"lime","#dce482"}, {"straw","#fbefa2"},
  {"husk","#46272a"}, {"umber","#6d3920"}, {"ochre","#a45c22"},
  {"amber","#d98c2b"}, {"gold","#f5b940"}, {"gleam","#ffdc73"},
  {"sun","#fff7c0"}, {"core","#2c1b22"}
}) do palette[#palette+1]=colour end
local s = px.sprite{w=362,h=239,palette=palette}
local c=s:layer("Wind Score")
local reed={"outline","pine","blueleaf","rush","fern","leaf","shoot","bud","lime","straw"}
local brass={"husk","umber","ochre","amber","gold","gleam","sun"}
local abs,sin,sqrt,floor=math.abs,math.sin,math.sqrt,math.floor
local function round(n) return floor(n+.5) end
local function shade(r,t) return r[math.max(1,math.min(#r,round(t)))] end

-- Turned metal catches the sunlight along one broken vertical stripe.
local function shine(u)
  return 4.5-1.6*u-1.8*u*u+1.9*math.exp(-((u+.42)^2)*80)
      +1.4*math.exp(-((u-.83)^2)*135)
end

local function pin(x,y)
  for v=-6,12 do
    local r=v==-6 and 1 or abs(v)>=5 and 2 or 1
    if v>=-5 and v<=-3 or v==4 then r=3 end
    for u=-r,r do
      local tone=shine(u/r)
      if v==-6 or abs(u)==r then tone=1
      elseif v==-5 or v==4 then tone=tone+2 end
      c:px(x+u,y+v,shade(brass,tone))
    end
  end
end

-- Cut on the bias. Draw each slice of the rim over the hollow.
local function mouth(x,y,r)
  for i=-r,r do
    local u=i/r
    local mid=-11.5*u
    local dy=11*sqrt(1-u*u)
    local top,front=round(mid-dy),round(mid+dy)
    local inner=math.max(0, .66-u*u)
    local a,b=round(mid-11*sqrt(inner)),round(mid+11*sqrt(inner))
    for j=top,front+4 do
      local col
      if j==top or j==front+4 or abs(i)==r then col="husk"
      elseif j>front then
        local tone=shine(u)
        if j==front+3 then tone=tone-1 end
        if i%7==3 then tone=tone-.8 end
        col=shade(brass,tone)
      elseif inner>0 and j>=a and j<=b then
        local depth=1.95+u*1.45-(j-a)*.106+.25*sin(i*1.6+j*.11)
        col=depth<.5 and "core" or shade(brass,depth)
        if j==b then col="sun" end
      elseif j==top+1 or j==front then col="sun"
      else col=shade(brass,5.5-.8*u+.6*sin(i*.36)) end
      c:px(x+i,y+j,col)
    end
  end
end

local function hole(x,y,r)
  for i=-r-1,r+1 do
    for j=-r-1,r+2 do
      local d=sqrt(i*i+j*j)
      local col
      if d<r-1.1 then col=j>r-3 and "core" or "outline"
      elseif d<r+.25 then col=shade(brass,5.2-(i+j)*.22)
      elseif d<r+1.2 then col="umber"
      elseif i*i+(j-1)^2<(r+1.1)^2 then col="rush" end
      if col then c:px(x+i,y+j,col) end
    end
  end
end

-- A pair of braided lashings held by a diamond clasp.
local function lashing(x,y,r)
  for i=-r,r do
    local u=i/r
    for _,side in ipairs({-1,1}) do
      local h=y+round(2*u*u+side*3)
      for j=-2,3 do
        local twist=(i+j*side)%5
        local tone=shine(u)-.4*j-.6
        if j==-2 or j==3 or abs(i)==r then tone=1
        elseif twist==0 then tone=tone-1.7
        elseif twist==1 then tone=tone+.8 end
        c:px(x+i,h+j,shade(brass,tone))
      end
    end
  end
  for i=-5,5 do
    for j=-6,6 do
      local d=abs(i)+abs(j)*.8
      if d<=5 then
        local tone=5-(i+j)*.32
        if d>4 then tone=1 elseif d<=2 then tone=2 end
        c:px(x+i,y+j,shade(brass,tone))
      end
    end
  end
  c:px(x,y,"sun")
end

local function flute(n,x,y,r,foot,holes)
  pin(x+14,y-25)
  local neck=y+33
  for j=y-12,238 do
    local dist=math.min(abs(j-neck-1),abs(j-foot-1))
    local width=r+ (dist<=2 and 2 or dist<=5 and 1 or 0)
    for i=-width,width do
      local u=i/width
      local grain=i+.42*sin(j*.07+n)+.23*sin(j*.24+i*.6)
      local t=6.7-2.45*u-3.5*u*u+.48*sin(grain*2.7+n)+.46*sin(grain*.91+n+j*.06)
      t=t+1.7*math.exp(-((u+.36)^2)*49)+1.2*math.exp(-((u-.91)^2)*170)
      -- Group the pale fibres into short patches that break at each node.
      local fibre=sin(grain*3.1+n)+sin(j*.37+floor(i*.44)*2.1)
      if fibre>1.55 and u<.45 then t=t+1.1 end
      if fibre< -1.6 and u>-.66 then t=t-.7 end
      local d=j-round(2*u*u)
      local joint=d<(neck+foot)/2 and d-neck or d-foot
      if joint<0 and joint>=-6 then t=t+1.25+joint*.18
      elseif joint>1 and joint<=6 then t=t-2+joint*.17 end
      if j-y+11.5*u < 6+12*sqrt(1-u*u) then t=t-2.1 end
      if j>=219 then t=t-1.25 end
      local col=shade(reed,t)
      if abs(i)==width then col="pine"
      elseif joint==-1 or joint==2 then col="husk"
      elseif joint==0 or joint==1 then col=shade(brass,shine(u)+1.2-2*joint) end
      if j-y >= round(-11.5*i/(r+1)) then c:px(x+i,j,col) end
    end
  end
  mouth(x,y,r+1)
  for _,h in ipairs(holes) do hole(x+1,h,n<3 and 5 or 6) end
  lashing(x,224,r+2)
end

flute(1, 26,135,20,214,{179,192,205})
flute(2,103,110,21,210,{156,176,196})
flute(3,180, 85,21,207,{132,152,172,192})
flute(4,257, 60,22,201,{109,133,157,181})
flute(5,334, 35,23,195,{ 86,112,138,164})
return s
