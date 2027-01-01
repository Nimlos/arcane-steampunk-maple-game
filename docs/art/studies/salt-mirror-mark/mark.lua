-- Wind-carved saltwood. Each bough runs from a root or a fork to a snapped tip.
local pal = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"hollow","#392637"},{"split","#573940"},{"marl","#795155"},
  {"drift","#9a7771"},{"bark","#bd9783"},{"wood","#dcb898"},
  {"shell","#efcfad"},{"bone","#ffe4bf"},{"salt","#fff6da"},
  {"wine","#802e38"},{"crimson","#ac3330"},{"red","#d74431"},
  {"coral","#f46643"},{"salmon","#ff9061"},{"peach","#ffc284"},
  {"bronze","#854728"},{"honey","#e79b38"},{"gold","#ffdb76"},
  {"opal","#c1dcdf"},{"flash","#ffffff"}
}) do pal[#pal+1] = colour end
local s = px.sprite{w=400,h=255,palette=pal}
local c = s:layer("saltwood")
local sin,abs,max,min,floor = math.sin,math.abs,math.max,math.min,math.floor
local function round(v) return floor(v+.5) end
local timber = {"hollow","split","marl","drift","bark","wood","shell","bone","salt"}
local kelp = {"wine","crimson","red","coral","salmon","peach"}
local function tone(ramp,n) return ramp[max(1,min(#ramp,round(n)))] end

-- Interpolate x, y and half-width between knots. Work along each bough's
-- grain, using the nearest section to keep the fluting continuous at elbows.
local function sweep(ramp,bias,knots)
  local field, length = {},0
  for i=1,#knots-1 do
    local a,b,d,e=knots[max(1,i-1)],knots[i],knots[i+1],knots[min(#knots,i+2)]
    local n=3*max(abs(d[1]-b[1]),abs(d[2]-b[2]))
    local function curve(j,t)
      local m,h=(d[j]-a[j])*.5,(e[j]-b[j])*.5
      return b[j]+t*(m+t*((3-2*t)*(d[j]-b[j])-(2-t)*m-(1-t)*h))
    end
    for k=0,n-1 do
      local t=k/n
      local x,y,r=curve(1,t),curve(2,t),max(.65,curve(3,t))
      local dx,dy=curve(1,t+1/n)-x,curve(2,t+1/n)-y
      local step=math.sqrt(dx*dx+dy*dy)
      length=length+step
      for yy=max(0,math.ceil(y-r)),min(254,floor(y+r)) do
        for xx=max(0,math.ceil(x-r)),min(399,floor(x+r)) do
          local id=yy*400+xx
          local dist=((xx-x)^2+(yy-y)^2)/(r*r)
          if dist<=1 and (not field[id] or field[id][1]>dist) then
            local v=((yy-y)*dx-(xx-x)*dy)/step
            field[id]={dist,length,v,r,(dx-dy)/step}
          end
        end
      end
    end
  end
  for key,f in pairs(field) do
    local d,u,v,r,light=table.unpack(f)
    local rim=(1-math.sqrt(d))*r
    local t
    if ramp==kelp then
      local fold=sin(u*.133+v*.31)
      t=3.7-v/r+fold*.94+sin(u*.28+v*.55)*.46
      if rim<.94 then t=1.2 elseif fold>.94 and v<0 then t=6 end
    else
      local groove=v/r*max(1.5,r*.41)+sin(u*.106+v/r*3)*.65+sin(u*.26)*.22
      t=4.8+1.36*math.sqrt(1-d)-2.5*v/r*light+sin(groove*2.7)*.7+sin(groove*1.05)*.64
      if sin(groove*3.2)>.78 then t=t-1.7 end
      if rim<.92 then t=1.9-v/r*light elseif rim<1.6 and v*light<0 then t=8 end
    end
    c:px(key%400,key//400,tone(ramp,t+bias))
  end
end
local function b(bias,...) sweep(timber,bias,{...}) end
local function flag(...) sweep(kelp,0,{...}) end

-- Far twigs and loose ends behind the main fork.
b(-1,{36,175,10},{26,130,8},{32,97,5},{20,65,3},{6,58,2},{-4,38,1})
b(-1,{25,77,2},{36,55,1.8},{33,37,1},{43,21,.6})
b(-1,{57,139,9},{86,108,5},{120,103,3},{138,88,2},{159,85,.5})
b(-1,{67,120,7},{69,76,6},{96,52,5},{101,32,4},{124,14,2},{135,5,.5})
b(-1,{100,39,2},{91,24,1.8},{94,11,.5})
b(-1,{110,24,2},{137,21,2},{150,25,1},{162,19,.5})
b(-1,{83,110,5},{133,74,7},{169,86,4},{198,77,.6})
b(-1,{125,69,2},{149,92,1.2},{159,100,.5})
flag({51,40,1.5},{64,47,5},{84,29,6},{108,17,3},{145,37,4},{168,38,.6})
flag({145,34,2},{162,29,5},{190,34,4},{217,27,1},{230,29,.6})
flag({136,77,1},{152,102,5},{173,110,3},{196,125,.65})
flag({208,69,1},{227,90,6},{251,95,2},{268,101,.65})
flag({301,43,2},{318,51,6},{331,50,5},{356,36,3},{385,41,1},{397,39,.7})

-- Shadow in the hollow and the rear roots.
b(-3,{74,267,29},{49,222,39},{47,161,39},{64,113,24},{45,70,19},{44,27,17},{67,-8,13})
b(-1,{67,132,17},{88,178,11},{87,204,11},{113,233,8},{135,239,5},{160,258,1})
b(-1,{51,165,14},{67,193,10},{76,227,12},{107,253,9},{126,260,5})
b(-1,{43,104,14},{16,121,10},{7,152,8},{-6,165,3})
b(-1,{18,176,12},{12,215,16},{2,254,13})
b(-1,{33,173,9},{39,210,8},{26,246,13},{15,265,6})

-- Crown, with long windward fingers.
b(-.3,{170,69,8},{207,68,6},{229,50,6},{257,49,5},{280,54,4},{299,44,3},{318,33,3},{344,27,2},{363,9,.6})
b(-.4,{246,49,3},{267,37,3},{283,19,1.6},{309,11,.6})
b(-.5,{278,26,1.5},{271,16,1.3},{270,5,.6})
b(-.4,{278,53,2},{294,62,1.7},{321,59,.6})
b(-.4,{317,34,2},{324,17,1.7},{341,8,.6})
b(-.4,{337,28,2},{354,29,1.3},{368,24,.6})
b(-.6,{198,48,4},{234,29,3},{248,15,2},{264,10,.5})
b(-.4,{221,36,2},{220,22,1},{211,15,.6})
b(0,{51,175,13},{81,133,16},{92,94,15},{121,71,13},{152,60,10},{182,65,10},{201,56,8},{215,31,6},{237,7,3},{247,-4,1})
b(-.2,{207,45,4},{201,27,3},{182,16,1.5},{179,6,.6})
b(.1,{46,198,9},{57,151,10},{69,130,9},{81,91,11},{103,69,12},{135,53,10},{147,32,8},{142,15,5},{150,-5,2})
b(-.2,{144,35,5},{161,16,3},{188,11,1},{198,2,.6})
b(-.2,{63,194,10},{74,172,8},{97,163,6},{113,162,4},{127,156,1})
-- The trunk doubles over its own shadow, then curls into three roots.
b(-.4,{58,120,14},{46,93,13},{48,64,14},{27,32,10},{1,15,8},{-7,1,6})
b(-.3,{41,60,9},{23,70,6},{8,94,3},{-4,98,1})
b(.45,{-6,225,12},{10,179,17},{27,142,19},{65,117,18},{64,80,17},{41,49,18},{48,18,16},{64,-7,14})
b(.05,{54,119,10},{21,134,11},{-2,157,8})
b(.15,{55,135,7},{48,163,8},{61,197,6},{64,220,4})
b(.3,{29,153,9},{23,187,13},{39,207,14},{70,224,13},{91,245,10},{118,259,7})
b(.25,{46,213,9},{56,230,9},{54,248,7},{48,261,5})
b(.3,{29,191,4},{54,206,6},{79,230,5},{103,237,4},{138,260,1})

-- Split ribbons double over the branches and stream towards open surf.
flag({9,20,2},{5,56,6},{22,68,6},{49,69,3},{61,81,.6})
flag({14,22,2},{20,44,4},{33,58,1},{38,68,.65})
flag({105,23,2},{121,32,4},{133,45,2},{154,42,.7})
flag({184,65,2},{198,86,5},{217,93,3},{238,102,1},{248,111,.65})
flag({209,68,2},{229,76,6},{252,63,3},{258,49,1})
flag({209,68,1},{235,81,4},{259,91,2},{280,85,1.3},{300,87,.6})
flag({253,49,2},{271,68,7},{292,75,7},{319,69,4},{350,65,1.5},{373,75,.65})
flag({254,49,1},{273,61,4},{310,64,5},{338,55,2},{365,58,1},{380,64,.6})
flag({318,33,1},{340,41,5},{360,31,6},{374,21,3},{396,27,.6})
local function rope(x,y,r)
  for i=-2,1,3 do
    c:line(x+i-1,y-r,x+i+2,y+r,"hollow")
    c:line(x+i+1,y-r,x+i+4,y+r,"hollow")
    c:line(x+i,y-r,x+i+3,y+r,"bronze")
    c:line(x+i,y-r,x+i+1,y,"gold")
    c:px(x+i,y-r+1,"salt")
  end
end
rope(10,20,7)
rope(104,24,4)
rope(136,78,6)
rope(183,64,10)
rope(207,68,7)
rope(253,49,6)
rope(316,33,4)
rope(300,43,3)

-- Short brass outrigger, shell inlay and pearl on its turning pin.
local function bead(x,y,r)
  c:circle(x,y,r,"hollow",true)
  c:circle(x,y,r-1,"bronze",true)
  c:circle(x,y-1,r-2,"gold",true)
  c:px(x-1,y-1,"salt")
end
local function pin(x,y,u,v)
  for i=-1,1 do
    c:line(x+i,y,u+i,v,i==0 and "honey" or "hollow")
  end
end
pin(103,159,103,215)
pin(103,170,119,179)
pin(119,179,119,212)
rope(103,162,6)
bead(103,173,3)
bead(103,211,3)
bead(119,179,3)
bead(119,212,3)
bead(119,195,13)
c:circle(119,195,10,"bronze",true)
c:circle(119,195,9,"opal",true)
c:circle(118,194,8,"shell",true)
for i=-3,3 do
  local a=i*.44
  local x,y=119+round(8*sin(a)),195-round(8*math.cos(a))
  c:line(119,202,x,y,"bark")
  c:line(119,201,x-1,y,"salt")
end
c:circle(119,198,5,"marl",true)
c:circle(119,198,4,"opal",true)
c:circle(118,197,3,"salt",true)
c:circle(117,196,1,"flash",true)
c:line(108,186,115,186,"flash")
c:line(111,182,111,190,"flash")
return s
