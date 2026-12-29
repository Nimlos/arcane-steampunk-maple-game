-- Fern Pools, 640 x 130. Shelves of blue-green forest recede into spray.
local p={table.unpack((require("palette")))}
local function ramp(name,colors)
  for i,hex in ipairs(colors) do p[#p+1]={name..i,"#"..hex} end
end
ramp("gully",{"4473a0","4c7ea8","538db2","579cb9","68b1bf","85c6bc","abd7ad","d4e4a4"})
ramp("bank",{"315886","376890","387999","458ca3","4d9ea8","68b7af","93c9a7","bcd998"})
ramp("brake",{"253f6b","284f79","295f80","2e718a","368696","469c9d","61b2a1","8ec391"})
local s=px.sprite{w=640,h=130,palette=p,frames=1}
local c=s:cel("understory",1)
local seed=4565
local function rand(n)
  seed=seed*48271%2147483647
  return seed%n
end
local function round(v) return math.floor(v+.5) end

-- Stacked clusters droop at the right edge, exposing the pale upper leaves.
local function thicket(x,y,w,h,tone,light)
  c:ellipse(x,y+3,w,h,tone.."2",true)
  for dx=-w,w,4 do
    local a,b=x+dx,y-round(h*(1-(dx/w)^2))+rand(5)-2
    local value=light-rand(2)-(dx>w/3 and 1 or 0)
    c:ellipse(a,b+4,4+rand(4),5,tone.."3",true)
    for k=1,10 do
      local u,v=a+rand(9)-5,b+rand(7)-2
      local leaf=tone..math.max(2,value-(v-b+1)//2)
      local d=u<=a and -1 or 1
      c:line(u,v,u+d*(1+rand(3)),v-1,leaf)
      c:px(u+d,v,leaf)
      if rand(4)==0 then c:px(u-1,v-1,tone..(value+1)) end
    end
  end
end

-- Arching sprays of paired leaflets break out of the closer banks.
local function spray(x,y,r,tone)
  for k=-3,3 do
    local reach=round(r*k*.38)+rand(5)-2
    local lift=r+rand(5)-math.abs(k)*2
    local n=math.max(lift,math.abs(reach))
    local d=reach<0 and -1 or 1
    for i=0,n do
      local t=i/n
      local u,v=x+round(reach*t),y-round(lift*t*(2.5-1.5*t))
      local val=2+round(2*t)
      c:px(u,v,tone..(val+1))
      if i%2==0 then
        local size=round(4*t*(1-t)*r*.23)
        c:line(u,v+1,u-d,v+size,tone..val)
        c:line(u,v,u+d*size,v-size,tone..(val+1))
      end
    end
  end
end

-- Silhouette points use local heights. The low saddle frames the central pour.
local function shelf(tone,profile,scale)
  local function height(x)
    for j=3,#profile,2 do
      local a,b,u,v=table.unpack(profile,j-2,j+1)
      if x<=u then return round(b+(v-b)*(x-a)/(u-a)) end
    end
    return profile[#profile]
  end
  for x=0,639 do
    local top=height(x)
    c:line(x,top,x,129,tone.."1")
  end
  for row=0,8 do
    local x=0
    while x<660 do
      local w=scale+rand(scale)
      local y=height(x)+row*scale+rand(7)-3
      if y<140 then
        local lit=row==0 and (rand(4)==0 and 7 or 6) or (rand(3)==0 and 5 or 4)
        thicket(x,y,w,w//2+rand(4),tone,lit)
        if row>0 and rand(3)==0 then spray(x,y+6,w,tone) end
      end
      x=x+w+rand(7)
    end
  end
end
shelf("gully",{0,16,65,41,113,58,162,49,202,59,252,31,282,14,319,35,348,19,388,27,
  425,47,455,39,491,62,534,51,576,31,603,36,639,12},10)
shelf("bank",{0,24,57,38,95,65,148,74,181,64,214,78,259,59,292,66,334,46,375,65,
  395,85,442,61,478,85,527,72,562,50,599,40,639,24},12)
shelf("brake",{0,31,51,40,88,78,139,92,177,103,199,92,242,104,297,92,326,81,
  356,95,394,123,427,112,448,92,474,100,525,118,552,99,617,65,639,38},13)
for _,plant in ipairs({{54,72,25},{87,80,17},{148,99,19},{191,116,24},{224,100,14},
  {307,110,24},{339,113,16},{431,123,15},{497,118,20},{546,110,17},{613,84,25},{635,70,21}}) do
  spray(plant[1],plant[2],plant[3],"brake")
end
return s
