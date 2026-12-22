-- Docked passenger koi. Native 960 x 306, side elevation, sun from top left.
-- The boarding sill ends on the quay at (576,288). The saloon is at rest.
return function(options)
local palette={table.unpack((require("palette")))}
for _,p in ipairs({
  {"ink","#211838"},{"night","#362252"},{"indigo","#353069"},
  {"cobalt","#403a8b"},{"iris","#5c4db3"},{"plum","#784bb0"},
  {"grape","#9561c8"},{"orchid","#c382e4"},{"rose","#f1a1e2"},
  {"pearl","#ffdbfa"},{"flash","#fffaff"},{"glaze","#99c8ff"},
  {"sky","#647ee9"},{"wisp","#c4acfb"},{"horizon","#c1e1ff"},
  {"tide","#6f54ce"},{"flame","#fc90fc"},{"flint","#9b76e5"},
  {"fin_air","#efb3ffcb"},{"fin_fold","#a578facf"},{"fin_ray","#8672e1da"},
  {"fin_dawn","#ffc9e6d9"},{"fin_lit","#f8b5f5ee"},
  {"wine","#50223c"},{"umber","#602e2c"},{"rust","#9e492d"},
  {"copper","#c06b34"},{"bronze","#d39050"},{"apricot","#f3ac66"},
  {"gold","#ffbd45"},{"foil","#ffdc75"},{"spark","#fff4b1"},
  {"lit","#ffffe6"},{"fire","#fe942b"},{"honey","#ffca75"},
  {"oak","#70414c"},{"wood","#925549"},{"sienna","#be7452"},
  {"clay","#db8a58"},{"amber","#f4a050"},{"melon","#f4b280"},
  {"cream","#ffda9d"},{"silk","#fce2c4"},{"dawn","#ffeebf"},
  {"cafe","#463149"},{"port","#743553"},{"ruby","#ad3b5f"},
  {"peony","#e95594"},{"navy","#243450"},{"sea","#255571"},
  {"wave","#31768c"},{"fan","#19585b"},{"reed","#4f8370"},
  {"lime","#a4b867"},{"ivory","#fff6d8"},{"mask","#010101"},
}) do palette[#palette+1]=p end
local s=px.sprite{w=960,h=306,palette=palette}
local c=s:cel("structures",1)
local pi,cos,sin,abs=math.pi,math.cos,math.sin,math.abs
local function int(x) return math.floor(x+.5) end
local function hash(x,y)
  local n=(x*374761393+y*668265263+1447)&0xffffffff
  n=((n ~ (n >> 13))*1274126177)&0xffffffff
  return (n ~ (n >> 16))%65521
end
local function tint(ramp,i)
  return ramp[math.min(#ramp,math.max(1,int(i)))]
end
local function dot(x,y,col) c:px(int(x),int(y),col) end
local function line(x,y,u,v,col) c:line(int(x),int(y),int(u),int(v),col) end
local function oval(x,y,r,h,col) c:ellipse(int(x),int(y),r,h,col,true) end
local function disk(x,y,r,col) c:circle(int(x),int(y),r,col,true) end
local function arc(x,y,r,h,a,b,col)
  local n=int(abs(a-b)*math.max(r,h))+1
  local u,v=x+r*cos(a),y+h*sin(a)
  for i=1,n do
    local t=a+(b-a)*i/n
    local j,k=x+r*cos(t),y+h*sin(t)
    line(u,v,j,k,col)
    u,v=j,k
  end
end
-- Connected cubic spans share their endpoints, including the veins of a fin.
local function curve(path)
  local x,y=path[1],path[2]
  local p={{x,y}}
  for i=3,#path,6 do
    local u,v,j,k,m,n=table.unpack(path,i,i+5)
    local count=math.max(8,abs(x-u)+abs(y-v)+abs(u-j)+abs(v-k)+abs(j-m)+abs(k-n))
    for step=1,count do
      local b=step/count
      local a=1-b
      local X=int(x*a^3+3*u*b*a*a+3*j*a*b*b+m*b^3)
      local Y=int(y*a^3+3*v*b*a*a+3*k*a*b*b+n*b^3)
      if p[#p][1]~=X or p[#p][2]~=Y then p[#p+1]={X,Y} end
    end
    x,y=m,n
  end
  return p
end
local function stroke(points,col,dx,dy)
  if not dx then c:path(points,col) return end
  local shifted={}
  for i,p in ipairs(points) do shifted[i]={p[1]+dx,p[2]+dy} end
  c:path(shifted,col)
end
local function fillet(path,dark,bright)
  local p=curve(path)
  stroke(p,dark or "umber",0,1)
  stroke(p,bright or "gold")
end
local function sparkle(x,y,col)
  line(x-2,y,x+2,y,col)
  line(x,y-2,x,y+2,col)
  dot(x,y,"flash")
end
local function fillShape(path,fn)
  local p=curve(path)
  local x0,y0,x1,y1=960,360,0,0
  for _,q in ipairs(p) do
    x0,y0=math.min(q[1],x0),math.min(q[2],y0)
    x1,y1=math.max(q[1],x1),math.max(q[2],y1)
  end
  c:poly(p,"mask")
  c:path(p,"mask",true)
  for y=y0,y1 do
    for x=x0,x1 do
      if c:get(x,y)=="mask" then c:px(x,y,fn(x,y)) end
    end
  end
  return p
end

-- Iridescent cast glass. Thin lead seams bow with the wider brass spars.
local glass={"tide","fin_ray","fin_fold","fin_air","fin_lit","fin_dawn"}
local function fin(path,rays,x0,x1,y0,y1,slant)
  local edge=fillShape(path,function(x,y)
    local u,v=(x-x0)/(x1-x0),(y-y0)/(y1-y0)
    local a=y-slant*(x-x0)+3*sin(x*.046)+3*sin(v*4)
    local b=x+.82*a+1.5*sin(y*.75)
    local i=4.4-3.1*u+.7*sin(.235*a)+.8*cos(.064*b)
    local col=tint(glass,i)
    if a%11<1 and b%31<25 then col=i>3 and "pearl" or "wisp"
    elseif (b+math.floor(a/11)*11)%23<1.1 then col=i>2 and "pearl" or "orchid"
    elseif (x+y*2)%73<3 then col="fin_dawn" end
    if hash(x,y)%301==0 then col="flash" end
    return col
  end)
  stroke(edge,"rust",0,1)
  stroke(edge,"gold")
  stroke(edge,"pearl",0,-1)
  for i,ray in ipairs(rays) do
    local p=curve(ray)
    stroke(p,"grape",0,1)
    stroke(p,i%2==0 and "apricot" or "rose")
    stroke(p,i%2==0 and "spark" or "pearl",0,-1)
  end
end
fin({416,10,492,-5,637,6,698,87,659,92,536,74,471,53,508,45,464,14,416,10},{
  {451,10,537,9,579,54,611,76},{508,6,562,10,622,38,646,80},
  {458,20,525,17,552,32,590,53},{483,35,521,38,562,48,584,72},
  {482,47,515,50,539,55,559,71},{568,14,621,20,661,54,675,83},
},416,697,4,87,.18)
fin({403,60,459,44,505,60,542,76,523,78,476,87,439,85,463,69,443,55,403,60},{
  {427,58,458,58,479,63,496,78},{456,54,476,55,499,65,521,75}
},403,542,53,86,.12)
if options.fork then
  -- Both lobes belong to the same fork, attached behind the collar.
  fin({209,163,187,154,176,91,76,112,117,117,104,161,144,176,
    171,186,164,195,139,205,109,217,111,250,76,252,
    161,274,180,215,211,211,219,201,218,181,209,163},{
    {93,111,157,113,166,164,207,173},{138,113,171,122,181,160,209,169},
    {103,124,145,124,169,150,185,164},{116,149,154,147,178,177,207,178},
    {139,173,172,166,191,177,207,182},{161,189,175,187,191,184,208,186},
    {136,207,162,210,182,193,207,190},{95,248,144,246,171,197,208,194},
    {109,234,138,238,167,213,181,204},{133,254,166,240,185,205,209,200},
    {167,242,182,227,191,210,209,205}
  },77,212,109,256,.05)
  sparkle(123,135,"pearl")
  sparkle(159,221,"pearl")
end
sparkle(545,34,"pearl")

-- The scales narrow near the keel. Raised gold rims alternate with cool
-- reflections from the canals. Each row interlocks with the one below.
local enamel={"night","indigo","cobalt","iris","plum","grape","orchid","rose"}
local outline=fillShape({213,165,251,109,429,78,610,80,804,78,862,139,927,175,
  948,180,950,194,928,208,869,268,786,278,675,278,
  498,279,403,286,322,274,276,258,245,237,214,208,209,197,209,180,213,165},
  function(x,y)
    local u=y+.00033*(x-541)^2
    local row=math.floor(u/8)
    local a=(x+row*6)%12-6
    local b=math.sqrt(37-a*a)
    local d=u%8-b
    if d>0 then
      a=(x+(row+1)*6)%12-6
      d=d+b-8-math.sqrt(37-a*a)
    end
    local m=3.5+1.6*cos((u-247)*.072)+.8*sin(x*.034+y*.02)
    if d> -1 then return u<260 and "bronze" or "wood" end
    if d> -2 and a< -2 then return u<259 and "apricot" or "bronze" end
    if d< -6 then m=m-1 end
    if a< -3 and u<259 then m=m+1 end
    return tint(enamel,m)
  end)
stroke(outline,"ink")
for i=0,15 do
  local col=({"ink","copper","gold","foil","spark","gold","copper","rust",
    "copper","bronze","gold","foil","umber","gold","rust","ink"})[i+1]
  stroke(curve({213+i,158,203+i,165,201+i,207,213+i,215}),col)
end
for _,y in ipairs({167,178,190,202,210}) do
  local x=211+int((y-189)^2*.008)
  disk(x,y,2,"umber")
  disk(x,y,1,"gold")
  dot(x-1,y-1,"lit")
end
sparkle(213,171,"lit")
-- Glass lantern roof. The top and base follow separate spans of the hull.
local function height(x)
  local t=(x-561)/358
  return int(73+53*t*t+45*t^6)
end
local function cornice(x)
  local t=(x-554)/346
  return int(127+17*t*t+24*t^6)
end
local function cap(x,y,w)
  oval(x,y+5,w,2,"umber")
  line(x-w,y+4,x+w,y+4,"foil")
  c:fill(x-w//2,y,w,4,"copper")
  c:fill(x-2,y,2,4,"foil")
  oval(x,y,w,2,"rust")
  line(x-w,y-1,x+w,y-1,"gold")
  c:poly({{x-w,y-1},{x,y-6},{x+w,y-1}},"copper")
  line(x-w,y-1,x,y-6,"spark")
  line(x,y-8,x,y-3,"gold")
  dot(x,y-8,"lit")
end
local trim={"ink","rust","gold","spark","copper","umber","ink"}
local roof={"night","cobalt","tide","wisp","rose","pearl","grape","iris",
  "iris","sky","sky","sky","glaze","glaze","horizon","wisp","sky","iris","plum","cobalt"}
local posts={232,252,277,304,334,367,400,434,470,510,544,578,611,644,685,724,760,792,819,844}
for x=214,852 do
  local h,b=height(x),cornice(x)
  if h<b then
    for y=h,b do
      local t=(y-h)/(b-h)
      local band=math.floor(19*t+.3*sin(x*.047+y*.077))+1
      local col=tint(roof,band)
      if y<h+6 then col=trim[y-h+1]
      elseif y>b-4 then col=trim[b-y+1]
      elseif band==15 and hash(x//4,y//2)%9==0 then col="flash"
      elseif abs(t-.41)<.017 or abs(t-.76)<.012 then col="cafe"
      elseif (x+y//2)%71<4 and band<16 then col="wisp" end
      c:px(x,y,col)
    end
  end
end
local function rib(x,major)
  local bend=(578-x)*.093
  local tip=int(x+bend)
  local p=curve({x,cornice(x),x,cornice(x)-22,tip-int(bend*.5),height(tip),tip,height(tip)})
  if major then
    for i=-3,2 do stroke(p,trim[4-i],i,0) end
    line(x-1,cornice(x)-12,x-1,cornice(x)-8,"lit")
  else
    stroke(p,"umber",1,0)
    stroke(p,"bronze")
  end
end
for i,x in ipairs(posts) do
  if i>1 then
    for j=1,2 do rib(int(x-(x-posts[i-1])*j/3),false) end
  end
  rib(x,true)
end
for _,x in ipairs({386,578,726}) do cap(x,height(x)-5,8) end
for _,x in ipairs({339,451,525,640,774}) do cap(x,height(x)-2,4) end
sparkle(403,94,"flash")
sparkle(516,80,"flash")
sparkle(718,117,"flash")

-- The cheek and gill have an enamel ground, inlaid with coiled wire.
local cheek=fillShape({837,119,873,130,901,161,934,177,
  953,180,941,195,904,204,863,221,811,231,798,201,
  787,162,852,158,837,119},function(x,y)
  local d=y-.55*(x-837)
  local m=4+2.4*cos((d-108)*.07)
  if y>180 then m=4+3*sin((y-184)*.047) end
  local col=tint(enamel,m+.3*sin(x*.3))
  local a=y-.37*x+3*sin(x*.31)
  if a%9<1 or (x+math.floor(a/9)*6+2*sin(y*.63))%16<1 then col="orchid" end
  if d<125 and d>118 then col="rose" end
  if abs(d-123)<1 then col="pearl" end
  return col
end)
stroke(cheek,"rust",0,2)
stroke(cheek,"gold",0,1)
stroke(cheek,"spark")
local function scroll(path)
  local p=curve(path)
  stroke(p,"wine",0,2)
  stroke(p,"copper",0,1)
  stroke(p,"foil")
  stroke(p,"spark",0,-1)
end
scroll({837,119,855,157,773,159,801,204,821,233,877,211,904,199})
scroll({821,216,800,189,838,153,840,171,844,180,831,182,833,175})
scroll({800,179,822,137,840,150,850,155,865,163,866,154,859,152})
scroll({879,211,844,220,826,197,843,185,853,177,867,188,856,193,851,196,849,191,852,189})
fillet({884,159,900,159,893,183,922,177},"plum","gold")
-- Gold aperture with a single sun reflection.
for _,p in ipairs({
  {17,"grape"},{16,"plum"},{15,"iris"},{14,"night"},{13,"wine"},{12,"gold"},
  {11,"spark"},{10,"copper"},{9,"umber"},{8,"rust"},{7,"fire"},{6,"gold"}
}) do disk(880,176,p[1],p[2]) end
arc(880,175,8,7,.2,pi-.2,"foil")
arc(880,176,12,12,pi,pi*1.6,"lit")
disk(879,174,5,"foil")
disk(877,173,4,"lit")
disk(885,178,1,"honey")
sparkle(872,167,"spark")
c:poly({{905,201},{935,179},{946,185},{946,193},{932,202},{914,207}},"wine")
local lip=curve({902,202,915,199,939,169,946,185,950,194,916,203,909,206})
c:poly(lip,"night")
for i=0,5 do
  stroke(curve({899,201+i,914,202+i,936,165+i,946,184+i}),trim[i+1])
end
for i=0,4 do
  stroke(curve({904,204+i,917,205+i,948,183+i,940,200+i}),trim[i+2])
end
line(946,184,946,189,"foil")
dot(947,187,"spark")
-- Two supple whiskers curve free of the chin.
local function whisker(path)
  local p=curve(path)
  stroke(p,"plum",0,2)
  stroke(p,"flame",0,1)
  stroke(p,"pearl")
end
fillet({899,198,879,190,863,242,842,235,838,233,842,230,844,233},"rust","foil")
whisker({901,198,884,200,884,244,857,249,846,252,836,240,826,247})
sparkle(877,232,"pearl")
-- Dining saloon. Palm shadows, brass lamp cages and passengers sit
-- behind the blue curtains and the arch tracery.
local function lamp(x,y,size)
  local r=size
  line(x,y-r-6,x,y+r+4,"umber")
  oval(x,y,r+3,r+5,"amber")
  oval(x,y,r+2,r+3,"honey")
  c:poly({{x-r-1,y-2},{x,y-r-2},{x+r+1,y-2},{x+r-1,y+r},{x-r+1,y+r}},"copper")
  c:poly({{x-r,y-2},{x,y-r},{x+r,y-2},{x+r-1,y+r-1},{x-r+1,y+r-1}},"spark")
  oval(x,y,r-2,r-1,"lit")
  line(x-r-1,y-r+1,x+r+1,y-r+1,"rust")
  line(x-r,y-r,x+r,y-r,"gold")
  line(x-r+1,y+r,x+r-1,y+r,"copper")
  for i=-1,1,2 do line(x+i*int(.7*r),y-r+1,x+i*int(.5*r),y+r,"gold") end
  disk(x,y+r+2,1,"foil")
  dot(x,y+r+3,"lit")
end
local function fan(x,y,h)
  line(x,y,x-1,y-h,"wood")
  for i=-1,1,2 do
    for j=0,3 do
      local m=y-h
      local a=x+i*(5+j*2)
      local b=m-6+j*4
      local p=curve({x,m+6,a-i*5,m-9+j,a,b-5,a,b})
      stroke(p,"fan",0,2)
      stroke(p,"reed",0,1)
      stroke(p,j<2 and "lime" or "fan")
      for k=4,#p,3 do line(p[k][1],p[k][2]+1,p[k][1]-i,p[k][2]+4,"fan") end
    end
  end
  oval(x,y-3,4,5,"wood")
  line(x-4,y-6,x+4,y-6,"bronze")
  line(x-2,y-5,x-2,y,"gold")
end
local function diamond(x,y,r)
  for i=-r,r do
    local h=r-abs(i)
    line(x+i,y-h-1,x+i,y+h+1,"umber")
    line(x+i,y-h,x+i,y+h,i>0 and "gold" or "foil")
  end
  disk(x,y,math.max(1,r-2),"rust")
  dot(x-1,y-1,"lit")
end
local shaft={"umber","copper","foil","gold","rust","umber","ink"}
local function post(x,top,bottom)
  for i,col in ipairs(shaft) do line(x+i-4,top,x+i-4,bottom,col) end
  line(x-1,top+9,x-1,top+16,"lit")
  line(x-1,bottom-10,x-1,bottom-6,"apricot")
  for _,y in ipairs({top,top+10,top+32,bottom-5,bottom}) do
    c:fill(x-4,y-1,9,3,"umber")
    line(x-4,y-1,x+4,y-1,"gold")
    line(x-3,y,x+1,y,"bronze")
    dot(x-2,y-1,"lit")
  end
  diamond(x,top,4)
  dot(x-2,top+31,"lit")
  dot(x-2,bottom-6,"lit")
end
local function sill(x)
  return int(229-14*((x-539)/325)^4)
end
local interior={"indigo","cobalt","sea","wave","oak","sienna","clay","melon","cream","silk","ivory"}
local function bay(a,b,i)
  local x=(a+b)//2
  local h=cornice(x)
  local y=sill(x)
  local r=(b-a)//2-2
  local foot=y-6
  for u=a,b do
    local t=cornice(u)
    local f=sill(u)
    local dx=abs(u-x)
    for v=t,f+2 do
      local m=(v-t)/(f-t)
      local col=tint(interior,1+m*11)
      if v<t+10 then col="indigo"
      elseif v>f-6 then col="wood"
      elseif (u-a)%9==3 and m>.48 then col="bronze"
      elseif (u-a)%9==4 and m>.56 then col="ivory"
      elseif m>.7 and (u-a)%9==6 then col="cream"
      elseif m>.6 and (u-a)%9==8 then col="melon"
      elseif dx>r-2 then col="oak" end
      c:px(u,v,col)
    end
    for j,col in ipairs(trim) do dot(u,t+j-4,col) end
    for j,col in ipairs(shaft) do dot(u,f+j-4,col) end
    if u%8==0 then dot(u,f-1,"spark") end
  end
  -- Fanlight, tiebacks and a gold lily in each spandrel.
  local pivot=h+32
  arc(x,pivot,r,21,pi,pi*2,"copper")
  arc(x,pivot,r-1,20,pi,pi*2,"foil")
  for j=-2,2 do
    local u=x+int((r-1)*sin(j*.75))
    local v=pivot-int(20*cos(j*.75))
    line(x,pivot,u,v,"bronze")
    if j~=0 then arc(x+j*3,pivot,6,9,pi,pi*2,"bronze") end
  end
  line(a,h+8,b,h+8,"gold")
  for d=-1,1,2 do
    line(x,h+7,x+d*5,h+4,"gold")
    dot(x+d*5,h+3,"foil")
    line(x,h+7,x+d,h+3,"bronze")
    local u=d==-1 and a+2 or b-2
    local w=int(.56*r)
    c:poly({{u,pivot},{u+d*w,pivot},{u+2*d,pivot+26},{u+d*5,foot},{u,foot}},"navy")
    line(u+d*w,pivot,u+2*d,pivot+25,"bronze")
    line(u+d*(w-2),pivot,u+2*d,pivot+18,"wave")
    line(u+2*d,pivot,u+d,pivot+22,"sea")
    dot(u+2*d,pivot+25,"gold")
  end
  line(x,h+3,x,h+7,"foil")
  if i%3==0 and r>=13 then fan(x,foot,23) end
  if r>=10 then
    -- The cabin cast appears at reduced scale in the two berth scenes.
    c:fill(x-5,foot-5,11,6,"oak")
    line(x-5,foot-6,x+5,foot-6,"honey")
    line(x-3,foot-5,x-3,foot,"bronze")
    c:fill(x,foot-9,2,3,"ivory")
    dot(x,foot-9,"port")
    dot(x-3,foot-8,"pearl")
  end
  -- Paired reflections in the tall lower panes.
  for d=-1,1,2 do
    line(x+d*5,pivot+18,x+d*6,pivot+24,"honey")
    dot(x+d*6,pivot+20,"lit")
    line(x+d*4,pivot+2,x+d*2,pivot+5,"bronze")
  end
  line(x,pivot-1,x,pivot+7,"bronze")
  lamp(x,pivot+9,r>=13 and 5 or 3)
end
for i=1,17 do
  if i<=9 or i>=14 then bay(posts[i],posts[i+1],i) end
end
for i=1,18 do
  if i<=10 or i>=14 then
    local x=posts[i]
    post(x,cornice(x),sill(x))
  end
end
-- Overlapping pectoral sails. Separate leading edges stay visible
-- against the violet scales below the last saloon windows.
fin({224,193,270,173,318,234,430,230,451,231,398,271,347,258,
  352,256,364,254,369,251,349,252,328,258,303,250,
  319,245,325,239,348,237,274,236,272,192,224,193},{
  {236,190,303,186,329,246,430,231},{253,195,302,195,328,237,409,237},
  {278,213,303,208,334,233,369,234},{310,250,352,242,385,250,429,233},
  {352,258,374,254,406,247,427,234},{380,258,408,249,415,242,432,233}
},224,441,187,260,.18)
fin({791,230,785,245,755,270,716,254,725,251,731,245,750,244,
  741,242,738,238,742,234,761,238,779,231,791,230},{
  {718,254,744,252,770,248,790,231},{746,257,762,249,779,245,789,232},
  {744,235,759,243,772,235,790,230}
},716,791,229,260,-.23)
for _,x in ipairs({433,790}) do
  disk(x,232,5,"umber")
  disk(x,232,4,"gold")
  disk(x,232,3,"apricot")
  disk(x-1,231,2,"spark")
end
sparkle(332,227,"flash")
sparkle(771,244,"flash")
-- Grand embarkation hall. The gap between the inner jambs is 96 pixels
-- from y208 to the quay. The paving is lit by a line of hanging lanterns.
local door=576
local vault={"ink","wine","copper","foil","spark","gold","copper","rust",
  "gold","foil","copper","umber","ink"}
local function archway(r,y,col)
  oval(door,y,r,r,col)
  c:fill(door-r,y,2*r+1,288-y,col)
end
archway(62,161,"ink")
for i,col in ipairs(vault) do archway(63-i,161,col) end
archway(58,161,"indigo")
for d=-1,1,2 do
  for i=0,3 do
    local a=pi*.14*i+.2
    local x=door+d*int(53*sin(a))
    local y=161-int(53*cos(a))
    arc(x,y,5,5,-pi,pi,"bronze")
    arc(x,y,4,4,pi,pi*2,"gold")
    dot(x,y,"gold")
  end
  for i=1,3 do
    local x=door+d*6*i
    local y=106+3*i
    local q=curve({door,128,x-4*d,119,x-7*d,y-3,x,y,x+5*d,y+1,x+5*d,y+5,x+2*d,y+5})
    stroke(q,"bronze",0,2)
    stroke(q,"gold",0,1)
    stroke(q,"foil")
  end
end
diamond(door,106,5)
for i,col in ipairs(vault) do archway(61-i,176,col) end
for i,col in ipairs({"wood","oak","wood","sienna","clay","amber","melon","cream","silk","ivory"}) do
  local h=176+4*i
  local r=51-i*4
  archway(r,h,col)
  arc(door,h,r,r,pi,2*pi,i<5 and "copper" or "gold")
  arc(door,h,r-1,r-1,pi,2*pi,i<5 and "bronze" or "spark")
  for d=-1,1,2 do
    line(door+d*(r-1),h,door+d*(r-1),236-i,"gold")
    line(door+d*(r-2),h,door+d*(r-2),236-i,"foil")
  end
end
for x=566,586,5 do line(x,210,x,224,"honey") end
line(566,215,586,215,"honey")
for _,p in ipairs({{201,3},{182,4},{160,8}}) do
  line(door,p[1]-26,door,p[1],"copper")
  lamp(door,p[1],p[2])
end
diamond(door,126,8)
for d=-1,1,2 do
  for i=1,3 do
    local x=door+d*(53-12*i)
    line(x,145+i*9,x,174+i*8,"umber")
    lamp(x,174+i*8,6-i)
  end
end
-- Narrow pools of reflected gold run down the polished floor.
local tile={"wood","sienna","clay","amber","melon","honey","cream","spark","lit"}
for y=224,287 do
  local d=y-224
  for x=528,623 do
    local u=abs(x-door)
    local f=(u/(1+d/63))%12
    local wave=hash(x//4,y)
    local m=6-u/11+.6*sin(.4*y)
    if f<1.6 or f>11 then m=m+2 end
    if wave%5==1 then m=m+1 end
    if wave%7==1 then m=m-1 end
    if u<2 then m=9 end
    c:px(x,y,tint(tile,m))
  end
end
for _,y in ipairs({229,233,238,245,254,265,280}) do
  for x=528,623 do
    local u=abs(x-door)
    c:px(x,y,u>31 and "copper" or u>13 and "amber" or "gold")
    c:px(x,y+1,u>31 and "gold" or u>13 and "honey" or "spark")
  end
end
local jamb={"ink","rust","gold","umber","copper","foil","spark","gold",
  "bronze","copper","umber","gold","rust","ink"}
for d=-1,1,2 do
  local x=d<0 and 521 or 631
  for i,col in ipairs(jamb) do
    line(x+i-8,161,x+i-8,287,col)
  end
  for _,y in ipairs({161,166,171,226,231,267,274,284}) do
    c:fill(x-7,y-1,14,4,"umber")
    line(x-7,y-1,x+6,y-1,"gold")
    line(x-5,y,x+3,y,"foil")
    line(x-3,y+1,x+5,y+1,"copper")
    dot(x-2,y,"lit")
  end
  line(x,180,x,203,"lit")
  line(x-1,242,x-1,260,"spark")
  diamond(x,228,5)
  diamond(x,278,4)
  sparkle(x-2,165,"spark")
end
local function flowers(x,y)
  oval(x,y-17,7,13,"umber")
  oval(x,y-17,6,12,"copper")
  oval(x-2,y-17,3,11,"gold")
  line(x-3,y-24,x-3,y-14,"spark")
  c:fill(x-4,y-8,9,7,"rust")
  line(x-2,y-9,x-2,y-1,"gold")
  for _,j in ipairs({-33,-29,-10,-4,-1}) do
    line(x-7,y+j,x+7,y+j,"umber")
    line(x-6,y+j-1,x+6,y+j-1,"gold")
    line(x-3,y+j-1,x+1,y+j-1,"spark")
  end
  oval(x,y-43,12,10,"fan")
  for j=0,42 do
    local n=hash(x,j)
    local a=x+n%25-12
    local b=y-38-(n//27)%18+abs(a-x)//2
    line(a,b,x,y-34,j%2==0 and "fan" or "reed")
    line(a,b,a+(a<x and -2 or 2),b-3,"lime")
  end
  for j=0,24 do
    local n=hash(x,j)
    local a=x+n%23-11
    local b=y-52+(n//83)%16+abs(a-x)//3
    disk(a,b,3,"port")
    disk(a,b-1,2,j%2==0 and "peony" or "orchid")
    line(a-2,b-2,a,b-3,j%3==0 and "rose" or "pearl")
    dot(a,b,"foil")
  end
end
flowers(501,285)
flowers(650,285)
-- The raised brass bevel ends just above the horizontal quay pixel.
for y=282,287 do
  local r=47+y-282
  line(door-r,y,door+r,y,trim[1+y-282])
  if y==284 then line(544,y,604,y,"spark") end
end
sparkle(576,284,"lit")
sparkle(545,129,"lit")
s:tag("Berthed",1,1)
s:duration(1,1000)
return s
end
