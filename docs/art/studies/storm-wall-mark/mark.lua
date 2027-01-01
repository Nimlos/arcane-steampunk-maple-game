-- Storm Wall. The last conductor and its tether on a tooth of wet slate.
local palette = {table.unpack((require("palette")))}
for _, colour in ipairs({
  {"seam","#352837"},{"burnt","#58353b"},{"umber","#815048"},{"rust","#ad6247"},
  {"copper","#d88355"},{"peach","#ffaf68"},{"gleam","#ffdb9c"},{"sun","#fff5d5"},
  {"deep","#373a57"},{"slate","#4a5070"},{"shale","#626d8e"},{"wet","#818eaa"},
  {"cloud","#a6b6cc"},{"ice","#d6e0e5"},{"glaze","#fffdf1"},{"moss","#847558"}
}) do palette[#palette+1]=colour end
local s=px.sprite{w=300,h=251,palette=palette}
local c=s:layer("conductor")
local abs, sqrt, sin, floor=math.abs, math.sqrt, math.sin, math.floor
local metal={"seam","burnt","umber","rust","copper","peach","gleam","sun"}
local china={"deep","shale","wet","cloud","ice","glaze"}
local function pick(r,t) return r[math.min(#r,math.max(1,floor(t+.5)))] end

-- Rolled copper reflects a bright streak of sky and a thinner band of sea.
local function shine(u)
  if u<-.84 then return 6 end
  if u<-.62 then return 4.7 end
  if u<-.39 then return 7.4 end
  if u<-.24 then return 6 end
  if u<.12 then return 4.8 end
  if u<.46 then return 3.4 end
  if u<.72 then return 2.2 end
  return 3.7
end
local function drum(x,y,r,h,light)
  for j=0,h-1 do
    for i=-r,r do
      local tone=shine(i/r)+light+.35*sin(i*1.6+j*.3)
      if j==1 then tone=tone+1.6
      elseif j>=h-2 then tone=tone-1 end
      c:px(x+i,y+j,(abs(i)==r or j==0 or j==h-1) and "seam" or pick(metal,tone))
    end
  end
end
local function bead(x,y,r)
  for i=-r,r do for j=-r,r do
    local d=sqrt(i*i+j*j)
    if d<=r+.25 then
      local t=4.2-(i+j)*1.6/r
      if i*i+j*j+(.8*i+.9*j)*r<-.24*r*r then t=8
      elseif j>r*.42 then t=2.2 elseif j>=0 then t=t-.9 end
      c:px(x+i,y+j,d>r-.75 and "seam" or pick(metal,t))
    end
  end end
end

-- Sweep the centreline through the bends. Store distance along the pipe for
-- the collars and signed distance across it for the moving reflection.
local function pipe(nodes,ribs)
  local field={}
  local function at(k,t)
    local p,a,b,q=nodes[math.max(1,k-1)],nodes[k],nodes[k+1],nodes[math.min(#nodes,k+2)]
    local function axis(i)
      local m,n=(b[i]-p[i])/2,(q[i]-a[i])/2
      return a[i]+t*(m+t*(3*(b[i]-a[i])-2*m-n+t*(2*(a[i]-b[i])+m+n)))
    end
    return axis(1),axis(2),axis(3)
  end
  local lastX,lastY,length=nodes[1][1],nodes[1][2],0
  for k=1,#nodes-1 do
    for step=1,80 do
      local x,y,r=at(k,step/80)
      local dx,dy=x-lastX,y-lastY
      length=length+sqrt(dx*dx+dy*dy)
      lastX,lastY=x,y
      for j=math.ceil(y-r-2),floor(y+r+2) do
        for i=math.ceil(x-r-2),floor(x+r+2) do
          local d=sqrt((i-x)^2+(j-y)^2)
          local id=j*300+i
          if not field[id] or d<field[id].d then
            local side=(i-x)*dy-(j-y)*dx
            field[id]={d=d,u=(side<0 and -d or d)/r,r=r,l=length}
          end
        end
      end
    end
  end
  for id,p in pairs(field) do
    local u=p.u
    local rail=99
    for _,l in ipairs(ribs) do
      rail=math.min(rail,abs(l-p.l+.16*p.r*(1-u*u)))
    end
    local rim=p.r-p.d+(rail<1.6 and 1.15 or 0)
    if rim>=0 then
      local t=shine(u)+.5*sin(p.l*.17)+.25*sin(p.l*.51+floor(u*6))
      if rail<.7 then t=t+1.2 elseif rail<1.8 then t=t-2.7
      elseif rail<2.8 then t=t+.5 end
      if p.r<3 then t=4-u*4 end
      c:px(id%300,floor(id/300),rim<.88 and "seam" or pick(metal,t))
    end
  end
end

-- Tether and open bronze eye.
c:circle(72,201,7,"seam"):circle(72,201,6,"peach"):circle(72,201,5,"umber")
c:line(68,204,64,214,"burnt"):line(67,204,63,214,"gleam")
for i=0,83 do
  local y=198-floor(75*i/83+.5)
  c:line(76+i,y-1,76+i,y+1,"deep"):px(76+i,y,i%4==0 and "umber" or "ice")
end
bead(159,123,4)

-- Flared stays and porcelain cooling skirts, set behind the main barrel.
local function insulator(x,y,r)
  for i=0,2 do
    local h=y+i*7
    c:rect(x-r+5,h,2*r-9,7,"deep")
    c:rect(x-r+6,h,2*r-12,7,"cloud")
    c:rect(x-r+7,h,3,7,"ice")
    for j=-r,r do
      local u=j/r
      local a=h+floor(u*u*2.7)
      local tone=5.5-u*1.35
      c:line(x+j,a,x+j,a+4,"deep")
      c:line(x+j,a+1,x+j,a+2,pick(china,tone))
      c:px(x+j,a+3,pick(china,tone-1.6))
    end
  end
  drum(x,y+20,r-2,4,0)
end
for _,side in ipairs({-1,1}) do
  local x=170+side*17
  pipe({{x,150,3},{x+side*3,164,3},{x+side*14,179,3},{x+side*20,195,3}},{16})
  drum(x,130,6,40,-.7)
  insulator(x,133,10)
end
drum(170,103,10,78,-.6)
drum(170,134,12,5,0)
drum(170,154,12,5,0)
drum(170,170,15,7,0)
drum(170,177,20,22,-1.2)
drum(170,175,23,9,-.3)
for i=-18,18,6 do bead(170+i,179,2) end

-- The two curls share the shaft. The outer bell thickens at its lower joint.
pipe({{170,60,4},{181,48,4},{197,45,5},{213,52,6},{222,66,7},
      {223,86,8},{214,102,9},{198,112,10},{182,118,11},{177,124,11}},
      {11,26,43,61,79,98,118,136})
pipe({{170,70,2.7},{179,79,2.6},{189,79,2.5},{194,72,2.2},{191,66,2},{186,66,1.8},{185,70,1.6}}, {})
bead(185,70,2)
drum(170,22,3,72,0)
for _,h in ipairs({24,42,63,76,83}) do drum(170,h,5,4,0) end
bead(170,35,5)
bead(170,59,8)
drum(170,85,8,7,0)
insulator(170,89,14)
c:poly({{167,24},{170,1},{173,24}},"seam")
c:poly({{168,23},{170,2},{171,23}},"copper")
c:line(170,2,169,22,"sun")

-- Wet slate cleaves steeply towards the sea. Warm edges catch the same
-- break in the weather as the spiral above.
local function tooth(x,y,w,face)
  local base=249
  local lean=floor((base-y)*.34)
  local h=floor(w*.47)
  c:poly({{x-lean,base},{x-4,y+11},{x,y+3},{x+h,y},{x+w,y+2},
          {x+w+1,y+13},{x+w-lean,base}},"deep")
  c:poly({{x-lean+2,base},{x-3,y+11},{x,y+4},{x+h,y+1},
          {x+h-2,y+12},{x-lean+h,base}},face)
  c:poly({{x+h,y+1},{x+w-1,y+3},{x+w-4,math.min(y+18,base)},
          {x+h-lean,base},{x+h-4,math.min(y+20,base)}},"slate")
  c:poly({{x-1,y+5},{x+h,y},{x+w-3,y+1},{x+4,y+5},{x-5,y+18}},"cloud")
  c:line(x,y+3,x+h,y,"linen_l")
  c:path({{x+h-1,y+5},{x+h-2,y+13},{x+h-6,math.min(y+20,base)},{x+h-10,math.min(y+34,base)}},"deep")
  c:line(x-4,y+17,x-8,math.min(y+28,base),"wet")
end
tooth(111,190,43,"wet")
tooth(134,185,39,"shale")
tooth(165,193,44,"shale")
tooth(194,188,30,"slate")
tooth(216,207,29,"shale")
tooth(102,212,37,"slate")
tooth(63,206,45,"wet")
tooth(38,225,42,"shale")
tooth(131,220,35,"shale")
tooth(157,229,46,"slate")

-- Break the light across chips, narrow ledges and lichen.
for _,p in ipairs({{65,209,18},{88,207,9},{110,194,8},{131,190,17},
                   {149,187,14},{166,196,16},{195,191,8},{218,211,12},
                   {51,225,12},{136,221,10},{118,212,7}}) do
  local x,y,w=table.unpack(p)
  c:poly({{x,y},{x+5,y-2},{x+w,y-2},{x+w-5,y+1},{x+2,y+2}},"shale")
  c:line(x+2,y,x+w-2,y-2,"moss"):line(x+3,y-1,x+6,y-2,"linen_l")
  c:line(x+4,y+2,x+7,y+2,"slate")
end
for _,p in ipairs({{64,212},{119,195},{140,191},{171,198},{206,194},{93,214},{228,215}}) do
  local x,y=p[1],p[2]
  c:poly({{x,y},{x+4,y},{x-1,y+7},{x-5,y+21},{x-3,y+8}},"wet")
  c:line(x,y,x-2,y+6,"cloud")
  c:path({{x+6,y+3},{x+2,y+14},{x-3,y+19},{x-4,y+25}},"slate")
end
return s
