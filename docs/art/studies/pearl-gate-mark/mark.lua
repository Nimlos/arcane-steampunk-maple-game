-- Pearl Gate. The fan leans out over the open side of the lower valve.
local palette={table.unpack((require("palette")))}
for _, colour in ipairs({
  {"wine","#71375e"},{"berry","#a34971"},{"rose","#cc5d7e"},
  {"salmon","#ee7c88"},{"blush","#fc9995"},{"melon","#ffb298"},
  {"peach","#ffc996"},{"apricot","#ffe1aa"},{"lemon","#fff2c0"},
  {"cream","#fff9e2"},{"white","#fffffc"},{"honey","#dd8848"},
  {"carmine","#aa503f"},{"berryice","#a46b98"},{"mauve","#bc87b0"},
  {"orchid","#d89bb8"},{"petal","#f5aac0"},{"milk","#ffc5c5"},
  {"silk","#ffdbce"},{"foam","#ffece0"},{"blue","#9ba6d8"},
  {"lilac","#c7b9e8"},{"sky","#b8dcf3"},{"pool","#d8f6fc"},
  {"opal","#eee7ff"},{"iris","#ebcfea"},{"plum","#54315a"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=336,h=256,palette=palette}
local c=s:layer("Offering")
local floor,abs,sqrt,sin,cos,pi=math.floor,math.abs,math.sqrt,math.sin,math.cos,math.pi
local function shade(r,t)
  return r[math.max(1,math.min(#r,floor(t+.5)))]
end
local pink={"wine","berryice","mauve","orchid","petal","milk","silk","foam","cream"}
local warm={"wine","berry","rose","salmon","blush","melon","peach","apricot","lemon","cream"}
local cool={"plum","berryice","mauve","lilac","iris","opal","foam","cream","white"}

-- From the tightly curled tip across the crown to the outermost fold.
-- One cubic for each flute, the two handles set the turn at its lip.
local fan={
  {59,89}, {31,87,36,55,59,54}, {68,53,64,28,86,32},
  {96,33,90,8,121,17}, {145,24,128,-8,173,9},
  {192,17,191,-8,226,11}, {238,22,260,5,270,32},
  {278,54,306,32,308,70}, {308,91,343,86,326,121},
  {321,131,337,150,293,151}
}
local function cubic(a,b,d,e,t)
  local v=1-t
  return a*v^3 + 3*b*t*v^2 + 3*d*v*t^2 + e*t^3
end
-- Sweep the lip inwards to the hidden hinge. Collect surface coordinates
-- before shading so the narrow end of each rib gets a single colour sample.
local surface={}
for i=2,#fan do
  local a,b=fan[i-1],fan[i]
  for j=0,180 do
    local f=j/180
    local u=(i-2+f)/(#fan-1)
    local x=cubic(a[#a-1],b[1],b[3],b[5],f)
    local y=cubic(a[#a],b[2],b[4],b[6],f)
    for k=0,400 do
      local t=k/400
      local bow=t*(1-t)*4
      local xx=floor(.5+114*(1-t)+x*t+bow*(23*(1-u)^3+12*sin(pi*u)-10*u^3))
      local yy=floor(.5+202*(1-t)+y*t-bow*(24*(1-u)^4+13*u^4))
      surface[yy*336+xx]={i,f,t}
    end
  end
end

-- Reflected gold spreads up each flute. Broken growth bands turn lavender
-- where the flutes face away from the sky.
for p,uv in pairs(surface) do
  local x,y=p%336,p//336
  local i,f,t=table.unpack(uv)
  local d=sqrt((x-164)^2+(y-140)^2)
  local wave=t*81+sin(f*pi)*2+sin(x*.2+y*.18)
  local grain=.32*sin(wave)+.2*sin(wave*2.7+f*7)+.18*sin(wave*.27+i)
  local g=math.max(0,1-(d-40)/83)
  local ridge=sin(2*pi*(f-.1))
  local light=4.8+.95*ridge+grain+.35*cos(12*f)+.46*sin(i*7+t*11)
  if f<.036 then light=light-2.1 elseif f<.073 then light=light+1.4 end
  if abs(f-.23)<.032 and sin(wave*.23)>0 then light=light+1.55 end
  local ramp=pink
  if g>.3-.14*ridge then
    ramp=warm
    light=light*.63+g*6.7+.75
  elseif t<.84+grain*.08 and ridge<-.3 and sin(t*14+i*4)>-.45 then
    ramp=cool
  end
  local col=shade(ramp,light)
  if t>.992 then col=f<.72 and "cream" or "milk"
  elseif t>.98 then col=shade(warm,6+ridge*2+sin(wave)+cos(f*17)*1.4)
  elseif t>.970 then col=f<.37 and "honey" or "carmine"
  elseif t>.961 and f<.7 then col="silk" end
  c:px(x,y,col)
end

-- The lower valve curves away on both sides. The front rim rolls over
-- the bottom of the pearl, hiding its contact with the bowl.
local function lip(u)
  return 185-16*u^2+3.1*sin(36*u+.6+sin(7*u)) + 1.6*sin(19*u)
end
for x=4,324 do
  local u=(x-164)/160
  local a=abs(u)
  local back=181-33*a-13*a^2+33*a^15+5*sin(27*u+sin(7*u))+2*sin(17*u)+8*u+math.max(0,8*u)
  local edge=lip(u)
  local low=math.min(254,171+89*(1-a^2.4))
  for y=floor(back),floor(low) do
    local h=(y-back)/math.max(1,edge-back)
    local groove=sin(36*u+3.2*h)
    local shine=1.2*sin(1.7*h+u*52)+.34*sin(x*.53+y*.29)
    local col=shade(a<.6 and warm or pink,4+4*(1-a)+2*h+shine+groove)
    if a<.36 then col="lemon"
    elseif y<back+1 then col="wine"
    elseif y<back+3 then col="silk"
    elseif y<back+5 then col="petal" end
    c:px(x,y,col)
  end
end

-- A cool reflection of the sky on top and the fire of the hinge below.
local pearl={"blue","lilac","iris","sky","pool","opal","cream","white"}
for dy=-50,50 do
  for dx=-50,50 do
    local x,y=164+dx,140+dy
    local r=sqrt(dx*dx+dy*dy)
    if r<=49.5 then
      local light=sqrt((dx+17)^2+(dy+24)^2)
      local glow=sqrt((dx-3)^2+(dy-32)^2)
      local band=sin(.22*dx+sin(.21*dy)*2)+.55*sin(.56*dx+.39*dy)
      local col=shade(pearl,7.5-light*.085+.32*band+.55*sin(.22*dy))
      if dy>5+band*3+.005*dx^2 then
        col=shade(pink,8.5-glow*.09+band*.32)
      end
      if glow<32+band*2 then col=shade(warm,11-glow*.088+.26*band) end
      if r>48.5 then col=dy>0 and "honey" or "berryice"
      elseif r>46.5 then col=dx+dy<0 and "white" or "lemon"
      elseif r>42+band and dx>0 then col=dy<12 and "milk" or "apricot"
      elseif r>40+band and dx<0 then col=dy<12 and "opal" or "foam"
      elseif abs(r-39)<1.4 and dx>29 and dy<7 then col="pool" end
      if (dx+16)^2+((dy+27+.4*(dx+16))*1.6)^2<95 or
         (dx+29)^2+(dy+17)^2<9 or glow<7+band then col="white" end
      c:px(x,y,col)
    end
  end
end
for x=4,324 do
  local u=(x-164)/160
  local a=abs(u)
  local edge=lip(u)
  local low=math.min(254,171+89*(1-a^2.4))
  for y=floor(edge),floor(low) do
    local h=y-edge
    local f=u*(1+.012*h)
    local flute=36*f+.6+sin(7*f)
    local band=sin(.32*h+sin(flute))+.45*sin(.71*h+1.5*sin(flute))
    local light=4.6-.014*h-1.6*a-.74*u+1.1*cos(flute)+.46*band+.4*sin(flute*2)
    if abs(f)<.38 then light=light+h*.036 end
    local col=shade(warm,light)
    if h<0 then col=a<.5 and "honey" or "wine"
    elseif h<2 then col="white"
    elseif h<5 then col=shade(pink,8+cos(flute)-a*2)
    elseif h<6 then col="honey"
    elseif h<7 then col="lemon"
    elseif h<9 then col="berry"
    elseif y>low-2 then col="wine"
    elseif a>.72 and cos(flute)<.2 then col=shade(cool,light+.55) end
    c:px(x,y,col)
  end
end
c:outline("outline")
return s
