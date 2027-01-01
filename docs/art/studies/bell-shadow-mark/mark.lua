-- Storm bell seen from below. At (0,0) the ties reach the left crop.
local palette = {table.unpack((require("palette")))}
local function ramp(prefix,colours)
  local out={}
  for i,colour in ipairs(colours) do
    out[i]=prefix..i
    palette[#palette+1]={out[i],"#"..colour}
  end
  return out
end
local bronze=ramp("bronze",{"2b1d29","493039","624138","885739","ae7241","ce904a","ecb668","ffda90","fff3c9"})
local patina=ramp("patina",{"262332","393440","434648","566060","70837a","9fa998","c9cdb0","f1e7c7"})
local smoke=ramp("smoke",{"100e18","181320","211927","2d2130","392834","4a3237","5c403d","805540","ad7755"})
local red=ramp("red",{"341b29","632030","952938","c84035","f26842","ffab60"})
local s=px.sprite{w=566,h=154,palette=palette}
local c=s:layer("storm bell")
local curves=require("arcane.curves")
local sin,sqrt,abs,floor=math.sin,math.sqrt,math.abs,math.floor
local function round(x) return floor(x+.5) end
local function shade(r,t) return r[math.max(1,math.min(#r,round(t)))] end

-- Broken planes of cast metal. The worn patches widen at the rim.
local function scar(u,v)
  return .37*sin(floor(u/4)*4.7+floor(v/3)*1.6)+.19*sin(floor(u/2)*3.2+floor(v/2)*5.8)
end
local function weather(x,y)
  return sin(x*.14+y*.046)+.9*sin(x*.049+y*.21)+.53*sin(x*.44-y*.15)+scar(x,y)
end

-- Soot rays spread from the hidden crown. Far edge catches the sea light.
local function throat(dx,y,bottom)
  local a=dx/(y+122)
  local u=258*a
  local h=bottom-y
  local t=.75+.034*(y-36)+1.85*a*a+.16*sin(u*.16)+.34*sin(u*.053)+scar(u,y)*.62
  local seam=h-14*sqrt(math.max(0,1-(dx/201)^2))
  if h<1.6 then t=t+2.7+.5*sin(u*.45)
  elseif abs(seam)<1 then t=t-1.6
  elseif seam>1 and seam<2.6 then t=t+.94
  elseif seam<0 then t=t+.4 end
  return shade(smoke,t)
end
local function bell(x,y)
  local dx=x-347
  local a=abs(dx)
  local arc=sqrt(1-(dx/218)^2)
  local bottom=round(96+57*arc)
  local edge=218-.36*(96-y)-.0012*(96-y)^2
  if y>bottom or a>edge then return end
  if y==bottom or edge-a<1.2 then return "outline" end
  local inner=sqrt(math.max(0,1-(dx/205)^2))
  local upper=round(96-58*inner)
  if y>=upper then return throat(dx,y,bottom) end
  -- Rolled lip. Each chased moulding follows the flare.
  local v=y-round(94-62*arc)
  local u=dx/(1+y*.002)
  local grain=scar(u+y*.25,v)
  local tarnish=weather(u,y)
  local light=1.36*math.exp(-((u+78)/73)^2)-.64*dx/218-.92*(dx/218)^4
  local t=4.81+light+.32*sin(u*.15)+grain+.29*tarnish
  local metal=bronze
  if v>0 then
    t=2.3+.6*light+grain+.29*sin(u*.62)
    if v<2 then t=t+1 end
  elseif v==0 then t=t-2.8
  elseif v>=-2 then t=t+1.9
  elseif v==-3 then t=t-.86
  elseif v>=-14 then
    if tarnish>1.23 then metal=patina; t=t-1.6 end
  elseif v>=-16 then t=t-3.1
  elseif v>=-19 then t=t+1.75
  elseif v==-20 then t=t-2.7
  else
    metal=patina
    t=t-1.62
    if tarnish<-.7 then metal=bronze; t=t+.4 end
  end
  if edge-a<2.5 then t=t+1.9 end
  return shade(metal,t)
end
for x=129,565 do
  for y=0,153 do
    local col=bell(x,y)
    if col then c:px(x,y,col) end
  end
end

-- Raised curling waves bend around both shoulders of the casting.
local function sweep(segment,r1,r2,mapping)
  local p=curves.cubic(table.unpack(segment))
  for pass=1,4 do
    for i,pt in ipairs(p) do
      local t=(i-1)/(#p-1)
      local r=r1+(r2-r1)*t
      local x,y=pt[1],pt[2]
      if mapping then x,y=mapping(x,y) end
      local light=1.2*math.exp(-((x-258)/80)^2)-.64*(x-347)/218
      local colour=shade(bronze,({1,2.4,6.65,4.76})[pass]+light+.28*sin(x*.37))
      local w=round(r+({1.2,.6,0,-.8})[pass])
      if w>=0 then c:circle(x,y+({1,1,0,1})[pass],w,colour,true) end
    end
  end
end
for _,sign in ipairs({-1,1}) do
  local function project(u,v)
    return 347+sign*u,round(94-62*sqrt(1-(u/218)^2))+v
  end
  local function wave(a,b,d,e,r,t) sweep({a,b,d,e},r,t,project) end
  wave({42,-40},{61,-19},{91,-52},{102,-33},1,3)
  wave({102,-33},{111,-19},{124,-35},{115,-36},3,1)
  wave({76,-36},{92,-24},{94,-40},{85,-35},2,1)
  wave({112,-29},{136,-45},{135,-18},{157,-27},3,1)
  wave({157,-27},{171,-32},{149,-38},{149,-31},1,1)
  wave({118,-26},{133,-37},{139,-20},{143,-25},.4,1)
  wave({137,-49},{146,-35},{162,-54},{173,-33},3,2)
  wave({173,-33},{180,-18},{191,-31},{184,-34},2,1)
  wave({146,-43},{160,-26},{169,-29},{162,-35},1,1)
end

-- Rope eye and the short wet end below the knot.
sweep({{145,53},{154,48},{157,32},{164,32}},2,2)
sweep({{147,54},{157,50},{163,44},{164,32}},2,1)
local function ribbon(points,start,finish,tone)
  local length=math.max(40,abs(points[1][1]-points[4][1])*2)
  local path=curves.cubic(points[1],points[2],points[3],points[4],length)
  for pass=1,2 do
    for i,p in ipairs(path) do
      local x,y=p[1],p[2]
      local t=(i-1)/length
      local r=start+(finish-start)*t+.6*sin(10*t)
      local width=round(math.max(0,r))
      local light=tone+.44*sin(17*t)+.26*sin(x*.45)
      if pass==1 then c:circle(x,y,width+1,red[1],true)
      else
        c:circle(x,y,width,shade(red,light),true)
        if width>0 then
          c:circle(x,y-round(width*.65),floor(width*.4),shade(red,light+1.55),true)
          c:px(x,y+width,red[2])
        end
      end
    end
  end
end
ribbon({{0,85},{14,82},{13,71},{45,75}},0,1,2.1)
ribbon({{0,58},{48,71},{74,105},{141,54}},0,4,2.4)
ribbon({{91,104},{106,93},{120,97},{141,54}},0,4,2.5)
ribbon({{110,98},{112,89},{129,86},{132,71}},0,1,2.8)
ribbon({{12,111},{64,96},{69,94},{121,67}},0,2,2.8)
ribbon({{38,107},{68,73},{106,88},{142,54}},0,5,3.55)
ribbon({{151,77},{136,67},{159,62},{142,53}},0,2,3.1)
ribbon({{137,58},{129,49},{142,38},{149,57}},3,2,2.8)
ribbon({{145,47},{152,47},{145,63},{139,59}},2,3,3.15)
ribbon({{137,48},{134,56},{143,59},{143,61}},2,2,3.35)
return s
