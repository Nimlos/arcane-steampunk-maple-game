-- Twin arches. Local coordinates in each elevation are relative to its flame.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"seam","#585360"},{"slate","#716c74"},{"cold","#90868a"},
  {"dust","#b49c92"},{"sand","#ceb4a0"},{"pearl","#e1c8b3"},
  {"warm","#f4dac1"},{"cream","#ffe9c9"},{"rim","#fff5d5"},
  {"bronze","#523842"},{"aged","#854734"},{"copper","#b56036"},
  {"shine","#ee9141"},{"amber","#ffb441"},{"lemon","#ffdc76"},
  {"hot","#fff9d1"},{"coal","#374c55"},{"green","#467371"},
  {"aqua","#769887"},{"celadon","#b6c698"},
  {"ivy","#475645"},{"sage","#6a783b"},{"fern","#99a342"},
  {"new","#d2c353"},{"tip","#ffe388"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=552,h=238,palette=palette}
local c=s:layer("Stone and lotus lamps")
local abs,sin,floor=math.abs,math.sin,math.floor
local function round(x) return floor(x+.5) end
local stone={"seam","slate","cold","dust","sand","pearl","warm","cream","rim"}
local function arch(cx,cy,k)
  local function X(u) return cx+round(u*k) end
  local function Y(v) return cy+round(v*k) end
  local function line(t,a,b,d,e) c:line(X(a),Y(b),X(d),Y(e),t) end
  local function draw(t,points,edge)
    local p={}
    for i=1,#points,2 do p[#p+1]={X(points[i]),Y(points[i+1])} end
    c:poly(p,t)
    if edge then c:path(p,edge,true) end
  end
  local function rock(n)
    if k<1 then n=5+(n-5)*.8 end
    return stone[math.max(1,math.min(9,round(n)))]
  end
  -- Chipped remains of the abutments under the ivy.
  draw("sand",{-128,117,-128,84,-115,77,-109,60,-102,58,-98,32,
       -93,25,-75,21,-66,26,-76,61,-113,118},"slate")
  draw("cream",{-124,105,-125,85,-111,79,-105,61,-97,57,-95,33,
       -91,26,-78,23,-81,34,-91,37,-95,55,-104,66})
  line("dust",-97,47,-83,41)
  line("dust",-91,37,-89,28)
  draw("cold",{108,111,113,77,122,75,126,78,125,94,130,97,129,117,118,123},"seam")
  draw("pearl",{114,78,121,76,125,78,121,83,121,90})
  line("slate",116,93,125,94)
  -- Elliptic courses with a recessed frieze, sunlit lip and deep soffit.
  for y=Y(7),Y(118) do
    for x=X(-123),X(123) do
      local u,v=(x-cx)/k,(Y(118)-y)/(.9*k)
      local r=math.sqrt(u*u+v*v)
      if r>=85 and r<=122 then
        local a=math.atan(u,v)*17/math.pi
        local joint=(a+.5)%1
        local light=(v-u)/r
        local n=5.9+light*.85+.43*sin(round(a)*2.65)
        if r<86.3 or r>120.8 then n=1.6+light
        elseif r<89 then n=2.2+u*.012
        elseif r<91 then n=3.1+u*.015
        elseif r<92 then n=2.9
        elseif r<96 then n=n+.5
        elseif r<97 then n=8.5+light
        elseif r<112 then n=n-.15
        elseif r<114 then n=n-1.6
        elseif r<115 then n=2.5
        elseif r<117 then n=n-.7
        elseif r<118 then n=8+light
        elseif r<120 then n=n+.2
        else n=8+light end
        if joint<.062 then n=n-2.2
        elseif joint>.94 then n=n+.7 end
        if abs(u)<17 and v>88 then n=n-1.6 end
        c:px(x,y,rock(n))
      end
    end
  end
  for _,side in ipairs({-1,1}) do
    local h=104*side
    -- Rebated masonry blocks at the waterline and fluted shafts.
    local function course(y,b,w,base,joint)
      for x=X(h-w),X(h+w) do
        local z=(x-cx)/k-h
        local n=base
        if z < -w+1.6 or z>w-1.6 then n=2.3
        elseif z < -w+5 then n=8.6
        elseif z>w-6 then n=3.3
        elseif z>w-9 then n=4.8
        elseif z< -w+7 then n=7.6
        elseif joint and abs(z-joint)<.75 then n=3.5
        elseif joint and abs(z-joint-1.6)<1 then n=7.6
        elseif z<0 then n=n+.6 end
        c:line(x,Y(y),x,Y(b),rock(n))
      end
      line("slate",h-w,y,h+w,y)
      line("rim",h-w+1,y+1,h+w-7,y+1)
      line("cold",h-w+2,b,h+w-2,b)
    end
    course(126,182,18,5.7,-6)
    course(118,124,23,6.6,6)
    course(124,128,21,5)
    course(128,130,19,3)
    course(141,176,15,4)
    course(143,174,13,6)
    course(138,143,20,6.4)
    course(180,188,20,5.6,-7)
    course(176,181,22,6.3,9)
    course(188,197,26,5.6,5)
    -- Raised lotus relief on each pier.
    for _,d in ipairs({-1,1}) do
      draw("sand",{h,165,h+4*d,156,h+10*d,153,h+9*d,162,h+5*d,166,h,166},"dust")
      line("cream",h+1*d,164,h+9*d,155)
      line("dust",h,166,h+5*d,169)
      line("cream",h,167,h+4*d,170)
    end
    draw("cream",{h,147,h+5,156,h+4,161,h,166,h-4,161,h-5,156},"dust")
    draw("sand",{h,150,h+4,156,h+3,161,h,165})
    line("dust",h,165,h,171)
    line("rim",h-1,165,h-1,170)
  end
  -- Ivy spills over the upper cornice and trails down the inner edges.
  local function vine(u,v,len,bias)
    for i=0,len do
      local x=u+round(1.6*sin(i*.88+u))+round(i*bias)
      local y=v+i*3
      local d=(i%2==0 and 1 or -1)
      if i>0 then line("ivy",u+round(1.6*sin((i-1)*.88+u))+round((i-1)*bias),y-3,x,y) end
      local w=(i<len-1 and 4 or 2)*d
      draw("ivy",{x,y,x+w,y-2,x+w,y+2,x+w*.4,y+4,x,y+2})
      local bright=sin(i*1.6+u)>.1
      line(bright and "fern" or "sage",x,y,x+w*.7,y+2)
      if i<len-1 then line(bright and "fern" or "sage",x,y+1,x+w*.7,y+3) end
      line(bright and (u<0 and "tip" or "new") or "fern",x,y,x+w*.8,y-1)
    end
  end
  draw("ivy",{-135,87,-130,77,-120,73,-115,75,-110,72,-104,79,-116,82,-122,91})
  draw("sage",{-102,31,-98,24,-88,23,-83,19,-69,20,-72,25,-89,27})
  draw("ivy",{33,15,46,12,56,18,62,18,77,28,68,31,53,24,46,23})
  for _,v in ipairs({{-130,79,12,0},{-124,77,5,-1},{-97,23,4,-.6},
    {-89,21,2,-1},{-78,20,2,1},{122,91,5,1},
    {-118,83,17,-.5},{-109,77,5,-1},{-116,80,7,1},
    {-68,24,4,-1},{-59,19,3,-2},{-49,16,6,-1},{-42,14,15,0},
    {-36,14,3,-1},{-51,55,8,-.4},{-36,49,6,0},{37,12,10,-.1},
    {43,12,4,0},{49,16,6,1},{55,17,7,1},{64,23,4,2},{70,27,3,2},
    {53,58,8,0},{58,63,4,.8},{98,116,7,-.5},{105,114,3,-1},
    {89,174,6,-.6},{96,176,3,1}}) do vine(table.unpack(v)) end

  -- A gilt pendant bridges the keystone and the open lotus.
  draw("dust",{-13,14,12,14,6,47,-5,47},"seam")
  draw("green",{-7,16,7,16,2,47,-2,47},"bronze")
  draw("shine",{-4,18,4,18,0,40},"aged")
  line("lemon",-3,19,0,34)
  draw("copper",{-16,-13,16,-13,13,13,-13,13},"bronze")
  for _,d in ipairs({-1,1}) do
    draw("amber",{8*d,-10,14*d,-11,12*d,6,8*d,11},"aged")
    line("lemon",10*d,-7,11*d,4)
  end
  draw("amber",{-7,-11,7,-11,6,9,-6,9},"aged")
  draw("lemon",{0,-9,6,-1,0,7,-6,-1})
  draw("hot",{0,-5,4,0,1,5,-3,3,-4,-1})
  for _,d in ipairs({-1,1}) do
    local function half(t,p,edge)
      for j=1,#p,2 do p[j]=p[j]*d end
      draw(t,p,edge)
    end
    half("green",{0,-29,12,-22,23,-18,28,-19,26,-14,18,-12,0,-12},"bronze")
    half("aqua",{1,-27,10,-21,18,-18,14,-16,8,-17})
    line("brass_l",d,-27,11*d,-16)
    line("shine",d,-14,24*d,-16)
    line("lemon",25*d,-16,28*d,-20)
    half("green",{4,15,16,6,33,-3,30,7,24,13,17,16},"bronze")
    line("shine",32*d,-2,20*d,10)
    half("copper",{0,16,6,6,23,-5,22,4,18,12,10,16},"bronze")
    half("shine",{3,14,9,6,22,-4,15,6})
    half("green",{6,15,15,12,21,6,16,13,10,15})
    line("lemon",7*d,7,21*d,-3)
    half("copper",{3,17,15,15,20,19,19,23,14,24,13,21,17,21,15,18,6,20},"bronze")
    line("shine",9*d,17,15*d,16)
  end
  draw("aqua",{-9,15,0,13,9,15,4,20,-4,20},"bronze")
  line("lemon",-7,15,0,14)
  line("bronze",0,-39,0,-27)
  c:circle(cx,Y(-33),round(4*k),"bronze",true)
  c:circle(cx,Y(-33),round(3*k),"green",true)
  line("amber",-2,-32,0,-35)
  line("lemon",-1,-34,0,-35)
  line("bronze",-5,-28,5,-28)
  line("shine",-3,-29,3,-29)
end
arch(146,40,1)
arch(474,116,.56)
return s
