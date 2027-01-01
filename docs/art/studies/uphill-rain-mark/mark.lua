-- Uphill Rain. Two menisci of opposite gravity.
local p={table.unpack((require("palette")))}
local function ramp(name,colours)
  local r={}
  for i,colour in ipairs(colours) do
    r[i]=name..i
    p[#p+1]={r[i],"#"..colour}
  end
  return r
end
local wood=ramp("willow",{"392844","543c61","72587b","977798","bd99b5","dcbdd2","ffe5d9","fff7ce"})
local green=ramp("blade",{"253745","344e46","46705a","64935d","8eb864","b9d963","dff281","f7ffd0"})
local rain=ramp("sky",{"192c79","1441af","0461e3","168dff","3ecbff","92f2ff","e0ffff","ffffff"})
local mana=ramp("wine",{"360c4c","541177","791ca6","a536d8","d068f6","ecabff","fff1ff","ffffff"})
local s=px.sprite{w=500,h=234,frames=12,palette=p}
local abs,sin,cos,sqrt=math.abs,math.sin,math.cos,math.sqrt
local min,max=math.min,math.max
local function round(n) return math.floor(.5+n) end
local function tone(r,n) return r[min(8,max(1,round(n)))] end

-- Fluted branches. Each station gives the cross section across the grain.
local function stem(c,vertical,stations,light)
  for i=2,#stations do
    local a,b=stations[i-1],stations[i]
    for j=a[1],b[1] do
      local u=(j-a[1])/(b[1]-a[1])
      local axis=a[2]+(b[2]-a[2])*u
      local radius=a[3]+(b[3]-a[3])*u
      for k=round(axis-radius),round(axis+radius) do
        local v=(k-axis)/radius
        local flute=sin(v*10+j*.077+sin(j*.15)*.6)
        local l=light-2*v+flute*.85+.45*cos(v*27+j*.12)
        if flute<-.9 then l=l-1 end
        if radius-abs(k-axis)<.9 then l=1 end
        c:px(vertical and k or j,vertical and j or k,tone(wood,l))
      end
    end
  end
end
local function leaf(c)
  -- A shallow bowl seen from below. Fold the upper edge towards the light.
  for x=205,487 do
    local u=(x-349)/144
    local w=sqrt(max(0,1-u*u))
    local lo=round(47-41*w-5*u+3*sin(.07*x)+2*sin(.19*x))
    local hi=round(47+26*w-5*u+2*sin(.09*x)+sin(.23*x))
    local rib=46-19*w-4*u
    local lip=lo+min(12,5-9*u)*w
    for y=lo,hi do
      local d=y-rib
      local vein=x-1.1*d*(u-.5)-.007*d*d
      local v=sin(.22*vein+sin(.07*vein))
      local l=3.7+.058*abs(d)+.44*v+.25*cos(.7*x+.83*y)
      if v<-.96 then l=l-1.6 elseif v<-.78 then l=l+.85 end
      if abs(d)<2 then l=d<0 and 5.2 or 2 end
      if hi-y==1 then l=7 end
      if y<lip then l=5.8+.9*sin(.12*x+.35*y)+.3*cos(.65*x) end
      if y==round(lip) or y==lo+1 then l=8 end
      if y==lo or y==hi or y==round(lip)+1 then l=2 end
      c:px(x,y,tone(green,l))
    end
  end
  stem(c,false,{{287,33,1},{331,29,2},{382,29,3},{422,33,4},{448,42,6},{464,60,10},{481,77,8}},3.8)
end
local function garden(c)
  leaf(c)
  stem(c,true,{{35,479,2},{46,484,7},{60,481,11},{80,464,13},{95,458,13},
    {111,459,14},{135,475,16},{155,477,15},{174,467,18},{193,450,23},
    {213,443,25},{228,455,39},{232,460,35}},4.5)
  stem(c,false,{{264,231,1},{288,220,4},{307,206,7},{325,201,7},{355,208,6},
      {380,205,7},{422,183,12},{444,182,12},{457,173,9}},4.2)
  stem(c,false,{{396,229,1},{413,220,7},{427,203,8},{442,198,9},{464,209,8},
      {479,223,6},{496,231,1}},4.6)
  stem(c,false,{{279,231,1},{303,218,6},{331,211,8},{363,213,8},{396,209,9},{435,190,10},{451,182,7}},4.9)
end

-- Elliptical wavefronts, with broken reflections at the near and far lips.
local function pool(c,r,x,y,rx,ry,f)
  for j=-ry,ry do
    for i=-rx,rx do
      local d=sqrt((i/rx)^2+(j/ry)^2)
      if d<=1 then
        local wave=cos(32*d-math.pi*f/6+.22*sin(.29*i))
        local l=3+wave+sin(i*.28+j*1.6)*.42
        if wave>.83 then l=l+2 end
        if d<.24 then l=l+2 end
        if d>.92 then l=6 end
        if d>.973 or abs(j)==ry then l=1 end
        c:px(i+x,j+y,tone(r,l))
      end
    end
  end
end

-- Local y points in the direction of travel. Keep the sky glint high on both.
local function bead(c,r,x,y,dir,radius,tail)
  for j=-tail,radius do
    local half=j<0 and radius*(.025+.975*(1+j/tail)^3) or sqrt(radius^2-j*j)
    local w=round(half)
    local yy=y+dir*j
    if yy>0 and yy<233 then
      for i=-w,w do
        local l=3.1-i*.32+2.1*sin(1.7*j/radius)
        if abs(i)==w then l=(w==0 and 3 or 1)
        elseif i==w-1 then l=5
        elseif (i+1.6)^2+2*(dir*j+2)^2<=3.5 then l=8
        elseif i==1 and dir*j==1 then l=6 end
        c:px(x+i,yy,tone(r,l))
      end
    end
  end
  if tail>14 and dir<0 and y+tail<205 then
    for j=tail+4,tail+11,7 do
      local yy=y-j*dir
      if yy>1 and yy<232 then c:ellipse(x,yy,1,1,r[2],true) end
    end
  end
end

-- Crown jets spread as they rise, then shed a separate pearl.
local function splash(c,r,x,y,dir,phase)
  local reach=5+3*sin(phase)
  local height=14+4*sin(phase)
  for j=0,34 do
    local spread=30+reach*(j/19)^1.55
    for i=-round(spread),round(spread) do
      local u=i/spread
      local crest=(1+cos(4*math.pi*u))*.5
      local top=height+2*sin(phase+u*5)+13*crest^2
      if j<=top then
        local l=3.2+.65*sin(17*u+j*.25)+1.2*crest-.5*u
        if j<3 then l=l+2 end
        if abs(i)>=round(spread)-1 then l=6 end
        if top-j<3 then l=7 end
        if top-j<1.6 or abs(i)==round(spread) then l=1 end
        c:px(x+i,y-dir*j,tone(r,l))
      end
    end
  end
  for i=-2,2 do
    local u=i/2
    local h=round(height+2*sin(phase+u*5)+13)
    local dx=round(u*(30+reach*(h/19)^1.55))
    local free=round(3+2*cos(phase+i))
    bead(c,r,x+dx,y-dir*h,-dir,2,4)
    if free>2 then c:ellipse(x+dx+round(u*4),y-dir*(h+free+1),1,2,r[3],true) end
  end
end

for f=0,11 do
  local c=s:cel("rain",f+1)
  garden(c)
  pool(c,rain,105,220,102,12,f)
  pool(c,mana,365,215,55,9,f)
  pool(c,mana,365,43,78,11,f)
  stem(c,false,{{294,231,1},{311,221,5},{321,219,6},{351,228,4},{385,227,5},
        {409,220,7},{429,207,8},{442,201,4}},5.1)
  -- New leaves grow from the shaded forks of the roots.
  for _,point in ipairs({{306,218},{322,220},{409,218},{454,206},{472,217},{460,149},{453,155}}) do
    for i=-1,1 do
      local x,y=point[1]+4*i,point[2]+2*abs(i)
      for j=0,9 do
        local w=round(3*sin(j*math.pi/9))
        for k=-w,w do
          local l=abs(k)==w and 2 or (k==0 and 7 or 5-k*.5-j*.13)
          c:px(x+k+round(i*(4-j*.5)),y+j,tone(green,l))
        end
      end
    end
  end
  for i,offset in ipairs({3,9,2,7,11,5,0,8,4}) do
    local t=(f+offset)%12
    local u=t/12
    local x=105+round((i-5)*(16-5*u^4))
    local y=round(8+210*u*(.7+.3*u)+17*u^6)
    bead(c,rain,x,y,1,t==0 and 3 or 5,min(y-2,21+t))
    local a=(f+offset+3)%12
    local v=a/12
    x=365+round((i-5)*(10+2*sin(v*math.pi)))
    y=round(213-169*v*(.59+.41*v)-9*v^6)
    bead(c,mana,x,y,-1,a==0 and 3 or 6,min(214-y,20+a))
  end
  splash(c,rain,105,219,1,math.pi*f/3)
  splash(c,mana,365,44,-1,math.pi*f/3+1.7)
  s:duration(f+1,200)
end
s:tag("Loop",1,12)
return s
